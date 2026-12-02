extends SceneTree
const Profile = preload("res://scripts/progression/profile.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Verifier = preload("res://scripts/intelligence/server_verify.gd")
const OnlinePanelScript = preload("res://scripts/online/online_panel.gd")
var failures: int=0
func _initialize() -> void:
	call_deferred("_test")
func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	var p:=Profile.new()
	p.path="user://above_all_integration_%s.json" % str(Time.get_ticks_usec())
	p.load_profile()
	check(p.settle("p1",100,5,0,false,"fairy",["spark"],1,90),"local settlement")
	var batch:=p.prepare_sync("project#alice")
	check(batch.size()==1 and not batch[0].has("scope"),"bound batch strips local metadata")
	check(p.prepare_sync("project#bob").is_empty(),"other account cannot upload")
	check(p.store_sync_receipts("project#bob",batch,[{"id":"p1","status":"practice_only"}]),"foreign receipt ignored")
	check(p.data["outbox"]["p1"]["status"]=="pending","foreign scope cannot acknowledge")
	check(p.store_sync_receipts("project#alice",batch,[{"id":"p1","status":"practice_only"}]),"receipt persisted")
	check(p.prepare_sync("project#alice").is_empty() and int(p.data["coins"])==5,"no practice credit duplication")
	# Reproduce the independently issued server Challenge spec and its actual time cap.
	# A practice bot surviving 1800 ticks is valid, not a completed ranked run.
	var spec: Dictionary={"ruleset":Replay.RULESET,"seed":42,"character":"fairy","pets":["spark","wisp"],"stages":{},"damage":0,"assist":false,"relief":0.0,"ranked":true}
	var world:=Combat.new()
	world.configure("fairy",["spark","wisp"],{},0,false,0.0,-1,true)
	world.reset(42)
	var replay:=Replay.new()
	replay.begin(42,world)
	var player:=Replay.START
	world.step(player)
	replay.append_frame(player,false)
	var partial:=replay.export_run(world)
	check(bool(Replay.verify(partial)["ok"]),"partial simulation valid")
	check(not bool(Verifier.verify_attempt(spec,partial)["ok"]),"actual unfinished ranked replay rejected")
	for i in range(1,Combat.RANKED_TICKS):
		if world.defeated:
			break
		player=Bot.choose(world,player)
		replay.append_frame(player,false)
		world.step(player)
	var record:=replay.export_run(world)
	check(not record.is_empty(),"ranked recording within frame limit")
	check(record["config"]==spec,"record matches server-issued ranked spec")
	check(bool(record["result"]["defeated"]),"ranked sample completes by defeat or time cap")
	var verified:=Verifier.verify_attempt(spec,record)
	check(bool(verified["ok"]),"trusted starter replay: "+str(verified.get("reason","ok")))
	print("RANKED SAMPLE: ",record["result"]," verification=",verified.get("ok",false))
	var altered:=record.duplicate(true)
	altered["config"]["damage"]=100
	check(not bool(Verifier.verify_attempt(spec,altered)["ok"]),"client loadout override rejected")
	altered=record.duplicate(true)
	altered["result"]["defeated"]=false
	check(not bool(Verifier.verify_attempt(spec,altered)["ok"]),"unfinished run rejected")
	var panel:=OnlinePanelScript.new()
	root.add_child(panel)
	panel.setup(p)
	check(panel.client.token.is_empty() and panel.client.endpoint.is_empty(),"online UI does not connect on load")
	panel.free()
	# Instantiate the actual gameplay scene as well as the standalone online panel.
	var scene: PackedScene = load("res://scenes/gameplay/main.tscn")
	check(scene != null,"main scene loads")
	if scene != null:
		var game = scene.instantiate()
		game.profile.path = p.path
		root.add_child(game)
		check(is_instance_valid(game.online_panel),"gameplay online panel mounted")
		game.start_run(42)
		check(not game.online_run,"practice starts without network")
		game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path))
	if failures==0:
		print("PASS: account UI and trusted replay integration tests")
	quit(0 if failures==0 else 1)
