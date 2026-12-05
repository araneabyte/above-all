extends RefCounted

const TRACK_TICKS := 37
const RECOVERY_TICKS := 60
const STUN_TICKS := 26
const STUN_IMMUNITY := 142
const DOT_EXPOSURE := 54
const FLOOR := Vector2(24, 106)
const CEILING := Vector2(456, 822)
const REACTION_TICKS := 10
const ROUTE_TICKS := 156
const ROUTE_DIRECTIONS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN,
	Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]

# Normal interval, pattern, angular separation, burst gap. Signature cadence
# and animation timing come from the existing roster balance.
const NORMAL := {
	"octopus":[65, "stagger", 0.20, 19],
	"tortoise":[76, "aim", 0.16, 0],
	"jellyfish":[69, "fan", 0.24, 0],
	"fat_dragon":[80, "alternate", 0.26, 0],
	"scorpio":[67, "stagger", 0.17, 17],
	"black_cat":[64, "alternate", 0.21, 0],
	"banana_capybara":[86, "aim", 0.23, 0],
	"frost_bear":[82, "fan", 0.29, 0],
	"thornback_gorilla":[84, "alternate", 0.26, 0],
	"thunder_butterfly":[59, "stagger", 0.26, 15],
	"toxic_toad":[88, "fan", 0.25, 0],
	"radiant_axolotl":[71, "alternate", 0.25, 0],
	"steel_porcupine":[73, "stagger", 0.14, 18],
	"astral_manta":[78, "fan", 0.32, 0],
	"sonic_bat":[62, "alternate", 0.19, 0],
}
const ENCORES := {"tortoise":24, "black_cat":28, "sonic_bat":30}
const ATTACHMENTS := {
	"octopus":Vector2(26, 34), "tortoise":Vector2(13, 43), "jellyfish":Vector2(0, 28),
	"fat_dragon":Vector2(0, -4), "scorpio":Vector2(47, -55), "black_cat":Vector2(34, 42),
	"banana_capybara":Vector2(3, 16), "frost_bear":Vector2(42, 31), "thornback_gorilla":Vector2(46, 26),
	"thunder_butterfly":Vector2(46, 15), "toxic_toad":Vector2(0, 25), "radiant_axolotl":Vector2(0, -36),
	"steel_porcupine":Vector2(33, 38), "astral_manta":Vector2(0, 8), "sonic_bat":Vector2(0, 17),
}

static func attachment(boss: Dictionary, target: Vector2) -> Vector2:
	var id: String = boss["pattern"]
	var p: Vector2 = boss["pos"]
	var offset: Vector2 = ATTACHMENTS[id]
	if target.x < p.x and id in ["octopus", "black_cat", "frost_bear", "thornback_gorilla", "thunder_butterfly", "steel_porcupine"]:
		offset.x = -offset.x
	return p + offset * (float(boss["spec"]["size"]) / 64.0)

static func reset_schedule(world: RefCounted, boss: Dictionary) -> void:
	var spec: Dictionary = boss["spec"]
	boss.erase("normal_fired_at")
	boss.erase("normal_origin")
	if world.continuous_roster:
		boss["completed_signature"] = false
	boss["schedule"] = {"normal":38 if boss["phase"] == 1 else 54,
		"signature": int(spec["idle"]) - 32 - _pressure(world, boss),
		"follow":-1, "burst":-1, "volley_index":0}
	if world.continuous_roster:
		var variation := int(spec["idle"]) - 164
		boss["schedule"]["normal"] = 14 + variation / 4 if boss["phase"] == 1 else 20 + variation / 4
		boss["schedule"]["signature"] = 48 + variation / 2 - _pressure(world, boss) + (10 if world.assisted else 0)

static func _pressure(world: RefCounted, boss: Dictionary) -> int:
	return mini(15, world.bosses_defeated * 3) + (12 if boss["phase"] == 2 else 0)

static func lock_duration(world: RefCounted, boss: Dictionary) -> int:
	var duration := int(boss["spec"]["lock_ticks"]) + (5 if world.balanced_roster and world.assisted else 0)
	if world.survival_flight:
		duration = maxi(30, duration) + maxi(0, 4 - world.bosses_defeated)
	return duration

static func _recover_duration(world: RefCounted, spec: Dictionary) -> int:
	if world.survival_flight:
		return clampi(int(spec["recover"]), 36, 72)
	return int(spec["recover"]) - (12 if world.layered_roster else 0) if world.balanced_roster else RECOVERY_TICKS

static func _track_target(world: RefCounted, timeline: Dictionary, sampled: Vector2) -> Vector2:
	var previous: Vector2 = timeline["target"]
	var velocity: Vector2 = timeline.get("target_velocity", Vector2.ZERO)
	var offset := sampled - previous
	const ACCELERATION := 0.34
	var max_step := 2.4 + mini(8, world.bosses_defeated) * 0.20
	var speed := minf(max_step, sqrt(2.0 * ACCELERATION * offset.length()))
	velocity = velocity.move_toward(offset.normalized() * speed, ACCELERATION)
	timeline["target_velocity"] = velocity
	return (previous + velocity).clamp(Vector2(32, 284), Vector2(448, 784))

static func step(world: RefCounted, boss: Dictionary, player: Vector2) -> void:
	var timeline: Dictionary = boss["special"]
	var id: String = boss["pattern"]
	var spec: Dictionary = boss["spec"]
	var phase := int(boss["phase"])
	var t: int = int(timeline.get("age", 0)) + 1
	var state: String = timeline.get("state", "idle")
	timeline["age"] = t
	boss["warning"] = state in ["track","lock"]
	boss["attack_age"] = 16 if state == "active" else 0
	var center := Vector2(240 + sin(world.boss_ticks * float(spec["pace"])) * float(spec["sway"]),
		260 + cos(world.boss_ticks * float(spec["pace"]) * 0.71) * (34 if id in ["sonic_bat","thunder_butterfly","astral_manta"] else 14))
	var p: Vector2 = boss["pos"]
	var sampled: Vector2 = world.delayed_target() if world.survival_flight else player
	var track_point := sampled.clamp(Vector2(32, 284), Vector2(448, 784))
	var balanced: bool = world.balanced_roster
	var layered: bool = world.layered_roster
	var lock_ticks := lock_duration(world, boss)
	match state:
		"idle":
			boss["pos"] = p.move_toward(center, 3.2)
			var interval := maxi(158, 251 - world.boss_count * 9 - (30 if phase == 2 else 0))
			if balanced:
				interval = int(spec["idle"]) - mini(31,world.bosses_defeated*2) - (14 if phase == 2 else 0)
				interval += 18 if world.assisted else 0
			if not layered and (t == 32 or t == 99):
				volley(world, boss, player, 1 if t == 32 else (3 if phase == 2 else 2))
			if not layered and t >= interval:
				_begin(world, boss, track_point)
		"track":
			var track_ticks := int(spec["track"]) if balanced else TRACK_TICKS
			if world.survival_flight:
				track_point = _track_target(world, timeline, track_point)
				track_ticks = maxi(track_ticks, 48)
			if id in ["black_cat","steel_porcupine","tortoise","fat_dragon","sonic_bat"]:
				var follow_speed := 5.1 if id in ["black_cat","steel_porcupine"] else 3.2
				boss["pos"] = p.move_toward(Vector2(track_point.x, center.y), follow_speed)
			elif id == "jellyfish":
				boss["pos"] = p.move_toward(Vector2(p.x, -110), 13.0)
			timeline["target"] = track_point
			timeline["regions"] = _regions(world, boss, track_point, false)
			if t >= track_ticks:
				if id == "jellyfish":
					boss["pos"] = Vector2(p.x, -110)
				timeline["from"] = boss["pos"]
				timeline["regions"] = _regions(world, boss, track_point, true)
				timeline.merge({"state":"lock","age":0}, true)
				if layered:
					_lock_signature(world, boss, timeline, player)
		"lock":
			if t >= lock_ticks:
				timeline.merge({"state":"active","age":0}, true)
				if id == "banana_capybara":
					if layered:
						_emit_signature(world, boss, player, 0)
					else:
						var aim: Vector2 = timeline["target"]
						world.emit_hostile(p, (aim - p).normalized() * (350.0 if balanced else 415.0), false, 18.0, "stun_saliva")
		"active":
			_active(world, boss, timeline, t)
			if layered:
				_emit_signature(world, boss, player, t)
			if t >= _duration(boss, timeline):
				if world.continuous_roster:
					boss["completed_signature"] = true
				timeline.merge({"state":"recover","age":0,"exposure":0}, true)
				if layered and not timeline.get("encore", false) and ENCORES.has(id) and (phase == 2 or id == "tortoise" or id == "sonic_bat"):
					var gap := maxi(int(ENCORES[id]), _recover_duration(world, spec)) if world.survival_flight else int(ENCORES[id])
					boss["schedule"]["follow"] = world.boss_ticks + gap
		"recover":
			boss["pos"] = p.move_toward(center, 9.0 if id in ["jellyfish","black_cat","steel_porcupine"] else 4.2)
			if t >= _recover_duration(world, spec):
				timeline.clear()
	if layered:
		_layered_step(world, boss, player, track_point)

static func _begin(world: RefCounted, boss: Dictionary, target: Vector2, encore: bool = false) -> void:
	if not world.layered_roster:
		world.hostile.clear()
	boss["attack_index"] = int(boss["attack_index"]) + 1
	boss["special"] = {"state":"track","age":0,"target":target,"from":boss["pos"],
		"regions":_regions(world, boss, target, false), "exposure":0}
	if world.layered_roster:
		boss["special"]["encore"] = encore
	boss["warning"] = true
	if world.lab_active:
		world.lab_attack = {"roster":true,"timeline":boss["special"].duplicate(true),"pos":boss["pos"],
			"tick":world.boss_ticks,"rng":world.rng.state}
		if world.layered_roster:
			world.lab_attack.merge({"schedule":boss["schedule"].duplicate(true), "index":boss["attack_index"],
				"hostile":world.hostile.duplicate(true)})

static func _layered_step(world: RefCounted, boss: Dictionary, player: Vector2, track_point: Vector2) -> void:
	var schedule: Dictionary = boss["schedule"]
	var timeline: Dictionary = boss["special"]
	var tick: int = world.boss_ticks
	var state: String = timeline.get("state", "idle")
	var pressure := _pressure(world, boss)
	var spacing := maxi(4, 16 - world.bosses_defeated * 2) if world.survival_flight else 0
	if int(schedule["follow"]) >= 0 and tick >= int(schedule["follow"]):
		schedule["follow"] = -1
		_begin(world, boss, track_point, true)
	elif state == "idle" and tick >= int(schedule["signature"]):
		var spec: Dictionary = boss["spec"]
		var gap := 94
		if world.continuous_roster:
			gap = 86 if boss["pattern"] == "jellyfish" else 24
		schedule["signature"] = tick + int(spec["idle"]) + gap - pressure + spacing + (18 if world.assisted else 0)
		_begin(world, boss, track_point)
	var burst := int(schedule["burst"]) >= 0 and tick >= int(schedule["burst"])
	if not burst and tick < int(schedule["normal"]):
		return
	timeline = boss["special"]
	if not _can_fire(boss, timeline):
		return
	var rhythm: Array = NORMAL[boss["pattern"]]
	if burst:
		schedule["burst"] = -1
	else:
		schedule["volley_index"] += 1
		schedule["normal"] = tick + int(rhythm[0]) - pressure / 2 - (16 if world.continuous_roster else 0) + spacing + (12 if world.assisted else 0)
	var aim: Vector2 = world.delayed_target() if world.survival_flight else player
	var shots := _normal_shots(world, boss, aim, rhythm, int(schedule["volley_index"]), burst)
	if not shots.is_empty() and dodge_route(world, boss, timeline, player, shots):
		world.hostile.append_array(shots)
		boss["normal_fired_at"] = tick
		boss["normal_origin"] = shots[0]["pos"]
		if not burst and rhythm[1] == "stagger":
			schedule["burst"] = tick + int(rhythm[3])

static func _can_fire(boss: Dictionary, timeline: Dictionary) -> bool:
	var p: Vector2 = boss["pos"]
	var state: String = timeline.get("state", "idle")
	var age := int(timeline.get("age", 0))
	var id: String = boss["pattern"]
	if p.y < 18 or p.y > CEILING.y or p.x < 0 or p.x > 480:
		return false
	if state == "recover":
		return age >= 14
	if state != "active":
		return true
	if id in ["jellyfish", "steel_porcupine", "black_cat"]:
		return false
	return not ((id == "sonic_bat" and age in [2, 18, 34]) or (id == "banana_capybara" and age < 12))

static func _normal_shots(world: RefCounted, boss: Dictionary, player: Vector2, rhythm: Array, index: int, burst: bool) -> Array[Dictionary]:
	var from: Vector2 = boss["pos"]
	var default_offset := attachment(boss, player) - from if world.continuous_roster else Vector2(0, float(boss["radius"]) * 0.72)
	from += Vector2(float(world.lab_tuning.get("roster_origin_x", default_offset.x)),
		float(world.lab_tuning.get("roster_origin_y", default_offset.y)))
	var shots: Array[Dictionary] = []
	if from.distance_to(player) < 110.0:
		return shots
	var spec: Dictionary = boss["spec"]
	var speed := float(spec["bolt_speed"]) * (0.9 if world.assisted else 1.0)
	var phase_two: bool = boss["phase"] == 2
	var edge := float(rhythm[2])
	var angles: Array = [0.0]
	match rhythm[1]:
		"fan": angles = [-edge, 0.0, edge] if phase_two or world.bosses_defeated >= 3 else [-edge, edge]
		"alternate":
			var side := -1.0 if index % 2 == 0 else 1.0
			angles = [side * edge, side * edge * 0.35] if phase_two or index % 2 == 0 else [side * edge]
		"stagger": angles = [-edge, edge] if burst else ([0.0, edge] if phase_two else [0.0])
		"aim": angles = [(edge if world.continuous_roster and index % 4 == 0 else -edge), 0.0] if phase_two and index % 2 == 0 else [0.0]
	for angle: float in angles:
		shots.append(world.hostile_shot(from, from.direction_to(player).rotated(angle) * speed, 8.0, spec["projectile"]))
	return shots

static func _lock_signature(world: RefCounted, boss: Dictionary, timeline: Dictionary, player: Vector2) -> void:
	if _reserve_dodge(world, boss, timeline, player):
		return
	if (timeline["regions"] as Array).size() > 1 and (not world.continuous_roster or boss["pattern"] != "fat_dragon"):
		timeline["regions"] = [timeline["regions"][0]]
		if _reserve_dodge(world, boss, timeline, player):
			return
	# Keep the existing field intact. An unsafe tell ends before it locks.
	boss["special"] = {"state":"recover","age":0}
	boss["warning"] = false
	var schedule: Dictionary = boss["schedule"]
	schedule["signature"] = mini(int(schedule["signature"]), world.boss_ticks + 78)

static func _reserve_dodge(world: RefCounted, boss: Dictionary, timeline: Dictionary, player: Vector2) -> bool:
	var goal: Variant = dodge_goal(world, boss, timeline, player)
	if goal == null:
		return false
	if world.survival_flight:
		timeline["escape_goal"] = goal
	return true

static func volley(world: RefCounted, boss: Dictionary, player: Vector2, count: int) -> void:
	var from: Vector2 = boss["pos"]
	from += Vector2(float(world.lab_tuning.get("roster_origin_x",0.0)),
		float(world.lab_tuning.get("roster_origin_y",float(boss["radius"])*0.72)))
	if world.balanced_roster and from.distance_to(player) < 98.0:
		return
	var dir := from.direction_to(player)
	if dir.is_zero_approx():
		dir = Vector2.DOWN
	var kind: String = boss["spec"]["projectile"]
	var speed := float({"ink":205,"air":280,"jelly":170,"flame":235,"stinger":290,"claw":315,
		"saliva":205,"ice_crystal":219,"thorn_seed":220,"spark":305,"toxic_drop":175,
		"light_orb":225,"quill":275,"gravity_orb":185,"echo_wave":260}.get(kind,220))
	if world.balanced_roster:
		speed = float(boss["spec"]["bolt_speed"]) * (0.9 if world.assisted else 1.0)
	for i in range(count):
		world.emit_hostile(from, dir.rotated((i - (count - 1) * 0.5) * 0.22) * speed, false, 8.0, kind)

static func _disc(point: Vector2, radius: float) -> Dictionary:
	return {"shape":"disc","point":point,"radius":radius}

static func _path(from: Vector2, target: Vector2, radius: float) -> Dictionary:
	return {"shape":"path","from":from,"point":target,"radius":radius}

static func _regions(world: RefCounted, boss: Dictionary, target: Vector2, locked: bool) -> Array:
	var id: String = boss["pattern"]
	var p: Vector2 = boss["pos"]
	var origin := attachment(boss, target) if world.continuous_roster else p
	match id:
		"tortoise", "black_cat", "steel_porcupine", "banana_capybara":
			var reach := 29.0 if id != "banana_capybara" else 19.0
			if world.balanced_roster:
				reach = float({"black_cat":35.0,"steel_porcupine":47.0}.get(id,reach))
			return [_path(origin if id in ["tortoise", "banana_capybara"] else p, target, reach)]
		"fat_dragon":
			var x := clampf(target.x, 60, 420)
			var start := Vector2(x, p.y + (61.0 if world.continuous_roster else 31.0))
			var regions := [{"shape":"lane","point":start,"radius":60.0}]
			if world.continuous_roster:
				regions.append(_path(origin, start, 15.0))
			return regions
		"jellyfish":
			return [_disc(target, 59.0)]
		"astral_manta":
			return [_disc(target, 100.0)]
		"radiant_axolotl":
			return []
		"sonic_bat":
			var direction := origin.direction_to(target)
			return [{"shape":"cone","from":origin,"point":origin + direction * 570.0,"radius":0.24}]
	var radius := 44.0 if id != "toxic_toad" else 52.0
	var regions: Array = [_disc(target, radius)]
	if locked:
		# At most one mark per lane. Extra marks are separated from the tracked one
		# and from one another horizontally, leaving an unmarked route every time.
		var columns := [62.0, 186.0, 310.0, 418.0]
		var start: int = world.rng.randi_range(0, columns.size() - 1)
		for i in range(columns.size()):
			var x: float = columns[(start + i) % columns.size()]
			if absf(x - target.x) < 128.0:
				continue
			regions.append(_disc(Vector2(x, clampf(target.y + world.rng.randi_range(-108,108), 390, 758)), radius))
			if regions.size() >= (3 if int(boss["phase"]) == 2 else 2):
				break
		if id == "thunder_butterfly" and regions.size() >= 2:
			var end: Vector2 = regions[1]["point"]
			regions.append(_path(target, end, 15))
		if world.layered_roster and id == "octopus" and int(boss["attack_index"]) % 2 == 1:
			for i in range(regions.size()):
				regions[i]["delay"] = i * 9
	if world.continuous_roster and id in ["octopus", "toxic_toad"]:
		for region in regions:
			region["from"] = attachment(boss, region["point"])
	return regions

static func _active(world: RefCounted, boss: Dictionary, timeline: Dictionary, age: int) -> void:
	var id: String = boss["pattern"]
	var from: Vector2 = timeline["from"]
	var target: Vector2 = timeline["target"]
	match id:
		"jellyfish":
			boss["pos"] = Vector2(target.x, lerpf(-110, target.y, smoothstep(0.0, 17.0, age)))
		"black_cat", "steel_porcupine":
			boss["pos"] = from.lerp(target, smoothstep(0.0, 20.0, age))
		"sonic_bat":
			if not world.layered_roster and age in [2, 18, 34]:
				var dir := from.direction_to(target)
				for i in range(-2,3):
					var speed := 274.0 if world.balanced_roster else 290.0 + age * 2.0
					world.emit_hostile(from, dir.rotated(i * 0.11) * speed, false, 13.0, "sonic_wave")
		"thornback_gorilla":
			if not world.layered_roster and age == 64:
				for region in timeline["regions"]:
					var point: Vector2 = region["point"]
					for side in [-1,1]:
						var side_speed := 45 if world.balanced_roster else 115
						world.emit_hostile(point, Vector2(side * side_speed, 148), false, 7.0, "thorn_seed")
		"radiant_axolotl":
			if not world.layered_roster and age == 36:
				volley(world, boss, target, 3)

static func _signature_shots(world: RefCounted, boss: Dictionary, timeline: Dictionary, age: int) -> Array[Dictionary]:
	var shots: Array[Dictionary] = []
	var from: Vector2 = timeline["from"]
	var target: Vector2 = timeline["target"]
	if world.continuous_roster and boss["pattern"] in ["banana_capybara", "sonic_bat"]:
		from = timeline["regions"][0]["from"]
	if from.y < 18 or from.y > CEILING.y:
		return shots
	var direction := from.direction_to(target)
	match boss["pattern"]:
		"banana_capybara":
			if age == 0:
				shots.append(world.hostile_shot(from, direction * 350.0, 18.0, "stun_saliva"))
		"sonic_bat":
			if age in [2, 18, 34]:
				for i in range(-2, 3):
					shots.append(world.hostile_shot(from, direction.rotated(i * 0.11) * 274.0, 13.0, "sonic_wave"))
		"thornback_gorilla":
			if age == 64:
				for region in timeline["regions"]:
					for side in [-1, 1]:
						shots.append(world.hostile_shot(region["point"], Vector2(side * 45.0, 148), 7.0, "thorn_seed"))
	return shots

static func _signature_beats(id: String) -> Array:
	match id:
		"banana_capybara": return [0]
		"sonic_bat": return [2, 18, 34]
		"thornback_gorilla": return [64]
	return []

static func _emit_signature(world: RefCounted, boss: Dictionary, player: Vector2, age: int) -> void:
	if age not in _signature_beats(boss["pattern"]):
		return
	var timeline: Dictionary = boss["special"]
	var shots := _signature_shots(world, boss, timeline, age)
	if not shots.is_empty() and dodge_route(world, boss, timeline, player, shots):
		world.hostile.append_array(shots)
		if world.continuous_roster and boss["pattern"] in ["banana_capybara", "sonic_bat"]:
			boss["normal_origin"] = shots[0]["pos"]
			boss["normal_fired_at"] = world.boss_ticks

# Test paths with a reaction delay and less than full steering speed. Include
# committed projectiles, scheduled signature emissions, collision regions and
# movement effects. Rejected attacks leave the live projectile field untouched.
static func dodge_route(world: RefCounted, boss: Dictionary, timeline: Dictionary, player: Vector2, proposed: Array[Dictionary] = []) -> bool:
	return dodge_goal(world, boss, timeline, player, proposed, timeline.get("escape_goal")) != null

static func dodge_goal(world: RefCounted, boss: Dictionary, timeline: Dictionary, player: Vector2, proposed: Array[Dictionary] = [], escape_goal: Variant = null) -> Variant:
	var state: String = timeline.get("state", "idle")
	var locked := state in ["lock", "active"]
	var id: String = boss["pattern"]
	var age := int(timeline.get("age", 0))
	var lock := lock_duration(world, boss)
	var first_age := age if state == "active" else age - lock
	var duration := _duration(boss, timeline)
	var horizon := maxi(ROUTE_TICKS, duration - first_age + 12) if world.survival_flight and locked else ROUTE_TICKS
	var radius: float = world.player_radius() + 3.0
	var speed: float = world.unrestricted_steering_speed() * 0.64 / 60.0
	var rushing: bool = world.rushing()
	var body: Vector2 = boss["pos"]
	var body_radius := pow(float(boss["radius"]) + radius, 2.0)
	var stun_left := int(world.effects.get("boss_stun", 0))
	if world.survival_flight:
		stun_left = maxi(stun_left, int(world.effects.get("barrage", 0)))
	var slow_left := int(world.effects.get("slow", 0))
	var travel := PackedFloat32Array([0.0])
	var ages := PackedInt32Array([first_age])
	for tick in range(1, horizon + 1):
		var is_slow := tick < slow_left and not rushing
		travel.append(travel[-1] + (2.4 if rushing else (0.45 if is_slow else 1.0)))
		ages.append(ages[-1] + (0 if is_slow and (world.ticks + tick) % 2 == 0 else 1))

	var field: Array[Dictionary] = []
	field.append_array(world.hostile)
	field.append_array(proposed)
	if locked:
		for beat: int in _signature_beats(id):
			if beat <= first_age:
				continue
			var arrival := ages.find(beat)
			if arrival >= 0:
				for shot in _signature_shots(world, boss, timeline, beat):
					shot["arrival"] = arrival
					field.append(shot)
	if world.survival_flight:
		for meteor: Dictionary in world.meteors:
			field.append({"pos":meteor["pos"], "vel":Vector2(0, float(meteor["speed"])), "radius":meteor["radius"], "life":horizon + 1})
		for warning: Dictionary in world.warnings:
			if not warning.get("tracking", false):
				field.append({"pos":Vector2(float(warning["x"]), -36), "vel":Vector2(0, float(warning["speed"])),
					"radius":23.0, "life":horizon + 1, "arrival":warning["remaining"]})
	var danger: Array[Array] = []
	for tick in range(horizon + 1):
		var points: Array[Vector3] = []
		for shot in field:
			var start := int(shot.get("arrival", 0))
			if tick < start or tick - start >= int(shot["life"]):
				continue
			var from: Vector2 = shot["pos"]
			var velocity: Vector2 = shot["vel"]
			var at := from + velocity * ((travel[tick] - travel[start]) / 60.0)
			if at.x >= FLOOR.x - 45.0 and at.x <= CEILING.x + 45.0 and at.y >= FLOOR.y - 45.0 and at.y <= CEILING.y + 45.0:
				points.append(Vector3(at.x, at.y, pow(radius + float(shot["radius"]), 2.0)))
		danger.append(points)
	var goals: Array[Vector2] = []
	if escape_goal is Vector2 and locked:
		goals.append(escape_goal)
	else:
		goals.append(player)
		for distance in [136.0, 390.0]:
			for direction: Vector2 in ROUTE_DIRECTIONS:
				goals.append((player + direction.normalized() * distance).clamp(FLOOR, CEILING))
	for goal in goals:
		var point := player
		var exposure := int(timeline.get("exposure", 0))
		var safe := true
		for tick in range(horizon + 1):
			var signature_age := ages[tick]
			var active := locked and signature_age >= 0 and signature_age < duration
			var frozen := active and id == "frost_bear" and _in_regions(timeline["regions"], point, 0.0)
			if tick > 0 and active and id == "astral_manta" and point.distance_to(timeline["target"]) <= 115.0 and not rushing:
				point = point.move_toward(timeline["target"], 6.0).clamp(FLOOR, CEILING)
			if tick > maxi(REACTION_TICKS, stun_left):
				point = point.move_toward(goal, speed * (0.56 if frozen else 1.0))
			if active and id == "toxic_toad" and signature_age >= 20:
				exposure = maxi(0, exposure + (1 if _in_regions(timeline["regions"], point, radius) else -3))
			if exposure >= DOT_EXPOSURE or (active and _signature_hits(id, timeline, point, radius, signature_age)):
				safe = false
				break
			# The body can hit during the tell and regular flight. Keep the
			# clearing path out of the current body's footprint during those beats.
			if not active and state != "recover" and body.y >= 0.0 and point.distance_squared_to(body) <= body_radius:
				safe = false
				break
			for shot: Vector3 in danger[tick]:
				if point.distance_squared_to(Vector2(shot.x, shot.y)) <= shot.z:
					safe = false
					break
			if not safe:
				break
		if safe:
			return goal
	return null

static func _in_regions(regions: Array, point: Vector2, radius: float) -> bool:
	for region in regions:
		if contains(region, point, radius):
			return true
	return false

static func contains(region: Dictionary, p: Vector2, hit_radius: float = 0.0) -> bool:
	var point: Vector2 = region["point"]
	var radius: float = float(region["radius"]) + hit_radius
	match region["shape"]:
		"disc": return point.distance_squared_to(p) <= radius * radius
		"path":
			var from: Vector2 = region["from"]
			return Geometry2D.get_closest_point_to_segment(p, from, point).distance_squared_to(p) <= radius * radius
		"lane": return p.y >= point.y - hit_radius and absf(p.x - point.x) <= radius
		"cone":
			var from: Vector2 = region["from"]
			var axis := from.direction_to(point)
			var offset := p-from
			var along := offset.dot(axis)
			return along>=-hit_radius and along<=from.distance_to(point)+hit_radius and absf(offset.cross(axis))<=along*tan(float(region["radius"]))+hit_radius
	return false

static func harmful(id: String, age: int) -> bool:
	match id:
		"jellyfish": return age >= 17 and age < 27
		"fat_dragon": return age >= 5 and age < 38
		"black_cat": return age > 3 and age < 24
		"steel_porcupine": return age > 3 and age < 22
		"frost_bear": return age >= 91 and age < 104
		"thornback_gorilla": return age >= 20 and age < 83
		"toxic_toad", "astral_manta", "radiant_axolotl", "banana_capybara", "sonic_bat": return false
		_: return age >= 3 and age < 22

static func _duration(boss: Dictionary, timeline: Dictionary) -> int:
	var duration := int(boss["spec"]["duration"])
	if boss["pattern"] == "octopus":
		for region in timeline.get("regions", []):
			duration = maxi(duration, 24 + int(region.get("delay", 0)))
	return duration

static func region_age(region: Dictionary, age: int) -> int:
	return age - int(region.get("delay", 0))

static func active_regions(boss: Dictionary) -> Array:
	var timeline: Dictionary = boss["special"]
	var id: String = boss["pattern"]
	if id in ["black_cat", "steel_porcupine"]:
		return [_disc(boss["pos"], 35.0 if id == "black_cat" else 47.0)]
	return _active_regions(boss["pattern"], timeline, timeline["age"])

static func _active_regions(id: String, timeline: Dictionary, age: int) -> Array:
	match id:
		"tortoise":
			var from: Vector2 = timeline["regions"][0]["from"]
			var target: Vector2 = timeline["target"]
			return [_path(from, from.lerp(target, smoothstep(0.0, 4.0, age)), 29)]
		"black_cat", "steel_porcupine":
			var from: Vector2 = timeline["from"]
			return [_disc(from.lerp(timeline["target"], smoothstep(0.0, 20.0, age)), 35.0 if id == "black_cat" else 47.0)]
	return timeline["regions"]

static func _signature_hits(id: String, timeline: Dictionary, player: Vector2, radius: float, age: int) -> bool:
	if id != "octopus" and not harmful(id, age):
		return false
	for region in _active_regions(id, timeline, age):
		if harmful(id, region_age(region, age)) and contains(region, player, radius):
			return true
	return false

static func collide(world: RefCounted, boss: Dictionary, player: Vector2) -> void:
	var timeline: Dictionary = boss["special"]
	if timeline.get("state","") != "active":
		return
	var kind: String = boss["pattern"]
	var age: int = timeline["age"]
	if world.layered_roster and kind != "toxic_toad":
		if _signature_hits(kind, timeline, player, world.player_radius(), age):
			world._take_hit(kind)
		return
	var inside := false
	for region in active_regions(boss):
		if contains(region, player, world.player_radius()):
			inside = true
			break
	if kind == "toxic_toad" and age >= 20:
		timeline["exposure"] = maxi(0, int(timeline["exposure"]) + (1 if inside else -3))
		if int(timeline["exposure"]) == DOT_EXPOSURE:
			world._take_hit("poison_cloud")
	elif inside and harmful(kind, age):
		world._take_hit(kind)

static func invisible(boss: Dictionary) -> bool:
	return boss.get("pattern", "") == "jellyfish" and (boss.get("pos", Vector2.ZERO) as Vector2).y < 0.0

static func drift(boss: Dictionary, from: Vector2, balanced: bool = false) -> Vector2:
	var timeline: Dictionary = boss.get("special", {})
	if timeline.get("state") != "active" or boss.get("pattern") != "astral_manta":
		return from
	var center: Vector2 = timeline["target"]
	if from.distance_to(center) > 115.0:
		return from
	return from.move_toward(center, 6.0 if balanced else 8.0).clamp(FLOOR, CEILING)

static func movement_factor(boss: Dictionary, p: Vector2) -> float:
	var timeline: Dictionary = boss.get("special", {})
	if timeline.get("state") == "active" and boss.get("pattern") == "frost_bear":
		for region in timeline["regions"]:
			if contains(region, p):
				return 0.56
	return 1.0
