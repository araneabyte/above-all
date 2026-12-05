extends SceneTree
const Policy=preload("res://scripts/intelligence/aime/policy_registry.gd")
const Store=preload("res://scripts/intelligence/aime/policy_store.gd")
const Director=preload("res://scripts/intelligence/aime/revive_director.gd")
const Mock=preload("res://scripts/intelligence/aime/mock_provider.gd")
const Metrics=preload("res://scripts/intelligence/aime/telemetry.gd")
const Profile=preload("res://scripts/progression/profile.gd")
const Replay=preload("res://scripts/intelligence/run_replay.gd")
const RunState=preload("res://scripts/core/run_state.gd")
var failures: int=0

func _initialize() -> void:
	call_deferred("_test")

func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)

func _test() -> void:
	var now:=10000
	var config: Dictionary={"schema_version":1,"config_id":"fixture","min_app":Store.APP_CODE,"max_app":Store.APP_CODE,"issued_at":now-1,"expires_at":now+600,"disabled":false,"traits":{"provider":"mock","revive_limit":1,"intro_runs":0,"intro_seconds":0,"session_cap":1,"cooldown_seconds":60},"experiment":{"id":"test","arms":[{"id":"control","weight":5000,"traits":{"revive_limit":0}},{"id":"variant","weight":5000,"traits":{}}]}}
	check(Policy.validate(config,now,Store.APP_CODE),"allowlisted config")
	check(not Policy.validate(config,now+601,Store.APP_CODE),"expired config rejected")
	check(not Policy.validate(config,now,Store.APP_CODE+1),"app compatibility")
	var bad:=config.duplicate(true)
	bad["traits"]["difficulty_multiplier"]=2
	check(not Policy.validate(bad,now,Store.APP_CODE),"commercial config cannot set combat difficulty")
	bad=config.duplicate(true)
	bad["experiment"]["arms"][0]["weight"]=4999
	check(not Policy.validate(bad,now,Store.APP_CODE),"invalid weights")
	check(Policy.resolve(config,"stable-install",false,now,Store.APP_CODE)["provider"]=="disabled","no consent holdout")
	check(Policy.resolve(config,"stable-install",true,now,Store.APP_CODE)==Policy.resolve(config,"stable-install",true,now,Store.APP_CODE),"stable assignment")
	var store:=Store.new()
	store.path="user://aime_fixture_%s.json" % Time.get_ticks_usec()
	check(not store.configured() and store.snapshot("",false,now)["provider"]=="disabled","default key absent")
	# Ephemeral test key only; never shipped or persisted.
	var crypto:=Crypto.new()
	var key:=crypto.generate_rsa(2048)
	var raw:=JSON.stringify(config)
	var hash:=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(raw.to_utf8_buffer())
	var signature:=Marshalls.raw_to_base64(crypto.sign(HashingContext.HASH_SHA256,hash.finish(),key))
	store.trusted_pem=key.save_to_string(true)
	check(not store.install({"payload":raw+" ","signature":signature},now),"tampered bytes rejected")
	check(store.install({"payload":raw,"signature":signature},now),"signed config cached")
	var restored:=Store.new()
	restored.path=store.path
	restored.trusted_pem=store.trusted_pem
	check(restored.restore(now),"cache signature rechecked")
	check(restored.snapshot("",false,now+601)["provider"]=="disabled","expired cache fails closed")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path))
	var snapshot:=Policy.safe()
	snapshot.merge(config["traits"],true)
	var d:=Director.new()
	var mock:=Mock.new()
	d.provider=mock
	d.begin("first",snapshot)
	check(not d.offer(0,0,0,false,true),"ranked and trial excluded")
	check(d.offer(1000,0,0,true,true),"eligible mock offer")
	check(d.accept(1001,true),"show starts")
	mock.emit_test("closed")
	d.poll(1002)
	check(d.state==Director.State.SHOWING,"close waits for late reward")
	mock.emit_test("reward","wrong-attempt")
	mock.emit_test("reward")
	mock.emit_test("reward")
	d.poll(1003)
	check(d.consume_reward() and not d.consume_reward(),"only one reward consumed")
	check(not d.offer(1004,0,0,true,true),"cap enforced")
	var timeout:=Director.new()
	timeout.provider=Mock.new()
	timeout.begin("timeout",snapshot)
	check(timeout.offer(1000,0,0,true,true) and timeout.accept(1000,true),"timeout fixture")
	timeout.poll(122000)
	check(timeout.state==Director.State.FINISHED and not timeout.consume_reward(),"no reward on timeout")
	var metrics:=Metrics.new()
	metrics.record("accepted")
	check(metrics.summary().is_empty(),"diagnostics opt-in")
	metrics.set_consent(true)
	metrics.record("accepted")
	check(int(metrics.summary().get("accepted",0))==1,"local counter")
	metrics.set_consent(false)
	check(metrics.summary().is_empty(),"opt-out deletes counts")
	var p:=Profile.new()
	p.path="user://aime_profile_%s.json" % Time.get_ticks_usec()
	p.load_profile()
	var pending: Dictionary={"id":"crash","ruleset":Replay.RULESET,"score":35,"coins":17,"energy":1,"assist":false,"character":"fairy","pets":["spark","wisp"],"wave":2,"ticks":120,"stats":{"revives":0,"instances":p.data["equipped_instances"].duplicate()}}
	check(p.checkpoint_defeat(pending),"durable defeat before offer")
	check(not p.checkpoint_reward("crash","crash:2",2),"skipped receipt refused")
	check(p.checkpoint_reward("crash","crash:1",1) and not p.checkpoint_reward("crash","crash:1",1),"durable unique receipt")
	var q:=Profile.new()
	q.path=p.path
	q.load_profile()
	check(q.recover_pending_defeat() and q.recover_pending_defeat(),"crash recovery idempotent")
	check(int(q.data["coins"])==17 and int(q.data["best"])==0 and int(q.data["revived_best"])==35 and q.pending_events().is_empty(),"revived settlement isolated")
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path+suffix))
	var scene: PackedScene=load("res://scenes/gameplay/main.tscn")
	var game=scene.instantiate()
	game.profile.path="user://aime_scene_%s.json" % Time.get_ticks_usec()
	root.add_child(game)
	var provider:=Mock.new()
	check(game.install_test_continuation(provider,snapshot),"headless-only mock injection")
	game.start_run(42)
	game.combat.coins=9
	game.combat.score=11
	for life in range(3):
		game.combat.effects.erase("grace")
		game.combat._take_hit("meteor")
	game._on_combat_defeat()
	check(game.run.phase==RunState.Phase.DEFEAT_PENDING and int(game.profile.data["coins"])==0,"suspended before settlement")
	game._accept_continuation()
	provider.emit_test("reward")
	game._poll_continuation()
	check(game.run.phase==RunState.Phase.DEFEAT_PENDING,"reward alone does not resume behind ad")
	provider.emit_test("closed")
	game._poll_continuation()
	check(game.run.phase==RunState.Phase.RUNNING and not game.combat.defeated and game.combat.active("grace") and game.combat.coins==9 and game.combat.base_lives==3,"same-run recovery restores base protection")
	game.combat.effects["grace"]=0
	for life in range(3):
		game.combat.effects.erase("grace")
		game.combat._take_hit("meteor")
	game._on_combat_defeat()
	check(game.run.phase==RunState.Phase.DEFEATED and int(game.profile.data["coins"])==9 and int(game.profile.data["revived_best"])==11,"final settlement after cap")
	check(game.profile.data["pending_continuation"].is_empty(),"checkpoint cleared")
	var filename: String=game.profile.path
	game.free()
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(filename+suffix))
	if failures==0:
		print("PASS: AIME policy and continuation tests")
	quit(0 if failures==0 else 1)
