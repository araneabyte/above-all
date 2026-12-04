-- Run in a disposable database after schema, admin and market staging migrations.
begin;
create temp table market_fixture(username text,id uuid);
with created as (
 insert into aa_private.accounts(username,pin_salt,pin_hash,recovery_hash)
 select username,repeat(symbol,32),repeat(symbol,64),repeat(symbol,64)
 from (values ('mktops','a'),('mkta','b'),('mktb','c'),('mktrev','d')) p(username,symbol)
 returning username,id
)
insert into market_fixture select * from created;
insert into aa_private.wallet(account_id) select id from market_fixture;
insert into aa_private.admin_roles select id,case username when 'mktops' then 'operator' else 'reviewer' end
 from market_fixture where username in ('mktops','mktrev');
insert into aa_private.sessions(token_hash,account_id,expires_at,epoch)
 select repeat(case username when 'mktops' then 'a' when 'mkta' then 'b' when 'mktb' then 'c' else 'd' end,64),
 id,now()+interval '1 hour',1 from market_fixture;
grant select on market_fixture to service_role;
set local role service_role;
do $$
declare operator text:=repeat('a',64); player text:=repeat('b',64); other text:=repeat('c',64); reviewer text:=repeat('d',64);
 token_hash text:=repeat('1',64); expired_hash text:=repeat('2',64); revoked_hash text:=repeat('3',64);
 args jsonb; issued jsonb; result jsonb; original jsonb; rid uuid; uid uuid;
begin
 select id into uid from market_fixture where username='mkta';
 if has_function_privilege('anon','public.aa_market(text,text,jsonb)','EXECUTE') or
    has_function_privilege('authenticated','public.aa_reward_admin(text,text,jsonb)','EXECUTE') then
  raise exception 'client has privileged RPC access';
 end if;
 args:=jsonb_build_object('code_hash',token_hash,'reason','promo','max_uses',2,'expires_at',now()+interval '1 day',
  'bundle','{"coins":5,"gems":100,"raid_tokens":10,"pet_mouse":1,"skin_mouse_twilight":1,"fruit":2,"xp_orb":5}'::jsonb);
 if public.aa_reward_admin(player,'issue',args)->>'code' is distinct from 'forbidden'
    or public.aa_reward_admin(reviewer,'issue',args)->>'code' is distinct from 'forbidden' then
  raise exception 'code issued without operator role';
 end if;
 if public.aa_reward_admin(operator,'issue',args||'{"reason":"commercial"}')->>'code' is distinct from 'invalid_request'
    or public.aa_reward_admin(operator,'issue',args||'{"bundle":{"gems":-5}}')->>'code' is distinct from 'invalid_request' then
  raise exception 'invalid commercial or negative bundle accepted';
 end if;
 issued:=public.aa_reward_admin(operator,'issue',args);
 if issued->>'ok' is distinct from 'true' or issued->'record' ? 'code_hash' then raise exception 'issuance %',issued; end if;
 original:=public.aa_market(player,'redeem_code',jsonb_build_object('code_hash',token_hash));
 if original->>'ok' is distinct from 'true' or original#>>'{wallet,gems}' is distinct from '100' then raise exception 'award %',original; end if;
 result:=public.aa_market(player,'redeem_code',jsonb_build_object('code_hash',token_hash));
 if result->>'code' is distinct from 'already_used' or result#>>'{receipt,receipt}' is distinct from original#>>'{receipt,receipt}' then
  raise exception 'duplicate %',result;
 end if;
 if public.aa_market(other,'redeem_code',jsonb_build_object('code_hash',token_hash))->>'ok' is distinct from 'true' then
  raise exception 'limited-use second account rejected';
 end if;
 args:=jsonb_build_object('offer','pet_dog','request',repeat('0',32));
 original:=public.aa_market(player,'market_buy',args);
 result:=public.aa_market(player,'market_buy',args);
 if original#>>'{wallet,gems}' is distinct from '64' or original#>>'{receipt,receipt}' is distinct from result#>>'{receipt,receipt}'
    or result#>>'{wallet,items,pet_dog}' is distinct from '1' then raise exception 'buy idempotency % %',original,result; end if;
 if public.aa_market(player,'market_buy',args||'{"offer":"fruit"}')->>'code' is distinct from 'request_conflict' then raise exception 'request key reused'; end if;
 result:=public.aa_market(player,'market_buy',jsonb_build_object('offer','boost_double_score','request',repeat('2',32)));
 if result#>>'{wallet,raid_tokens}' is distinct from '6' then raise exception 'token debit %',result; end if;
 args:=jsonb_build_object('offer','boost_double_score','request',repeat('3',32),'device',repeat('4',32));
 original:=public.aa_market(player,'market_arm',args);
 result:=public.aa_market(player,'market_arm',args);
 if original#>>'{receipt,details,activate}' is distinct from 'double_score' or result#>>'{wallet,items,boost_double_score}' is not null
    or original#>>'{receipt,receipt}' is distinct from result#>>'{receipt,receipt}' then
  raise exception 'activation retry % %',original,result;
 end if;
 args:=jsonb_build_object('code_hash',expired_hash,'reason','event','max_uses',1,'expires_at',now()+interval '1 day','bundle','{"gems":1}'::jsonb);
 issued:=public.aa_reward_admin(operator,'issue',args);
 if issued->>'ok' is distinct from 'true' then raise exception 'issue expired fixture %',issued; end if;
 update aa_private.reward_codes set expires_at=now()-interval '1 hour' where code_hash=expired_hash;
 if public.aa_market(player,'redeem_code',jsonb_build_object('code_hash',expired_hash))->>'code' is distinct from 'expired_code' then raise exception 'expiry ignored'; end if;
 issued:=public.aa_reward_admin(operator,'issue',args||jsonb_build_object('code_hash',revoked_hash,'account',uid));
 if public.aa_market(other,'redeem_code',jsonb_build_object('code_hash',revoked_hash))->>'code' is distinct from 'invalid_code' then raise exception 'account restriction bypassed'; end if;
 if public.aa_reward_admin(operator,'revoke',jsonb_build_object('id',issued#>>'{record,id}'))->>'ok' is distinct from 'true' then raise exception 'revoke failed'; end if;
 if public.aa_market(player,'redeem_code',jsonb_build_object('code_hash',revoked_hash))->>'code' is distinct from 'revoked_code' then raise exception 'revocation ignored'; end if;
 if public.aa_market(player,'redeem_code','{"code_hash":"no"}')->>'code' is distinct from 'invalid_code' then raise exception 'invalid code accepted'; end if;
 for i in 1..4 loop
  result:=public.aa_market(player,'redeem_code',jsonb_build_object('code_hash',repeat('f',64)));
 end loop;
 if result->>'code' is distinct from 'try_later' then raise exception 'redemption limit not applied'; end if;
 insert into aa_private.raids(title,starts_at,ends_at,boss_slot,hp,max_hp,reward_coins)
  values('Market trial',now()-interval '1 day',now()+interval '1 day',0,0,20,5) returning id into rid;
 insert into aa_private.raid_claims(raid_id,account_id) values(rid,uid);
 insert into aa_private.raid_claims(raid_id,account_id) values(rid,uid) on conflict do nothing;
 result:=public.aa_market(player,'market','{}');
 if result#>>'{wallet,raid_tokens}' is distinct from '7' or jsonb_array_length(result->'receipts')<>5 then
  raise exception 'raid token or ledger duplicated %',result;
 end if;
 result:=public.aa_reward_admin(reviewer,'history','{}');
 if jsonb_array_length(result->'redemptions')<>2 or result->'codes' @> '[{"code_hash":null}]' then raise exception 'private audit incomplete'; end if;
end $$;
reset role;
rollback;
