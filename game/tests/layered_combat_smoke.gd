extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const Roster = preload("res://scripts/data/original_bosses.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const START := Vector2(240, 700)

var failures := 0
var layered_routes := 0

func _initialize() -> void:
	call_deferred("_run")

func _world(slot: int, seed_value: int = 42, phase: int = 1) -> World:
	var world := World.new()
	world.configure("fairy", [], {}, 0, false, 0.0, slot, false, true, true, true, false)
	world.reset(seed_value)
	world.rehearse_phase(phase)
	while world.boss_phase_shift > 0:
		world._update_boss(START)
	return world

func _run() -> void:
	for slot in range(Roster.ROSTER.size()):
		_observe_layers(slot)
		for phase in [1, 2]:
			for start in [START, Vector2(24, 822), Vector2(456, 515)]:
				_escape(slot, phase, start)
	_persistence_and_rejection()
	_visual_collision_timing()
	_replays_and_journal()
	print("LAYERED: %d simulated dodge routes across the 15 trials" % layered_routes)
	if failures == 0:
		print("PASS: layered boss schedules, dodge routes and legacy replay compatibility")
	quit(int(failures > 0))

func _observe_layers(slot: int) -> void:
	var first := _world(slot)
	var world := _world(slot, 42, 2)
	var id := str(world.boss["pattern"])
	var kind := str(world.boss["spec"]["projectile"])
	_check(int(world.boss["schedule"]["signature"]) < int(first.boss["schedule"]["signature"]), id + " has earlier phase-two signatures")
	first.bosses_defeated = 4
	Attack.reset_schedule(first, first.boss)
	_check(int(first.boss["schedule"]["signature"]) < int(first.boss["spec"]["idle"]) - 32, id + " accelerates in later encounters")
	var idle_normal := 0
	var overlay := 0
	var exclusive_normal_states := {}
	var normal_batches := []
	var encores := 0
	var signature_shots := 0
	var mark_styles := {}
	for tick in range(1, 1550):
		var p := Vector2(240 + sin(tick * 0.018) * 80, 680)
		world.ticks += 1
		world.last_player = p
		world._move_entities(p)
		world._update_boss(p)
		var timeline: Dictionary = world.boss["special"]
		var state := str(timeline.get("state", "idle"))
		var age := int(timeline.get("age", 0))
		if state == "track" and age == 0 and timeline.get("encore", false):
			encores += 1
		if state == "lock" and age == 0 and timeline["regions"].size() > 1:
			mark_styles[bool(timeline["regions"].back().get("delay", 0))] = true
		var in_flight := false
		var new_count := 0
		for shot in world.hostile:
			if shot["kind"] == kind:
				in_flight = true
				if shot["life"] == 600:
					new_count += 1
			if shot["life"] == 600 and shot["kind"] in ["stun_saliva", "sonic_wave"]:
				signature_shots += 1
		if new_count > 0:
			normal_batches.append(tick)
			if state == "idle":
				idle_normal += 1
			else:
				exclusive_normal_states[state] = true
		if state == "active" and in_flight:
			overlay += 1
		if Attack.invisible(world.boss):
			_check(new_count == 0, "Jellyfish never fires while out of view")
	_check(idle_normal > 0 and overlay > 0, id + " carries normal fire into its signature")
	if id not in ["jellyfish", "black_cat", "steel_porcupine"]:
		_check(exclusive_normal_states.has("active") or exclusive_normal_states.has("lock"), id + " emits while its signature clock runs")
	if id in Attack.ENCORES:
		_check(encores >= 2, id + " schedules fresh consecutive specials")
	if id in ["banana_capybara", "sonic_bat"]:
		_check(signature_shots > 0, id + " emits its signature projectile alongside its normal kind")
	if id == "octopus":
		_check(mark_styles.size() == 2, "Octopus uses synchronized and staggered slams")
	if Attack.NORMAL[id][1] == "stagger":
		var found := false
		for i in range(1, normal_batches.size()):
			found = found or normal_batches[i] - normal_batches[i - 1] == int(Attack.NORMAL[id][3])
		_check(found, id + " queues its independent short burst")

func _escape(slot: int, phase: int, start: Vector2) -> void:
	var world := _world(slot, 77, phase)
	world.boss["schedule"]["normal"] = 9999
	world.boss["schedule"]["signature"] = 9999
	Attack._begin(world, world.boss, start)
	while world.boss["special"].get("state") == "track":
		world._update_boss(start)
	if not _check(world.boss["special"].get("state") == "lock", "%s phase %d locks from %s" % [world.boss["name"], phase, start]):
		return
	var timeline: Dictionary = world.boss["special"]
	var locked_target: Vector2 = timeline["target"]
	var locked_regions: Array = timeline["regions"].duplicate(true)
	world.emit_hostile(Vector2(230, 345), Vector2(-125, 245), false, 8, world.boss["spec"]["projectile"])
	world.emit_hostile(Vector2(265, 345), Vector2(127, 242), false, 8, world.boss["spec"]["projectile"])
	var goal: Variant = Attack.dodge_goal(world, world.boss, timeline, start)
	if not _check(goal != null, "%s has a reachable route under two incoming bolts" % world.boss["name"]):
		return
	var p := start
	for tick in range(1, Attack.ROUTE_TICKS + 1):
		p = world.drift_position(p)
		if tick > Attack.REACTION_TICKS:
			p = p.move_toward(goal, world.steering_speed() * World.DT * 0.64)
		world.last_player = p
		world.ticks += 1
		world._move_entities(p)
		world._update_boss(p)
		world._resolve_hazards(p)
		var state: String = world.boss["special"].get("state", "")
		if state in ["lock", "active"] and not world.boss["special"].get("encore", false):
			_check(world.boss["special"]["target"] == locked_target and world.boss["special"]["regions"] == locked_regions,
				"Movement during the dodge never retargets a locked attack")
		if not _check(not world.defeated and not world.active("boss_stun"), "%s phase %d escaped at %s (%s)" % [world.boss["name"], phase, start, world.defeat_cause]):
			return
		if state not in ["lock", "active"]:
			world.boss["schedule"]["follow"] = -1
	layered_routes += 1

func _persistence_and_rejection() -> void:
	var world := _world(0)
	world.emit_hostile(Vector2(34, 410), Vector2(4, 25), false, 8, "ink")
	var saved := world.hostile[0].duplicate()
	Attack._begin(world, world.boss, START)
	_check(world.hostile[0] == saved, "Starting a signature leaves every field of an existing bolt intact")
	world._move_entities(START)
	_check(world.hostile[0]["pos"] == saved["pos"] + saved["vel"] * World.DT and world.hostile[0]["life"] == 599,
		"A layered bolt retains trajectory and lifetime")
	world.boss_ticks = 200
	world._damage_boss(int(world.boss["max_hp"]))
	_check(world.boss_phase_shift > 0 and world.hostile[0]["life"] == 599, "Crossing half HP preserves already emitted bolts")
	while world.boss_phase_shift > 0:
		world._update_boss(START)
	Attack._begin(world, world.boss, START)
	world.emit_hostile(START - Vector2(0, 37), Vector2(0, 360), false, 8, "ink")
	var count := world.hostile.size()
	while world.boss["special"].get("state") == "track":
		world._update_boss(START)
	_check(world.boss["special"].get("state") == "recover" and world.hostile.size() == count,
		"The scheduler declines an unsafe lock without deleting a bolt")

func _visual_collision_timing() -> void:
	var world := _world(0)
	Attack._begin(world, world.boss, START)
	while world.boss["special"].get("state") == "track":
		world._update_boss(START)
	var timeline: Dictionary = world.boss["special"]
	timeline["state"] = "active"
	timeline["age"] = 3
	var regions := Attack.active_regions(world.boss)
	if not _check(regions.size() > 1, "Staggered slam exposes multiple marked regions"):
		return
	var near: Vector2 = regions[0]["point"]
	var far: Vector2 = regions[1]["point"]
	_check(Attack.harmful("octopus", Attack.region_age(regions[0], 3)) and not Attack.harmful("octopus", Attack.region_age(regions[1], 3)), "Renderer distinguishes the lit slam from the pending mark")
	Attack.collide(world, world.boss, far)
	_check(not world.defeated, "Pending visible mark is still harmless")
	Attack.collide(world, world.boss, near)
	_check(world.defeated, "Only the active rendered slam can hit")

func _replays_and_journal() -> void:
	for ruleset in Replay.LOCAL_ROSTER_RULESETS:
		var world := World.new()
		world.configure("fairy", ["spark", "wisp"], {}, 0, false, 0.0, 13, false, true,
			ruleset != Replay.PRIOR_ROSTER_RULESET, ruleset != Replay.PRIOR_ROSTER_RULESET and ruleset != Replay.BALANCED_ROSTER_RULESET,
			ruleset in [Replay.ROSTER_RULESET, Replay.EXPANDED_RULESET, Replay.SURVIVAL_RULESET],
			ruleset in [Replay.EXPANDED_RULESET, Replay.SURVIVAL_RULESET], ruleset == Replay.SURVIVAL_RULESET)
		world.reset(42)
		var replay := Replay.new()
		replay.begin(42, world)
		var p := START
		for tick in range(1200):
			if world.defeated:
				break
			p = world.move_guardian(p, Vector2(240 + sin(tick * 0.021) * 155, 705), World.DT)
			replay.append_frame(p, false)
			world.step(p)
		var verification := Replay.verify(replay.export_run(world))
		_check(replay.config["ruleset"] == ruleset and verification["ok"], ruleset + " has a deterministic verification path")
		# These outcomes were recorded using the v0.10.1 baseline with the same inputs.
		if ruleset == Replay.PRIOR_ROSTER_RULESET:
			_check(world.ticks == 1200 and not world.defeated and world.boss_damage == 299, "Original v0.10.0 replay outcome is preserved")
		elif ruleset == Replay.BALANCED_ROSTER_RULESET:
			_check(world.ticks == 725 and world.defeated and world.boss_damage == 79, "Original v0.10.1 replay outcome is preserved")
		elif ruleset == Replay.LAYERED_ROSTER_RULESET:
			_check(world.ticks == 402 and world.defeated and world.boss_damage == 29, "Original v0.10.2 replay outcome is preserved")
	var profile := Profile.new()
	profile.path = "user://layered_legacy_%d.json" % Time.get_ticks_usec()
	profile.load_profile()
	profile.data["coins"] = 493
	profile.data["xp"]["fairy"] = 185
	_check(profile.checkpoint_defeat({"id":"old", "ruleset":Replay.BALANCED_ROSTER_RULESET,
		"score":33, "coins":7, "energy":0, "assist":false, "character":"fairy", "pets":[], "wave":6, "ticks":300, "stats":{}}),
		"A v0.10.1 checkpoint saves with preexisting progression")
	var restored := Profile.new()
	restored.path = profile.path
	restored.load_profile()
	_check(restored.recover_pending_defeat() and restored.data["coins"] == 500 and restored.data["xp"]["fairy"] > 185,
		"A v0.10.1 checkpoint and rewards survive reloading the journal")
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile.path + suffix))

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures += 1
		push_error("FAIL: " + message)
	return ok
