-- Run only against disposable database AFTER candidate schema is applied.
-- Transaction rolls back fixtures. No live project was used.
begin;
do $$
declare a jsonb; b jsonb; x jsonb; t text:=repeat('a',64); h text:=repeat('b',64); salt text:=repeat('c',32); rec text:=repeat('d',64);
begin
 if has_function_privilege('anon','public.aa_auth_lookup(text)','EXECUTE') or has_function_privilege('authenticated','public.aa_game(text,text,jsonb)','EXECUTE') then raise exception 'client RPC grant'; end if;
 if has_table_privilege('anon','aa_private.wallet','SELECT') then raise exception 'wallet exposed'; end if;
 if has_table_privilege('anon','aa_private.aime_policy_envelopes','SELECT') or has_table_privilege('authenticated','aa_private.aime_policy_envelopes','SELECT') then raise exception 'policy table exposed'; end if;
 a:=public.aa_auth_finish('register','qat01',null,null,salt,h,null,rec,t);
 if a->>'ok'<>'true' then raise exception 'registration'; end if;
 x:=public.aa_game(t,'aime_policy','{}');
 if x->>'code'<>'policy_unavailable' then raise exception 'default policy must remain unpublished'; end if;
 b:=public.aa_auth_finish('register','qat01',null,null,salt,h,null,rec,repeat('e',64));
 if b->>'ok'<>'false' then raise exception 'duplicate account'; end if;
 x:=public.aa_game(t,'profile_put','{"display_name":"Sky Pilot","emblem":"mech","avatar_png":""}');
 if x->>'ok' is distinct from 'true' then raise exception 'identity insert'; end if;
 if public.aa_game(t,'profile_get','{}')#>>'{profile,display_name}' is distinct from 'Sky Pilot'
  then raise exception 'identity read'; end if;
 x:=public.aa_game(t,'backup_put','{"expected_revision":0,"journal":{"version":1,"coins":1234}}');
 if x->>'revision' is distinct from '1' then raise exception 'backup insert'; end if;
 x:=public.aa_game(t,'backup_put','{"expected_revision":0,"journal":{"version":1,"coins":456}}');
 if x->>'code' is distinct from 'backup_conflict' then raise exception 'stale backup write accepted'; end if;
 x:=public.aa_game(t,'backup_put','{"expected_revision":1,"journal":{"version":1,"coins":2345}}');
 if x->>'revision' is distinct from '2' then raise exception 'backup revision'; end if;
 if public.aa_game(t,'backup_get','{}')#>>'{backup,journal,coins}' is distinct from '2345'
  then raise exception 'wrong backup version'; end if;
 if has_table_privilege('authenticated','aa_private.player_profiles','SELECT')
  or has_table_privilege('anon','aa_private.practice_backups','SELECT')
  then raise exception 'private profile or backup table exposed'; end if;
 b:=public.aa_auth_finish('register','qat02',null,null,salt,h,null,repeat('1',64),repeat('2',64));
 if b->>'ok' is distinct from 'true' then raise exception 'second account registration'; end if;
 if public.aa_game(repeat('2',64),'profile_get',jsonb_build_object('player_id',a->>'id'))->'profile' is distinct from '{}'::jsonb
  or public.aa_game(repeat('2',64),'backup_get','{}')->'backup' is distinct from '{}'::jsonb
  then raise exception 'cross-account data access'; end if;
 x:=public.aa_game(t,'sync','{"events":[{"id":"run1","kind":"run_summary","coins":999999}]}');
 if x#>>'{receipts,0,status}'<>'practice_only' then raise exception 'practice receipt'; end if;
 x:=public.aa_game(t,'sync','{"events":[{"id":"run1","kind":"run_summary","coins":999998}]}');
 if x#>>'{receipts,0,status}'<>'conflict' then raise exception 'conflict'; end if;
 x:=public.aa_game(t,'snapshot','{}');
 if (x->>'coins')::integer<>0 then raise exception 'unverified credit'; end if;
 x:=public.aa_game(t,'leaderboard','{}');
 if x->>'ok' is distinct from 'true' or x->'items' is distinct from '[]'::jsonb
  then raise exception 'unverified practice entered the leaderboard'; end if;
 x:=public.aa_game(repeat('f',64),'snapshot','{}');
 if x->>'code'<>'unauthorized' then raise exception 'invalid token'; end if;
 x:=public.aa_game(t,'revive','{}');
 if x->>'code'<>'provider_not_configured' then raise exception 'ad bypass'; end if;
 x:=public.aa_auth_finish('recover','qat01',null,null,salt,h,rec,repeat('e',64),repeat('f',64));
 if x->>'ok'<>'true' then raise exception 'recovery'; end if;
 x:=public.aa_game(t,'snapshot','{}');
 if x->>'code'<>'unauthorized' then raise exception 'old session valid'; end if;
 x:=public.aa_auth_finish('login','qat01',h,2,salt,h,null,null,t);
 if x->>'ok' is distinct from 'true' then raise exception 'second session'; end if;
 x:=public.aa_game(t,'deactivate','{}');
 if x->>'ok' is distinct from 'true' then raise exception 'deactivation'; end if;
 if public.aa_game(t,'snapshot','{}')->>'code' is distinct from 'unauthorized'
  or public.aa_game(repeat('f',64),'snapshot','{}')->>'code' is distinct from 'unauthorized'
  then raise exception 'deactivation left a session active'; end if;
 if public.aa_auth_finish('login','qat01',h,3,salt,h,null,null,t)->>'code' is distinct from 'account_inactive'
  then raise exception 'inactive login allowed'; end if;
 if public.aa_auth_finish('reactivate','qat01',h,3,salt,h,null,null,t)->>'ok' is distinct from 'true'
  then raise exception 'reactivation'; end if;
 if public.aa_auth_finish('delete_account','qat01',repeat('f',64),4,salt,h,null,null,t)->>'ok' is distinct from 'false'
  then raise exception 'incorrect PIN could delete'; end if;
 if public.aa_auth_finish('delete_account','qat01',h,4,salt,h,null,null,repeat('f',64))->>'ok' is distinct from 'false'
  then raise exception 'revoked token could delete'; end if;
 if public.aa_auth_finish('delete_account','qat01',h,4,salt,h,null,null,t)->>'ok' is distinct from 'true'
  then raise exception 'deletion'; end if;
 if exists(select 1 from aa_private.accounts where username='qat01')
  or exists(select 1 from aa_private.sessions where token_hash=t)
  or exists(select 1 from aa_private.sync_events where event_id='run1')
  or exists(select 1 from aa_private.player_profiles)
  or exists(select 1 from aa_private.practice_backups)
  then raise exception 'account data survived deletion'; end if;
end $$;
rollback;
