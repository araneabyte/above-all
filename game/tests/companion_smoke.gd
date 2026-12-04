extends SceneTree

const Combat = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const PLAYER := Vector2(240,700)
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool,label: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: "+label)

func _world(pets: Array,character: String = "fairy") -> Combat:
	var world := Combat.new()
	world.configure(character,pets,{},0,false)
	world.reset(15)
	return world

func _run() -> void:
	var mouse := _world(["mouse",""])
	for tick in range(1,361):
		mouse.ticks = tick
		mouse._advance_companions(PLAYER)
	check(mouse.active("mouse_burst") and mouse.shots.size()==3 and mouse.mouse_charge[0]==0,"mouse charge fires three targeted shots")
	check(mouse.companion_state(0)=="activation","mouse activation")
	mouse.ticks += 35
	check(mouse.companion_state(0)=="empowered","mouse empowered")
	mouse.ticks += 147
	check(mouse.companion_state(0)=="recovery","mouse recovery")
	mouse.ticks += 70
	check(mouse.companion_state(0)=="flight","mouse returns to flight")
	var cat := _world(["cat",""])
	var criticals := 0
	for i in range(3200):
		cat.ticks = i*8+1
		cat.shots.clear()
		cat.fire_guardian(PLAYER)
		var shot: Dictionary = cat.shots[0]
		if shot["critical"]:
			criticals += 1
	check(cat.guardian_fired_at == cat.ticks, "Guardian pose follows an emitted shot")
	cat.ticks += 1
	cat.fire_guardian(PLAYER)
	check(cat.guardian_fired_at == cat.ticks - 1, "No attack pose reset between Guardian shots")
	check(criticals>112 and criticals<208 and is_equal_approx(float(cat.shots[0]["size_scale"]),1.08),"cat seeded critical chance and shot scale")
	var hit := Vector2(240,550)
	cat.spawn_enemy(hit,20,0)
	var edge := hit+Vector2(float(cat.enemies[0]["radius"])+3.12,0)
	cat.shots.clear()
	cat.fire(edge+Vector2(0,7),1,"","",Vector2(0,-780),1.08)
	cat._resolve_shots()
	check(int(cat.enemies[0]["hp"])==19,"increased projectile coverage is used in collision")
	var dog := _world(["dog",""])
	dog.ticks=320
	dog._advance_companions(PLAYER)
	check(dog.active("battle_bark"),"dog bark starts timed buff")
	dog.spawn_enemy(hit+Vector2(36,0),5,0)
	dog.spawn_enemy(hit,5,0)
	dog.fire(hit+Vector2(0,7),1,"dog")
	dog._resolve_shots()
	check(int(dog.enemies[0]["hp"])==4 and int(dog.enemies[1]["hp"])==4,"dog splash reaches one nearby enemy")
	var bird := _world(["bird","bird"])
	check(is_equal_approx(bird.steering_speed(),Combat.STEER_SPEED*1.05),"bird speed does not stack")
	check(is_equal_approx(bird.player_radius(),Combat.PLAYER_RADIUS*0.92),"bird hurtbox does not stack")
	var replay := Replay.new()
	replay.begin(15,bird)
	var p := PLAYER
	for i in range(37):
		p=p.move_toward(Vector2(420,780),bird.steering_speed()*Combat.DT)
		replay.append_frame(p,false)
		bird.step(p)
	check(bool(Replay.verify(replay.export_run(bird))["ok"]),"bird movement verifies in the replay ruleset")
	var capy := _world(["capybara","capybara"])
	capy.fire_companions(PLAYER)
	check(capy.companion_fired_at[0] == 0, "Companion pose follows a released bubble")
	check(capy.shots[0]["element"]=="bubble","sleeping capybara fires bubbles")
	capy._take_hit("test")
	check(not capy.capy_heart and capy.active("capy_shield") and not capy.defeated,"capybara uses its one bonus heart and wakes")
	capy.shots.clear()
	capy.ticks = Combat.companion_interval("capybara")
	capy.companion_active[0] = capy.ticks
	capy.fire_companions(PLAYER)
	check(capy.companion_fired_at[0] == 0, "Shield cast does not announce a basic shot")
	check(capy.shots.is_empty(),"capybara stops firing during shield cast")
	capy.effects.erase("grace")
	capy._take_hit("test")
	check(capy.capy_shield_used and not capy.defeated,"capybara can shield once")
	capy.effects.erase("grace")
	capy._take_hit("test")
	check(capy.defeated,"capybara protection cannot repeat or stack")
	var crossbreed := _world(["capybara",""],"crossbreed")
	check(not crossbreed.capy_heart and crossbreed.spare_life,"crossbreed and capybara share the bonus hit")
	_test_journal()
	if failures==0:
		print("PASS: companion abilities, slot independence and 0.8.5 save migration")
	quit(0 if failures==0 else 1)

func _test_journal() -> void:
	var profile := Profile.new()
	profile.path="user://above_all_v086_%s.json" % Time.get_ticks_usec()
	profile.load_profile()
	var first := profile._create_instance("mouse",1,214,0)
	var second := profile._create_instance("mouse",1,214,1)
	var third := profile._create_instance("mouse",2,628,2)
	check(profile.select_loadout("fairy",[first,third],false),"distinct copies can fill both positions")
	var stages := profile.equipped_combat_stages()
	check(stages["slot:0"]==1 and stages["slot:1"]==2 and stages["power:slot:0"]<stages["power:slot:1"],"independent stage and power reach combat")
	check(not profile.select_loadout("fairy",[first,first],false),"same individual cannot occupy both positions")
	check(profile.select_loadout("fairy",[first,second],false),"equipping an evolution partner")
	check(profile.evolve("mouse",first) and profile.data["equipped_instances"]==[first,""],"evolution consumes donor without cloning equipment")
	profile.data["score_ruleset"]="flight-0.8.4"
	profile.data["best"]=318
	profile.data["coins"]=25
	check(profile.checkpoint_defeat({"id":"old-flight","ruleset":"flight-0.8.4","score":51,"coins":5,"energy":0,
		"assist":false,"character":"fairy","pets":[],"wave":1,"ticks":500,"stats":{}}),"save a prior-version continuation")
	var restored := Profile.new()
	restored.path = profile.path
	restored.load_profile()
	check(restored.data["coins"]==25 and restored.data["prior_collection_best"]==318 and restored.data["crew_instances"].has(first),"previous coins, personal best and individual crew migrate")
	check(restored.recover_pending_defeat() and restored.data["coins"]==30 and restored.data["outbox"].is_empty(),"legacy checkpoint settles without a new competitive receipt")
	var backup := {"revision":1,"journal":restored.backup_payload()}
	check(not backup["journal"].has("online_attempts") and not backup["journal"].has("local_avatar"),"practice backup excludes online evidence and identity")
	restored.data["coins"]=0
	check(restored.restore_backup("account-one",backup) and restored.data["coins"]==30,"explicit backup restores practice progress")
	check(not restored.restore_backup("account-two",backup),"backup cannot cross an established account binding")
	for suffix in ["",".bak",".before_cloud_restore"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(restored.path+suffix))
