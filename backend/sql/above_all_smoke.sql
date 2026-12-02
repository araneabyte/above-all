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
 x:=public.aa_game(t,'sync','{"events":[{"id":"run1","kind":"run_summary","coins":999999}]}');
 if x#>>'{receipts,0,status}'<>'practice_only' then raise exception 'practice receipt'; end if;
 x:=public.aa_game(t,'sync','{"events":[{"id":"run1","kind":"run_summary","coins":999998}]}');
 if x#>>'{receipts,0,status}'<>'conflict' then raise exception 'conflict'; end if;
 x:=public.aa_game(t,'snapshot','{}');
 if (x->>'coins')::integer<>0 then raise exception 'unverified credit'; end if;
 x:=public.aa_game(repeat('f',64),'snapshot','{}');
 if x->>'code'<>'unauthorized' then raise exception 'invalid token'; end if;
 x:=public.aa_game(t,'revive','{}');
 if x->>'code'<>'provider_not_configured' then raise exception 'ad bypass'; end if;
 x:=public.aa_auth_finish('recover','qat01',null,null,salt,h,rec,repeat('e',64),repeat('f',64));
 if x->>'ok'<>'true' then raise exception 'recovery'; end if;
 x:=public.aa_game(t,'snapshot','{}');
 if x->>'code'<>'unauthorized' then raise exception 'old session valid'; end if;
end $$;
rollback;
