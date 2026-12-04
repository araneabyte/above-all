// No dependencies, no client service key. Custom opaque sessions (not Supabase JWT).
// Deploy with gateway JWT verification disabled ONLY for this endpoint,
// after verifying the endpoint's own authentication and throttling in staging.
const encoder = new TextEncoder();
const hex = (a: Uint8Array) => Array.from(a, n => n.toString(16).padStart(2,"0")).join("");
const random = (n: number) => hex(crypto.getRandomValues(new Uint8Array(n)));
const sha = async (s: string) => hex(new Uint8Array(await crypto.subtle.digest("SHA-256", encoder.encode(s))));
const reply = (status: number, body: unknown) => Response.json(body,{status,headers:{"Cache-Control":"no-store","X-Content-Type-Options":"nosniff"}});
const bad = () => reply(400,{ok:false,code:"invalid_request"});
const fail = () => reply(401,{ok:false,code:"invalid_credentials"});
const tokenPattern = /^[a-f0-9]{64}$/;
const usernamePattern = /^[A-Za-z0-9]{3,6}$/;
const pinPattern = /^[0-9]{7}$/;
type Obj = Record<string, unknown>;
function obj(x:unknown): x is Obj { return typeof x==="object" && x!==null && !Array.isArray(x); }
function validProfile(payload: Obj): boolean {
 const name = payload.display_name, avatar = payload.avatar_png;
 if (typeof name !== "string" || !name.trim() || [...name.trim()].length > 24 || /[\u0000-\u001f\u007f]/.test(name))
  return false;
 if (typeof avatar !== "string" || avatar.length > 100000 || !/^[A-Za-z0-9+/]*={0,2}$/.test(avatar)) return false;
 if (!avatar) return true;
 try {
  const header = Uint8Array.from(atob(avatar.slice(0, 44)), char => char.charCodeAt(0));
  if (header.length < 29 || ![137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82].every((byte,i) => header[i] === byte))
   return false;
  const view = new DataView(header.buffer);
  return view.getUint32(16) === 128 && view.getUint32(20) === 128;
 } catch { return false; }
}

function timingEqual(a:string,b:string):boolean {
 if(a.length!==b.length)return false;
 let diff=0; for(let i=0;i<a.length;i++)diff|=a.charCodeAt(i)^b.charCodeAt(i);
 return diff===0;
}
async function pinDigest(pin:string,salt:string,pepper:string):Promise<string>{
 const key=await crypto.subtle.importKey("raw",encoder.encode(pepper),{name:"HMAC",hash:"SHA-256"},false,["sign"]);
 const pre=await crypto.subtle.sign("HMAC",key,encoder.encode(pin));
 const material=await crypto.subtle.importKey("raw",pre,"PBKDF2",false,["deriveBits"]);
 const bytes=new Uint8Array(salt.match(/../g)!.map(v=>parseInt(v,16)));
 const bits=await crypto.subtle.deriveBits({name:"PBKDF2",hash:"SHA-256",salt:bytes,iterations:600000},material,256);
 return hex(new Uint8Array(bits));
}
async function readBounded(req:Request):Promise<unknown>{
 const reader=req.body?.getReader(); if(!reader)throw Error("body");
 let size=0;const chunks:Uint8Array[]=[];
 try{while(true){const {done,value}=await reader.read();if(done)break;if(value){size+=value.length;if(size>1000000){await reader.cancel();throw Error("size");}chunks.push(value);}}}finally{reader.releaseLock();}
 const bytes=new Uint8Array(size);let pos=0;for(const part of chunks){bytes.set(part,pos);pos+=part.length;}
 return JSON.parse(new TextDecoder("utf-8",{fatal:true}).decode(bytes));
}
async function rpc(name:string,payload:Obj):Promise<Obj>{
 const url=Deno.env.get("SUPABASE_URL"),key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
 if(!url||!key)throw Error("configuration");
 const res=await fetch(url+"/rest/v1/rpc/"+name,{method:"POST",headers:{apikey:key,Authorization:"Bearer "+key,"Content-Type":"application/json"},body:JSON.stringify(payload),signal:AbortSignal.timeout(8000)});
 if(!res.ok)throw Error("rpc");
 const data:unknown=await res.json();if(!obj(data))throw Error("rpc_shape");return data;
}
Deno.serve(async(req:Request)=>{
 if(req.method!=="POST")return reply(405,{ok:false,code:"method"});
 if(!(req.headers.get("content-type")||"").toLowerCase().startsWith("application/json"))return bad();
 let body:unknown;try{body=await readBounded(req);}catch{return bad();}
 if(!obj(body)||typeof body.action!=="string")return bad();
 const action=body.action;
 const payload=obj(body.payload)?body.payload:{};
 const authorization=req.headers.get("authorization")||"";
 const bearer=authorization.startsWith("Bearer ")&&tokenPattern.test(authorization.slice(7))?authorization.slice(7):"";
 const checkPin=["login","reactivate","delete_account"].includes(action);
 try{
  if(checkPin||["register","recover"].includes(action)){
   const username=payload.username,pin=payload.pin;
   if(typeof username!=="string"||!usernamePattern.test(username)||typeof pin!=="string"||!pinPattern.test(pin))return bad();
   if(action==="recover"&&(typeof payload.recovery!=="string"||!tokenPattern.test(payload.recovery)))return fail();
   if(action==="delete_account"&&(!bearer||payload.confirmation!=="DELETE"))return bad();
   const pepper=Deno.env.get("AA_PIN_PEPPER");
   if(!pepper||pepper.length<43)return reply(503,{ok:false,code:"not_configured"});
   const normalized=username.toLowerCase();
   const lookup=await rpc("aa_auth_lookup",{p_username:normalized});
   if(lookup.limited===true)return reply(429,{ok:false,code:"try_later"});
   if(lookup.ok!==true)return fail();
   const salt=checkPin&&typeof lookup.salt==="string"?lookup.salt:random(16);
   const digest=await pinDigest(pin,salt,pepper);
   if(checkPin&&(lookup.exists!==true||typeof lookup.hash!=="string"||!timingEqual(digest,lookup.hash)))return fail();
   if(action==="register"&&lookup.exists===true)return fail();
   const token=action==="delete_account"?bearer:random(32), recovery=random(32);
   const result=await rpc("aa_auth_finish",{
    p_action:action,p_username:normalized,p_expected_hash:checkPin?digest:null,p_epoch:checkPin?lookup.epoch:null,
    p_salt:salt,p_hash:digest,p_recovery_old:action==="recover"?await sha(String(payload.recovery)):null,
    p_recovery_new:await sha(recovery),p_token_hash:await sha(token)
   });
   if(result.code==="account_inactive")return reply(409,{ok:false,code:"account_inactive"});
   if(result.ok!==true)return fail();
   if(action==="delete_account")return reply(200,{ok:true});
   if(result.inactive===true)return reply(200,{ok:true,username:result.username,inactive:true,recovery});
   return reply(200,{ok:true,username:result.username,token,expires_in:result.expires_in,...(["register","recover"].includes(action)?{recovery}: {})});
  }
  if(action==="admin"){
   if(!bearer)return fail();
   if(typeof payload.operation!=="string"||!obj(payload.data))return bad();
   const result=await rpc("aa_admin",{p_token_hash:await sha(bearer),p_action:payload.operation,p_payload:payload.data});
   return reply(result.code==="forbidden"?403:result.code==="try_later"?429:result.ok===true?200:409,result);
  }
  if(action==="reward_admin"){
   if(!bearer)return fail();
   const operation=payload.operation, data=payload.data;
   if(typeof operation!=="string"||!obj(data)||!["issue","revoke","history"].includes(operation))return bad();
   const plain=operation==="issue"?random(18).toUpperCase():"";
   const result=await rpc("aa_reward_admin",{p_token_hash:await sha(bearer),p_action:operation,
    p_payload:{...data,...(plain?{code_hash:await sha(plain)}:{})}});
   return reply(result.code==="forbidden"?403:result.code==="try_later"?429:result.ok===true?200:409,
    result.ok===true&&plain?{...result,code:plain.match(/.{6}/g)!.join("-")}:result);
  }
  if(["market","market_buy","market_arm","redeem_code"].includes(action)){
   if(!bearer)return fail();
   let parameters=payload;
   if(action==="redeem_code"){
    const input=payload.code;
    if(typeof input!=="string"||input.length>64)return reply(400,{ok:false,code:"invalid_code"});
    const normalized=input.trim().replace(/-/g,"").toUpperCase();
    if(!/^[A-F0-9]{36}$/.test(normalized))return reply(400,{ok:false,code:"invalid_code"});
    parameters={code_hash:await sha(normalized)};
   }
   const result=await rpc("aa_market",{p_token_hash:await sha(bearer),p_action:action,p_payload:parameters});
   return reply(result.code==="unauthorized"?401:result.code==="try_later"?429:result.ok===true?200:409,result);
  }
  const allowed=["deactivate","logout","aime_policy","snapshot","profile_get","profile_put","backup_get","backup_put","sync","friend_request","friend_accept","friends","leaderboard","raids","raid_claim","events","revive","issue_run","issue_raid","submit_run","run_status","abandon_run"];
  if(!allowed.includes(action))return bad();
  if(!bearer)return fail();
  if(action==="profile_put"&&!validProfile(payload))return bad();
  const result=await rpc("aa_game",{p_token_hash:await sha(bearer),p_action:action,p_payload:payload});
  return reply(result.code==="unauthorized"?401:result.ok===true?200:409,result);
 }catch{ // Never log credentials, request bodies or privileged responses.
  return reply(503,{ok:false,code:"service_unavailable"});
 }
});
