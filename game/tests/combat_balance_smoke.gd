extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Roster = preload("res://scripts/data/original_bosses.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Benchmark = preload("res://scripts/intelligence/benchmark_bot.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const START := Vector2(240,700)
const DIRECTIONS := [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,
	Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var escapes := 0
	var smallest_margin := 100
	var seeded_clears := 0
	var peak_entities := 0
	for slot in range(Roster.ROSTER.size()):
		var spec := Roster.at(slot)
		var margin := 100
		for phase in [1,2]:
			for start in [Vector2(25,390),Vector2(456,536),START,Vector2(24,822),Vector2(456,800)]:
				for seed_value in [42,77,109]:
					var ticks := _escape(slot,phase,start,seed_value)
					_check(ticks >= 0,"%s phase %d dodge from %s, seed %d" % [spec["name"],phase,start,seed_value])
					if ticks >= 0:
						escapes += 1
						margin = mini(margin,int(spec["lock_ticks"])-ticks)
		var sample := _simulate(42+slot*13,false,slot,3600)
		_check(sample["verified"],str(spec["name"])+" seeded trial replay")
		seeded_clears += int(sample["clears"])
		_check(sample["clears"] == 1, str(spec["name"])+" can be cleared by the starter crew")
		peak_entities = maxi(peak_entities,int(sample["peak"]))
		smallest_margin = mini(smallest_margin,margin)
		print("BOSS %s | HP %d | dodge margin %d ticks | clears %d | time %d | cause %s" % [
			spec["name"],spec["hp"],margin,sample["clears"],sample["ticks"],sample["cause"]])
	for assist in [false,true]:
		for seed_value in [42,77,109]:
			var sample := _simulate(seed_value,assist,-1,10800)
			_check(sample["verified"] and sample["wave"]>=6,"Continuous flight reaches and verifies the first boss")
			peak_entities = maxi(peak_entities,int(sample["peak"]))
			print("FLIGHT seed %d assist %s | wave %d | clears %d | time %d | peak %d | cause %s" % [
				seed_value,str(assist),sample["wave"],sample["clears"],sample["ticks"],sample["peak"],sample["cause"]])
	_validate_damage_and_status()
	print("BALANCE %d escapes | min %d lock ticks left | %d solo clears | peak %d actors" % [
		escapes,smallest_margin,seeded_clears,peak_entities])
	if failures == 0:
		print("PASS: measured practice balance and Guardian-speed dodge routes")
	quit(int(failures > 0))

func _world(slot: int, seed_value: int, assist: bool = false, guardian: String = "fairy", pets: Array = []) -> World:
	var world := World.new()
	world.configure(guardian,pets,{},0,assist,0.25,slot,false,true,true,false)
	world.reset(seed_value)
	return world

func _escape(slot: int, phase: int, start: Vector2, seed_value: int) -> int:
	var world := _world(slot,seed_value)
	world.rehearse_phase(phase)
	world.boss_phase_shift = 0
	Attack._begin(world,world.boss,start.clamp(Vector2(32,284),Vector2(448,784)))
	while world.boss["special"]["state"] == "track":
		world._update_boss(start)
	var goal := _dodge_goal(world,start)
	var player := start
	var tick := 0
	var first_safe := -1
	while world.boss["special"].get("state","idle") != "idle":
		player = world.move_guardian(player,goal,World.DT)
		world.last_player = player
		world._move_entities(player)
		world._update_boss(player)
		world._resolve_hazards(player)
		tick += 1
		if first_safe < 0 and _clear_of_marks(world,player):
			first_safe = tick
		if world.defeated or world.active("boss_stun"):
			return -1
	return first_safe if first_safe <= int(world.boss["spec"]["lock_ticks"]) else -1

func _clear_of_marks(world: World, point: Vector2) -> bool:
	var special: Dictionary = world.boss["special"]
	for shape in special.get("regions",[]):
		if Attack.contains(shape,point,world.player_radius()+14.0):
			return false
		if world.boss["pattern"]=="thornback_gorilla":
			var vine: Vector2 = shape["point"]
			if point.y>vine.y and absf(point.x-vine.x)<(point.y-vine.y)*0.31+32.0:
				return false
	return true

func _dodge_goal(world: World, player: Vector2) -> Vector2:
	var special: Dictionary = world.boss["special"]
	var best := player
	var nearest := INF
	for distance in [0.0,52.0,86.0,136.0,188.0,244.0]:
		for direction: Vector2 in DIRECTIONS:
			var candidate: Vector2 = (player+direction.normalized()*distance).clamp(Attack.FLOOR,Attack.CEILING)
			var cost := player.distance_squared_to(candidate)
			if cost>=nearest or not _clear_of_marks(world,candidate):
				continue
			if candidate.distance_to(world.boss["pos"])<=float(world.boss["radius"])+24:
				continue
			if world.boss["pattern"]=="radiant_axolotl" and absf(candidate.x-float(special["target"].x))<136:
				continue
			best = candidate
			nearest = cost
	return best

func _simulate(seed_value: int, assist: bool, slot: int, limit: int) -> Dictionary:
	var world := _world(slot,seed_value,assist,"fairy",["spark","wisp"])
	var player := START
	var replay := Replay.new()
	replay.begin(seed_value,world)
	var peak := 0
	var locked_goal := START
	for i in range(limit):
		var target := Benchmark.choose(world,player)
		if not world.boss.is_empty():
			var special: Dictionary = world.boss["special"]
			var state := str(special.get("state","idle"))
			if state=="lock" and special["age"]==0:
				locked_goal = _dodge_goal(world,player)
			if state in ["lock","active"]:
				target = locked_goal
		player = world.move_guardian(player,target,World.DT)
		replay.append_frame(player,false)
		world.step(player)
		peak = maxi(peak,world.enemies.size()+world.hostile.size()+world.shots.size()+world.drops.size()+world.meteors.size())
		if world.defeated:
			break
	return {"verified":Replay.verify(replay.export_run(world))["ok"],"ticks":world.ticks,"clears":world.bosses_defeated,
		"wave":world.wave,"cause":world.defeat_cause,"peak":peak}

func _validate_damage_and_status() -> void:
	var world := _world(0,42)
	world.rehearse_phase(1)
	var advantage := 0
	var disadvantage := 0
	for i in range(40):
		advantage += world._boss_shot_damage({"damage":1,"element":"lightning"})
	world.boss.erase("damage_fraction")
	for i in range(40):
		disadvantage += world._boss_shot_damage({"damage":1,"element":"fire"})
	_check(advantage==60 and disadvantage==30,"Base shots retain 150%/75% matchups over time")
	for id in Catalog.RELEASE_GUARDIANS:
		var guardian := _world(-1,42,false,id)
		var total := 0
		for t in range(1,601):
			guardian.ticks = t
			guardian.fire_guardian(START)
			for shot in guardian.shots:
				total += int(shot["damage"])
			guardian.shots.clear()
		_check(total>=65 and total<=125,id+" ten-second base fire damage")
	var support := _world(-1,42,false,"fairy",["dog","mouse"])
	for t in range(1,430):
		support.ticks = t
		support._advance_companions(START)
	_check(support.active("battle_bark") and support.active("mouse_burst"),"Dog and Mouse support can activate together")
	_check(World.practice_companion_interval("rapid") > World.companion_interval("rapid"),"Practice companion cadence is capped")
	var journal := Profile.new()
	journal.path = "user://balance_journal_%d.json" % Time.get_ticks_usec()
	journal.load_profile()
	_check(journal.settle("balance_fixture",40,2,0,false,"fairy",[],1,120,{},
		{"recovered_ruleset":Replay.ROSTER_RULESET}),"New practice result can be saved")
	var events := journal.prepare_sync("balance-test")
	_check(events.size()==1 and events[0]["ruleset"]==Replay.ROSTER_RULESET,"Offline practice result queues for unranked sync")
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal.path+suffix))
	var toad := _world(10,109)
	toad.rehearse_phase(1)
	toad.boss["special"] = {"state":"active","age":20,"regions":[{"shape":"disc","point":START,"radius":52}],"exposure":0}
	for i in range(Attack.DOT_EXPOSURE-1):
		Attack.collide(toad,toad.boss,START)
	_check(not toad.defeated,"Poison gives a full escape window")
	Attack.collide(toad,toad.boss,START+Vector2(170,0))
	Attack.collide(toad,toad.boss,START)
	_check(not toad.defeated,"Exiting poison immediately reduces exposure")
	for i in range(3):
		Attack.collide(toad,toad.boss,START)
	_check(toad.defeated and toad.defeat_cause=="poison_cloud","Sustained exposure triggers one poison hit")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: "+message)
