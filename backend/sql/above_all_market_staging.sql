-- Apply after above_all_schema.sql and above_all_admin.sql in a disposable/staging database.
begin;

alter table aa_private.wallet add column gems bigint not null default 0 check(gems>=0);
alter table aa_private.wallet add column raid_tokens bigint not null default 0 check(raid_tokens>=0);

create table aa_private.market_items (
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 item text not null, quantity bigint not null check(quantity>=0), primary key(account_id,item)
);
create table aa_private.market_journal (
 seq bigint generated always as identity unique,
 receipt uuid not null default gen_random_uuid() unique,
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 reference text not null, details jsonb not null, created_at timestamptz not null default now(),
 primary key(account_id,reference)
);
create index aa_market_journal_feed on aa_private.market_journal(account_id,seq);
create table aa_private.reward_codes (
 id uuid primary key default gen_random_uuid(),
 code_hash text not null unique check(code_hash ~ '^[a-f0-9]{64}$'),
 bundle jsonb not null, reason text not null check(reason in ('promo','event','compensation','giveaway')),
 expires_at timestamptz not null, allowed_account uuid references aa_private.accounts(id) on delete cascade,
 max_uses integer not null check(max_uses between 1 and 1000), used integer not null default 0 check(used between 0 and max_uses),
 reference text, created_by uuid not null, created_at timestamptz not null default now(), revoked_at timestamptz
);
create table aa_private.market_offers (
 id text primary key, currency text check(currency in ('gems','raid_tokens')), price integer not null check(price>0),
 bundle jsonb not null
);
insert into aa_private.market_offers values
 ('pet_mouse','gems',24,'{"pet_mouse":1}'), ('pet_dog','gems',36,'{"pet_dog":1}'),
 ('pet_capybara','gems',54,'{"pet_capybara":1}'), ('skin_mouse_twilight','gems',32,'{"skin_mouse_twilight":1}'),
 ('fruit','gems',18,'{"fruit":1}'),
 ('boost_double_coins','raid_tokens',4,'{"boost_double_coins":1}'),
 ('boost_double_score','raid_tokens',4,'{"boost_double_score":1}'),
 ('boost_double_xp','raid_tokens',4,'{"boost_double_xp":1}'),
 ('boost_rare_drops','raid_tokens',5,'{"boost_rare_drops":1}'),
 ('boost_head_start','raid_tokens',5,'{"boost_head_start":1}'),
 ('boost_extra_revive','raid_tokens',6,'{"boost_extra_revive":1}'),
 ('boost_boss_reward','raid_tokens',6,'{"boost_boss_reward":1}');

alter table aa_private.market_items enable row level security;
alter table aa_private.market_journal enable row level security;
alter table aa_private.reward_codes enable row level security;
alter table aa_private.market_offers enable row level security;
revoke all on aa_private.market_items,aa_private.market_journal,aa_private.reward_codes,aa_private.market_offers from public,anon,authenticated;
grant select,insert,update on aa_private.market_items,aa_private.reward_codes to service_role;
grant select,insert on aa_private.market_journal to service_role;
grant select on aa_private.market_offers to service_role;
grant usage,select on sequence aa_private.market_journal_seq_seq to service_role;

create function aa_private.valid_reward(bundle jsonb) returns boolean
language plpgsql immutable set search_path='' as $$
declare part record;
begin
 if bundle is null or jsonb_typeof(bundle)<>'object' or bundle='{}' or octet_length(bundle::text)>3000 then return false; end if;
 for part in select key,value from jsonb_each_text(bundle) loop
  if jsonb_typeof(bundle->part.key)<>'number' or part.value !~ '^[1-9][0-9]{0,5}$' then return false; end if;
  if part.key ~ '^pet_(spark|wisp|thorn|mist|shade|gear|glint|prism|breeze|beacon|trail|ember|zephyr|lumen|mosaic|rune|harvest|comet|quill|onyx|rime|siren|moss|bolt|trine|mouse|cat|dog|bird|capybara)$' then
   if part.value::integer>10 then return false; end if;
  elsif part.key='skin_mouse_twilight' then
   if part.value::integer<>1 then return false; end if;
  elsif part.key not in ('coins','gems','raid_tokens','fruit','guardian_shard','companion_shard','xp_orb','evolution_stone') then
   return false;
  end if;
 end loop;
 return true;
end $$;

-- Call only while holding the player's wallet row lock.
create function aa_private.market_balance(uid uuid) returns jsonb
language sql stable set search_path='' as $$
 select jsonb_build_object('account',account_id,'coins',coins,'gems',gems,'raid_tokens',raid_tokens,'revision',revision,
  'items',coalesce((select jsonb_object_agg(item,quantity) from aa_private.market_items where account_id=uid and quantity>0),'{}'::jsonb))
 from aa_private.wallet where account_id=uid
$$;

create function aa_private.market_award(uid uuid, ref text, bundle jsonb, spent jsonb default '{}'::jsonb,
 extra jsonb default '{}'::jsonb) returns aa_private.market_journal
language plpgsql set search_path='' as $$
declare entry aa_private.market_journal; gain record;
begin
 insert into aa_private.market_journal(account_id,reference,details) values(uid,ref,
  jsonb_build_object('reward',bundle,'spent',spent)||extra) returning * into entry;
 update aa_private.wallet set
  coins=coins+coalesce((bundle->>'coins')::bigint,0),
  gems=gems+coalesce((bundle->>'gems')::bigint,0)-coalesce((spent->>'gems')::bigint,0),
  raid_tokens=raid_tokens+coalesce((bundle->>'raid_tokens')::bigint,0)-coalesce((spent->>'raid_tokens')::bigint,0),
  revision=revision+1 where account_id=uid;
 for gain in select key,value from jsonb_each_text(bundle) where key not in ('coins','gems','raid_tokens') loop
  insert into aa_private.market_items as items(account_id,item,quantity) values(uid,gain.key,gain.value::bigint)
  on conflict(account_id,item) do update set quantity=case when excluded.item like 'skin_%' then 1 else items.quantity+excluded.quantity end;
 end loop;
 return entry;
end $$;

create function public.aa_market(p_token_hash text,p_action text,p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare uid uuid; w aa_private.wallet; item aa_private.market_offers; code aa_private.reward_codes;
 entry aa_private.market_journal; ref text; req text; cursor_id bigint; label text; outcome jsonb;
begin
 select a.id into uid from aa_private.sessions s join aa_private.accounts a on a.id=s.account_id and a.epoch=s.epoch
 where s.token_hash=p_token_hash and s.expires_at>now() and a.deactivated_at is null for share of a;
 if uid is null then return jsonb_build_object('ok',false,'code','unauthorized'); end if;
 if not aa_private.take_budget('market:'||uid::text,40,300) then
  return jsonb_build_object('ok',false,'code','try_later');
 end if;
 if p_action='market' then
  if coalesce(p_payload->>'after','0') !~ '^[0-9]{1,15}$' then return jsonb_build_object('ok',false,'code','invalid_request'); end if;
  cursor_id:=coalesce(p_payload->>'after','0')::bigint;
  return jsonb_build_object('ok',true,'wallet',aa_private.market_balance(uid),'receipts',
   coalesce((select jsonb_agg(to_jsonb(feed) order by feed.seq) from (
     select seq,receipt,details from aa_private.market_journal where account_id=uid and seq>cursor_id order by seq limit 50
   ) feed),'[]'::jsonb));
 end if;

 if p_action='redeem_code' then
  if coalesce(p_payload->>'code_hash','') !~ '^[a-f0-9]{64}$' then return jsonb_build_object('ok',false,'code','invalid_code'); end if;
  if not aa_private.take_budget('redeem:'||uid::text,6,300) then return jsonb_build_object('ok',false,'code','try_later'); end if;
  select * into code from aa_private.reward_codes where code_hash=p_payload->>'code_hash' for update;
  if code.id is null or (code.allowed_account is not null and code.allowed_account<>uid) then
   return jsonb_build_object('ok',false,'code','invalid_code');
  end if;
  ref:='code:'||code.id::text;
  select * into entry from aa_private.market_journal where account_id=uid and reference=ref;
  if entry.receipt is not null then
   return jsonb_build_object('ok',false,'code','already_used','receipt',to_jsonb(entry)-'account_id'-'reference',
    'wallet',aa_private.market_balance(uid));
  end if;
  if code.revoked_at is not null then return jsonb_build_object('ok',false,'code','revoked_code'); end if;
  if code.expires_at<=now() then return jsonb_build_object('ok',false,'code','expired_code'); end if;
  if code.used>=code.max_uses then return jsonb_build_object('ok',false,'code','already_used'); end if;
  perform 1 from aa_private.wallet where account_id=uid for update;
  update aa_private.reward_codes set used=used+1 where id=code.id;
  entry:=aa_private.market_award(uid,ref,code.bundle);
 elsif p_action in ('market_buy','market_arm') then
  req:=coalesce(p_payload->>'request','');
  if req !~ '^[a-f0-9]{32}$' then return jsonb_build_object('ok',false,'code','invalid_request'); end if;
  select * into w from aa_private.wallet where account_id=uid for update;
  ref:=p_action||':'||req;
  select * into entry from aa_private.market_journal where account_id=uid and reference=ref;
  if entry.receipt is null then
   label:=p_payload->>'offer';
   if p_action='market_buy' then
    select * into item from aa_private.market_offers where id=label;
    if item.id is null then return jsonb_build_object('ok',false,'code','invalid_offer'); end if;
    if (item.currency='gems' and w.gems<item.price) or (item.currency='raid_tokens' and w.raid_tokens<item.price) then
     return jsonb_build_object('ok',false,'code','insufficient_balance','wallet',aa_private.market_balance(uid));
    end if;
    if label like 'skin_%' and exists(select 1 from aa_private.market_items where account_id=uid and market_items.item=label and quantity>0) then
     return jsonb_build_object('ok',false,'code','already_owned');
    end if;
    entry:=aa_private.market_award(uid,ref,item.bundle,jsonb_build_object(item.currency,item.price),jsonb_build_object('offer',label));
   else
    if coalesce(label,'') !~ '^boost_(double_coins|double_score|double_xp|rare_drops|head_start|extra_revive|boss_reward)$'
      or coalesce(p_payload->>'device','') !~ '^[a-f0-9]{32}$' then return jsonb_build_object('ok',false,'code','invalid_request'); end if;
    update aa_private.market_items set quantity=quantity-1 where account_id=uid and market_items.item=label and quantity>0;
    if not found then return jsonb_build_object('ok',false,'code','not_owned','wallet',aa_private.market_balance(uid)); end if;
    outcome:=jsonb_build_object('activate',substr(label,7),'device',p_payload->>'device','offer',label);
    entry:=aa_private.market_award(uid,ref,'{}',jsonb_build_object(label,1),outcome);
   end if;
  elsif entry.details->>'offer' is distinct from p_payload->>'offer'
     or (p_action='market_arm' and entry.details->>'device' is distinct from p_payload->>'device') then
   return jsonb_build_object('ok',false,'code','request_conflict');
  end if;
 else
  return jsonb_build_object('ok',false,'code','invalid_request');
 end if;

 return jsonb_build_object('ok',true,'wallet',aa_private.market_balance(uid),'receipt',to_jsonb(entry)-'account_id'-'reference');
end $$;

create function public.aa_reward_admin(p_token_hash text,p_action text,p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare actor uuid; role_name text; entry aa_private.reward_codes; result jsonb;
 limit_count integer; expiration timestamptz; restricted uuid;
begin
 select a.id,r.role into actor,role_name from aa_private.sessions s
 join aa_private.accounts a on a.id=s.account_id and a.epoch=s.epoch
 join aa_private.admin_roles r on r.account_id=a.id
 where s.token_hash=p_token_hash and s.expires_at>now() and a.deactivated_at is null for share of a;
 if actor is null then return jsonb_build_object('ok',false,'code','forbidden'); end if;
 if not aa_private.take_budget('reward-admin:'||actor::text,40,300) then return jsonb_build_object('ok',false,'code','try_later'); end if;
 if p_action='history' then
  return jsonb_build_object('ok',true,'codes',coalesce((select jsonb_agg(to_jsonb(c)-'code_hash') from
   (select * from aa_private.reward_codes order by created_at desc limit 100) c),'[]'::jsonb),
   'redemptions',coalesce((select jsonb_agg(to_jsonb(j)) from
   (select receipt,account_id,reference,created_at,details from aa_private.market_journal where reference like 'code:%' order by seq desc limit 100) j),'[]'::jsonb));
 end if;
 if role_name<>'operator' then return jsonb_build_object('ok',false,'code','forbidden'); end if;
 if p_action='issue' then
  if not aa_private.valid_reward(p_payload->'bundle')
     or coalesce(p_payload->>'code_hash','') !~ '^[a-f0-9]{64}$'
     or coalesce(p_payload->>'max_uses','') !~ '^[1-9][0-9]{0,3}$'
     or coalesce(p_payload->>'reason','') not in ('promo','event','compensation','giveaway')
     or length(coalesce(p_payload->>'reference',''))>120 then
   return jsonb_build_object('ok',false,'code','invalid_request');
  end if;
  limit_count:=(p_payload->>'max_uses')::integer;
  begin
   expiration:=(p_payload->>'expires_at')::timestamptz;
   restricted:=nullif(p_payload->>'account','')::uuid;
  exception when invalid_text_representation or invalid_datetime_format or datetime_field_overflow then
   return jsonb_build_object('ok',false,'code','invalid_request');
  end;
  if expiration is null or expiration<=now() or expiration>now()+interval '1 year' or limit_count>1000
     or (restricted is not null and not exists(select 1 from aa_private.accounts where id=restricted and deactivated_at is null)) then
   return jsonb_build_object('ok',false,'code','invalid_request');
  end if;
  insert into aa_private.reward_codes(code_hash,bundle,reason,expires_at,allowed_account,max_uses,reference,created_by)
   values(p_payload->>'code_hash',p_payload->'bundle',p_payload->>'reason',expiration,restricted,limit_count,p_payload->>'reference',actor)
   returning * into entry;
 elsif p_action='revoke' then
  if coalesce(p_payload->>'id','') !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
   return jsonb_build_object('ok',false,'code','invalid_request');
  end if;
  update aa_private.reward_codes set revoked_at=now() where id=(p_payload->>'id')::uuid and used<max_uses and revoked_at is null returning * into entry;
  if entry.id is null then return jsonb_build_object('ok',false,'code','already_used_or_revoked'); end if;
 else
  return jsonb_build_object('ok',false,'code','invalid_request');
 end if;
 result:=to_jsonb(entry)-'code_hash';
 insert into aa_private.admin_log(actor,action,after_value) values(actor,'reward_code_'||p_action,result);
 return jsonb_build_object('ok',true,'record',result);
end $$;

-- The existing verified raid claim's unique row grants one token in the same transaction.
create function aa_private.raid_token_after_claim() returns trigger
language plpgsql set search_path='' as $$
begin
 perform 1 from aa_private.wallet where account_id=new.account_id for update;
 perform aa_private.market_award(new.account_id,'raid:'||new.raid_id::text,'{"raid_tokens":1}');
 return new;
end $$;
create trigger aa_raid_token after insert on aa_private.raid_claims
 for each row execute function aa_private.raid_token_after_claim();

revoke all on function public.aa_market(text,text,jsonb),public.aa_reward_admin(text,text,jsonb),
 aa_private.valid_reward(jsonb),aa_private.market_balance(uuid),
 aa_private.market_award(uuid,text,jsonb,jsonb,jsonb),aa_private.raid_token_after_claim() from public,anon,authenticated;
grant execute on function public.aa_market(text,text,jsonb),public.aa_reward_admin(text,text,jsonb),
 aa_private.valid_reward(jsonb),aa_private.market_balance(uuid),
 aa_private.market_award(uuid,text,jsonb,jsonb,jsonb),aa_private.raid_token_after_claim() to service_role;
commit;
