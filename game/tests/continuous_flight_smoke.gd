extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const Roster = preload("res://scripts/data/original_bosses.gd")
const START := Vector2(240, 700)
const CREWS := [
	["fairy", ["spark", "wisp"], {}, 0],
	["mech", ["cat", "dog"], {"power:cat":2, "power:dog":2}, 5],
	["steampunk", ["mouse", "dog"], {"power:mouse":4, "power:dog":4}, 18],
]
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_rush_contact()
	_homing_and_formation()
	_continuous_flight()
	_durability_curve()
	for slot in range(Roster.ROSTER.size()):
		for phase in [1, 2]:
			_escape(slot, phase)
		for tier in range(CREWS.size()):
			var before := _trial(slot, tier, false)
			var after := _trial(slot, tier, true)
			_check(after["cleared"] and after["opening"] > 0 and after["opening"] < 40,
				"%s crew %d clears a promptly attacking boss" % [after["boss"], tier])
			_check(after["signatures"] >= 2 and after["signature_phases"] == [1, 2],
				"%s crew %d sees a signature in both phases" % [after["boss"], tier])
			print("TRIAL ", JSON.stringify({"before":before, "after":after}))
	if failures == 0:
		print("PASS: continuous flight, contact Rush, targeting and all 15 boss rehearsals")
	quit(int(failures > 0))

func _world(slot: int = -1, tier: int = 0, continuous: bool = true) -> World:
	var crew: Array = CREWS[tier]
	var world := World.new()
	world.configure(crew[0], crew[1], crew[2], crew[3], false, 0.0, slot, false, true, true, true, continuous)
	world.reset(42 + maxi(slot, 0) * 13)
	return world

func _trial(slot: int, tier: int, continuous: bool) -> Dictionary:
	var world := _world(slot, tier, continuous)
	var result := {"boss":Roster.at(slot)["name"], "crew":tier, "hp":0, "opening":0, "signature":0,
		"signatures":0, "signature_phases":[], "normal_gaps":[], "peak_hostiles":0, "fight":0, "cleared":false}
	var start_tick := 0
	var previous_volley := 0
	var player := START
	for tick in range(World.RAID_TICKS):
		var in_entrance := world.boss_entry > 0
		var pos: Vector2 = world.boss.get("pos", START)
		# Isolate kill time and attack exposure with the same protected aiming policy.
		world.effects["grace"] = 2
		player = world.move_guardian(player, Vector2(pos.x, 768), World.DT)
		world.step(player)
		if in_entrance and world.boss_entry == 0:
			start_tick = world.ticks
			result["hp"] = world.boss["max_hp"]
		if start_tick > 0 and not world.boss.is_empty():
			var elapsed := world.ticks - start_tick
			var timeline: Dictionary = world.boss["special"]
			if timeline.get("state") == "active" and timeline.get("age") == 0:
				if result["signature"] == 0:
					result["signature"] = elapsed
				result["signatures"] += 1
				var phase: int = world.boss["phase"]
				if phase not in result["signature_phases"]:
					result["signature_phases"].append(phase)
			if world.boss.get("normal_fired_at", -1) == world.boss_ticks and world.boss_phase_shift == 0 and (world.hostile.any(func(s: Dictionary) -> bool: return s["life"] == 600 and s["kind"] == world.boss["spec"]["projectile"])):
				if previous_volley > 0:
					result["normal_gaps"].append(elapsed - previous_volley)
				else:
					result["opening"] = elapsed
				previous_volley = elapsed
			result["peak_hostiles"] = maxi(result["peak_hostiles"], world.hostile.size())
		if world.bosses_defeated > 0:
			result["fight"] = world.ticks - start_tick
			result["cleared"] = true
			break
	return result

func _continuous_flight() -> void:
	var world := _world(-1, 1)
	world.character_id = "ascendant"
	world.charge = 10
	world.activate_skill()
	var checked := {}
	var hp: Array[int] = []
	var player := START
	for tick in range(10500):
		var state := _encounter_state(world)
		var probe: Dictionary = {}
		var bullet: Dictionary = {}
		if state != "waves" and not checked.has(state):
			_check(not world.rushing(), state + " ends or excludes Rush")
			world.charge = 10
			var charge := world.charge
			var drop_count := world.drops.size()
			world.activate_skill()
			world.apply_boost("speed_rush")
			world.spawn_drop(START, 1, "rush")
			_check(world.charge == charge and not world.rushing() and world.drops.size() == drop_count,
				state + " preserves charge and blocks Rush and its pickup")
			world.fire(Vector2(12, 808), 1)
			world.emit_hostile(Vector2(468, 210), Vector2(0, 60))
			probe = world.shots.back()
			bullet = world.hostile.back()
		world.effects["grace"] = 2
		var pos: Vector2 = world.boss.get("pos", START)
		player = world.move_guardian(player, Vector2(pos.x, 768), World.DT)
		var count := world.boss_count
		world.step(player)
		if world.boss_count > count:
			hp.append(int(world.boss["max_hp"]))
		if not probe.is_empty():
			_check(world.shots.has(probe) and probe["pos"] == Vector2(12, 795), state + " advances the existing Guardian shot")
			_check(world.hostile.has(bullet) and bullet["life"] == 599 and bullet["pos"].y > 210, state + " advances the existing hostile shot")
			checked[state] = true
		if state == "waves" and world.bosses_defeated == 3:
			world.charge = 10
			world.activate_skill()
			_check(world.rushing(), "Rush works again when normal waves resume")
			break
	_check(checked.size() == 5 and hp.size() == 3 and world.bosses_defeated == 3, "A single flight covers five encounter beats and three consecutive bosses")
	for i in range(1, hp.size()):
		_check(hp[i] > hp[i - 1], "Successive encounter HP grows")
	print("FLIGHT ", JSON.stringify({"encounter_hp":hp, "checked":checked.keys(), "ticks":world.ticks}))

func _encounter_state(world: World) -> String:
	if world.boss_alert > 0: return "approach"
	if world.boss_entry > 0: return "entrance"
	if world.boss_phase_shift > 0: return "phase shift"
	if world.boss_recovery > 0: return "recovery"
	if not world.boss.is_empty(): return "active"
	return "waves" if world.rush_available() else "recovery"

func _durability_curve() -> void:
	var world := _world(-1, 1)
	var hp: Array[int] = []
	for slot in range(Roster.ROSTER.size()):
		world.bosses_defeated = slot
		world._spawn_boss()
		hp.append(int(world.boss["max_hp"]))
		_check(world.boss["pattern"] == Roster.at(slot)["pattern"] and (slot == 0 or hp[slot] > hp[slot - 1]),
			"Encounter order increases durability with the same crew and attack level")
	print("DURABILITY ", JSON.stringify(hp))

func _rush_contact() -> void:
	var world := _world()
	world.capture_visuals = true
	world.next_row_tick = 9999
	world.next_meteor_tick = 9999
	world.spawn_enemy(Vector2(240, 579), 10, 0)
	world.spawn_enemy(Vector2(240, 484), 10, 0)
	world.spawn_enemy(Vector2(410, 579), 10, 0)
	world.apply_boost("rush")
	_check(world.enemy_kills == 0 and world.enemies.size() == 3, "Activating Rush leaves the approaching rows intact")
	var player := START
	var at: Array[int] = []
	for tick in range(1, 10):
		player = world.move_guardian(player, Vector2(240, 420), World.DT)
		world.step(player)
		if world.defeated_enemies.size() > at.size():
			at.append(tick)
	_check(at == [2, 5] and world.enemy_kills == 2 and world.enemies.size() == 1,
		"Only contacted enemies poof and settle once, at separate ticks")
	world.effects["rush"] = 1
	world.step(player)
	_check(not world.rushing(), "Rush expires to ordinary combat")
	world.wave = world.next_boss_wave
	world.next_row_tick = world.ticks + 1
	world.fire(Vector2(12, 808), 1)
	var shot: Dictionary = world.shots.back()
	world.apply_boost("rush")
	_check(world.rushing(), "Rush can begin on the last normal wave")
	world.step(player)
	_check(world.boss_alert > 0 and not world.rushing() and world.shots.has(shot), "Boss approach safely ends an active Rush and lets its existing shot travel")
	print("RUSH ", JSON.stringify({"impact_ticks":at, "survivors":world.enemies.size()}))

func _homing_and_formation() -> void:
	var world := _world(2)
	world.rehearse_phase(1)
	world.fire(START, 1, "homing")
	var shot := world.shots[0]
	world._resolve_shots()
	_check(shot.get("target_id") == -world.boss_count, "A visibly settled Jellyfish is targetable")
	world.boss["pos"] = Vector2(240, -110)
	var velocity: Vector2 = shot["vel"]
	world._resolve_shots()
	_check(not shot.has("target_id") and shot["vel"] == velocity and world.shots.has(shot), "A hidden target releases without deleting or steering the projectile")
	world.spawn_enemy(Vector2(305, 352), 300, 0)
	world._resolve_shots()
	_check(shot.get("target_id") == world.enemies[0]["id"], "A visible substitute can be acquired")
	world.enemies[0]["pos"] = Vector2(-10, 352)
	world.boss["pos"] = Vector2(240, 318)
	world._resolve_shots()
	_check(shot.get("target_id") == -world.boss_count, "A returned boss can be reacquired")
	for x in [24.0, 456.0]:
		var edge := Vector2(x, 700)
		world.shots.clear()
		for tick in [0, 3]:
			world.ticks = tick
			world.fire_companions(edge)
		for slot in range(2):
			var expected := World.companion_position(edge, slot, true)
			_check(world.shots[slot]["pos"] == expected and absf(expected.x - x) == 76.0, "Companion pose and shot share a fixed offset at either edge")
		world._resolve_shots(false)
		_check(world.shots.size() == 2, "An off-screen companion shot keeps its lifetime")

func _escape(slot: int, phase: int) -> void:
	var world := _world(slot)
	world.rehearse_phase(phase)
	world.boss_phase_shift = 0
	world.boss["schedule"]["normal"] = 9999
	world.boss["schedule"]["signature"] = 9999
	var player := START if phase == 1 else Vector2(24, 822)
	Attack._begin(world, world.boss, player)
	while world.boss["special"].get("state") == "track":
		world._update_boss(player)
	var special: Dictionary = world.boss["special"]
	world.emit_hostile(Vector2(236, 330), Vector2(-60, 245))
	var goal: Variant = Attack.dodge_goal(world, world.boss, special, player)
	if not _check(special.get("state") == "lock" and goal != null, "%s phase %d has a locked dodge route" % [world.boss["name"], phase]):
		return
	var id: String = world.boss["pattern"]
	if id in ["fat_dragon", "tortoise", "banana_capybara", "sonic_bat"]:
		var path: Dictionary = special["regions"][1 if id == "fat_dragon" else 0]
		_check(path["from"] == Attack.attachment(world.boss, special["target"]), id + " locks its physical attack and telegraph to the same body attachment")
	if id == "octopus":
		for region in special["regions"]:
			_check(region["from"] == Attack.attachment(world.boss, region["point"]), "Octopus slam reaches from a body attachment")
	for tick in range(1, Attack.ROUTE_TICKS + 1):
		player = world.drift_position(player)
		if tick > Attack.REACTION_TICKS:
			player = player.move_toward(goal, world.steering_speed() * World.DT * 0.64)
		world.last_player = player
		world.ticks += 1
		world._move_entities(player)
		world._update_boss(player)
		world._resolve_hazards(player)
		if not _check(not world.defeated and not world.active("boss_stun"), "%s phase %d dodge avoids damage and stun" % [world.boss["name"], phase]):
			return
		if world.boss["special"].get("state") == "recover":
			world.boss["schedule"]["follow"] = -1

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures += 1
		push_error("FAIL: " + message)
	return ok
