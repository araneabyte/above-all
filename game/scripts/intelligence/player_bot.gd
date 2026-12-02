extends RefCounted
const Combat = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")

# Fixed deterministic policy; no wallet, ads, network or player save access.
static func choose(world: RefCounted, player: Vector2) -> Vector2:
	var best := player
	var best_value := -1e20
	for lane in range(11):
		var target := Vector2(40+lane*40,700)
		var candidate := player.move_toward(target,18)
		var value := -candidate.distance_to(target)*0.15
		for group in [world.enemies,world.meteors,world.hostile]:
			for e in group:
				var p: Vector2 = e["pos"]
				var distance := candidate.distance_to(p)
				if distance<135:
					value-=pow(135-distance,2)
		for z in world.zones:
			var distance := candidate.distance_to(z["pos"])
			if distance<float(z["radius"])+40:
				value-=4000
		for w in world.warnings:
			if absf(candidate.x-float(w["x"]))<44:
				value-=500
		for d in world.drops:
			var p: Vector2 = d["pos"]
			if p.y>450 and p.y<790:
				value+=maxf(0,170-candidate.distance_to(p))
		if not world.boss.is_empty():
			var bp: Vector2=world.boss["pos"]
			if bool(world.boss.get("split_active",false)):
				var nearest:=1e20
				for e in world.enemies:
					if e.get("kind","")=="fragment":
						var ep: Vector2=e["pos"]
						if absf(ep.x-candidate.x)<nearest:
							nearest=absf(ep.x-candidate.x)
							bp=ep
			value-=absf(candidate.x-bp.x)*0.7
		if value>best_value:
			best_value=value
			best=candidate
	return best.clamp(Vector2(24,106),Vector2(456,822))

static func run(seed_value: int, assisted: bool = false, limit: int = 1800) -> Dictionary:
	var world := Combat.new()
	world.configure("fairy",["spark","wisp"],{},0,assisted,0.25)
	world.reset(seed_value)
	var replay := Replay.new()
	replay.begin(seed_value,world)
	var player := Replay.START
	var peak := 0
	for i in range(clampi(limit,1,Replay.MAX_TICKS)):
		player=choose(world,player)
		replay.append_frame(player,false)
		world.step(player)
		peak=maxi(peak,world.shots.size()+world.enemies.size()+world.hostile.size()+world.drops.size()+world.meteors.size())
		if world.defeated:
			break
	return {"record":replay.export_run(world),"peak_entities":peak}
