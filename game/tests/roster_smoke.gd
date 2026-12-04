extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Roster = preload("res://scripts/data/original_bosses.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const Element = preload("res://scripts/data/elements.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const START := Vector2(240,700)
var failures := 0

func check(ok: bool, notice: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + notice)

func _initialize() -> void:
	call_deferred("_run")

func _world(slot: int, seed_value: int = 771) -> World:
	var world := World.new()
	world.configure("fairy",["spark","wisp"],{},0,false,0.0,slot,false,true,true,false)
	world.reset(seed_value)
	return world

func _run() -> void:
	var kinds := {}
	for slot in range(Roster.ROSTER.size()):
		_boss(slot)
		var spec := Roster.at(slot)
		kinds[spec["projectile"]] = true
	check(kinds.size() == 15, "Fifteen normal projectiles")
	_test_statuses()
	_test_elements()
	_test_gems()
	_test_replay()
	_test_market_journal()
	if failures == 0:
		print("PASS: original boss roster, elemental combat, gem poses and market journal")
	quit(int(failures > 0))

func _boss(slot: int) -> void:
	var world := _world(slot)
	var spec := Roster.at(slot)
	var name := str(spec["name"])
	check(world.upcoming_boss_name() == name, name + " selects its stable trial")
	for i in range(World.BOSS_ALERT_TICKS + World.BOSS_ENTRY_TICKS - 21):
		world.step(START)
	check(world.boss_entry > 0 and not world.boss_targetable() and not world.shots.is_empty(),
		name + " cannot be targeted during its entrance and player shots continue")
	for i in range(21):
		world.step(START)
	world.hostile.clear()
	for i in range(34):
		world._update_boss(START)
	check(not world.hostile.is_empty() and world.hostile.back()["kind"] == spec["projectile"], name + " fires its normal projectile")
	var phases: Array[String] = []
	var lock_target := Vector2.ZERO
	var lock_regions: Array = []
	for i in range(750):
		var current: Dictionary = world.boss["special"]
		var before := str(current.get("state","idle"))
		var player := START if before in ["idle","track"] else Vector2(28,760)
		world._update_boss(player)
		var state := str(world.boss["special"].get("state","idle"))
		if phases.is_empty() or phases.back() != state:
			phases.append(state)
		if state == "lock" and before == "track":
			lock_target = world.boss["special"]["target"]
			lock_regions = world.boss["special"]["regions"].duplicate(true)
			_escape(name, lock_regions, lock_target)
			if spec["pattern"] == "jellyfish":
				check(not world.boss_targetable(), "Jellyfish leaves the targetable field")
		elif state == "lock" or state == "active":
			check(world.boss["special"]["target"] == lock_target and world.boss["special"]["regions"] == lock_regions,
				name + " keeps locked aim and regions")
		if phases.size() >= 6:
			break
	check(phases == ["idle","track","lock","active","recover","idle"], name + " follows its full timeline " + str(phases))
	world.boss_ticks = 400
	world._damage_boss(int(world.boss["max_hp"]))
	check(world.boss_phase_shift > 0 and world.boss["phase"] == 2, name + " opens phase two")
	for i in range(World.BOSS_PHASE_TICKS):
		world._update_boss(START)
	world.boss_ticks = 400
	world._damage_boss(int(world.boss["max_hp"]))
	check(world.bosses_defeated == 1 and world.boss_recovery == World.BOSS_RECOVERY_TICKS, name + " enters reward recovery")
	for i in range(World.BOSS_DEATH_TICKS+1):
		world._step_boss_transition(START)
	check(not world.drops.is_empty(), name + " releases its rewards once")

func _escape(name: String, regions: Array, locked: Vector2) -> void:
	var reachable := false
	for offset in [Vector2(-152,0),Vector2(152,0),Vector2(0,124),Vector2(0,-124)]:
		var point: Vector2 = (locked+offset).clamp(Attack.FLOOR,Attack.CEILING)
		var inside := false
		for region in regions:
			if Attack.contains(region,point,World.PLAYER_RADIUS):
				inside = true
		reachable = reachable or (not inside and point.distance_to(locked)>64)
	check(reachable, name + " has an unobstructed nearby dodge point")
	for region in regions:
		if name == "Fat Dragon":
			check(region["shape"]=="lane" and is_equal_approx(region["radius"]*2/World.WIDTH,0.25),
				"Flame sweep covers only a quarter of the field")
		if region["shape"] == "disc":
			for other in regions:
				if other["shape"]=="disc" and other != region:
					check((region["point"] as Vector2).distance_to(other["point"]) >= region["radius"]+other["radius"]+World.PLAYER_RADIUS,
						name + " distributed hazards do not overlap")

func _test_statuses() -> void:
	var capy := _world(6)
	capy.emit_hostile(START, Vector2.ZERO, false,18,"stun_saliva")
	capy._resolve_hazards(START)
	check(not capy.defeated and capy.active("boss_stun") and capy.steering_speed()==0.0, "Stun saliva immobilizes without damage")
	capy.ticks = 1
	capy.fire_guardian(START)
	check(not capy.shots.is_empty(), "Stunned Guardian still fires")
	capy.effects["boss_stun"]=0
	capy.emit_hostile(START, Vector2.ZERO, false,18,"stun_saliva")
	capy._resolve_hazards(START)
	check(not capy.active("boss_stun"), "Stun grace prevents chaining")
	var manta := _world(13)
	manta.rehearse_phase(1)
	manta.boss["special"]={"state":"active","age":10,"target":START+Vector2(30,0)}
	check(manta.drift_position(START).x>START.x and manta.move_guardian(START,Vector2(24,700),World.DT).x<START.x,
		"Pull has a reachable countersteer")
	var frost := _world(7)
	frost.rehearse_phase(1)
	frost.boss["special"]={"state":"active","age":15,"regions":[{"shape":"disc","point":START,"radius":45.0}]}
	frost.last_player = START
	check(frost.steering_speed()<World.STEER_SPEED and not Attack.harmful("frost_bear",15) and Attack.harmful("frost_bear",95), "Frost slow precedes shatter")
	frost.last_player = Vector2(25,700)
	check(is_equal_approx(frost.steering_speed(), World.STEER_SPEED), "Frozen field has usable lanes")

func _test_elements() -> void:
	for defender in Element.WEAKNESS:
		var attacker: String = Element.WEAKNESS[defender]
		check(is_equal_approx(Element.matchup(attacker,defender),1.5), "Weakness " + defender)
		var reverse := 1.5 if Element.WEAKNESS[attacker]==defender else 0.75
		check(is_equal_approx(Element.matchup(defender,attacker),reverse), "Reverse matchup " + defender)
	check(is_equal_approx(Element.multiplier("lightning","fire","water"),1.275), "Dual damage weights use an additive blend")
	check(is_equal_approx(Element.matchup("nature","earth"),1.5) and is_equal_approx(Element.matchup("neutral","wind"),1.0), "Companion alias and neutral element")

func _test_gems() -> void:
	var world := _world(-1)
	var baseline := world.rng.state
	var critical := world.critical_rng.state
	var poses := {}
	for i in range(30):
		world.spawn_drop(START,1,"gem")
		poses[world.drops.back()["pose"]] = true
	check(poses.size()==3 and world.rng.state==baseline and world.critical_rng.state==critical, "Gem variety uses an isolated RNG")
	var old_pose: int = world.drops[0]["pose"]
	world.effects["magnet"]=60
	for i in range(12):
		world._move_drops(Vector2(240,800))
	check(world.drops[0]["pose"]==old_pose and world.drops[0]["pos"]!=START, "Gem keeps its pose during gravity and attraction")

func _test_replay() -> void:
	var world := _world(13,42)
	var replay := Replay.new()
	replay.begin(42,world)
	var pos := START
	for i in range(990):
		if world.defeated:
			break
		var x := 240.0 + sin(i*0.011)*172.0
		pos = world.move_guardian(pos, Vector2(x,700),World.DT)
		replay.append_frame(pos,false)
		world.step(pos)
	check(replay.config["ruleset"]==Replay.BALANCED_ROSTER_RULESET and Replay.verify(replay.export_run(world))["ok"],
		"Original roster replay validates forced movement")

func _test_market_journal() -> void:
	var profile := Profile.new()
	profile.path = "user://roster_smoke_%s.json" % Time.get_ticks_usec()
	profile.load_profile()
	var id := "f59c5294-348d-4589-8f5a-c42a63012345"
	var scope := "fixture"
	var wallet := {"account":"test","coins":10,"gems":4,"raid_tokens":2,"revision":1,"items":{}}
	var bundle := {"coins":10,"fruit":2,"pet_mouse":1,"skin_mouse_twilight":1,"xp_orb":3}
	var entry := {"seq":3,"receipt":id,"details":{"reward":bundle}}
	var response := {"receipt":entry,"wallet":wallet}
	check(profile.apply_market(scope,response,false,false) and profile.apply_market(scope,{"receipts":[entry],"wallet":wallet},true,false),
		"Market award and retry feed settle")
	check(profile.data["coins"]==10 and profile.data["eggs"]==2 and profile.data["pets"].get("mouse")==1
		and profile.data["market_resources"]["xp_orb"]==3 and profile.data["market_after"][scope]==3, "Receipts apply one time")
	var stored := profile.market_request(scope,"market_buy","pet_mouse")
	check(profile.market_request(scope,"market_buy","fruit")==stored and not str(stored.get("request","")).is_empty(), "Purchase key persists across ambiguous results")
	var restored := Profile.new()
	restored.path = profile.path
	restored.load_profile()
	check(restored.market_request(scope,"market_buy","pet_mouse")==stored and restored.data["coins"]==10, "Existing progress and pending transaction survive restart")
	check(restored.settle("boosted-flight",90,6,0,false,"fairy",[],3,60,{},{"practice_boost":"double_xp"}), "Boosted flight settles locally")
	check(restored.data["boosted_best"]==90 and restored.data["best"]==0 and restored.data["outbox"].is_empty() and restored.data["xp"]["fairy"]==18,
		"Boosted best stays separate and XP multiplier applies")
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile.path+suffix))
