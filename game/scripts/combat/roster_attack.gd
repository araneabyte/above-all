extends RefCounted

const TRACK_TICKS := 37
const RECOVERY_TICKS := 60
const STUN_TICKS := 26
const STUN_IMMUNITY := 142
const DOT_EXPOSURE := 54
const FLOOR := Vector2(24, 106)
const CEILING := Vector2(456, 822)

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
	var track_point := player.clamp(Vector2(32, 284), Vector2(448, 784))
	var balanced: bool = world.balanced_roster
	var lock_ticks := int(spec["lock_ticks"]) + (5 if balanced and world.assisted else 0)
	match state:
		"idle":
			boss["pos"] = p.move_toward(center, 3.2)
			var interval := maxi(158, 251 - world.boss_count * 9 - (30 if phase == 2 else 0))
			if balanced:
				interval = int(spec["idle"]) - mini(31,world.bosses_defeated*2) - (14 if phase == 2 else 0)
				interval += 18 if world.assisted else 0
			if t == 32 or t == 99:
				volley(world, boss, player, 1 if t == 32 else (3 if phase == 2 else 2))
			if t >= interval:
				_begin(world, boss, track_point)
		"track":
			if id in ["black_cat","steel_porcupine","tortoise","fat_dragon","sonic_bat"]:
				var follow_speed := 5.1 if id in ["black_cat","steel_porcupine"] else 3.2
				boss["pos"] = p.move_toward(Vector2(track_point.x, center.y), follow_speed)
			elif id == "jellyfish":
				boss["pos"] = p.move_toward(Vector2(p.x, -110), 13.0)
			timeline["target"] = track_point
			timeline["regions"] = _regions(world, boss, track_point, false)
			if t >= (int(spec["track"]) if balanced else TRACK_TICKS):
				if id == "jellyfish":
					boss["pos"] = Vector2(p.x, -110)
				timeline["from"] = boss["pos"]
				timeline["regions"] = _regions(world, boss, track_point, true)
				timeline.merge({"state":"lock","age":0}, true)
		"lock":
			if t >= lock_ticks:
				timeline.merge({"state":"active","age":0}, true)
				if id == "banana_capybara":
					var aim: Vector2 = timeline["target"]
					world.emit_hostile(p, (aim - p).normalized() * (350.0 if balanced else 415.0), false, 18.0, "stun_saliva")
		"active":
			_active(world, boss, timeline, t)
			if t >= int(spec["duration"]):
				timeline.merge({"state":"recover","age":0,"exposure":0}, true)
		"recover":
			boss["pos"] = p.move_toward(center, 9.0 if id in ["jellyfish","black_cat","steel_porcupine"] else 4.2)
			if t >= (int(spec["recover"]) if balanced else RECOVERY_TICKS):
				timeline.clear()

static func _begin(world: RefCounted, boss: Dictionary, target: Vector2) -> void:
	# Give the special its own dodge window. Old normal bolts expire before the tell.
	world.hostile.clear()
	boss["attack_index"] = int(boss["attack_index"]) + 1
	boss["special"] = {"state":"track","age":0,"target":target,"from":boss["pos"],
		"regions":_regions(world, boss, target, false), "exposure":0}
	boss["warning"] = true
	if world.lab_active:
		world.lab_attack = {"roster":true,"timeline":boss["special"].duplicate(true),"pos":boss["pos"],
			"tick":world.boss_ticks,"rng":world.rng.state}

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
	match id:
		"tortoise", "black_cat", "steel_porcupine", "banana_capybara":
			var reach := 29.0 if id != "banana_capybara" else 19.0
			if world.balanced_roster:
				reach = float({"black_cat":35.0,"steel_porcupine":47.0}.get(id,reach))
			return [_path(p, target, reach)]
		"fat_dragon":
			var x := clampf(target.x, 60, 420)
			return [{"shape":"lane","point":Vector2(x,p.y + 31),"radius":60.0}]
		"jellyfish":
			return [_disc(target, 59.0)]
		"astral_manta":
			return [_disc(target, 100.0)]
		"radiant_axolotl":
			return []
		"sonic_bat":
			var direction := p.direction_to(target)
			return [{"shape":"cone","from":p,"point":p + direction * 570.0,"radius":0.24}]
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
			if age in [2, 18, 34]:
				var dir := from.direction_to(target)
				for i in range(-2,3):
					var speed := 274.0 if world.balanced_roster else 290.0 + age * 2.0
					world.emit_hostile(from, dir.rotated(i * 0.11) * speed, false, 13.0, "sonic_wave")
		"thornback_gorilla":
			if age == 64:
				for region in timeline["regions"]:
					var point: Vector2 = region["point"]
					for side in [-1,1]:
						var side_speed := 45 if world.balanced_roster else 115
						world.emit_hostile(point, Vector2(side * side_speed, 148), false, 7.0, "thorn_seed")
		"radiant_axolotl":
			if age == 36:
				volley(world, boss, target, 3)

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

static func active_regions(boss: Dictionary) -> Array:
	var timeline: Dictionary = boss["special"]
	var id: String = boss["pattern"]
	var age: int = timeline["age"]
	match id:
		"tortoise":
			var from: Vector2 = timeline["from"]
			var target: Vector2 = timeline["target"]
			return [_path(from, from.lerp(target, smoothstep(0.0, 4.0, age)), 29)]
		"black_cat", "steel_porcupine":
			return [_disc(boss["pos"], 35.0 if id == "black_cat" else 47.0)]
	return timeline["regions"]

static func collide(world: RefCounted, boss: Dictionary, player: Vector2) -> void:
	var timeline: Dictionary = boss["special"]
	if timeline.get("state","") != "active":
		return
	var kind: String = boss["pattern"]
	var age: int = timeline["age"]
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
