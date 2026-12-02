-- Fresh disposable candidate schema only. Synthetic trusted-worker fixtures;
-- does not test actual replay, Edge runtime, or simultaneous transactions.
begin;
do $$
declare t text:=repeat('a',64); a jsonb; x jsonb; spec jsonb; raid uuid; attempt uuid; lease uuid; uid uuid;
begin
 a:=public.aa_auth_finish('register','raid01',null,null,repeat('b',32),repeat('c',64),null,repeat('d',64),t);
 if a->>'ok'<>'true' then raise exception 'register'; end if;
 select id into uid from aa_private.accounts where username='raid01';
 insert into aa_private.raids(title,boss_slot,max_hp,hp,starts_at,ends_at,reward_coins)
 values('Fixture',6,10,10,now()-interval '1 minute',now()+interval '10 minutes',25) returning id into raid;
 x:=public.aa_game(t,'issue_raid',jsonb_build_object('raid_id',raid));
 if x->>'ok'<>'true' then raise exception 'issue'; end if;
 spec:=x->'spec';
 if spec->>'raid_boss'<>'6' then raise exception 'raid boss spec'; end if;
 attempt:=(x->>'attempt_id')::uuid;
 if (select energy from aa_private.wallet where account_id=uid)<>6 then raise exception 'one energy debit'; end if;
 x:=public.aa_game(t,'issue_raid',jsonb_build_object('raid_id',raid));
 if x->>'code'<>'active_attempt' or (select energy from aa_private.wallet where account_id=uid)<>6 then raise exception 'duplicate attempt charge'; end if;
 x:=public.aa_game(t,'submit_run',jsonb_build_object('attempt_id',attempt,'record',jsonb_build_object('config',spec,'frames','[[240,700,false]]'::jsonb)));
 if x->>'ok'<>'true' then raise exception 'submit'; end if;
 x:=public.aa_worker_lease();
 lease:=(x->>'lease')::uuid;
 if x->>'attempt_id'<>attempt::text then raise exception 'lease'; end if;
 x:=public.aa_worker_finish(attempt,lease,true,'{"score":100,"coins":900,"energy":0,"boss_damage":100}');
 if x->>'ok'<>'true' then raise exception 'worker'; end if;
 if (select hp from aa_private.raids where id=raid)<>0 then raise exception 'shared hp'; end if;
 if (select damage from aa_private.raid_contributions where attempt_id=attempt)<>10 then raise exception 'damage capped by HP'; end if;
 if (select coins from aa_private.wallet where account_id=uid)<>0 then raise exception 'raid double payout'; end if;
 x:=public.aa_game(t,'raids','{}');
 if x#>>'{items,0,your_damage}'<>'10' or x#>>'{items,0,open}'<>'false' then raise exception 'credited damage view'; end if;
 x:=public.aa_game(t,'raid_claim',jsonb_build_object('raid_id',raid));
 if x->>'ok'<>'true' then raise exception 'claim'; end if;
 x:=public.aa_game(t,'raid_claim',jsonb_build_object('raid_id',raid));
 if x->>'already_claimed'<>'true' then raise exception 'duplicate claim'; end if;
 if (select coins from aa_private.wallet where account_id=uid)<>25 then raise exception 'claim amount'; end if;
 update aa_private.wallet set energy_anchor=now()-interval '21 minutes' where account_id=uid;
 x:=public.aa_game(t,'snapshot','{}');
 if (x->>'energy')::integer<>7 then raise exception 'energy regeneration'; end if;
 x:=public.aa_game(t,'snapshot','{}');
 if (x->>'energy')::integer<>7 then raise exception 'natural cap'; end if;
end $$;
rollback;
