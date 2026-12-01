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
			var value: float=-absf(candidate.y-700)*0.08
			if world.invulnerable():
				value-=candidate.distance_to(target)*0.03
			for group in [world.enemies,world.meteors,world.hostile]:
				for e in group:
					var p: Vector2=e["pos"]
					var v: Vector2=e.get("vel",Vector2(0,float(e.get("speed",490))))
					for dt in [0.0,0.18,0.4]:
						var d:=candidate.distance_to(p+v*float(dt))-float(e["radius"])-14.0
						if d<70 and not world.invulnerable():
							value-=pow(70-d,2)*0.55
			for enemy in world.enemies:
				var target_pos: Vector2=enemy["pos"]
				if target_pos.y<candidate.y-110:
					var reward:=1.45 if bool(enemy["reward"]) else 1.0
					value+=maxf(0,55.0-absf(candidate.x-target_pos.x))*0.20*reward
			for z in world.zones:
				if int(z["delay"])<42 and candidate.distance_to(z["pos"])<float(z["radius"])+35:
					value-=6000
			for w in world.warnings:
				if int(w["remaining"])<=35 and absf(candidate.x-float(w["x"]))<50:
					value-=900
			for drop in world.drops:
				var p: Vector2=drop["pos"]
				if p.y>410 and p.y<800:
					var kind:=str(drop.get("kind","coin"))
					var weight:=1.5 if kind in ["attack","rush","speed_rush"] else (0.8 if kind=="coin" else 1.15)
					value+=maxf(0,180-candidate.distance_to(p))*weight
			if not world.boss.is_empty():
				var bp: Vector2=world.boss["pos"]
				value-=absf(candidate.x-bp.x)*1.0
			if value>best_value:
				best_value=value
				best=candidate
	return best.clamp(Vector2(24,106),Vector2(456,822))

static func sample(seed_value: int, limit: int=1800, assisted: bool=false, raid_slot: int=-1) -> Dictionary:
	var c:=Combat.new()
	c.configure("fairy",["spark","wisp"],{},0,assisted,0.30,raid_slot)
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
	return {"record":r.export_run(c),"peak_entities":peak,"cause":c.defeat_cause,"formations":c.formations_cleared,"boss_damage":c.boss_damage}

static func compare(seeds: Array, limit: int=1800) -> Dictionary:
	var base_score:=0
	var candidate_score:=0
	var base_ticks:=0
	var candidate_ticks:=0
	var candidate_bosses:=0
	var peak:=0
	var failures: Dictionary={}
	var verified:=true
	for seed_value in seeds:
		var a:=Baseline.run(int(seed_value),false,limit)
		var b:=sample(int(seed_value),limit)
		base_score+=int(a["record"]["result"]["score"])
		candidate_score+=int(b["record"]["result"]["score"])
		base_ticks+=int(a["record"]["result"]["ticks"])
		candidate_ticks+=int(b["record"]["result"]["ticks"])
		candidate_bosses+=int(b["record"]["result"]["bosses"])
		peak=maxi(peak,int(b["peak_entities"]))
		var cause:=str(b["cause"])
		if not cause.is_empty():
			failures[cause]=int(failures.get(cause,0))+1
		var result:=Replay.verify(b["record"])
		verified=bool(result["ok"]) and verified
	return {"runs":seeds.size(),"baseline_score":base_score,"candidate_score":candidate_score,"baseline_ticks":base_ticks,"candidate_ticks":candidate_ticks,"candidate_bosses":candidate_bosses,"peak_entities":peak,"defeat_causes":failures,"verified":verified}
