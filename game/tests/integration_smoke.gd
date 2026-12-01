extends SceneTree
const Profile = preload("res://scripts/progression/profile.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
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
	var sample:=Bot.run(42,false,1800)
	var record: Dictionary=sample["record"]
	var spec: Dictionary=record["config"].duplicate(true)
	check(bool(record["result"]["defeated"]),"sample completes")
	check(bool(Verifier.verify_attempt(spec,record)["ok"]),"trusted starter replay")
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
