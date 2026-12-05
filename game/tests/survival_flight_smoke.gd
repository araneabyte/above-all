extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const START := Vector2(240, 700)
var failures := 0
var safe_routes := 0
var emissions := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func flight(slot: int = -1, guardian: String = "fairy", crew: Array = [], seed_value: int = 42) -> World:
	var world := World.new()
	world.configure(guardian, crew, {}, 0, false, 0.0, slot, false, true, true, true, true, true, true)
	world.reset(seed_value)
	return world

func test() -> void:
	lives()
	restoration()
	homing()
	for phase in [1, 2]:
		for encounter in [0, 8]:
			for slot in range(15):
				rehearse(slot, phase, encounter)
	replays()
	print("SAFE_ROUTES cases=", safe_routes, " layered_bolts=", emissions)
	if failures == 0:
		print("PASS: hidden survival, delayed boss tracking and flight replay")
	quit(int(failures != 0))

func lives() -> void:
	var world := flight()
	world.next_row_tick = 1000
	world.next_meteor_tick = 1000
	world.emit_hostile(START, Vector2.ZERO)
	world.emit_hostile(START, Vector2.ZERO)
	world.step(START)
	check(world.base_lives == 2 and world.active("grace") and world.effects["grace"] == 90, "first overlapping hits cost one life")
	for tick in range(89):
		world.step(START)
	check(world.base_lives == 2 and world.effects["grace"] == 1, "89 following ticks preserve life")
	world.step(START)
	check(world.base_lives == 1 and world.effects["grace"] == 90, "persistent hazard hits again at tick 90")
	for tick in range(90):
		world.step(START)
	check(world.base_lives == 0 and world.defeated and world.life_loss_number == 3, "third separated hit defeats the Guardian")
	var lethal_tick := world.life_loss_tick
	world._take_hit("meteor")
	check(world.life_loss_tick == lethal_tick and world.defeat_cause == "hostile", "no post-death hit processing")
	check(world.resume_after_reward() and world.base_lives == 3 and world.effects["grace"] == 120, "authorized revive restores base lives")
	world.reset(5)
	check(world.base_lives == 3 and world.heal_tick < 0 and not world.active("grace"), "new run resets hidden survival")

	world.apply_boost("shield")
	world._take_hit()
	check(world.base_lives == 3 and not world.active("shield"), "shield protects base lives")
	world.effects.clear()
	world.apply_boost("rush")
	world._take_hit()
	check(world.base_lives == 3 and world.rushing(), "Rush protects base lives")
	world.effects.clear()
	world.apply_boost("blast")
	world._take_hit()
	check(world.base_lives == 3 and world.invulnerable(), "Laser retains its immunity")
	world.effects.clear()
	world.apply_boost("barrage")
	world._take_hit()
	check(world.base_lives == 2 and world.steering_speed() == 0.0, "Barrage locks movement without immunity")
	world.effects.clear()
	world.emit_hostile(START, Vector2.ZERO, false, 18, "stun_saliva")
	world._resolve_hazards(START)
	check(world.base_lives == 2 and world.active("boss_stun"), "saliva remains non-damaging")

	for guardian in ["fairy", "crossbreed"]:
		world = flight(-1, guardian, ["capybara"])
		for hit in range(2):
			world._take_hit()
			world.effects.clear()
		check(world.spare_life or world.capy_heart, "extra survival remains available after the first two hits")
		check(not (world.spare_life and world.capy_heart), "Crossbreed and Capybara first rescue remain non-stacking")
		world._take_hit()
		check(world.base_lives == 0 and not world.defeated and world.active("capy_shield"), "lethal protection uses its existing rescue")
		world.effects.erase("grace")
		world._take_hit()
		check(world.capy_shield_used and not world.defeated, "Capybara shield still provides its one use")
		world.effects.erase("grace")
		world._take_hit()
		check(world.defeated and world.resume_after_reward() and world.base_lives == 3 and world.capy_shield_used
			and not world.spare_life and not world.capy_heart, "authorized revive does not refresh used bonus protection")
	world = flight()
	world.base_lives = 1
	world.arm_practice_boost("extra_revive")
	world._take_hit()
	check(world.boost_revived and world.base_lives == 0 and not world.defeated, "practice boost retains its one rescue")
	world.effects.clear()
	world._take_hit()
	check(world.defeated, "practice boost provides no repeated rescue")

func restoration() -> void:
	for remaining in [1, 2, 3]:
		var world := flight(0)
		world.rehearse_phase(1)
		world.base_lives = remaining
		world.ticks = 20
		world._finish_boss()
		check(world.base_lives == 3 and (world.heal_tick == 20) == (remaining < 3), "heal only on a missing life at boss defeat")
		world._finish_boss()
		check(world.bosses_defeated == 1, "duplicate finish does not heal or grant an encounter")
		# A committed hit later on the victory tick resolves after restoration.
		world._take_hit()
		check(world.base_lives == 2, "same-tick committed hit applies after boss restoration")

func homing() -> void:
	var world := flight()
	world.emit_hostile(Vector2(280, 190), Vector2(35, 125), false, 8.0, "spirit_wind")
	var previous: Vector2 = world.hostile[0]["vel"]
	world._move_hostile(Vector2(456, 700), 1.0)
	var velocity: Vector2 = world.hostile[0]["vel"]
	check(absf(velocity.x - previous.x) <= 4.0 and velocity.x < previous.x
		and velocity.y == previous.y, "wind volley uses the delayed sample with bounded steering")

func rehearse(slot: int, phase: int, encounter: int) -> void:
	var world := flight(slot, "fairy", [], slot + 51)
	world.bosses_defeated = encounter
	world.rehearse_phase(phase)
	world.boss_phase_shift = 0
	var point := START
	var label := "%s phase %d encounter %d" % [world.boss["name"], phase, encounter + 1]
	Attack._begin(world, world.boss, point)
	if encounter > 0:
		world.spawn_meteor(430, 530.0)
		world.warn_meteor(405, false, 530.0)
	var previous: Vector2 = world.boss["special"]["target"]
	var track_ticks := 0
	while world.boss["special"].get("state") == "track" and track_ticks < 90:
		var goal := Vector2(456 if track_ticks < 20 else 24, 745)
		point = world.move_guardian(point, goal, World.DT)
		world.step(point)
		var target: Vector2 = world.boss["special"].get("target", previous)
		check(target.distance_to(previous) <= 2.41 + encounter * 0.20, label + " bounded tracking")
		if track_ticks < World.TRACK_DELAY:
			check(target == START, label + " delayed sample")
		previous = target
		track_ticks += 1
	check(track_ticks == 48 and world.boss["special"].get("state") == "lock", label + " locks after 48 ticks")
	if world.boss["special"].get("state") != "lock":
		return
	var committed: Array = world.boss["special"]["regions"].duplicate(true)
	var lock_target: Vector2 = world.boss["special"]["target"]
	var route: Variant = Attack.dodge_goal(world, world.boss, world.boss["special"], point)
	check(route != null, label + " has a reaction-delayed route")
	if route == null:
		return
	var lives_at_lock := world.base_lives
	var saw_active := false
	var peak := 0
	for tick in range(190):
		if tick >= Attack.REACTION_TICKS:
			point = world.move_guardian(point, route, World.DT * 0.64)
		world.step(point)
		peak = maxi(peak, world.hostile.size())
		var timeline: Dictionary = world.boss["special"]
		if timeline.get("state") == "active":
			saw_active = true
		if timeline.get("state") in ["lock", "active"]:
			check(timeline["regions"] == committed and timeline["target"] == lock_target, label + " stays locked")
		elif saw_active:
			break
	check(saw_active and lives_at_lock == 3 and world.base_lives == 3 and not world.active("boss_stun"), label + " dodge avoids damage and stun")
	emissions += peak
	if saw_active and world.base_lives == 3:
		safe_routes += 1

func replays() -> void:
	for seed_value in range(16):
		var world := flight(-1, "crossbreed", ["spark", "wisp"], seed_value)
		var recorder := Replay.new()
		recorder.begin(seed_value, world)
		var point := START
		for i in range(3600):
			point = world.move_guardian(point, Vector2(240 + sin(i * 0.024) * 175, 700), World.DT)
			recorder.append_frame(point, false)
			world.step(point)
			if world.defeated:
				break
		var evidence := recorder.export_run(world)
		check(evidence["config"]["ruleset"] == Replay.SURVIVAL_RULESET and Replay.verify(evidence)["ok"], "verify seeded survival replay")
		evidence["result"]["base_lives"] = -1
		check(not Replay.verify(evidence)["ok"], "verification checks hidden survival result")
	print("SURVIVAL_REPLAYS seeds=16")
