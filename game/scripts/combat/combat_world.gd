extends RefCounted
## Fixed-tick combat model. All numerical values are provisional Above All tuning,
## not verified EverWing constants. Rendering and input are owned by GameRoot.

const WIDTH: float = 480.0
const HEIGHT: float = 854.0
const DT: float = 1.0 / 60.0
const PLAYER_RADIUS: float = 14.0
const FIRE_INTERVAL: int = 8
const ROW_INTERVAL: int = 150
const METEOR_INTERVAL: int = 420
const WARNING_TICKS: int = 75

var rng := RandomNumberGenerator.new()
var ticks: int = 0
var wave: int = 0
var score: int = 0
var coins: int = 0
var defeated: bool = false
var shots: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var warnings: Array[Dictionary] = []
var meteors: Array[Dictionary] = []
var drops: Array[Dictionary] = []

func reset(seed_value: int) -> void:
	rng.seed = seed_value
	ticks = 0
	wave = 0
	score = 0
	coins = 0
	defeated = false
	shots.clear()
	enemies.clear()
	warnings.clear()
	meteors.clear()
	drops.clear()

func spawn_enemy(p: Vector2, hp: int, speed: float, reward: bool = false) -> void:
	var health := maxi(1, hp)
	enemies.append({"pos": p, "hp": health, "max_hp": health, "speed": speed, "radius": 20.0, "reward": reward, "flash": 0})

func spawn_row() -> void:
	wave += 1
	var gap: int = rng.randi_range(0, 5)
	var reward_lane: int = (gap + rng.randi_range(1, 5)) % 6
	var tier := mini(12, 1 + floori(float(wave - 1) / 3.0))
	for lane in range(6):
		if lane == gap:
			continue
		var p := Vector2(40.0 + float(lane) * 80.0, -25.0)
		if wave % 3 == 0:
			p.y -= float(lane % 2) * 28.0
		spawn_enemy(p, 2 + tier, 76.0 + float(tier) * 9.0, lane == reward_lane)

func warn_meteor(x: float) -> void:
	warnings.append({"x": clampf(x, 35.0, WIDTH - 35.0), "remaining": WARNING_TICKS})

func spawn_meteor(x: float) -> void:
	meteors.append({"pos": Vector2(x, -36.0), "radius": 23.0})

func spawn_drop(p: Vector2, value: int) -> void:
	drops.append({"pos": p, "value": maxi(1, value)})

func step(player: Vector2) -> void:
	if defeated:
		return
	ticks += 1
	if ticks % FIRE_INTERVAL == 1:
		shots.append({"pos": player + Vector2(0, -21), "damage": 1})
	if ticks == 30 or (ticks > 30 and (ticks - 30) % ROW_INTERVAL == 0):
		spawn_row()
	if ticks % METEOR_INTERVAL == 0:
		warn_meteor(rng.randf_range(35.0, WIDTH - 35.0))
	_move_entities()
	_resolve_shots()
	_resolve_hazards(player)
	if not defeated:
		_collect_drops(player)

func _move_entities() -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		var p: Vector2 = enemy["pos"]
		p.y += float(enemy["speed"]) * DT
		enemy["pos"] = p
		enemy["flash"] = maxi(0, int(enemy["flash"]) - 1)
		if p.y > HEIGHT + 40.0:
			enemies.remove_at(i)
	for i in range(warnings.size() - 1, -1, -1):
		var warning: Dictionary = warnings[i]
		warning["remaining"] = int(warning["remaining"]) - 1
		if int(warning["remaining"]) <= 0:
			spawn_meteor(float(warning["x"]))
			warnings.remove_at(i)
	for i in range(meteors.size() - 1, -1, -1):
		var p: Vector2 = meteors[i]["pos"]
		p.y += 490.0 * DT
		meteors[i]["pos"] = p
		if p.y > HEIGHT + 45.0:
			meteors.remove_at(i)
	for i in range(drops.size() - 1, -1, -1):
		var p: Vector2 = drops[i]["pos"]
		p.y += 115.0 * DT
		drops[i]["pos"] = p
		if p.y > HEIGHT + 15.0:
			drops.remove_at(i)

func _resolve_shots() -> void:
	for i in range(shots.size() - 1, -1, -1):
		var p: Vector2 = shots[i]["pos"]
		p.y -= 780.0 * DT
		shots[i]["pos"] = p
		var hit := false
		for j in range(enemies.size() - 1, -1, -1):
			var enemy: Dictionary = enemies[j]
			var ep: Vector2 = enemy["pos"]
			if p.distance_squared_to(ep) > pow(float(enemy["radius"]) + 3.0, 2):
				continue
			enemy["hp"] = int(enemy["hp"]) - int(shots[i]["damage"])
			enemy["flash"] = 4
			if int(enemy["hp"]) <= 0:
				score += 10 * int(enemy["max_hp"])
				spawn_drop(ep, 5 if bool(enemy["reward"]) else 1)
				enemies.remove_at(j)
			hit = true
			break
		if hit or p.y < -25.0:
			shots.remove_at(i)

func _resolve_hazards(player: Vector2) -> void:
	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		if p.distance_squared_to(player) <= pow(float(enemy["radius"]) + PLAYER_RADIUS, 2):
			defeated = true
			return
	for meteor in meteors:
		var p: Vector2 = meteor["pos"]
		if p.distance_squared_to(player) <= pow(float(meteor["radius"]) + PLAYER_RADIUS, 2):
			defeated = true
			return

func _collect_drops(player: Vector2) -> void:
	for i in range(drops.size() - 1, -1, -1):
		var p: Vector2 = drops[i]["pos"]
		if p.distance_squared_to(player) <= pow(PLAYER_RADIUS + 10.0, 2):
			var value: int = drops[i]["value"]
			coins += value
			score += value
			drops.remove_at(i)
