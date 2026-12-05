extends SceneTree

const World = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const START := Vector2(240, 700)
var failures := 0

func _initialize() -> void:
	call_deferred("test")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func flight(seed_value: int = 42, trial: int = -1, eligible: bool = false) -> World:
	var world := World.new()
	world.configure("fairy", [], {}, 0, false, 0.0, trial, false, true, true, true, true, true)
	world.bonus_eligible = eligible
	world.reset(seed_value)
	return world

func test() -> void:
	rotation()
	specials()
	bonus()
	economy_sample()
	replays()
	endurance()
	journal()
	if failures == 0:
		print("PASS: expanded flight powers, roster and journal recovery")
	quit(int(failures != 0))

func rotation() -> void:
	var first := {}
	for seed_value in range(120):
		var world := flight(seed_value)
		var previous := ""
		var seen := {}
		for encounter in range(30):
			world._begin_boss_alert()
			var next := world.upcoming_boss_name()
			check(next != previous, "distinct consecutive bosses")
			check(not seen.has(next), "no repeat before the roster is exhausted")
			seen[next] = true
			world._spawn_boss(true)
			check(world.boss["name"] == next, "announced identity matches entrance")
			if encounter == 0:
				first[next] = int(first.get(next, 0)) + 1
			if encounter % 15 == 14:
				check(seen.size() == 15, "all original bosses represented")
				seen.clear()
			previous = next
	check(first.size() == 15, "all bosses can be first")
	print("FIRST_BOSSES ", JSON.stringify(first))
	var trial := flight(42, 0)
	trial._spawn_boss(true)
	check(trial.boss["name"] == "Octopus", "explicit trials preserve the selected boss")

func specials() -> void:
	var world := flight()
	world.next_row_tick = 9999
	for kind in ["fire", "ice", "toxic", "shadow", "armored"]:
		world.spawn_enemy(Vector2(30 + world.enemies.size() * 60, 140), 100, 0, false, kind)
	for i in range(570):
		world.step(START)
	check(world.hostile.is_empty() and not world.meteors.is_empty(), "ordinary variants fire no bullets and meteors still spawn")
	world = flight()
	world.capture_visuals = true
	world.next_row_tick = 9999
	world.spawn_enemy(Vector2(320, 160), 10000, 0)
	world.spawn_enemy(Vector2(50, -22), 10000, 0)
	world.spawn_meteor(62)
	world.spawn_drop(START, 1, "judgment")
	world._collect_drops(START)
	check(world.enemies.size() == 1 and world.power_hits.size() == 1 and world.meteors.size() == 1,
		"judgment strikes only eligible enemies at collection")
	world.step(START)
	check(world.enemies.size() == 1 and world.guardian_fired_at == 1, "judgment leaves later enemies and firing alone")
	world._begin_boss_alert()
	world.spawn_drop(START, 1, "judgment")
	check(not world.can_collect_power("judgment") and not world.drops.any(func(drop: Dictionary) -> bool: return drop["kind"] == "judgment"),
		"encounter blocks judgment drops and collection")
	world = flight(42, 0)
	world.rehearse_phase(1)
	world.boss_ticks = 500
	world.apply_boost("barrage")
	world.apply_boost("blast")
	world.apply_boost("rush")
	check(not world.active("blast") and not world.rushing() and not world.invulnerable(), "barrage excludes primary overlaps and adds no immunity")
	check(world.move_guardian(START, Vector2(50, 700), World.DT) == START, "barrage locks movement")
	for i in range(World.BARRAGE_TICKS):
		world.effects["grace"] = 2
		if i == 80:
			world.spawn_enemy(Vector2(50, 180), 10000, 0)
		world.step(START)
	check(not world.active("barrage") and world.steering_speed() > 0, "barrage expires in 180 ticks")
	check(world.barrage_damage > 0 and world.barrage_damage <= int(world.boss["max_hp"]) * 13 / 100, "aggregate barrage damage obeys cap")
	check(world.boss["phase"] == 1 and world.enemies.is_empty() and world.guardian_fired_at == -60, "barrage clears later entrants and suppresses Guardian shots")
	var phase_check := flight(42, 0)
	phase_check.rehearse_phase(1)
	phase_check.boss_ticks = 500
	phase_check.boss["hp"] = int(phase_check.boss["max_hp"]) / 2 + 1
	phase_check.apply_boost("barrage")
	phase_check._special_strikes(false)
	check(phase_check.boss_phase_shift > 0, "barrage enters mandatory phase boundary")
	var dealt := phase_check.barrage_damage
	phase_check._special_strikes(false)
	check(phase_check.barrage_damage == dealt, "barrage respects phase invulnerability")

func bonus() -> void:
	var world := flight(42, -1, true)
	world.capture_visuals = true
	world.spawn_drop(START, 1, "ricochet")
	world._collect_drops(START)
	check(world.bonus_spent and not world.can_collect_power("ricochet") and world.steering_speed() > 0,
		"bonus activates once with movement retained")
	world.wave = world.next_boss_wave
	world.next_row_tick = 1
	var links := 0
	for i in range(World.BONUS_TICKS - 1):
		world.effects["grace"] = 2
		world.step(START)
		for hit in world.power_hits:
			if hit["kind"] == "ricochet":
				links += 1
		check(world.boss_alert == 0, "pending boss waits for bonus")
	world.step(START)
	check(world.boss_alert > 0 and not world.active("ricochet"), "normal boss progression resumes")
	check(world.coins > 0 and world.coins <= 80 and links > 0, "bounded payout and visible chains")
	print("BONUS_CONTROL coins=", world.coins, " links=", links, " score=", world.score)

func economy_sample() -> void:
	var counts := {"barrage":0, "judgment":0}
	var candidates := 0
	for seed_value in range(120):
		var world := flight(seed_value)
		for row in range(30):
			world.spawn_row()
			if world.wave >= World.BONUS_FIRST_WAVE:
				candidates += 1
			for drop in world.drops:
				counts[drop["kind"]] += 1
			world.drops.clear()
			world.enemies.clear()
	check(counts["barrage"] > 0 and counts["judgment"] > 0, "both powers appear in the drop sample")
	var payouts: Array[int] = []
	for seed_value in range(12):
		var world := flight(seed_value, -1, true)
		world.pet_ids = ["spark", "wisp"] if seed_value % 2 == 0 else []
		world.reset(seed_value)
		world.apply_boost("ricochet")
		var point := START
		for tick in range(World.BONUS_TICKS):
			var goal := Vector2(240 + sin(tick * (0.014 + seed_value * 0.002)) * 170, 693)
			point = world.move_guardian(point, goal, World.DT)
			world.effects["grace"] = 2
			world.step(point)
		check(world.coins <= 80 and world.score == 0, "bonus never exceeds the per-activation economy bound")
		payouts.append(world.coins)
	payouts.sort()
	print("ECONOMY offers=", JSON.stringify(counts), " eligible_waves=", candidates, " bonus_yields=", payouts)

func replays() -> void:
	var finishes := 0
	var max_coins := 0
	for seed_value in range(24):
		var world := flight(seed_value, -1, seed_value % 2 == 0)
		var recorder := Replay.new()
		recorder.begin(seed_value, world)
		var point := START
		for i in range(5400):
			point = world.move_guardian(point, Vector2(240 + 169 * sin(i * 0.017), 700), World.DT)
			recorder.append_frame(point, false)
			world.step(point)
			if world.defeated:
				finishes += 1
				break
		var evidence := recorder.export_run(world)
		check(evidence["config"]["ruleset"] == Replay.EXPANDED_RULESET and Replay.verify(evidence)["ok"], "seeded expanded replay")
		max_coins = maxi(max_coins, world.coins)
	print("SEEDED_FLIGHTS count=24 cap_ticks=5400 deaths=", finishes, " max_coins=", max_coins)

func endurance() -> void:
	var peaks: Array[int] = []
	var clears: Array[int] = []
	for seed_value in [42, 77, 109, 199, 263, 507]:
		var world := flight(seed_value, -1, true)
		world.permanent_damage = 8
		world.pet_ids = ["spark", "wisp"]
		world.reset(seed_value)
		var player := START
		var peak := 0
		for tick in range(7200):
			var x := 240.0 + 160.0 * sin(tick * 0.021)
			if world.boss_targetable():
				x = float(world.boss["pos"].x)
			elif world.active("ricochet"):
				x = 240.0
			player = world.move_guardian(player, Vector2(x, 700), World.DT)
			world.effects["grace"] = 2
			world.step(player)
			peak = maxi(peak, world.enemies.size() + world.shots.size() + world.hostile.size() + world.drops.size())
		check(world.ticks == 7200 and world.bosses_defeated > 0, "extended flight progresses through shuffled encounters")
		peaks.append(peak)
		clears.append(world.bosses_defeated)
	print("ENDURANCE protected_ticks=7200 clears=", clears, " peak_entities=", peaks)

func journal() -> void:
	var path := "user://expanded_flight_%d.json" % Time.get_ticks_usec()
	var profile := Profile.new()
	profile.path = path
	profile.load_profile()
	for i in range(3):
		var key := "completed_%d" % i
		check(profile.checkpoint_flight(key, 5, 5, 1, 60, "fairy", false, false), "checkpoint natural flight")
		check(profile.settle(key,5,5,0,false,"fairy",[],1,61,{},{"cause":"collision","recovered_ruleset":Replay.EXPANDED_RULESET}), "settle natural death")
		check(profile.settle(key,5,5,0,false,"fairy",[],1,61,{},{"cause":"collision"}), "retry settlement")
	check(profile.data["ricochet_progress"] == 3 and profile.data["runs"] == 3 and profile.data["coins"] == 15, "exactly three natural deaths")
	check(profile.checkpoint_flight("missed_bonus",12,20,2,100,"fairy",false,false), "checkpoint while eligible")
	var recovered := Profile.new()
	recovered.path = path
	recovered.load_profile()
	check(recovered.recover_pending_defeat() and recovered.recover_pending_defeat(), "recover force-close twice")
	check(recovered.data["ricochet_progress"] == 3 and recovered.data["runs"] == 3 and recovered.data["coins"] == 27
		and recovered.data["records"][0]["outcome"] == "terminated", "missed bonus retained, coins only credited once")
	check(recovered.checkpoint_flight("bonus_used",0,0,0,0,"fairy",false,false), "new flight checkpoints identity")
	check(recovered.checkpoint_flight("bonus_used",9,10,3,120,"fairy",false,true), "atomic collection receipt")
	check(recovered.checkpoint_flight("bonus_used",11,10,3,124,"fairy",false,true), "subsequent checkpoint accepts same collection")
	check(recovered.settle("bonus_used",10,11,0,false,"fairy",[],3,124,{},{"cause":"meteor","revives":1,"recovered_ruleset":Replay.EXPANDED_RULESET}), "settle revived death")
	check(recovered.data["ricochet_progress"] == 0 and recovered.data["runs"] == 3 and recovered.data["coins"] == 38, "revival and consumption persist independently")
	recovered.data["ricochet_progress"] = 3
	check(recovered.checkpoint_flight("crash_after_pickup",4,0,3,160,"fairy",false,true), "atomic wallet checkpoint at pickup")
	var after_bonus := Profile.new()
	after_bonus.path = path
	after_bonus.load_profile()
	check(after_bonus.recover_pending_defeat() and after_bonus.data["coins"] == 42
		and after_bonus.data["ricochet_progress"] == 0, "crash after collection cannot restore eligibility")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
