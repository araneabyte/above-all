-- Disposable fixture. Operations execute under the same SQL privileges as Edge.
begin;
create temp table operator_cases(label text primary key,id uuid);
with accounts as (
 insert into aa_private.accounts(username,pin_salt,pin_hash,recovery_hash)
 values('ops90',repeat('a',32),repeat('a',64),repeat('a',64)),
 ('rev90',repeat('b',32),repeat('b',64),repeat('b',64)),
 ('usr90',repeat('c',32),repeat('c',64),repeat('c',64)) returning username,id
)
insert into operator_cases select * from accounts;
insert into aa_private.wallet(account_id) select id from operator_cases;
insert into aa_private.admin_roles select id,case label when 'ops90' then 'operator' else 'reviewer' end
from operator_cases where label<>'usr90';
insert into aa_private.sessions(token_hash,account_id,expires_at,epoch)
select repeat(case label when 'ops90' then 'a' when 'rev90' then 'b' else 'c' end,64),id,now()+interval '1 hour',1 from operator_cases;
set local role service_role;
do $$
declare operator_token text:=repeat('a',64); reviewer_token text:=repeat('b',64);
 player_token text:=repeat('c',64); result jsonb; event jsonb; raid jsonb;
begin
 if public.aa_admin(player_token,'audit','{}')->>'code' is distinct from 'forbidden'
  then raise exception 'ordinary account could read audit'; end if;
 if public.aa_admin(reviewer_token,'diagnostics','{}')->>'ok' is distinct from 'true'
  then raise exception 'reviewer cannot inspect diagnostics'; end if;
 if public.aa_admin(reviewer_token,'put_draft','{}')->>'code' is distinct from 'forbidden'
  then raise exception 'reviewer can mutate'; end if;
 if public.aa_admin(operator_token,'inspect_player','{"username":"usr90"}')#>>'{item,username}' is distinct from 'usr90'
  then raise exception 'authorized inspection failed'; end if;
 if public.aa_admin(operator_token,'put_draft','{"kind":"fruit","id":"base","values":{"common":40,"rare":40,"epic":15}}')->>'code' is distinct from 'invalid_probabilities'
  then raise exception 'invalid rarity odds accepted'; end if;
 result:=public.aa_admin(operator_token,'put_draft','{"kind":"fruit","id":"base","values":{"common":40,"rare":45,"epic":15}}');
 if result->>'ok' is distinct from 'true' then raise exception 'draft rejected: %',result; end if;
 event:='{"id":"ops_notice","title":"Test announcement","kind":"announcement","starts_at":"2026-01-01T00:00:00Z","ends_at":"2099-01-01T00:00:00Z"}';
 if public.aa_admin(operator_token,'put_event',event)->>'ok' is distinct from 'true' then raise exception 'announcement scheduling failed'; end if;
 if public.aa_admin(operator_token,'put_event',event||'{"title":"Revised announcement"}')->>'ok' is distinct from 'true'
  then raise exception 'announcement replacement failed'; end if;
 raid:='{"id":"fe5068a1-2f28-4aaf-9b25-a8f744d9e9ca","title":"Storm Crown","starts_at":"2026-01-01T00:00:00Z","ends_at":"2099-01-01T00:00:00Z","boss_slot":0,"hp":1000,"reward_coins":10}';
 if public.aa_admin(operator_token,'create_raid',raid)->>'ok' is distinct from 'true' then raise exception 'raid scheduling failed'; end if;
 if public.aa_admin(operator_token,'create_raid',raid)->>'unchanged' is distinct from 'true' then raise exception 'duplicate raid not idempotent'; end if;
 if jsonb_array_length(public.aa_admin(reviewer_token,'audit','{}')->'item')<>4
  then raise exception 'missing or duplicate audit receipts'; end if;
 if (public.aa_game(player_token,'backup_put','{"expected_revision":0,"journal":{"version":1,"coins":99}}')->>'revision')::int<>1
  then raise exception 'could not save backup'; end if;
 if public.aa_game(player_token,'backup_put','{"expected_revision":0,"journal":{"version":1,"coins":99}}')->>'replayed' is distinct from 'true'
  then raise exception 'interrupted backup retry did not reuse revision'; end if;
 if public.aa_game(player_token,'backup_put','{"expected_revision":0,"journal":{"version":1,"coins":100}}')->>'code' is distinct from 'backup_conflict'
  then raise exception 'different journal overwrote newer data'; end if;
 if (public.aa_game(player_token,'snapshot','{}')->>'coins')::int<>0 then raise exception 'backup credited server wallet'; end if;
end $$;
reset role;
rollback;
