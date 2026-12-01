extends RefCounted
# Separate experimental policy; original bot and competitive combat rules unchanged.
const Combat = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Baseline = preload("res://scripts/intelligence/player_bot.gd")

static func choose(world: RefCounted, player: Vector2) -> Vector2:
	var best:=player
	var best_value: float=-1e20
	for x in [44,100,160,220,280,340,400,436]:
		for y in [540,650,760]:
			var target:=Vector2(x,y)
			var candidate:=player.move_toward(target,24.0)
			var value: float=-absf(candidate.y-690)*0.08
			for group in [world.enemies,world.meteors,world.hostile]:
				for e in group:
					var p: Vector2=e["pos"]
					var v: Vector2=e.get("vel",Vector2(0,float(e.get("speed",490))))
					for dt in [0.0,0.18,0.4]:
						var d:=candidate.distance_to(p+v*float(dt))-float(e["radius"])-14.0
						if d<70:
							value-=pow(70-d,2)*0.55
			for z in world.zones:
				if candidate.distance_to(z["pos"])<float(z["radius"])+35:
					value-=6000
			for w in world.warnings:
				if absf(candidate.x-float(w["x"]))<50:
					value-=900
			for drop in world.drops:
				var p: Vector2=drop["pos"]
				if p.y>420 and p.y<800:
					value+=maxf(0,180-candidate.distance_to(p))*0.7
			if not world.boss.is_empty():
				var bp: Vector2=world.boss["pos"]
				value-=absf(candidate.x-bp.x)*1.0
			if value>best_value:
				best_value=value
				best=candidate
	return best.clamp(Vector2(24,106),Vector2(456,822))

static func sample(seed_value: int, limit: int=1800) -> Dictionary:
	var c:=Combat.new()
	c.configure("fairy",["spark","wisp"],{},0,false,0.0)
	c.reset(seed_value)
	var r:=Replay.new()
	r.begin(seed_value,c)
	var p:=Replay.START
	var peak:=0
	for i in range(clampi(limit,1,Replay.MAX_TICKS)):
		p=choose(c,p)
		r.append_frame(p,false)
		c.step(p)
		peak=maxi(peak,c.enemies.size()+c.shots.size()+c.hostile.size()+c.drops.size()+c.meteors.size())
		if c.defeated:
			break
	return {"record":r.export_run(c),"peak_entities":peak}

static func compare(seeds: Array, limit: int=1800) -> Dictionary:
	var base_score:=0
	var candidate_score:=0
	var base_ticks:=0
	var candidate_ticks:=0
	var candidate_bosses:=0
	var verified:=true
	for seed_value in seeds:
		var a:=Baseline.run(int(seed_value),false,limit)
		var b:=sample(int(seed_value),limit)
		base_score+=int(a["record"]["result"]["score"])
		candidate_score+=int(b["record"]["result"]["score"])
		base_ticks+=int(a["record"]["result"]["ticks"])
		candidate_ticks+=int(b["record"]["result"]["ticks"])
		candidate_bosses+=int(b["record"]["result"]["bosses"])
		verified=verified and bool(Replay.verify(b["record"])["ok"])
	return {"runs":seeds.size(),"baseline_score":base_score,"candidate_score":candidate_score,"baseline_ticks":base_ticks,"candidate_ticks":candidate_ticks,"candidate_bosses":candidate_bosses,"verified":verified}
