-- Apply to a dedicated local or staging Above All database after the game schema.
begin;
create table aa_private.admin_roles (
 account_id uuid primary key references aa_private.accounts(id) on delete cascade,
 role text not null check(role in ('reviewer','operator'))
);
create table aa_private.admin_log (
 id uuid primary key default gen_random_uuid(),
 actor uuid not null, action text not null, before_value jsonb, after_value jsonb,
 created_at timestamptz not null default clock_timestamp()
);
create table aa_private.config_drafts (
 kind text not null, id text not null, body jsonb not null,
 updated_at timestamptz not null default now(), primary key(kind,id)
);
alter table aa_private.admin_roles enable row level security;
alter table aa_private.admin_log enable row level security;
alter table aa_private.config_drafts enable row level security;
revoke all on aa_private.admin_roles,aa_private.admin_log,aa_private.config_drafts from public,anon,authenticated;
grant select on aa_private.admin_roles to service_role;
grant select,insert on aa_private.admin_log to service_role;
grant select,insert,update on aa_private.config_drafts to service_role;

create function public.aa_admin(p_token_hash text,p_action text,p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare actor uuid; capability text; entry_key text; draft_kind text; name text; category text;
 starts timestamptz; ends timestamptz; previous jsonb; result jsonb; draft jsonb;
 slot integer; health integer; reward integer; field record; allowed jsonb;
begin
 select a.id,r.role into actor,capability
 from aa_private.sessions s join aa_private.accounts a on a.id=s.account_id and a.epoch=s.epoch
 join aa_private.admin_roles r on r.account_id=a.id
 where s.token_hash=p_token_hash and s.expires_at>now() and a.deactivated_at is null for share of a;
 if actor is null then return jsonb_build_object('ok',false,'code','forbidden'); end if;
 if not aa_private.take_budget('admin:'||actor::text,120,300) then
  return jsonb_build_object('ok',false,'code','try_later');
 end if;
 if p_action='inspect_player' then
  select jsonb_build_object('id',a.id,'username',a.username,'created_at',a.created_at,
   'deactivated_at',a.deactivated_at,'coins',w.coins,'energy',w.energy,
   'has_backup',exists(select 1 from aa_private.practice_backups b where b.account_id=a.id))
  into result from aa_private.accounts a left join aa_private.wallet w on w.account_id=a.id
  where a.username=lower(p_payload->>'username');
  if result is null then return jsonb_build_object('ok',false,'code','not_found'); end if;
 elsif p_action='diagnostics' then
  select jsonb_build_object('accounts',(select count(*) from aa_private.accounts),
   'queued_replays',(select count(*) from aa_private.replay_jobs where state='queued'),
   'leased_replays',(select count(*) from aa_private.replay_jobs where state='leased'),
   'active_events',(select count(*) from aa_private.events where starts_at<=now() and ends_at>now()),
   'active_raids',(select count(*) from aa_private.raids where starts_at<=now() and ends_at>now() and hp>0)) into result;
 elsif p_action='review_scores' then
  select coalesce(jsonb_agg(to_jsonb(rows)), '[]'::jsonb) into result from (
   select username,t.score,t.mode,t.ruleset,t.id,t.created_at
   from aa_private.run_attempts t join aa_private.accounts a on a.id=t.account_id
   where t.status='verified' and a.deactivated_at is null order by t.score desc,t.id limit 100
  ) rows;
 elsif p_action='audit' then
  select coalesce(jsonb_agg(to_jsonb(rows)), '[]'::jsonb) into result from (
   select logs.actor as actor_id,logs.action,logs.before_value,logs.after_value,logs.created_at
   from aa_private.admin_log logs order by created_at desc,id limit 100
  ) rows;
 elsif p_action='drafts' then
  select coalesce(jsonb_agg(to_jsonb(rows)), '[]'::jsonb) into result from (
   select d.kind,d.id,d.body,d.updated_at from aa_private.config_drafts d
   order by d.updated_at desc,d.kind,d.id limit 100
  ) rows;
 elsif p_action='schedule' then
  select jsonb_build_object('events',(select coalesce(jsonb_agg(to_jsonb(e)), '[]'::jsonb) from (
   select * from aa_private.events where ends_at>now() order by starts_at limit 100) e),
   'raids',(select coalesce(jsonb_agg(to_jsonb(r)), '[]'::jsonb) from (
   select * from aa_private.raids where ends_at>now() order by starts_at limit 100) r)) into result;
 elsif capability<>'operator' then
  return jsonb_build_object('ok',false,'code','forbidden');
 elsif p_action='put_draft' then
  draft_kind:=p_payload->>'kind'; entry_key:=p_payload->>'id'; draft:=p_payload->'values';
  allowed:=case draft_kind
   when 'guardian' then '{"damage":[1,50],"fire_interval":[2,120],"radius":[4,32]}'
   when 'companion' then '{"duration":[0,900],"cooldown":[0,1800],"modifier_percent":[0,25],"splash_radius":[0,85]}'
   when 'economy' then '{"upgrade_base":[1,10000],"fruit_cost":[1,10000]}'
   when 'reward' then '{"coins":[0,100000],"fruit":[0,100],"energy":[0,100]}'
   when 'fruit' then '{"common":[0,100],"rare":[0,100],"epic":[0,100]}'
   else null end;
  if allowed is null or coalesce(entry_key,'') !~ '^[a-z][a-z0-9_]{0,63}$'
   or jsonb_typeof(draft) is distinct from 'object' or draft='{}'::jsonb or octet_length(draft::text)>2048
   then return jsonb_build_object('ok',false,'code','invalid_draft'); end if;
  for field in select * from jsonb_each(draft) loop
   if not (allowed ? field.key) or jsonb_typeof(field.value)<>'number'
    or (field.value#>>'{}') !~ '^[0-9]{1,6}$'
    then return jsonb_build_object('ok',false,'code','invalid_draft'); end if;
   if (field.value#>>'{}')::integer not between (allowed->field.key->>0)::integer and (allowed->field.key->>1)::integer
    then return jsonb_build_object('ok',false,'code','draft_out_of_range'); end if;
  end loop;
  if draft_kind='fruit' and (not (draft ?& array['common','rare','epic'])
   or (draft->>'common')::integer+(draft->>'rare')::integer+(draft->>'epic')::integer<>100)
   then return jsonb_build_object('ok',false,'code','invalid_probabilities'); end if;
  perform pg_advisory_xact_lock(hashtextextended('draft:'||draft_kind||':'||entry_key,0));
  select to_jsonb(d) into previous from aa_private.config_drafts d where d.kind=draft_kind and d.id=entry_key;
  if previous->'body'=draft then return jsonb_build_object('ok',true,'item',previous,'unchanged',true); end if;
  insert into aa_private.config_drafts as d(kind,id,body) values(draft_kind,entry_key,draft)
   on conflict on constraint config_drafts_pkey do update set body=excluded.body,updated_at=now() returning to_jsonb(d) into result;
 elsif p_action in ('put_event','create_raid') then
  entry_key:=p_payload->>'id'; name:=btrim(coalesce(p_payload->>'title',''));
  if char_length(name) not between 1 and 80 or name ~ '[[:cntrl:]]'
   or coalesce(p_payload->>'starts_at','') !~ '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$'
   or coalesce(p_payload->>'ends_at','') !~ '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$'
   then return jsonb_build_object('ok',false,'code','invalid_schedule'); end if;
  starts:=(p_payload->>'starts_at')::timestamptz; ends:=(p_payload->>'ends_at')::timestamptz;
  if ends<=starts then return jsonb_build_object('ok',false,'code','invalid_window'); end if;
  if p_action='put_event' then
   category:=coalesce(p_payload->>'kind','event');
   if coalesce(entry_key,'') !~ '^[a-z][a-z0-9_]{0,63}$' or category not in ('event','announcement')
    then return jsonb_build_object('ok',false,'code','invalid_event'); end if;
   perform pg_advisory_xact_lock(hashtextextended('event:'||entry_key,0));
   select to_jsonb(e) into previous from aa_private.events e where e.id=entry_key;
   insert into aa_private.events as e(id,title,starts_at,ends_at,config)
    values(entry_key,name,starts,ends,jsonb_build_object('kind',category))
    on conflict (id) do update set title=excluded.title,starts_at=excluded.starts_at,ends_at=excluded.ends_at,config=excluded.config
    returning to_jsonb(e) into result;
  else
   if coalesce(entry_key,'') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    or coalesce(p_payload->>'boss_slot','') !~ '^[0-7]$' or coalesce(p_payload->>'hp','') !~ '^[1-9]\d{0,7}$'
    or coalesce(p_payload->>'reward_coins','') !~ '^[0-9]{1,6}$'
    then return jsonb_build_object('ok',false,'code','invalid_raid'); end if;
   slot:=(p_payload->>'boss_slot')::integer; health:=(p_payload->>'hp')::integer; reward:=(p_payload->>'reward_coins')::integer;
   if reward>100000 then return jsonb_build_object('ok',false,'code','invalid_raid'); end if;
   insert into aa_private.raids as r(id,title,boss_slot,starts_at,ends_at,hp,max_hp,reward_coins)
    values(entry_key::uuid,name,slot,starts,ends,health,health,reward) on conflict (id) do nothing returning to_jsonb(r) into result;
   if result is null then
    select to_jsonb(r) into previous from aa_private.raids r where r.id=entry_key::uuid and r.title=name
     and r.boss_slot=slot and r.starts_at=starts and r.ends_at=ends and r.max_hp=health and r.reward_coins=reward;
    if previous is null then return jsonb_build_object('ok',false,'code','raid_exists'); end if;
    return jsonb_build_object('ok',true,'item',previous,'unchanged',true);
   end if;
  end if;
 else
  return jsonb_build_object('ok',false,'code','unknown_action');
 end if;
 if p_action in ('put_draft','put_event','create_raid') and result is distinct from previous then
  insert into aa_private.admin_log(actor,action,before_value,after_value) values(actor,p_action,previous,result);
 end if;
 return jsonb_build_object('ok',true,'item',result);
exception when invalid_datetime_format or datetime_field_overflow then
 return jsonb_build_object('ok',false,'code','invalid_window');
end $$;

revoke all on function public.aa_admin(text,text,jsonb) from public,anon,authenticated;
grant execute on function public.aa_admin(text,text,jsonb) to service_role;
commit;
