-- Forward staging migration from the 0.8.5 schema.
-- Drain previously queued replay jobs with their original worker before applying.
-- The issuer and deployed worker must both use flight-0.8.6 after the cutover.
begin;
create table aa_private.player_profiles (
 account_id uuid primary key references aa_private.accounts(id) on delete cascade,
 display_name text not null check(char_length(display_name) between 1 and 24),
 emblem text not null check(emblem in ('fairy','mech','crossbreed','steampunk')),
 avatar_png text not null default '' check(octet_length(avatar_png)<=100000)
);
-- Backups are private offline journals. No competitive action reads this data.
create table aa_private.practice_backups (
 account_id uuid primary key references aa_private.accounts(id) on delete cascade,
 revision integer not null check(revision>0),
 journal jsonb not null check(jsonb_typeof(journal)='object' and octet_length(journal::text)<=600000),
 updated_at timestamptz not null default now()
);

alter table aa_private.player_profiles enable row level security;
alter table aa_private.practice_backups enable row level security;
revoke all on aa_private.player_profiles,aa_private.practice_backups from public,anon,authenticated;
grant select,insert,update,delete on aa_private.player_profiles,aa_private.practice_backups to service_role;

create or replace function public.aa_game(p_token_hash text,p_action text,p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare uid uuid; target uuid; rid uuid; active_ruleset constant text := 'flight-0.8.6'; attempt aa_private.run_attempts%rowtype; r aa_private.raids%rowtype; run_mode text; deadline timestamptz; ev jsonb; eid text; old_payload jsonb; old_status text; receipts jsonb:='[]'::jsonb; rowcount integer; w aa_private.wallet%rowtype;
begin
 if p_action='deactivate' then
  select s.account_id into uid from aa_private.sessions s join aa_private.accounts a on a.id=s.account_id and a.epoch=s.epoch
   where s.token_hash=p_token_hash and s.expires_at>now() and a.deactivated_at is null for update of a;
  if uid is null then return jsonb_build_object('ok',false,'code','unauthorized'); end if;
  update aa_private.accounts set deactivated_at=now(),epoch=epoch+1 where id=uid;
  delete from aa_private.sessions where account_id=uid;
  return jsonb_build_object('ok',true);
 end if;
 select s.account_id into uid from aa_private.sessions s join aa_private.accounts a on a.id=s.account_id and a.epoch=s.epoch
  where s.token_hash=p_token_hash and s.expires_at>now() and a.deactivated_at is null for share of a;
 if uid is null then return jsonb_build_object('ok',false,'code','unauthorized'); end if;
 if p_action='logout' then
  delete from aa_private.sessions where token_hash=p_token_hash;
  return jsonb_build_object('ok',true);
 elsif p_action='aime_policy' then
  if not aa_private.take_budget('aime_policy:'||uid::text,12,3600) then return jsonb_build_object('ok',false,'code','try_later'); end if;
  select jsonb_build_object('payload',payload,'signature',signature) into ev from aa_private.aime_policy_envelopes where published and issued_at<=now() and expires_at>now() order by issued_at desc,config_id desc limit 1;
  if ev is null then return jsonb_build_object('ok',false,'code','policy_unavailable'); end if;
  return jsonb_build_object('ok',true,'envelope',ev);
 elsif p_action='snapshot' then
  select * into w from aa_private.refresh_raid_energy(uid);
  return jsonb_build_object('ok',true,'coins',w.coins,'energy',w.energy,'revision',w.revision,'characters',(select coalesce(jsonb_agg(character_id),'[]'::jsonb) from aa_private.character_ownership where account_id=uid),'companions',(select coalesce(jsonb_agg(jsonb_build_object('id',id,'family',family,'stage',stage,'xp',xp)),'[]'::jsonb) from aa_private.companions where account_id=uid));
 elsif p_action='profile_get' then
  return jsonb_build_object('ok',true,'player_id',uid,'profile',coalesce((
   select jsonb_build_object('display_name',display_name,'emblem',emblem,'avatar_png',avatar_png)
   from aa_private.player_profiles where account_id=uid),'{}'::jsonb));
 elsif p_action='profile_put' then
  if jsonb_typeof(p_payload->'display_name') is distinct from 'string'
    or char_length(btrim(p_payload->>'display_name')) not between 1 and 24
    or coalesce(p_payload->>'emblem','') not in ('fairy','mech','crossbreed','steampunk')
    or jsonb_typeof(p_payload->'avatar_png') is distinct from 'string'
    or octet_length(p_payload->>'avatar_png')>100000 then
   return jsonb_build_object('ok',false,'code','invalid_profile');
  end if;
  if not aa_private.take_budget('profile:'||uid::text,30,3600) then
   return jsonb_build_object('ok',false,'code','try_later');
  end if;
  insert into aa_private.player_profiles(account_id,display_name,emblem,avatar_png)
   values(uid,btrim(p_payload->>'display_name'),p_payload->>'emblem',p_payload->>'avatar_png')
  on conflict(account_id) do update set display_name=excluded.display_name,emblem=excluded.emblem,avatar_png=excluded.avatar_png;
  return jsonb_build_object('ok',true,'player_id',uid);
 elsif p_action='backup_get' then
  return jsonb_build_object('ok',true,'backup',coalesce((
   select jsonb_build_object('revision',revision,'journal',journal,'updated_at',updated_at)
   from aa_private.practice_backups where account_id=uid),'{}'::jsonb));
 elsif p_action='backup_put' then
  if jsonb_typeof(p_payload->'journal') is distinct from 'object'
    or (p_payload->'journal'->'version') is distinct from '1'::jsonb
    or octet_length((p_payload->'journal')::text)>600000
    or jsonb_typeof(p_payload->'expected_revision') is distinct from 'number'
    or coalesce(p_payload->>'expected_revision','') !~ '^[0-9]{1,9}$' then
   return jsonb_build_object('ok',false,'code','invalid_backup');
  end if;
  if not aa_private.take_budget('backup:'||uid::text,30,3600) then
   return jsonb_build_object('ok',false,'code','try_later');
  end if;
  rowcount:=(p_payload->>'expected_revision')::integer;
  if rowcount=0 then
   insert into aa_private.practice_backups(account_id,revision,journal)
    values(uid,1,p_payload->'journal') on conflict(account_id) do nothing
    returning jsonb_build_object('revision',revision) into ev;
  else
   update aa_private.practice_backups
    set journal=p_payload->'journal',revision=revision+1,updated_at=now()
    where account_id=uid and revision=rowcount
    returning jsonb_build_object('revision',revision) into ev;
  end if;
  if ev is null then return jsonb_build_object('ok',false,'code','backup_conflict'); end if;
  return ev || jsonb_build_object('ok',true);
 elsif p_action='sync' then
  if jsonb_typeof(p_payload->'events') is distinct from 'array' or jsonb_array_length(p_payload->'events')>50 then return jsonb_build_object('ok',false,'code','invalid_batch'); end if;
  for ev in select value from jsonb_array_elements(p_payload->'events') loop
   eid:=ev->>'id';
   if eid is null or length(eid) not between 1 and 160 or jsonb_typeof(ev)!='object' or octet_length(ev::text)>4096 or ev->>'kind' is distinct from 'run_summary' then
    receipts:=receipts||jsonb_build_array(jsonb_build_object('id',eid,'status','invalid')); continue;
   end if;
   insert into aa_private.sync_events(account_id,event_id,payload,status) values(uid,eid,ev,'practice_only') on conflict(account_id,event_id) do nothing;
   select payload,status into old_payload,old_status from aa_private.sync_events where account_id=uid and event_id=eid;
   receipts:=receipts||jsonb_build_array(jsonb_build_object('id',eid,'status',case when old_payload=ev then old_status else 'conflict' end));
  end loop;
  return jsonb_build_object('ok',true,'receipts',receipts);
 elsif p_action in ('issue_run','issue_raid') then
  perform 1 from aa_private.wallet where account_id=uid for update;
  if not aa_private.take_budget('run:'||uid::text,10,3600) then return jsonb_build_object('ok',false,'code','try_later'); end if;
  select * into attempt from aa_private.run_attempts where account_id=uid and ruleset=active_ruleset and status='issued' and expires_at>now() order by created_at desc limit 1;
  if found then return jsonb_build_object('ok',false,'code','active_attempt','attempt_id',attempt.id); end if;
  run_mode:='challenge'; deadline:=now()+interval '10 minutes';
  if p_action='issue_raid' then
   if coalesce(p_payload->>'raid_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then return jsonb_build_object('ok',false,'code','invalid_raid'); end if;
   rid:=(p_payload->>'raid_id')::uuid;
   select * into r from aa_private.raids where id=rid and starts_at<=now() and ends_at>now()+interval '80 seconds' and hp>0;
   if not found then return jsonb_build_object('ok',false,'code','raid_unavailable'); end if;
   select * into w from aa_private.refresh_raid_energy(uid);
   if w.energy<1 then return jsonb_build_object('ok',false,'code','insufficient_energy'); end if;
   run_mode:='raid'; deadline:=least(deadline,r.ends_at);
  end if;
  insert into aa_private.run_attempts(account_id,seed,ruleset,loadout,mode,expires_at,raid_id)
  values(uid,floor(random()*2147483647)::bigint,active_ruleset,'{"character":"fairy","pets":["spark","wisp"],"stages":{},"damage":0,"assist":false,"relief":0}'::jsonb || case when run_mode='raid' then jsonb_build_object('raid_boss',r.boss_slot) else '{"ranked":true}'::jsonb end,run_mode,deadline,rid)
  returning * into attempt;
  if run_mode='raid' then
   insert into aa_private.ledger(account_id,event_id,coins,energy) values(uid,'raid_attempt:'||attempt.id::text,0,-1);
   update aa_private.wallet set energy=energy-1,revision=revision+1,energy_anchor=case when energy>=7 then now() else energy_anchor end where account_id=uid;
  end if;
  return jsonb_build_object('ok',true,'attempt_id',attempt.id,'mode',attempt.mode,'expires_at',attempt.expires_at,'spec',attempt.loadout||jsonb_build_object('ruleset',attempt.ruleset,'seed',attempt.seed));
 elsif p_action in ('submit_run','run_status','abandon_run') then
  if coalesce(p_payload->>'attempt_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then return jsonb_build_object('ok',false,'code','invalid_attempt'); end if;
  select * into attempt from aa_private.run_attempts where id=(p_payload->>'attempt_id')::uuid and account_id=uid for update;
  if not found then return jsonb_build_object('ok',false,'code','invalid_attempt'); end if;
  if p_action='abandon_run' then
   if exists(select 1 from aa_private.replay_jobs where attempt_id=attempt.id) then
    return jsonb_build_object('ok',false,'code','already_submitted');
   end if;
   update aa_private.run_attempts set status='rejected' where id=attempt.id and status='issued';
   return jsonb_build_object('ok',true);
  end if;
  if p_action='run_status' then
   if attempt.status='issued' and attempt.expires_at<=now() and not exists(select 1 from aa_private.replay_jobs where attempt_id=attempt.id) then
    update aa_private.run_attempts set status='rejected' where id=attempt.id returning * into attempt;
   end if;
   return jsonb_build_object('ok',true,'status',attempt.status,'score',attempt.score,'coins',attempt.coins,'mode',attempt.mode);
  end if;
  if exists(select 1 from aa_private.replay_jobs where attempt_id=attempt.id) then return jsonb_build_object('ok',true,'status',attempt.status); end if;
  if attempt.status<>'issued' or attempt.expires_at<=now() then return jsonb_build_object('ok',false,'code','expired_attempt'); end if;
  ev:=p_payload->'record';
  if ev#>>'{config,ruleset}' is distinct from attempt.ruleset then return jsonb_build_object('ok',false,'code','ruleset_mismatch'); end if;
  if jsonb_typeof(ev) is distinct from 'object' or octet_length(ev::text)>950000 or jsonb_typeof(ev->'frames') is distinct from 'array' then return jsonb_build_object('ok',false,'code','invalid_replay'); end if;
  if jsonb_array_length(ev->'frames') not between 1 and 18000 or jsonb_array_length(ev->'frames')>extract(epoch from (now()-attempt.created_at))*60+120 then return jsonb_build_object('ok',false,'code','invalid_duration'); end if;
  insert into aa_private.replay_jobs(attempt_id,record) values(attempt.id,ev);
  return jsonb_build_object('ok',true,'status','queued');
 elsif p_action='friend_request' then
  select id into target from aa_private.accounts where username=lower(p_payload->>'username') and deactivated_at is null;
  if target is null or target=uid then return jsonb_build_object('ok',false,'code','unavailable'); end if;
  insert into aa_private.friends(requester,recipient) values(uid,target) on conflict do nothing;
  return jsonb_build_object('ok',true);
 elsif p_action='friend_accept' then
  select id into target from aa_private.accounts where username=lower(p_payload->>'username') and deactivated_at is null;
  update aa_private.friends set status='accepted' where requester=target and recipient=uid and status='pending';
  get diagnostics rowcount=row_count;
  return jsonb_build_object('ok',rowcount=1);
 elsif p_action='friends' then
  return jsonb_build_object('ok',true,'items',(select coalesce(jsonb_agg(jsonb_build_object('username',a.username,'status',f.status,'incoming',f.recipient=uid)),'[]'::jsonb) from aa_private.friends f join aa_private.accounts a on a.id=case when f.requester=uid then f.recipient else f.requester end where uid in(f.requester,f.recipient) and a.deactivated_at is null));
 elsif p_action='leaderboard' then
  with best as (
   select t.account_id,max(t.score) as score
   from aa_private.run_attempts t join aa_private.accounts a on a.id=t.account_id
   where a.deactivated_at is null and t.status='verified' and t.mode='challenge' and t.ruleset=active_ruleset
   group by t.account_id
  ), ranked as (
   select b.account_id,b.score,rank() over(order by b.score desc) as position
   from best b
  ), board as (
   select a.username,coalesce(p.display_name,a.username) as display_name,
    coalesce(p.emblem,'fairy') as emblem,r.score,r.position
   from ranked r join aa_private.accounts a on a.id=r.account_id
   left join aa_private.player_profiles p on p.account_id=r.account_id
   order by r.position,a.username limit 100
  )
  select jsonb_build_object('ok',true,'items',coalesce((select jsonb_agg(to_jsonb(b) order by b.position,b.username) from board b),'[]'::jsonb),
    'your_rank',(select position from ranked where account_id=uid),
    'your_score',(select score from ranked where account_id=uid)) into ev;
  return ev;
 elsif p_action='raids' then
  select * into w from aa_private.refresh_raid_energy(uid);
  return jsonb_build_object('ok',true,'energy',w.energy,'items',(select coalesce(jsonb_agg(to_jsonb(r2) order by r2.ends_at),'[]'::jsonb) from (select listed.id,listed.title,listed.boss_slot,listed.hp,listed.max_hp,listed.ends_at,listed.reward_coins,
    coalesce((select sum(c.damage) from aa_private.raid_contributions c where c.raid_id=listed.id and c.account_id=uid),0) as your_damage,
    exists(select 1 from aa_private.raid_claims c where c.raid_id=listed.id and c.account_id=uid) as claimed,
    listed.ends_at>now()+interval '80 seconds' and listed.hp>0 as open
    from aa_private.raids listed where listed.starts_at<=now() and
    (listed.ends_at>now() or (listed.hp=0 and exists(select 1 from aa_private.raid_contributions c where c.raid_id=listed.id and c.account_id=uid))) order by listed.ends_at desc limit 50) r2));
 elsif p_action='raid_claim' then
  if coalesce(p_payload->>'raid_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then return jsonb_build_object('ok',false,'code','invalid_raid'); end if;
  rid:=(p_payload->>'raid_id')::uuid;
  select * into r from aa_private.raids where id=rid for update;
  if not found or r.hp<>0 or not exists(select 1 from aa_private.raid_contributions where raid_id=rid and account_id=uid) then return jsonb_build_object('ok',false,'code','ineligible'); end if;
  insert into aa_private.raid_claims(raid_id,account_id) values(rid,uid) on conflict do nothing;
  get diagnostics rowcount=row_count;
  if rowcount=1 then
   insert into aa_private.ledger(account_id,event_id,coins,energy) values(uid,'raid:'||rid::text,r.reward_coins,0);
   update aa_private.wallet set coins=coins+r.reward_coins,revision=revision+1 where account_id=uid;
  end if;
  return jsonb_build_object('ok',true,'already_claimed',rowcount=0);
 elsif p_action='events' then
  return jsonb_build_object('ok',true,'items',(select coalesce(jsonb_agg(to_jsonb(e)),'[]'::jsonb) from aa_private.events e where starts_at<=now() and ends_at>now()));
 elsif p_action='revive' then
  return jsonb_build_object('ok',false,'code','provider_not_configured');
 end if;
 return jsonb_build_object('ok',false,'code','unknown_action');
end $$;

commit;
