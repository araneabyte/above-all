-- Above All 0.8.6 candidate schema for a dedicated staging project.
-- Use a dedicated disposable Supabase environment and generate migration via CLI.
begin;
create schema aa_private;
revoke all on schema aa_private from public, anon, authenticated;
grant usage on schema aa_private to service_role;

create table aa_private.accounts (
 id uuid primary key default gen_random_uuid(),
 username text not null unique check (username ~ '^[a-z0-9]{3,6}$'),
 pin_salt text not null check (pin_salt ~ '^[a-f0-9]{32}$'),
 pin_hash text not null check (pin_hash ~ '^[a-f0-9]{64}$'),
 recovery_hash text not null unique check (recovery_hash ~ '^[a-f0-9]{64}$'),
 epoch bigint not null default 1,
 deactivated_at timestamptz,
 created_at timestamptz not null default now()
);
create table aa_private.sessions (
 token_hash text primary key check (token_hash ~ '^[a-f0-9]{64}$'),
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 expires_at timestamptz not null,
 epoch bigint not null
);
create index aa_sessions_owner on aa_private.sessions(account_id);
create table aa_private.auth_limits (
 bucket text primary key, window_start timestamptz not null, attempts integer not null check(attempts>=0)
);
-- Signed policy envelopes are public configuration data, but served through
-- the authenticated, rate-limited API. No executable payload or signing key.
create table aa_private.aime_policy_envelopes (
 config_id text primary key check(length(config_id) between 1 and 64),
 payload text not null check(octet_length(payload) between 1 and 32768),
 signature text not null check(length(signature) between 1 and 2048),
 issued_at timestamptz not null, expires_at timestamptz not null,
 published boolean not null default false,
 check(expires_at>issued_at and expires_at<=issued_at+interval '7 days')
);
alter table aa_private.aime_policy_envelopes enable row level security;
revoke all on aa_private.aime_policy_envelopes from public,anon,authenticated;
grant select on aa_private.aime_policy_envelopes to service_role;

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

create table aa_private.wallet (
 account_id uuid primary key references aa_private.accounts(id) on delete cascade,
 coins bigint not null default 0 check(coins>=0), energy bigint not null default 7 check(energy>=0),
 energy_anchor timestamptz not null default now(), revision bigint not null default 0
);
create table aa_private.ledger (
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 event_id text not null check(length(event_id) between 1 and 160),
 coins bigint not null, energy bigint not null, created_at timestamptz not null default now(),
 primary key(account_id,event_id)
);
create table aa_private.sync_events (
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 event_id text not null check(length(event_id) between 1 and 160),
 payload jsonb not null, status text not null check(status in ('practice_only','rejected','pending_verification')),
 created_at timestamptz not null default now(), primary key(account_id,event_id)
);
create table aa_private.character_ownership (
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 character_id text not null, xp bigint not null default 0 check(xp>=0), primary key(account_id,character_id)
);
create table aa_private.companions (
 id uuid primary key default gen_random_uuid(), account_id uuid not null references aa_private.accounts(id) on delete cascade,
 family text not null, stage integer not null default 1 check(stage between 1 and 3), xp bigint not null default 0 check(xp>=0)
);
create table aa_private.run_attempts (
 id uuid primary key default gen_random_uuid(), account_id uuid not null references aa_private.accounts(id) on delete cascade,
 seed bigint not null, ruleset text not null, loadout jsonb not null,
 mode text not null check(mode in ('challenge','assist','revived','raid')),
 expires_at timestamptz not null, status text not null default 'issued' check(status in ('issued','verified','rejected')),
 score bigint check(score>=0), coins bigint check(coins>=0), created_at timestamptz not null default now()
);
create table aa_private.replay_jobs (
 attempt_id uuid primary key references aa_private.run_attempts(id) on delete cascade,
 record jsonb not null, state text not null default 'queued' check(state in ('queued','leased','done')),
 lease uuid, lease_until timestamptz, tries integer not null default 0, created_at timestamptz not null default now()
);
create table aa_private.friends (
 requester uuid not null references aa_private.accounts(id) on delete cascade,
 recipient uuid not null references aa_private.accounts(id) on delete cascade,
 status text not null default 'pending' check(status in ('pending','accepted')),
 primary key(requester,recipient), check(requester<>recipient)
);
create unique index aa_friends_pair on aa_private.friends(least(requester,recipient),greatest(requester,recipient));
create table aa_private.raids (
 id uuid primary key default gen_random_uuid(), title text not null,
 boss_slot integer not null default 0 check(boss_slot between 0 and 7),
 max_hp bigint not null check(max_hp>0), hp bigint not null check(hp>=0 and hp<=max_hp),
 starts_at timestamptz not null, ends_at timestamptz not null check(ends_at>starts_at),
 reward_coins bigint not null check(reward_coins between 0 and 100000)
);
alter table aa_private.run_attempts add column raid_id uuid references aa_private.raids(id);
alter table aa_private.run_attempts add constraint aa_raid_mode check ((mode='raid')=(raid_id is not null));
create table aa_private.raid_contributions (
 raid_id uuid not null references aa_private.raids(id),
 attempt_id uuid primary key references aa_private.run_attempts(id),
 account_id uuid not null references aa_private.accounts(id) on delete cascade,
 damage bigint not null check(damage>0), created_at timestamptz not null default now()
);
create table aa_private.raid_claims (
 raid_id uuid not null references aa_private.raids(id), account_id uuid not null references aa_private.accounts(id) on delete cascade,
 primary key(raid_id,account_id)
);
create table aa_private.events (
 id text primary key, title text not null, starts_at timestamptz not null, ends_at timestamptz not null check(ends_at>starts_at),
 config jsonb not null default '{}'::jsonb
);
create table aa_private.ad_receipts (
 provider text not null, provider_event_id text not null, attempt_id uuid not null unique references aa_private.run_attempts(id),
 account_id uuid not null references aa_private.accounts(id) on delete cascade, verified_at timestamptz not null default now(),
 consumed_at timestamptz, primary key(provider,provider_event_id)
);
create index aa_verified_board on aa_private.run_attempts(ruleset,mode,score desc) where status='verified';
create index aa_raid_contributor on aa_private.raid_contributions(raid_id,account_id);
create index aa_friends_recipient on aa_private.friends(recipient);
do $$ declare t record; begin
 for t in select tablename from pg_tables where schemaname='aa_private' loop
  execute format('alter table aa_private.%I enable row level security',t.tablename);
  execute format('revoke all on aa_private.%I from public, anon, authenticated',t.tablename);
  execute format('grant select, insert, update, delete on aa_private.%I to service_role',t.tablename);
 end loop;
end $$;

-- Fixed-window atomic budgets. Both budgets are acquired on every auth attempt.
-- Global budget is intentionally conservative for an initial prototype; replace with
-- platform/WAF origin rate limits before public launch to avoid global denial of service.
create function aa_private.take_budget(p_key text,p_max integer,p_seconds integer) returns boolean
language plpgsql security invoker set search_path='' as $$
declare n integer;
begin
 insert into aa_private.auth_limits as b(bucket,window_start,attempts) values(p_key,now(),1)
 on conflict(bucket) do update set
 attempts=case when b.window_start<=now()-make_interval(secs=>p_seconds) then 1 else least(b.attempts+1,p_max+1) end,
 window_start=case when b.window_start<=now()-make_interval(secs=>p_seconds) then now() else b.window_start end
 returning attempts into n;
 return n<=p_max;
end $$;
create function public.aa_auth_lookup(p_username text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare a aa_private.accounts%rowtype;
begin
 if p_username !~ '^[a-z0-9]{3,6}$' then return jsonb_build_object('ok',false); end if;
 if not aa_private.take_budget('global',120,60) then return jsonb_build_object('ok',false,'limited',true); end if;
 if not aa_private.take_budget('user:'||p_username,5,300) then return jsonb_build_object('ok',false,'limited',true); end if;
 select * into a from aa_private.accounts where username=p_username;
 if not found then return jsonb_build_object('ok',true,'exists',false); end if;
 return jsonb_build_object('ok',true,'exists',true,'salt',a.pin_salt,'hash',a.pin_hash,'epoch',a.epoch);
end $$;

create function public.aa_auth_finish(p_action text,p_username text,p_expected_hash text,p_epoch bigint,p_salt text,p_hash text,p_recovery_old text,p_recovery_new text,p_token_hash text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare a aa_private.accounts%rowtype;
begin
 if p_username !~ '^[a-z0-9]{3,6}$' or p_token_hash !~ '^[a-f0-9]{64}$' then return jsonb_build_object('ok',false); end if;
 if p_action='register' then
  insert into aa_private.accounts(username,pin_salt,pin_hash,recovery_hash)
  values(p_username,p_salt,p_hash,p_recovery_new) on conflict(username) do nothing returning * into a;
  if not found then return jsonb_build_object('ok',false); end if;
  insert into aa_private.wallet(account_id) values(a.id);
  insert into aa_private.character_ownership(account_id,character_id) select a.id,x from unnest(array['fairy','mech','crossbreed','steampunk']) as x;
  insert into aa_private.companions(account_id,family) values(a.id,'spark'),(a.id,'wisp');
 else
  select * into a from aa_private.accounts where username=p_username for update;
  if not found then return jsonb_build_object('ok',false); end if;
  if p_action in ('login','reactivate','delete_account') then
   if a.pin_hash is distinct from p_expected_hash or a.epoch is distinct from p_epoch then return jsonb_build_object('ok',false); end if;
   if p_action='delete_account' then
    if not exists(select 1 from aa_private.sessions where token_hash=p_token_hash and account_id=a.id and epoch=a.epoch and expires_at>now()) then
     return jsonb_build_object('ok',false);
    end if;
    -- Remove attributed contributions. The shared raid's aggregate HP remains valid.
    delete from aa_private.raid_contributions where account_id=a.id;
    delete from aa_private.ad_receipts where account_id=a.id;
    delete from aa_private.auth_limits where bucket in ('user:'||a.username,'run:'||a.id::text,'aime_policy:'||a.id::text);
    delete from aa_private.accounts where id=a.id;
    return jsonb_build_object('ok',true);
   elsif p_action='reactivate' then
    if a.deactivated_at is null then return jsonb_build_object('ok',false); end if;
    update aa_private.accounts set deactivated_at=null,epoch=epoch+1 where id=a.id returning * into a;
   elsif a.deactivated_at is not null then
    return jsonb_build_object('ok',false,'code','account_inactive');
   end if;
  elsif p_action='recover' then
   if a.recovery_hash is distinct from p_recovery_old then return jsonb_build_object('ok',false); end if;
   update aa_private.accounts set pin_salt=p_salt,pin_hash=p_hash,recovery_hash=p_recovery_new,epoch=epoch+1 where id=a.id returning * into a;
   delete from aa_private.sessions where account_id=a.id;
   if a.deactivated_at is not null then
    return jsonb_build_object('ok',true,'inactive',true,'username',a.username);
   end if;
  else return jsonb_build_object('ok',false);
  end if;
 end if;
 delete from aa_private.sessions where account_id=a.id and expires_at<=now();
 insert into aa_private.sessions(token_hash,account_id,expires_at,epoch) values(p_token_hash,a.id,now()+interval '7 days',a.epoch);
 return jsonb_build_object('ok',true,'username',a.username,'expires_in',604800);
end $$;

-- Only the Edge service can invoke this RPC; account identity comes from the
-- hashed opaque token, never from the client-supplied account ID.
-- Regenerate natural energy only, cap seven; retain earned overflow.
create function aa_private.refresh_raid_energy(p_uid uuid) returns aa_private.wallet
language plpgsql security invoker set search_path='' as $$
declare w aa_private.wallet%rowtype; n bigint; gain bigint; instant timestamptz:=now();
begin
 select * into w from aa_private.wallet where account_id=p_uid for update;
 if not found then raise exception 'wallet missing'; end if;
 if w.energy>=7 then
  update aa_private.wallet set energy_anchor=instant where account_id=p_uid returning * into w;
  return w;
 end if;
 n:=greatest(0,floor(extract(epoch from (instant-w.energy_anchor))/1200)::bigint);
 gain:=least(7-w.energy,n);
 if gain>0 then
  insert into aa_private.ledger(account_id,event_id,coins,energy)
  values(p_uid,'energy:'||extract(epoch from w.energy_anchor)::text,0,gain);
  update aa_private.wallet set energy=energy+gain,revision=revision+1,
   energy_anchor=case when energy+gain>=7 then instant else energy_anchor+gain*interval '20 minutes' end
  where account_id=p_uid returning * into w;
 end if;
 return w;
end $$;
revoke all on function aa_private.refresh_raid_energy(uuid) from public,anon,authenticated;
grant execute on function aa_private.refresh_raid_energy(uuid) to service_role;

create function public.aa_game(p_token_hash text,p_action text,p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare uid uuid; target uuid; rid uuid; active_ruleset constant text := 'flight-0.9.2'; attempt aa_private.run_attempts%rowtype; r aa_private.raids%rowtype; run_mode text; deadline timestamptz; ev jsonb; eid text; old_payload jsonb; old_status text; receipts jsonb:='[]'::jsonb; rowcount integer; w aa_private.wallet%rowtype;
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
  if ev is null then
   -- Recover a lost acknowledgement for the same payload without another revision.
   select jsonb_build_object('revision',b.revision,'replayed',true) into ev
    from aa_private.practice_backups b where b.account_id=uid and b.revision=rowcount+1
     and b.journal=p_payload->'journal';
   if ev is null then return jsonb_build_object('ok',false,'code','backup_conflict'); end if;
  end if;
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
    coalesce(p.emblem,'fairy') as emblem,board_rank.score,board_rank.position
   from ranked board_rank join aa_private.accounts a on a.id=board_rank.account_id
   left join aa_private.player_profiles p on p.account_id=board_rank.account_id
   order by board_rank.position,a.username limit 100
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

create function public.aa_worker_lease() returns jsonb language plpgsql security invoker set search_path='' as $$
declare job aa_private.replay_jobs%rowtype; a aa_private.run_attempts%rowtype;
begin
 select * into job from aa_private.replay_jobs where state='queued' or (state='leased' and lease_until<now()) order by created_at for update skip locked limit 1;
 if not found then return jsonb_build_object('ok',true,'empty',true); end if;
 if job.tries>=3 then
  update aa_private.run_attempts set status='rejected' where id=job.attempt_id and status='issued';
  update aa_private.replay_jobs set state='done',record='{}'::jsonb where attempt_id=job.attempt_id;
  return jsonb_build_object('ok',true,'empty',true);
 end if;
 update aa_private.replay_jobs set state='leased',lease=gen_random_uuid(),lease_until=now()+interval '2 minutes',tries=tries+1 where attempt_id=job.attempt_id returning * into job;
 select * into a from aa_private.run_attempts where id=job.attempt_id;
 return jsonb_build_object('ok',true,'attempt_id',a.id,'lease',job.lease,'record',job.record,'spec',a.loadout||jsonb_build_object('ruleset',a.ruleset,'seed',a.seed));
end $$;
create function public.aa_worker_finish(p_attempt uuid,p_lease uuid,p_ok boolean,p_result jsonb) returns jsonb language plpgsql security invoker set search_path='' as $$
declare job aa_private.replay_jobs%rowtype; a aa_private.run_attempts%rowtype; score_value bigint; coin_value bigint; energy_value bigint; damage_value bigint; raid aa_private.raids%rowtype;
begin
 perform 1 from aa_private.accounts where id=(select account_id from aa_private.run_attempts where id=p_attempt) for key share;
 if not found then return jsonb_build_object('ok',false,'code','invalid_lease'); end if;
 select * into job from aa_private.replay_jobs where attempt_id=p_attempt for update;
 if not found or job.state<>'leased' or job.lease is distinct from p_lease or job.lease_until<=now() then return jsonb_build_object('ok',false,'code','invalid_lease'); end if;
 select * into a from aa_private.run_attempts where id=p_attempt for update;
 if a.status<>'issued' then return jsonb_build_object('ok',false,'code','finalized'); end if;
 if p_ok then
  score_value:=(p_result->>'score')::bigint; coin_value:=(p_result->>'coins')::bigint; energy_value:=(p_result->>'energy')::bigint;
  if score_value is null or coin_value is null or energy_value is null or score_value not between 0 and 1000000 or coin_value not between 0 and 100000 or energy_value not between 0 and 1000 then raise exception 'invalid worker output'; end if;
  if a.mode='raid' then
   -- Actual boss damage measured by trusted simulation, capped per attempt.
   -- Async shared HP: no client-provided damage and no contribution after expiry.
   select * into raid from aa_private.raids where id=a.raid_id for update;
   damage_value:=least(1000,coalesce((p_result->>'boss_damage')::bigint,0),raid.hp);
   if found and raid.starts_at<=job.created_at and raid.ends_at>job.created_at and damage_value>0 then
    insert into aa_private.raid_contributions(raid_id,attempt_id,account_id,damage) values(raid.id,a.id,a.account_id,damage_value);
    update aa_private.raids set hp=hp-damage_value where id=raid.id;
   end if;
   -- Raid attempts do not double-award ordinary challenge currency.
   coin_value:=0; energy_value:=0;
  end if;
  insert into aa_private.ledger(account_id,event_id,coins,energy) values(a.account_id,'run:'||a.id::text,coin_value,energy_value);
  update aa_private.wallet set coins=coins+coin_value,energy=energy+energy_value,revision=revision+1,energy_anchor=case when energy+energy_value>=7 then now() else energy_anchor end where account_id=a.account_id;
  update aa_private.run_attempts set status='verified',score=score_value,coins=coin_value where id=a.id;
 else
  update aa_private.run_attempts set status='rejected' where id=a.id;
 end if;
 update aa_private.replay_jobs set state='done',record='{}'::jsonb where attempt_id=a.id;
 return jsonb_build_object('ok',true);
end $$;
revoke all on function public.aa_worker_lease() from public,anon,authenticated;
revoke all on function public.aa_worker_finish(uuid,uuid,boolean,jsonb) from public,anon,authenticated;
grant execute on function public.aa_worker_lease() to service_role;
grant execute on function public.aa_worker_finish(uuid,uuid,boolean,jsonb) to service_role;


-- All privileged RPCs callable by service_role only. No direct client table access.
revoke all on function aa_private.take_budget(text,integer,integer) from public,anon,authenticated;
grant execute on function aa_private.take_budget(text,integer,integer) to service_role;
revoke all on function public.aa_auth_lookup(text) from public,anon,authenticated;
revoke all on function public.aa_auth_finish(text,text,text,bigint,text,text,text,text,text) from public,anon,authenticated;
revoke all on function public.aa_game(text,text,jsonb) from public,anon,authenticated;
grant execute on function public.aa_auth_lookup(text) to service_role;
grant execute on function public.aa_auth_finish(text,text,text,bigint,text,text,text,text,text) to service_role;
grant execute on function public.aa_game(text,text,jsonb) to service_role;
commit;
