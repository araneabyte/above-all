extends RefCounted
## Fixed-tick combat model. All numerical values are provisional Above All tuning,
## not verified EverWing constants. Rendering and input are owned by GameRoot.

const Catalog = preload("res://scripts/data/catalog.gd")
const WIDTH: float = 480.0
const HEIGHT: float = 854.0
const DT: float = 1.0 / 60.0
const PLAYER_RADIUS: float = 14.0
const FIRE_INTERVAL: int = 8
const ROW_INTERVAL: int = 150
const METEOR_INTERVAL: int = 420
const WARNING_TICKS: int = 75
const BOSS_ALERT_TICKS: int = 90
const BOSS_ENTRY_TICKS: int = 90
const BOSS_RECOVERY_TICKS: int = 150
const BOSS_SIZE: float = 384.0
const BOSS_RADIUS: float = 132.0
const BOSS_ARENA_Y: float = 345.0
const BOSS_ENTRY_Y: float = -216.0
const BOSS_DRIFT: float = 32.0
const GUARDIAN_SIZE: Vector2 = Vector2(112,118)
const COMPANION_SIZE: Vector2 = Vector2(58,58)
const COMPANION_OFFSET: float = 76.0
const RUSH_TICKS: int = 240
const SPEED_RUSH_TICKS: int = 360
const BLAST_TICKS: int = 90
const RUSH_ROW_INTERVAL: int = 48

var assist_relief: float = 0.2
var next_entity_id: int = 0
var blade: Dictionary = {}
var zones: Array[Dictionary] = []
var festival_stars: int = 0
var bosses_defeated: int = 0
var boss_damage: int = 0
var attack_level: int = 1
var effects: Dictionary = {}
var pickup_serial: int = 0
var last_pickup: String = ""
var last_pickup_pos: Vector2 = Vector2.ZERO
var energy: int = 0
var boss: Dictionary = {}
var boss_count: int = 0
var boss_ticks: int = 0
var boss_alert: int = 0
var boss_entry: int = 0
var boss_recovery: int = 0
var last_boss_name: String = ""
var cinematic_boss: bool = false
var next_boss_wave: int = 6
var hostile: Array[Dictionary] = []
var character_id: String = ""
var pet_ids: Array = []
var pet_stages: Dictionary = {}
var permanent_damage: int = 0
var assisted: bool = false
var spare_life: bool = false
var charge: int = 0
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
	festival_stars = 0
	bosses_defeated = 0
	boss_damage = 0
	next_entity_id = 0
	blade.clear()
	zones.clear()
	attack_level = 1
	effects.clear()
	pickup_serial=0
	last_pickup=""
	last_pickup_pos=Vector2.ZERO
	energy = 0
	boss.clear()
	boss_count = 0
	boss_ticks = 0
	boss_alert = 0
	boss_entry = 0
	boss_recovery = 0
	last_boss_name = ""
	cinematic_boss = false
	next_boss_wave = 6
	hostile.clear()
	spare_life = character_id == "crossbreed"
	charge = 0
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

func spawn_enemy(p: Vector2, hp: int, speed: float, reward: bool = false, kind: String = "normal") -> void:
	var health := maxi(1, hp)
	next_entity_id += 1
	enemies.append({"id":next_entity_id,"pos": p, "hp": health, "max_hp": health, "speed": speed, "radius": 20.0, "reward": reward, "flash": 0, "kind":kind})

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
		var kind := "normal"
		if wave >= 3 and lane == reward_lane:
			kind = ["ice","toxic","shadow","fire","bomb","chest","armored"][((wave - 3) % 7)]
		var hp := 2 + tier + (3 if kind == "armored" else 0)
		if assisted:
			hp = maxi(1,roundi(float(hp)*(1.0-assist_relief*0.65)))
		spawn_enemy(p, hp, (76.0 + float(tier) * 9.0) * (1.0-assist_relief if assisted else 1.0), lane == reward_lane, kind)

func warn_meteor(x: float) -> void:
	warnings.append({"x": clampf(x, 35.0, WIDTH - 35.0), "remaining": WARNING_TICKS})

func spawn_meteor(x: float) -> void:
	meteors.append({"pos": Vector2(x, -36.0), "radius": 23.0})

func spawn_drop(p: Vector2, value: int, kind: String = "coin") -> void:
	drops.append({"pos": p, "value": maxi(1, value), "kind":kind})

func configure(id: String, pets: Array, stages: Dictionary, damage: int, assist: bool, relief: float = 0.2) -> void:
	character_id = id
	pet_ids = pets.duplicate()
	pet_stages = stages.duplicate()
	permanent_damage = damage
	assisted = assist
	assist_relief = clampf(relief,0.10,0.45) if assist else 0.0

func active(kind: String) -> bool:
	return int(effects.get(kind,0)) > 0

func rushing() -> bool:
	return active("rush") or active("speed_rush")

func invulnerable() -> bool:
	return rushing() or active("blast") or active("grace")

func apply_boost(kind: String) -> void:
	match kind:
		"attack":
			attack_level = mini(70, attack_level + 1)
		"multi","magnet","slow","shield":
			var duration:=600 if kind=="multi" else 360
			effects[kind]=maxi(int(effects.get(kind,0)),roundi(float(duration)*(1.0+0.35*Catalog.passive(pet_ids,"duration"))))
		"rush","speed_rush":
			var duration:=RUSH_TICKS if kind=="rush" else SPEED_RUSH_TICKS
			effects[kind]=maxi(int(effects.get(kind,0)),roundi(float(duration)*(1.0+0.35*Catalog.passive(pet_ids,"duration"))))
			_clear_field()
		"blast":
			effects["blast"]=BLAST_TICKS
			_clear_field()
			if not boss.is_empty():
				_damage_boss(15)
		"energy":
			energy += 1
		"gem","gem20","gem40":
			var value := 10 if kind=="gem" else (20 if kind=="gem20" else 40)
			coins += value
			score += value
		"star":
			if character_id=="festival":
				festival_stars += 1
				if festival_stars>=5:
					festival_stars=0
					apply_boost("rush")
			else:
				coins += 2
				score += 2

func _clear_field() -> void:
	if boss_alert>0 or boss_entry>0 or boss_recovery>0:
		hostile.clear()
		zones.clear()
		warnings.clear()
		meteors.clear()
		return
	for e in enemies:
		score += int(e["max_hp"]) * 5
		spawn_drop(e["pos"],1)
	enemies.clear()
	meteors.clear()
	warnings.clear()
	hostile.clear()
	zones.clear()

func activate_skill() -> void:
	if charge < 10 or defeated:
		return
	match character_id:
		"ascendant":
			apply_boost("rush")
		"echo":
			effects["echo"] = 360
		"glacier":
			apply_boost("slow")
		"rebound":
			if not blade.is_empty():
				return
			blade = {"pos":Vector2.ZERO,"age":0}
		_:
			return
	charge = 0

static func companion_position(player: Vector2,slot: int) -> Vector2:
	return Vector2(clampf(player.x+(-COMPANION_OFFSET if slot==0 else COMPANION_OFFSET),COMPANION_SIZE.x*0.5,WIDTH-COMPANION_SIZE.x*0.5),player.y+4)

func fire(p: Vector2, damage: int, role: String = "", element: String = "", velocity: Vector2 = Vector2(0,-780)) -> void:
	shots.append({"pos":p,"damage":damage,"role":role,"element":element,"vel":velocity,"hits":[]})

func step(player: Vector2) -> void:
	if defeated:
		return
	ticks += 1
	for key in effects.keys():
		effects[key] = maxi(0,int(effects[key])-1)
	if boss_alert>0 or boss_entry>0 or boss_recovery>0:
		_step_boss_transition(player)
		return
	var row_due:=ticks==30 or (ticks>30 and ((ticks-30)%ROW_INTERVAL==0 or (rushing() and (ticks-30)%RUSH_ROW_INTERVAL==0)))
	if boss.is_empty() and wave>=next_boss_wave and row_due:
		_begin_boss_alert()
		_step_boss_transition(player)
		return
	if ticks % (4 if rushing() else FIRE_INTERVAL) == 1:
		var damage := attack_level + permanent_damage + (1 if character_id == "mech" else 0)
		var role: String="pierce" if character_id=="glacier" else ""
		var element: String="prismatic" if character_id=="spectrum" else ("water" if character_id=="glacier" else "")
		if active("multi"):
			fire(player+Vector2(-19,-21),damage,role,element)
			fire(player+Vector2(19,-21),damage,role,element)
		else:
			fire(player+Vector2(0,-21),damage,role,element)
		if character_id=="steampunk":
			fire(player+Vector2(-28,-10),damage,"","",Vector2(-55,-780))
			fire(player+Vector2(28,-10),damage,"","",Vector2(55,-780))
	for slot in range(pet_ids.size()):
		var id := str(pet_ids[slot])
		var pet := Catalog.pet(id)
		if pet.is_empty():
			continue
		var role := str(pet["role"])
		var interval := 12 if role == "rapid" else 20
		if ticks % interval == (slot * 5):
			var origin := companion_position(player,slot)
			var d := int(pet_stages.get(id,1))
			fire(origin,d,role,str(pet["element"]))
			if role == "multi" or active("echo"):
				fire(origin,d,role,str(pet["element"]),Vector2(80,-780))
		if role == "spawn" and ticks % 540 == slot*90 and ticks>=450 and boss.is_empty():
			spawn_enemy(Vector2(rng.randf_range(50,430),-25),3,90,true,"lantern")
		if role == "clear" and ticks % 180 == 0 and not hostile.is_empty():
			hostile.pop_back()
	if boss.is_empty() and row_due:
		spawn_row()
	if ticks % METEOR_INTERVAL == 0 and boss.is_empty():
		warn_meteor(rng.randf_range(35.0, WIDTH - 35.0))
	if ticks % 210 == 0:
		spawn_drop(Vector2(rng.randf_range(45,435),110),1,Catalog.BOOSTS[rng.randi_range(0,Catalog.BOOSTS.size()-1)])
	if ticks % 630 == 0:
		var gems := ["gem","gem","gem20","gem40"]
		spawn_drop(Vector2(rng.randf_range(45,435),110),1,gems[rng.randi_range(0,gems.size()-1)])
	if character_id=="festival" and ticks % 120 == 0:
		spawn_drop(Vector2(rng.randf_range(45,435),110),1,"star")
	_move_entities(player)
	_update_boss(player)
	_update_zones()
	_update_blade(player)
	_resolve_shots()
	if rushing():
		if ticks%12==0:
			_clear_field()
	elif active("blast"):
		if ticks%12==0:
			_clear_field()
			if not boss.is_empty():
				_damage_boss(5)
	elif not active("grace"):
		_resolve_hazards(player)
	if not defeated:
		_collect_drops(player)

func _move_entities(player: Vector2) -> void:
	var rate := 2.4 if rushing() else (0.45 if active("slow") else 1.0)
	for i in range(enemies.size()-1,-1,-1):
		var e: Dictionary = enemies[i]
		var p: Vector2 = e["pos"]
		p.y += float(e["speed"]) * DT * rate * (0.5 if int(e.get("frozen",0))>0 else 1.0)
		e["frozen"] = maxi(0,int(e.get("frozen",0))-1)
		if e["kind"] in ["shadow","lantern"]:
			p.x = clampf(p.x + sin(float(ticks)*0.07) * 1.1,25,455)
		e["pos"] = p
		e["flash"] = maxi(0,int(e["flash"])-1)
		if int(e.get("poison",0)) > 0:
			e["poison"] = int(e["poison"])-1
			if ticks % 30 == 0:
				e["hp"] = int(e["hp"])-1
				if int(e["hp"]) <= 0:
					_kill_enemy(i)
					continue
		if e["kind"] in ["fire","toxic","ice"] and ticks % 150 == 0 and p.y > 110 and p.y < player.y-100:
			var direction := (player-p).normalized()
			if e["kind"] == "fire":
				emit_hostile(p,direction*220.0)
			elif e["kind"] == "ice":
				for j in range(-1,2):
					emit_hostile(p,direction.rotated(float(j)*0.25)*115.0)
			else:
				emit_hostile(p,direction*105.0,false,13.0)
		if p.y > HEIGHT+40:
			enemies.remove_at(i)
	for i in range(warnings.size()-1,-1,-1):
		var w: Dictionary = warnings[i]
		w["remaining"] = int(w["remaining"])-1
		if int(w["remaining"]) <= 0:
			spawn_meteor(float(w["x"]))
			warnings.remove_at(i)
	for i in range(meteors.size()-1,-1,-1):
		var p: Vector2 = meteors[i]["pos"]
		p.y += 490.0*DT*rate
		meteors[i]["pos"] = p
		if p.y > HEIGHT+45:
			meteors.remove_at(i)
	for i in range(hostile.size()-1,-1,-1):
		var h: Dictionary = hostile[i]
		var p: Vector2 = h["pos"]
		var v: Vector2 = h["vel"]
		p += v*DT*rate
		if bool(h.get("bounce",false)) and (p.x < 8 or p.x > WIDTH-8):
			v.x = -v.x
			p.x = clampf(p.x,8,WIDTH-8)
			h["vel"] = v
		h["pos"] = p
		h["life"] = int(h["life"])-1
		if int(h["life"]) <= 0 or p.y > HEIGHT+50 or p.y < -80 or p.x < -70 or p.x > WIDTH+70:
			hostile.remove_at(i)
	_move_drops(player)

func _move_drops(player: Vector2) -> void:
	for i in range(drops.size()-1,-1,-1):
		var p: Vector2 = drops[i]["pos"]
		p.y += 115.0*DT
		var radius := 1600.0 if active("magnet") or rushing() else (115.0 if character_id == "fairy" else 0.0)
		radius = maxf(radius,100.0*Catalog.passive(pet_ids,"magnet"))
		if radius > 0 and p.distance_to(player) < radius:
			p = p.move_toward(player,(1100.0 if rushing() else (620.0 if active("magnet") else 360.0))*DT)
		drops[i]["pos"] = p
		if p.y > HEIGHT+15:
			drops.remove_at(i)

func emit_hostile(p: Vector2, velocity: Vector2, bounce: bool = false, radius: float = 7.0) -> void:
	hostile.append({"pos":p,"vel":velocity,"radius":radius,"bounce":bounce,"life":600})

func upcoming_boss_name() -> String:
	return str(Catalog.BOSSES[boss_count % Catalog.BOSSES.size()]["name"])

func _begin_boss_alert() -> void:
	boss_alert=BOSS_ALERT_TICKS
	cinematic_boss=true
	# Retreat surviving enemies without granting kill rewards. Expire old threats.
	shots.clear()
	hostile.clear()
	warnings.clear()
	meteors.clear()
	zones.clear()
	blade.clear()

func _step_boss_transition(player: Vector2) -> void:
	# A readable entrance, not a hazard or free score farm. Coins already earned
	# remain collectible. No new enemies, bullets, or boost spawns.
	shots.clear()
	hostile.clear()
	warnings.clear()
	meteors.clear()
	zones.clear()
	for i in range(enemies.size()-1,-1,-1):
		var p: Vector2=enemies[i]["pos"]
		p.y-=12.0
		enemies[i]["pos"]=p
		if p.y < -80:
			enemies.remove_at(i)
	_move_drops(player)
	_collect_drops(player)
	if boss_alert>0:
		boss_alert-=1
		if boss_alert==0:
			enemies.clear()
			_spawn_boss(true)
		return
	if boss_entry>0:
		boss_entry-=1
		var t:=1.0-float(boss_entry)/float(BOSS_ENTRY_TICKS)
		var ease_out:=1.0-pow(1.0-t,3)
		boss["pos"]=Vector2(240,lerpf(BOSS_ENTRY_Y,BOSS_ARENA_Y,ease_out))
		return
	if boss_recovery>0:
		boss_recovery-=1
		if boss_recovery==0:
			enemies.clear()

func _spawn_boss(with_entrance: bool = false) -> void:
	var spec: Dictionary = Catalog.BOSSES[boss_count % Catalog.BOSSES.size()]
	boss_count += 1
	boss_ticks = 0
	cinematic_boss=with_entrance
	boss_entry=BOSS_ENTRY_TICKS if with_entrance else 0
	next_boss_wave = wave + 6
	var hp := 90 + boss_count * 35
	boss = {"name":spec["name"],"pattern":spec["pattern"],"weakness":spec["weakness"],"hp":hp,"max_hp":hp,"pos":Vector2(240,BOSS_ENTRY_Y),"radius":BOSS_RADIUS,"phase":1,"warning":false,"flash":0}

func _update_boss(player: Vector2) -> void:
	if boss.is_empty():
		return
	if boss_entry>0:
		return
	boss_ticks += 1
	boss["flash"]=maxi(0,int(boss.get("flash",0))-1)
	var p: Vector2 = boss["pos"]
	p.y = move_toward(p.y,BOSS_ARENA_Y,2.8)
	p.x = clampf(240.0 + sin(float(boss_ticks)*0.018)*BOSS_DRIFT,BOSS_SIZE*0.5+12.0,WIDTH-BOSS_SIZE*0.5-12.0)
	boss["pos"] = p
	if int(boss["phase"]) == 1 and int(boss["hp"])*2 <= int(boss["max_hp"]):
		boss["phase"] = 2
		if boss["pattern"] == "split":
			spawn_enemy(p+Vector2(-145,100),12,0,false,"fragment")
			spawn_enemy(p+Vector2(145,100),12,0,false,"fragment")
	var interval := 108 if int(boss["phase"]) == 1 else 80
	if assisted:
		interval += roundi(80.0*assist_relief)
	boss["warning"] = boss_ticks > 70 and boss_ticks % interval >= interval-24
	if boss_ticks < 90 or boss_ticks % interval != 0:
		return
	var direction := (player-p).normalized()
	match str(boss["pattern"]):
		"spread":
			for j in range(-2,3):
				emit_hostile(p,Vector2.DOWN.rotated(float(j)*0.28)*175.0,int(boss["phase"])==2)
			emit_hostile(p,direction*290)
		"arc":
			for j in range(5):
				emit_hostile(p,Vector2.DOWN.rotated((float(j)-1.0)*0.24*(-1.0 if floori(float(boss_ticks)/float(interval))%2==0 else 1.0))*210)
		"split":
			for j in range(-1,2):
				emit_hostile(p,direction.rotated(float(j)*0.35)*200)
		"summon":
			spawn_enemy(p+Vector2(-45,25),6,85,false,"shadow")
			spawn_enemy(p+Vector2(45,25),6,85,false,"toxic")
			zones.append({"pos":Vector2(clampf(player.x,60,420),clampf(player.y,220,750)),"radius":48.0,"delay":75,"life":100})
		"ice":
			for j in range(3):
				emit_hostile(p+Vector2(float(j-1)*55,0),Vector2(0,230),false,13)
			warn_meteor(player.x)
			if int(boss["phase"]) == 2:
				zones.append({"pos":Vector2(clampf(player.x,45,435),760),"radius":44.0,"delay":85,"life":90})
		"freeze":
			for j in range(-3,4):
				emit_hostile(p,Vector2.DOWN.rotated(float(j)*0.19)*140,false,9)
			if int(boss["phase"]) == 2:
				emit_hostile(Vector2(0,player.y),Vector2(230,-20))
		"labyrinth":
			var gap := rng.randi_range(0,5)
			for lane in range(6):
				if lane!=gap:
					emit_hostile(Vector2(40+80*lane,160),Vector2(0,180),false,15.0)
			if int(boss["phase"])==2:
				warn_meteor(player.x)
		"mechanical":
			emit_hostile(p,direction*320)
			if int(boss["phase"]) == 2:
				zones.append({"pos":Vector2(clampf(player.x,60,420),clampf(player.y,220,750)),"radius":38.0,"delay":65,"life":60})
			for j in range(-2,3):
				emit_hostile(p,Vector2.DOWN.rotated(float(j)*0.35+sin(float(boss_ticks)*0.02)*0.25)*220)

func _damage_boss(damage: int) -> void:
	if boss.is_empty() or boss_entry>0:
		return
	var previous_hp := int(boss["hp"])
	boss["hp"] = previous_hp-damage
	boss["flash"]=5
	if int(boss["hp"])<=0 and boss["pattern"]=="split" and int(boss["phase"])==2:
		for enemy in enemies:
			if enemy["kind"]=="fragment":
				boss["hp"]=1
				boss_damage+=maxi(0,previous_hp-1)
				return
	boss_damage+=maxi(0,previous_hp-maxi(0,int(boss["hp"])))
	if int(boss["hp"]) <= 0:
		bosses_defeated+=1
		last_boss_name=str(boss["name"])
		if cinematic_boss:
			boss_recovery=BOSS_RECOVERY_TICKS
		var p: Vector2 = boss["pos"]
		score += int(boss["max_hp"])*10
		boss.clear()
		hostile.clear()
		zones.clear()
		spawn_drop(p,20)
		spawn_drop(p+Vector2(-35,0),1,"energy")
		spawn_drop(p+Vector2(35,0),1,"gem")

func _kill_enemy(index: int) -> void:
	var e: Dictionary = enemies[index]
	var p: Vector2 = e["pos"]
	score += 10*int(e["max_hp"])
	var value := 5 if bool(e["reward"]) else 1
	if e["kind"] == "chest":
		value += 10
	value += roundi(Catalog.passive(pet_ids,"loot"))
	if e["kind"]=="lantern":
		spawn_drop(p,1,"star")
	spawn_drop(p,value)
	if e["kind"] == "bomb":
		zones.append({"pos":p,"radius":54.0,"delay":40,"life":18})
		for j in range(-1,2):
			emit_hostile(p,Vector2.DOWN.rotated(float(j)*0.55)*160)
	enemies.remove_at(index)

func _resolve_shots() -> void:
	for i in range(shots.size()-1,-1,-1):
		var s: Dictionary = shots[i]
		var p: Vector2 = s["pos"]
		var v: Vector2 = s.get("vel",Vector2(0,-780))
		var role := str(s.get("role",""))
		if role == "homing":
			var target := Vector2(-999,-999)
			var distance := 999999.0
			for e in enemies:
				var ep: Vector2 = e["pos"]
				if ep.y < p.y and p.distance_squared_to(ep) < distance:
					target = ep
					distance = p.distance_squared_to(ep)
			if not boss.is_empty() and boss_entry==0 and distance == 999999.0:
				target = boss["pos"]
			if target.x >= 0 and target.y < p.y:
				v = v.move_toward((target-p).normalized()*780,100)
		p += v*DT
		s["pos"] = p
		s["vel"] = v
		var hit := false
		for j in range(enemies.size()-1,-1,-1):
			var e: Dictionary = enemies[j]
			var ep: Vector2 = e["pos"]
			if p.distance_squared_to(ep) > pow(float(e["radius"])+3,2):
				continue
			if role == "pierce" and s["hits"].has(e["id"]):
				continue
			e["hp"] = int(e["hp"])-int(s["damage"])
			e["flash"] = 4
			if role == "poison":
				e["poison"] = 90
			if role == "pierce":
				s["hits"].append(e["id"])
				if character_id == "glacier" and s.get("element","") == "water":
					e["frozen"] = 120
			if int(e["hp"]) <= 0:
				_kill_enemy(j)
			hit = role != "pierce"
			break
		if not hit and not boss.is_empty() and boss_entry==0:
			var bp: Vector2 = boss["pos"]
			if p.distance_squared_to(bp) <= pow(float(boss["radius"])+3,2):
				var d := int(s["damage"])
				if role == "boss":
					d *= 2
				if s.get("element","") == boss["weakness"] or s.get("element","") == "prismatic":
					d = ceili(float(d)*1.5)
				_damage_boss(d)
				hit = true
		if hit or p.y < -25 or p.x < -30 or p.x > WIDTH+30:
			shots.remove_at(i)

func _take_hit() -> void:
	if invulnerable():
		return
	if active("shield"):
		effects["shield"] = 0
		effects["grace"] = 75
		_clear_field()
	elif spare_life:
		spare_life = false
		effects["grace"] = 90
		_clear_field()
	else:
		defeated = true

func _resolve_hazards(player: Vector2) -> void:
	for z in zones:
		if int(z["delay"]) <= 0 and player.distance_to(z["pos"]) <= float(z["radius"])+PLAYER_RADIUS:
			_take_hit()
			return
	if not boss.is_empty() and boss_entry==0:
		var p: Vector2 = boss["pos"]
		if p.distance_squared_to(player) <= pow(float(boss["radius"])+PLAYER_RADIUS,2):
			_take_hit()
			return
	for group in [enemies,meteors,hostile]:
		for e in group:
			var p: Vector2 = e["pos"]
			if p.distance_squared_to(player) <= pow(float(e["radius"])+PLAYER_RADIUS,2):
				_take_hit()
				return

func _collect_drops(player: Vector2) -> void:
	for i in range(drops.size()-1,-1,-1):
		var p: Vector2 = drops[i]["pos"]
		if p.distance_squared_to(player) <= pow(PLAYER_RADIUS+10.0,2):
			var kind := str(drops[i].get("kind","coin"))
			pickup_serial+=1
			last_pickup=kind
			last_pickup_pos=p
			if kind == "coin":
				var value: int = drops[i]["value"]
				coins += value * (2 if character_id == "treasurer" else 1)
				score += value
				charge = mini(10,charge+1)
				drops.remove_at(i)
			else:
				drops.remove_at(i)
				apply_boost(kind)

func _update_zones() -> void:
	for i in range(zones.size()-1,-1,-1):
		var z: Dictionary = zones[i]
		if int(z["delay"])>0:
			z["delay"] = int(z["delay"])-1
		else:
			z["life"] = int(z["life"])-1
			if int(z["life"])<=0:
				zones.remove_at(i)

func _update_blade(player: Vector2) -> void:
	if blade.is_empty():
		return
	var age := int(blade["age"])
	var p: Vector2 = blade["pos"]
	if age == 0:
		p = player
	if age < 42:
		p.y -= 12.0
		if age%7==0:
			fire(p,3,"pierce","")
	else:
		p = p.move_toward(player,10.0)
		if p.distance_to(player)<18.0:
			charge = mini(10,charge+4)
			blade.clear()
			return
	if age>150:
		blade.clear()
		return
	blade["pos"] = p
	blade["age"] = age+1
