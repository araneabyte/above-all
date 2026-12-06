extends RefCounted
## Fixed-tick combat model. All numerical values are provisional Above All tuning,
## not verified EverWing constants. Rendering and input are owned by GameRoot.

const OriginalBosses = preload("res://scripts/data/original_bosses.gd")
const RosterAttack = preload("res://scripts/combat/roster_attack.gd")
const Elements = preload("res://scripts/data/elements.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Tuning = preload("res://scripts/combat/flight_tuning.gd")
const WIDTH: float = 480.0
const HEIGHT: float = 854.0
const DT: float = 1.0 / 60.0
const PLAYER_RADIUS: float = 14.0
const FIRE_INTERVAL: int = 8
const ROW_INTERVAL: int = 150
const METEOR_INTERVAL: int = 420
const WARNING_TICKS: int = Tuning.WARNING_TICKS
const METEOR_LOCK_TICKS: int = Tuning.LOCK_TICKS
const BOSS_ALERT_TICKS: int = 90
const BOSS_ENTRY_TICKS: int = 90
const BOSS_RECOVERY_TICKS: int = 190
const BOSS_DEATH_TICKS: int = 66
const BOSS_PHASE_TICKS: int = 36
const RANKED_TICKS: int = 18000
const RAID_TICKS: int = 3600
const STEER_SPEED: float = 1740.0
const RUSH_STEER_SPEED: float = 2200.0
const FORMATIONS = [
	[0,0,0,0,0,0], [0,1,2,2,1,0], [2,1,0,0,1,2], [0,2,0,2,0,2],
	[0,1,2,3,2,1], [3,2,1,0,1,2]
]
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

# Assigned only by the desktop Content Studio. Replay and ordinary flight use defaults.
var lab_tuning: Dictionary = {}
var lab_attack: Dictionary = {}
var lab_active := false
var assist_relief: float = 0.2
var next_entity_id: int = 0
var blade: Dictionary = {}
var zones: Array[Dictionary] = []
var festival_stars: int = 0
var bosses_defeated: int = 0
var boss_damage: int = 0
var raid_boss: int = -1
var ranked: bool = false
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
var boss_phase_shift: int = 0
var fallen_boss: Dictionary = {}
var formation_kills: Dictionary = {}
var formations_cleared: int = 0
var defeat_cause: String = ""
var capture_visuals: bool=false
var defeated_enemies: Array[Dictionary]=[]
var next_meteor_tick: int = METEOR_INTERVAL
var next_row_tick: int = Tuning.FIRST_ROW_TICK
var last_row_tick: int = Tuning.FIRST_ROW_TICK-RUSH_ROW_INTERVAL
var last_player: Vector2=Vector2(240,700)
var last_boss_name: String = ""
var cinematic_boss: bool = false
var next_boss_wave: int = 6
var rush_resume_tick := 0
var hostile: Array[Dictionary] = []
var character_id: String = ""
var pet_ids: Array = []
var pet_stages: Dictionary = {}
var permanent_damage: int = 0
var assisted: bool = false
var spare_life: bool = false
var capy_heart := false
var capy_shield_used := false
var mouse_charge: Array[int] = []
var companion_active: Array[int] = []
# Presentation timestamps. They do not drive shot cadence or replay outcomes.
var guardian_fired_at := -60
var companion_fired_at: Array[int] = []
var shot_clock := 800
var bark_remainder := 0
var critical_rng := RandomNumberGenerator.new()
var visual_rng := RandomNumberGenerator.new()
var original_roster := false
var balanced_roster := false
var layered_roster := false
var continuous_roster := false
var practice_boost := ""
var boost_revived := false
const GEM_DROPS := {"gem":"gem_green","gem20":"gem_blue","gem40":"gem_purple","energy":"diamond",
	"gem_green":"gem_green","gem_blue":"gem_blue","gem_purple":"gem_purple","gem_red":"gem_red","diamond":"diamond"}
var charge: int = 0
var rng := RandomNumberGenerator.new()
var ticks: int = 0
var wave: int = 0
var score: int = 0
var enemy_kills: int=0
var coins: int = 0
var defeated: bool = false
var shots: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var warnings: Array[Dictionary] = []
var meteors: Array[Dictionary] = []
var meteor_impact_tick: int = -1
var meteor_impact_pos: Vector2 = Vector2.ZERO
var drops: Array[Dictionary] = []

const BARRAGE_TICKS := 180
const BARRAGE_CAP := 13
const BONUS_TICKS := 480
const BONUS_CADENCE := 48
const BONUS_ROW := 4
const BONUS_COIN := 2
const BONUS_FIRST_WAVE := 3
const SPECIAL_DROP_ROLL := 32
const SPECIAL_KEYS := ["barrage", "judgment", "ricochet"]

const BASE_LIVES := 3
const HIT_GRACE := 90
const TRACK_DELAY := 12

var survival_flight := false
var base_lives := BASE_LIVES
var life_loss_tick := -1000
var life_loss_number := 0
var heal_tick := -1000
var target_history: Array[Vector2] = []

var expanded_flight := false
var bonus_eligible := false
var bonus_spent := false
var bonus_offered := false
var bonus_chain: Array[Vector2] = []
var barrage_damage := 0
var power_hits: Array[Dictionary] = []
var boss_order: Array[int] = []
var rotation_rng := RandomNumberGenerator.new()
var special_rng := RandomNumberGenerator.new()

func reset(seed_value: int) -> void:
	base_lives = BASE_LIVES
	life_loss_tick = -1000
	life_loss_number = 0
	heal_tick = -1000
	_reset_target_history()
	practice_boost = ""
	bonus_spent = false
	bonus_offered = false
	bonus_chain.clear()
	power_hits.clear()
	barrage_damage = 0
	boss_order.clear()
	if expanded_flight:
		rotation_rng.seed = seed_value ^ 0x73D28A
		special_rng.seed = seed_value ^ 0x89B275
		_shuffle_bosses()
	boost_revived = false
	lab_attack.clear()
	rng.seed = seed_value
	critical_rng.seed = seed_value ^ 0xAD763A
	visual_rng.seed = seed_value ^ 0x7EC1372F
	festival_stars = 0
	bosses_defeated = 0
	boss_damage = 0
	next_entity_id = 0
	blade.clear()
	zones.clear()
	attack_level=clampi(1+permanent_damage,1,50)
	effects.clear()
	pickup_serial=0
	last_pickup=""
	last_pickup_pos=Vector2.ZERO
	energy = 0
	boss.clear()
	boss_count = 0
	boss_ticks = 0
	boss_alert = BOSS_ALERT_TICKS if raid_boss>=0 else 0
	boss_entry = 0
	boss_recovery = 0
	boss_phase_shift = 0
	fallen_boss.clear()
	formation_kills.clear()
	formations_cleared = 0
	defeat_cause = ""
	defeated_enemies.clear()
	next_meteor_tick = METEOR_INTERVAL
	meteor_impact_tick = -1
	meteor_impact_pos = Vector2.ZERO
	next_row_tick=Tuning.FIRST_ROW_TICK
	last_row_tick=Tuning.FIRST_ROW_TICK-RUSH_ROW_INTERVAL
	last_player=Vector2(240,700)
	last_boss_name = ""
	cinematic_boss = raid_boss>=0
	next_boss_wave = 6
	rush_resume_tick = 0
	hostile.clear()
	spare_life = character_id == "crossbreed"
	capy_heart = pet_ids.has("capybara") and not spare_life
	capy_shield_used = false
	guardian_fired_at = -60
	companion_fired_at.resize(pet_ids.size())
	companion_fired_at.fill(-60)
	shot_clock = 100 * guardian_interval()
	bark_remainder = 0
	mouse_charge.resize(pet_ids.size())
	mouse_charge.fill(0)
	companion_active.resize(pet_ids.size())
	companion_active.fill(-600)
	charge = 0
	ticks = 0
	wave = 0
	score = 0
	enemy_kills=0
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
	enemies.append({"id":next_entity_id,"pos": p, "hp": health, "max_hp": health, "speed": speed, "radius": 20.0 * float(lab_tuning.get("enemy_scale",1.0)), "reward": reward, "flash": 0, "kind":kind})

func spawn_row() -> void:
	wave+=1
	last_row_tick=ticks
	next_row_tick=ticks+Tuning.row_interval(bosses_defeated)
	if balanced_roster:
		next_row_tick=ticks+maxi(108, 156-(wave-1)/3-bosses_defeated*2)
	var mixed := bosses_defeated >= 1 and wave >= 8 and not rushing()
	var dense:=not mixed and bosses_defeated>=1 and wave%3!=0 and not assisted
	var gap:=rng.randi_range(0,5)
	var reward_lane:=rng.randi_range(0,4) if dense else (gap+rng.randi_range(1,5))%6
	var tier:=Tuning.enemy_tier(wave,bosses_defeated)
	if balanced_roster:
		tier=mini(28,1+(wave-1)/5+bosses_defeated/2)
	var style := (wave/2 + bosses_defeated)%3
	var pattern: Array=FORMATIONS[0 if wave<=2 else (wave-2)%FORMATIONS.size()]
	formation_kills[wave]=0
	for lane in range(5 if dense else 6):
		if not dense and lane==gap:
			continue
		var kind: String="normal"
		if wave>=3 and lane==reward_lane:
			kind=["ice","toxic","shadow","fire","bomb","chest","armored"][(wave-3)%7]
		if mixed and lane != reward_lane and not assisted:
			if lane==(gap+2)%6:
				kind = "shadow"
			elif bosses_defeated>=(3 if balanced_roster else 2) and lane==(gap+4)%6:
				kind = "fire" if style==0 else ("ice" if style==1 else "toxic")
		var hp:=2+tier+(7 if kind=="armored" else (2 if kind=="chest" else 0))
		if mixed and kind=="shadow":
			hp = maxi(2,hp-1)
		if assisted:
			hp=maxi(1,roundi(float(hp)*(1.0-assist_relief*0.65)))
		var speed:=Tuning.enemy_speed(tier,bosses_defeated)*(1.0-assist_relief if assisted else 1.0)
		if balanced_roster:
			speed=minf(236.0,108.0+tier*4.0+bosses_defeated*3.0)*(1.0-assist_relief if assisted else 1.0)
		if kind in ["armored","chest"]:
			speed*=0.8
		var x:=48.0+float(lane)*96.0 if dense else 40.0+float(lane)*80.0
		var stagger := int(pattern[lane])*21
		if mixed:
			stagger = 19*lane if style==0 else (19*(5-lane) if style==1 else 24*absi(2-lane))
			if kind=="shadow":
				speed *= 1.16
		var entry := clampf(x+(-32.0 if style==0 else 32.0),25.0,455.0) if mixed and style<2 else x
		spawn_enemy(Vector2(entry,-28-stagger),hp,speed,lane==reward_lane,kind)
		var e: Dictionary=enemies.back()
		e["row"]=wave
		e["born"]=ticks
		e["home_x"]=x
		if mixed:
			e["entry_x"] = entry
			e["staggered"] = true
			e["attack_at"] = ticks + 128 + lane*15
		e["radius"]=(25.0 if kind=="armored" else (17.0 if kind=="shadow" else 20.0))*float(lab_tuning.get("enemy_scale",1.0))
	formation_kills.erase(wave-12)
	if expanded_flight and raid_boss < 0 and wave >= BONUS_FIRST_WAVE:
		if bonus_eligible and not bonus_offered:
			bonus_offered = true
			spawn_drop(Vector2(last_player.x, 420), 1, "ricochet")
		elif special_rng.randi_range(1, SPECIAL_DROP_ROLL) == 1:
			spawn_drop(Vector2(special_rng.randf_range(48, WIDTH - 48), 290), 1,
				"barrage" if special_rng.randi_range(0, 1) == 0 else "judgment")

func warn_meteor(x: float, track: bool = false, speed: float = 490.0) -> void:
	warnings.append({"x":clampf(x,35.0,WIDTH-35.0),"remaining":WARNING_TICKS,"tracking":track,"speed":speed})

func spawn_meteor(x: float, speed: float = 490.0) -> void:
	meteors.append({"pos":Vector2(x,-36.0),"radius":23.0,"speed":speed})

func spawn_drop(p: Vector2, value: int, kind: String = "coin", drift: Vector2 = Vector2.ZERO) -> void:
	if kind in ["rush", "speed_rush"] and not rush_available():
		return
	if kind in SPECIAL_KEYS and (not expanded_flight or (kind != "barrage" and boss_encounter())):
		return
	var drop := {"pos":p,"value":maxi(1,value),"kind":kind,"drift":drift,"born":ticks}
	if GEM_DROPS.has(kind):
		drop["pose"] = visual_rng.randi_range(0, 2)
	drops.append(drop)

func configure(id: String, pets: Array, stages: Dictionary, damage: int, assist: bool, relief: float = 0.2, raid_slot: int = -1, ranked_flight: bool = false, use_original_roster: bool = false, use_roster_balance: bool = true, use_layered_attacks: bool = true, use_continuous_flight: bool = true, use_expanded_flight: bool = false, use_survival: bool = false) -> void:
	character_id = id
	pet_ids = pets.duplicate()
	pet_stages = stages.duplicate()
	permanent_damage = damage
	assisted = assist
	original_roster = use_original_roster and not ranked_flight
	balanced_roster = original_roster and use_roster_balance
	layered_roster = balanced_roster and use_layered_attacks
	continuous_roster = layered_roster and use_continuous_flight
	expanded_flight = continuous_roster and use_expanded_flight
	survival_flight = expanded_flight and use_survival
	bonus_eligible = false
	var count := OriginalBosses.ROSTER.size() if original_roster else Catalog.BOSSES.size()
	raid_boss=raid_slot if raid_slot>=0 and raid_slot<count else -1
	ranked=ranked_flight
	assist_relief = clampf(relief,0.10,0.45) if assist else 0.0

func arm_practice_boost(id: String) -> void:
	if not original_roster or ranked or raid_boss >= 0 or not practice_boost.is_empty():
		return
	practice_boost = id
	if id == "head_start" and rush_available():
		apply_boost("speed_rush")
		effects["speed_rush"] = 180

func active(kind: String) -> bool:
	return int(effects.get(kind,0)) > 0

func rushing() -> bool:
	return active("rush") or active("speed_rush")

func rush_available() -> bool:
	return (not continuous_roster or (ticks >= rush_resume_tick and not boss_encounter())) and (
		not expanded_flight or not (active("blast") or active("barrage") or active("ricochet")))

func boss_encounter() -> bool:
	return boss_alert > 0 or boss_entry > 0 or boss_phase_shift > 0 or boss_recovery > 0 or not boss.is_empty()

func can_collect_power(kind: String) -> bool:
	match kind:
		"rush", "speed_rush": return rush_available()
		"blast", "barrage":
			return not (rushing() or active("blast") or active("barrage") or active("ricochet"))
		"judgment": return not boss_encounter() and not active("ricochet")
		"ricochet":
			return bonus_eligible and not bonus_spent and not boss_encounter() and not (
				rushing() or active("blast") or active("barrage"))
	return true

func unrestricted_steering_speed() -> float:
	return (RUSH_STEER_SPEED if rushing() else STEER_SPEED) * (1.0 + float(lab_tuning.get("bird_speed",5))*0.01 if pet_ids.has("bird") else 1.0)

func steering_speed() -> float:
	if active("barrage"):
		return 0.0
	var base := unrestricted_steering_speed()
	if not original_roster or rushing():
		return base
	return 0.0 if active("boss_stun") else base * RosterAttack.movement_factor(boss, last_player)

func drift_position(origin: Vector2) -> Vector2:
	if active("barrage"):
		return origin
	return RosterAttack.drift(boss, origin, balanced_roster) if original_roster and not rushing() else origin

func move_guardian(origin: Vector2, target: Vector2, delta: float) -> Vector2:
	if continuous_roster:
		target = target.clamp(RosterAttack.FLOOR, RosterAttack.CEILING)
	return drift_position(origin).move_toward(target, steering_speed() * delta)

func player_radius() -> float:
	return float(lab_tuning.get("guardian_radius",PLAYER_RADIUS)) * (1.0-float(lab_tuning.get("bird_radius",8))*0.01 if pet_ids.has("bird") else 1.0)

func invulnerable() -> bool:
	return rushing() or active("blast") or active("grace")

func apply_boost(kind: String) -> void:
	if expanded_flight and not can_collect_power(kind):
		return
	match kind:
		"barrage":
			if expanded_flight:
				barrage_damage = 0
				effects["barrage"] = BARRAGE_TICKS
		"judgment":
			if expanded_flight:
				_special_strikes(true)
		"ricochet":
			if expanded_flight:
				bonus_spent = true
				effects["ricochet"] = BONUS_TICKS
				bonus_chain.clear()
		"attack":
			attack_level = mini(70, attack_level + 1)
		"multi","magnet","slow","shield":
			var duration:=600 if kind=="multi" else 360
			effects[kind]=maxi(int(effects.get(kind,0)),roundi(float(duration)*(1.0+0.40*Catalog.passive(pet_ids,"duration"))))
		"rush","speed_rush":
			if not rush_available():
				return
			var duration:=RUSH_TICKS if kind=="rush" else SPEED_RUSH_TICKS
			effects[kind]=maxi(int(effects.get(kind,0)),roundi(float(duration)*(1.0+0.40*Catalog.passive(pet_ids,"duration"))))
			if not continuous_roster:
				shots.clear()
				blade.clear()
				_clear_field()
		"blast":
			effects["blast"]=BLAST_TICKS
			if not rushing():
				_blast_sweep(last_player,15)
		"energy":
			energy += 1
		"gem","gem20","gem40":
			var value := 10 if kind=="gem" else (20 if kind=="gem20" else 40)
			coins += value
			score += value
		"star":
			if character_id=="festival":
				festival_stars = mini(5, festival_stars + 1)
				if festival_stars>=5 and rush_available():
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
	for i in range(enemies.size()-1,-1,-1):
		# Dash clears formations, not boss fragments or their reserved HP.
		if not _enemy_targetable(enemies[i]) or enemies[i]["kind"]=="fragment" or (rushing() and enemies[i].has("spirit_slot")):
			continue
		_kill_enemy(i,true)
	meteors.clear()
	warnings.clear()
	hostile.clear()
	zones.clear()

func _beam_hits(p: Vector2,radius: float,player: Vector2) -> bool:
	return absf(p.x-player.x)<=42.5+radius and p.y<=player.y+radius

func _blast_sweep(player: Vector2,boss_hit: int) -> void:
	if boss_alert>0 or boss_entry>0 or boss_recovery>0:
		return
	for i in range(enemies.size()-1,-1,-1):
		var e: Dictionary=enemies[i]
		if _enemy_targetable(e) and _beam_hits(e["pos"],float(e["radius"]),player):
			if e["kind"]=="fragment":
				_hit_fragment(i,boss_hit)
			else:
				_kill_enemy(i,true)
	for i in range(meteors.size()-1,-1,-1):
		if _beam_hits(meteors[i]["pos"],float(meteors[i]["radius"]),player):
			meteors.remove_at(i)
	for i in range(hostile.size()-1,-1,-1):
		if _beam_hits(hostile[i]["pos"],float(hostile[i]["radius"]),player):
			hostile.remove_at(i)
	if not boss.is_empty() and (not original_roster or boss_targetable()) and _beam_hits(boss["pos"],float(boss["radius"]),player):
		_damage_boss(boss_hit)

func skill_available() -> bool:
	if charge < 10 or defeated:
		return false
	match character_id:
		"ascendant":
			return rush_available()
		"rebound":
			return blade.is_empty() and (not expanded_flight or not (
				active("barrage") or active("ricochet") or active("blast") or rushing()))
		"echo", "glacier":
			return true
	return false

func activate_skill() -> void:
	if not skill_available():
		return
	match character_id:
		"ascendant":
			apply_boost("rush")
		"echo":
			effects["echo"] = 360
		"glacier":
			apply_boost("slow")
		"rebound":
			blade = {"pos":Vector2.ZERO,"age":0}
	charge = 0

static func companion_position(player: Vector2,slot: int, fixed_formation: bool = false) -> Vector2:
	var x := player.x + (-COMPANION_OFFSET if slot == 0 else COMPANION_OFFSET)
	return Vector2(x if fixed_formation else clampf(x, COMPANION_SIZE.x*0.5, WIDTH-COMPANION_SIZE.x*0.5), player.y+4)

func fire(p: Vector2, damage: int, role: String = "", element: String = "", velocity: Vector2 = Vector2(0,-780), size_scale: float = 1.0, critical: bool = false) -> void:
	if rushing():
		return
	shots.append({"born":ticks,"pos":p,"damage":damage,"role":role,"element":element,"vel":velocity,"hits":[],"size_scale":size_scale,"critical":critical})

func _reset_target_history() -> void:
	target_history.clear()
	if survival_flight:
		target_history.resize(TRACK_DELAY + 1)
		target_history.fill(Vector2(240, 700))

func delayed_target() -> Vector2:
	return target_history[posmod(ticks + 1, target_history.size())] if not target_history.is_empty() else last_player

func step(player: Vector2) -> void:
	if defeated:
		return
	var previous_player := last_player
	var travel := player.distance_to(previous_player)
	last_player=player
	ticks += 1
	if survival_flight:
		target_history[ticks % target_history.size()] = player
	if expanded_flight:
		power_hits.clear()
	var bonus_ending := int(effects.get("ricochet", 0)) == 1
	var barrage_firing := active("barrage")
	if pet_ids.has("bird") and travel >= 20.0:
		_mark_bird_wind()
	if (raid_boss>=0 and ticks>=RAID_TICKS and boss_recovery==0) or (ranked and ticks>=RANKED_TICKS):
		defeat_cause="time"
		defeated=true
		return
	for key in effects.keys():
		effects[key] = maxi(0,int(effects[key])-1)
	if bonus_ending:
		_finish_bonus()
	if boss_alert>0 or boss_entry>0 or boss_recovery>0:
		_step_boss_transition(player, barrage_firing)
		if barrage_firing and int(effects.get("barrage", 0)) % 6 == 0:
			_special_strikes(false)
		return
	var row_due := not active("ricochet") and (ticks>=next_row_tick or (rushing() and ticks>=Tuning.FIRST_ROW_TICK and ticks-last_row_tick>=RUSH_ROW_INTERVAL))
	if boss.is_empty() and wave>=next_boss_wave and row_due:
		_begin_boss_alert()
		_step_boss_transition(player, barrage_firing)
		if barrage_firing and int(effects.get("barrage", 0)) % 6 == 0:
			_special_strikes(false)
		return
	if continuous_roster and festival_stars >= 5 and rush_available():
		festival_stars = 0
		apply_boost("rush")
	# No normal Guardian or companion attacks during dash.
	if not rushing():
		_advance_companions(player)
		if not barrage_firing:
			fire_guardian(player)
		fire_companions(player, not active("ricochet"))
	if active("ricochet"):
		_step_bonus()
	if boss.is_empty() and row_due:
		spawn_row()
	if ticks>=next_meteor_tick and boss.is_empty():
		var meteor_speed := minf(685.0,475.0+bosses_defeated*15.0) if balanced_roster else Tuning.meteor_speed(bosses_defeated)
		warn_meteor(player.x,true,meteor_speed)
		if bosses_defeated>=(4 if balanced_roster else 2) and wave%2==0:
			warn_meteor(70.0 if player.x>WIDTH*0.5 else WIDTH-70.0,false,meteor_speed)
		next_meteor_tick=ticks+(maxi(282,432-bosses_defeated*12) if balanced_roster else Tuning.meteor_interval(bosses_defeated))
	_move_entities(player, previous_player)
	_update_boss(player)
	if barrage_firing and int(effects.get("barrage", 0)) % 6 == 0:
		_special_strikes(false)
	_update_zones()
	_update_blade(player)
	_resolve_shots()
	if rushing():
		if not continuous_roster and ticks%12==0:
			_clear_field()
	elif active("blast"):
		if ticks%6==0:
			_blast_sweep(player,3)
	elif not active("grace"):
		_resolve_hazards(player)
	if not defeated:
		_collect_drops(player)

func guardian_interval() -> int:
	return Catalog.guardian_fire_interval(character_id,balanced_roster) if original_roster else FIRE_INTERVAL

func fire_guardian(player: Vector2) -> void:
	var interval := guardian_interval()
	var charge_needed := interval * 100
	if not pet_ids.has("mouse"):
		if ticks % interval != 1:
			return
	else:
		if shot_clock < charge_needed:
			shot_clock += 100 + int(lab_tuning.get("mouse_passive",5)) + (int(lab_tuning.get("mouse_bonus",15)) if active("mouse_burst") else 0)
			if shot_clock < charge_needed:
				return
		shot_clock -= charge_needed
	if not rushing():
		guardian_fired_at = ticks
	var damage := Catalog.guardian_shot_damage(character_id,attack_level-1)
	if active("battle_bark"):
		bark_remainder += damage * int(lab_tuning.get("dog_bonus",10))
		damage += bark_remainder / 100
		bark_remainder %= 100
	var role := "pierce" if character_id == "glacier" else ""
	var element := "prismatic" if character_id == "spectrum" else ("water" if character_id == "glacier" else "")
	var start := shots.size()
	var elements := Catalog.guardian_elements(character_id)
	if original_roster:
		element = str(elements[0])
	var scale_factor := float(lab_tuning.get("cat_size",1.08)) if pet_ids.has("cat") else 1.0
	var critical := pet_ids.has("cat") and (critical_rng.randi_range(1,20)==1 if not lab_tuning.has("cat_crit")
		else critical_rng.randi_range(1,100)<=int(lab_tuning["cat_crit"]))
	if critical:
		damage = roundi(damage * 1.5)
		_mark_companion("cat")
	if active("multi"):
		fire(player+Vector2(-19,-21),damage,role,element,Vector2(0,-780),scale_factor,critical)
		fire(player+Vector2(19,-21),damage,role,element,Vector2(0,-780),scale_factor,critical)
	else:
		fire(player+Vector2(0,-21),damage,role,element,Vector2(0,-780),scale_factor,critical)
	if character_id=="steampunk":
		var sides := [-1,1]
		if balanced_roster and not active("multi"):
			sides = [-1 if (ticks/interval)%2==0 else 1]
		for side in sides:
			fire(player+Vector2(side*28,-10),damage,"",element if original_roster else "",Vector2(side*55,-780),scale_factor,critical)
	if original_roster:
		for i in range(start, shots.size()):
			shots[i]["secondary"] = elements[1]
			shots[i]["guardian"] = character_id

static func companion_interval(role: String) -> int:
	return int({"mouse":24,"cat":27,"dog":38,"bird":28,"capybara":45}.get(role,Tuning.companion_interval(role)))

static func basic_companion_damage(id: String, power: int) -> int:
	return maxi(1,power / 2) if Catalog.ANIMALS.has(id) else power

static func practice_companion_interval(role: String) -> int:
	return int({"rapid":11,"multi":17,"triple":20}.get(role, maxi(14,companion_interval(role))))

func companion_stage(slot: int) -> int:
	var id := str(pet_ids[slot])
	return int(pet_stages.get("slot:"+str(slot),pet_stages.get(id,1)))

func companion_power(slot: int) -> int:
	var id := str(pet_ids[slot])
	return clampi(int(pet_stages.get("power:slot:"+str(slot),pet_stages.get("power:"+id,companion_stage(slot)))),1,50)

func fire_companions(player: Vector2, allow_spawn: bool = true) -> void:
	for slot in range(pet_ids.size()):
		var id := str(pet_ids[slot])
		var pet := Catalog.pet(id)
		if pet.is_empty():
			continue
		var role := str(pet["role"])
		var interval:=practice_companion_interval(role) if balanced_roster else companion_interval(role)
		if ticks % interval == posmod(slot*3,interval):
			var origin := companion_position(player,slot,continuous_roster)
			var d := basic_companion_damage(id, companion_power(slot))
			if id == "capybara":
				if companion_state(slot) != "activation":
					if not rushing():
						companion_fired_at[slot] = ticks
					fire(origin+Vector2(0,-13),d,role,"bubble",Vector2(0,-430))
				continue
			if not rushing():
				companion_fired_at[slot] = ticks
			fire(origin,d,role,str(pet["element"]))
			if role=="multi" or active("echo"):
				fire(origin,d,role,str(pet["element"]),Vector2(80,-780))
			if role=="triple":
				for side in [-1,1]:
					fire(origin,maxi(1,roundi(float(d)*0.5)),role,str(pet["element"]),Vector2(side*130,-780))
		if allow_spawn and role == "spawn" and ticks % 540 == slot*90 and ticks>=450 and boss.is_empty():
			spawn_enemy(Vector2(rng.randf_range(50,430),-25),3,90,true,"lantern")
		if role=="power" and ticks%300==slot*30:
			if not rushing():
				companion_fired_at[slot] = ticks
			fire(companion_position(player,slot,continuous_roster),(5 if balanced_roster else 10)*companion_power(slot),"power",str(pet["element"]))
		if role=="clear" and ticks%300==slot*30:
			if allow_spawn or not continuous_roster:
				_clear_companion_cone(companion_position(player,slot,continuous_roster))

func _advance_companions(player: Vector2) -> void:
	for slot in range(pet_ids.size()):
		var id := str(pet_ids[slot])
		var age := ticks - companion_active[slot]
		var mouse_duration := int(lab_tuning.get("mouse_duration",156 if balanced_roster else 180))
		if id == "mouse" and age > mouse_duration+30:
			mouse_charge[slot] += 1
			if mouse_charge[slot] >= int(lab_tuning.get("mouse_charge",360)):
				mouse_charge[slot] = 0
				companion_active[slot] = ticks
				effects["mouse_burst"] = mouse_duration
				for side in [-1,0,1]:
					fire(companion_position(player,slot,continuous_roster),basic_companion_damage(id,companion_power(slot)),
						"homing","light",Vector2(side*125,-730))
		elif id == "dog" and age >= int(lab_tuning.get("dog_cooldown",300)) and ticks >= 320:
			companion_active[slot] = ticks
			effects["battle_bark"] = int(lab_tuning.get("dog_duration",180 if balanced_roster else 240))
			bark_remainder = 0

func _mark_bird_wind() -> void:
	for slot in range(pet_ids.size()):
		if pet_ids[slot] == "bird" and ticks - companion_active[slot] >= 56:
			companion_active[slot] = ticks

func _mark_companion(id: String) -> void:
	for slot in range(pet_ids.size()):
		if pet_ids[slot] == id:
			companion_active[slot] = ticks

func companion_state(slot: int) -> String:
	var age := ticks - companion_active[slot]
	var duration := int({"mouse":lab_tuning.get("mouse_duration",156 if balanced_roster else 180),"dog":lab_tuning.get("dog_duration",180 if balanced_roster else 240),"cat":27,"bird":35,"capybara":54}.get(pet_ids[slot],0))
	if duration == 0:
		return "flight"
	if age < 12 or (pet_ids[slot] == "capybara" and age < 32):
		return "activation"
	if age < duration:
		return "empowered"
	if age < duration + 16:
		return "recovery"
	return "flight"

func _move_entities(player: Vector2, previous_player: Vector2 = Vector2.INF) -> void:
	var rate := 2.4 if rushing() else (0.45 if active("slow") else 1.0)
	var rush_contact := continuous_roster and rushing() and previous_player.is_finite()
	for i in range(enemies.size()-1,-1,-1):
		var e: Dictionary = enemies[i]
		var p: Vector2 = e["pos"]
		var previous_enemy := p
		if e.get("kind","")=="fragment" and e.has("branch_budget") and not boss.is_empty():
			var depth:=int(e["split_depth"])
			var slot:=int(e["split_slot"])
			var target:=_fragment_anchor(depth,slot)
			target.y+=sin(float(ticks-int(e.get("born",ticks)))*0.036)*35.0
			target.x+=sin(float(ticks)*0.035+slot)*14.0
			if ticks < int(e.get("dive_until",0)):
				target.y += 58.0
			e["pos"]=p.move_toward(target,3.0*rate)
			e["flash"]=maxi(0,int(e["flash"])-1)
			continue
		if e.has("spirit_slot") and not boss.is_empty():
			var anchor: Vector2=boss["pos"]
			var side: float=-1.0 if int(e["spirit_slot"])==0 else 1.0
			p=p.move_toward(anchor+Vector2(side*115.0,100.0),4.0*rate)
			e["pos"]=p
			e["flash"]=maxi(0,int(e["flash"])-1)
			if _poison_tick(e) and int(e["hp"])<=0:
				_kill_enemy(i,true)
				continue
			_spirit_attack(e,player)
			continue
		var slow_factor:=minf(0.5 if int(e.get("frozen",0))>0 else 1.0,0.65 if int(e.get("chill",0))>0 else 1.0)
		p.y+=float(e["speed"])*DT*rate*slow_factor*(1.0-0.10*Catalog.passive(pet_ids,"aura"))
		e["chill"]=maxi(0,int(e.get("chill",0))-1)
		e["frozen"] = maxi(0,int(e.get("frozen",0))-1)
		if e.has("entry_x") and p.y<170:
			p.x = lerpf(float(e["entry_x"]),float(e["home_x"]),smoothstep(0,170,p.y))
		elif e["kind"] in ["shadow","lantern"]:
			p.x=clampf(float(e.get("home_x",p.x))+sin(float(ticks-int(e.get("born",0)))*0.07)*17.0,25,455)
		if e["kind"]=="armored" and p.y>460.0:
			var windup:=int(e.get("windup",0))+1
			e["windup"]=windup
			p.y += (-float(e["speed"]) if windup<38 else 240.0)*DT*rate
		e["pos"] = p
		e["flash"] = maxi(0,int(e["flash"])-1)
		if rush_contact and _enemy_targetable(e):
			var closest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO, previous_enemy - previous_player, p - player)
			if closest.length_squared() <= pow(float(e["radius"]) + player_radius() + 14.0, 2.0):
				_kill_enemy(i, true)
				continue
		if _poison_tick(e):
			if int(e["hp"])<=0:
				_kill_enemy(i,e["kind"]=="bomb")
				continue
		if not expanded_flight and e["kind"] in ["fire","toxic","ice"] and p.y>110 and p.y<player.y-100:
			if bool(e.get("staggered",false)):
				if not e.has("aim") and ticks>=int(e["attack_at"]):
					e["aim"] = player
					e["attack_at"] = ticks+25
				elif e.has("aim") and ticks>=int(e["attack_at"]):
					_enemy_volley(e,p,e["aim"])
					e.erase("aim")
					e["attack_at"] = ticks+maxi(135,185-bosses_defeated*6)
			elif ticks%150==0:
				_enemy_volley(e,p,player)
		elif e.has("aim"):
			# Cancel the tell if the target passes the firing boundary.
			e.erase("aim")
			e["attack_at"] = ticks+30
		if p.y > HEIGHT+40:
			enemies.remove_at(i)
	for i in range(warnings.size()-1,-1,-1):
		var w: Dictionary = warnings[i]
		w["remaining"] = int(w["remaining"])-1
		if bool(w.get("tracking",false)) and int(w["remaining"])>METEOR_LOCK_TICKS:
			w["x"]=move_toward(float(w["x"]),clampf(player.x,35,WIDTH-35),6.0*rate)
		if int(w["remaining"])==METEOR_LOCK_TICKS and bool(w.get("tracking",false)):
			for other in warnings:
				if not bool(other.get("tracking",false)) and absf(float(other["x"])-float(w["x"]))<90.0:
					w["x"]=clampf(float(other["x"])+(-96.0 if float(other["x"])>WIDTH*0.5 else 96.0),35.0,WIDTH-35.0)
			w["tracking"]=false
		if int(w["remaining"]) <= 0:
			spawn_meteor(float(w["x"]),float(w.get("speed",490.0)))
			warnings.remove_at(i)
	for i in range(meteors.size()-1,-1,-1):
		var p: Vector2 = meteors[i]["pos"]
		p.y += float(meteors[i].get("speed",490.0))*DT*rate
		meteors[i]["pos"] = p
		if p.y > HEIGHT+45:
			meteors.remove_at(i)
	_move_hostile(player, rate)
	_move_drops(player)

func _move_hostile(player: Vector2, rate: float) -> void:
	for i in range(hostile.size()-1,-1,-1):
		var h: Dictionary = hostile[i]
		var p: Vector2 = h["pos"]
		var v: Vector2 = h["vel"]
		var kind:=str(h.get("kind",""))
		if kind=="spirit_wind":
			var target_x := delayed_target().x if survival_flight else player.x
			v.x=move_toward(v.x,clampf((target_x-p.x)*1.6,-95.0,95.0),4.0*rate)
		elif kind=="spirit_water":
			v.y+=95.0*DT*rate
		elif kind=="drone":
			v.x=sin(float(600-int(h["life"]))*0.055)*100.0
		p += v*DT*rate
		h["vel"]=v
		if kind=="drone" and p.y>=HEIGHT-115.0:
			_zone(p,96.0,42,35,"impact")
			hostile.remove_at(i)
			continue
		if bool(h.get("bounce",false)) and (p.x < 8 or p.x > WIDTH-8):
			v.x = -v.x
			p.x = clampf(p.x,8,WIDTH-8)
			h["vel"] = v
		h["pos"] = p
		h["life"] = int(h["life"])-1
		if kind=="ice_seed" and (p.x<=15.0 or p.x>=WIDTH-15.0 or int(h["life"])<=500):
			p.x=clampf(p.x,15.0,WIDTH-15.0)
			for side in [-1,1]:
				emit_hostile(p,Vector2(side*131,181),false,7.0,"frost")
			hostile.remove_at(i)
			continue
		if int(h["life"]) <= 0 or p.y > HEIGHT+50 or p.y < -80 or p.x < -70 or p.x > WIDTH+70:
			hostile.remove_at(i)

func _enemy_volley(enemy: Dictionary,p: Vector2,target: Vector2) -> void:
	if balanced_roster and (hostile.size()>=6 or target.distance_to(p)<125.0):
		return
	var direction := (target-p).normalized()
	match enemy["kind"]:
		"fire": emit_hostile(p,direction*220.0)
		"ice":
			for side in range(-1,2):
				emit_hostile(p,direction.rotated(side*0.25)*115.0)
		"toxic": emit_hostile(p,direction*105.0,false,13.0)

func _move_drops(player: Vector2) -> void:
	var wide:=active("magnet") or rushing()
	var radius:=1600.0 if wide else (115.0 if character_id=="fairy" else 0.0)
	radius=maxf(radius,100.0*Catalog.passive(pet_ids,"magnet"))
	if boss_recovery>0 and boss_recovery<int(lab_tuning.get("recovery_ticks",BOSS_RECOVERY_TICKS))-BOSS_DEATH_TICKS-12:
		radius=1600.0
	var attraction:=1100.0 if rushing() else (720.0 if wide or boss_recovery>0 else 360.0)
	for i in range(drops.size()-1,-1,-1):
		var p: Vector2 = drops[i]["pos"]
		var drift: Vector2=drops[i].get("drift",Vector2.ZERO)
		p += (Vector2(0,123.0)+drift)*DT
		drops[i]["drift"]=drift.move_toward(Vector2.ZERO,640.0*DT)
		if radius>0 and p.distance_squared_to(player)<radius*radius:
			p=p.move_toward(player,attraction*DT)
		if drops[i]["kind"] == "bonus_coin":
			p.y = minf(p.y, HEIGHT - 22.0)
		drops[i]["pos"] = p
		if p.y > HEIGHT+15:
			drops.remove_at(i)

func emit_hostile(p: Vector2, velocity: Vector2, bounce: bool = false, radius: float = 7.0, kind: String = "hostile") -> void:
	hostile.append(hostile_shot(p, velocity, radius, kind, bounce))

func hostile_shot(p: Vector2, velocity: Vector2, radius: float, kind: String, bounce: bool = false) -> Dictionary:
	var scale := minf(1.28,1.0+bosses_defeated*0.018) if balanced_roster else Tuning.hostile_speed_factor(bosses_defeated)
	return {"pos":p,"vel":velocity*float(lab_tuning.get("hostile_speed",1.0))*scale,"radius":radius,"bounce":bounce,"life":600,"kind":kind}

func upcoming_boss_name() -> String:
	return str(boss_spec(_boss_slot())["name"])

func boss_spec(slot: int) -> Dictionary:
	return OriginalBosses.at(slot) if original_roster else Catalog.BOSSES[posmod(slot,Catalog.BOSSES.size())]

func _boss_slot() -> int:
	if raid_boss >= 0:
		return raid_boss
	if expanded_flight:
		return boss_order[boss_count % boss_order.size()]
	return boss_count % (OriginalBosses.ROSTER.size() if original_roster else Catalog.BOSSES.size())

func _shuffle_bosses(previous: int = -1) -> void:
	boss_order.assign(range(OriginalBosses.ROSTER.size()))
	for i in range(boss_order.size() - 1, 0, -1):
		var j := rotation_rng.randi_range(0, i)
		var slot := boss_order[i]
		boss_order[i] = boss_order[j]
		boss_order[j] = slot
	if boss_order[0] == previous:
		var j := rotation_rng.randi_range(1, boss_order.size() - 1)
		boss_order[0] = boss_order[j]
		boss_order[j] = previous

func boss_targetable() -> bool:
	if boss.is_empty() or boss_entry > 0 or bool(boss.get("split_active", false)):
		return false
	var p: Vector2 = boss["pos"]
	return _visible_target(p) and not RosterAttack.invisible(boss) and (not continuous_roster or (boss_phase_shift == 0 and p.y >= 18.0))

func _begin_boss_alert() -> void:
	boss_alert=BOSS_ALERT_TICKS
	cinematic_boss=true
	# Retreat surviving enemies and cancel hazards that have yet to spawn.
	if continuous_roster:
		effects.erase("rush")
		effects.erase("speed_rush")
	else:
		hostile.clear()
	warnings.clear()
	meteors.clear()
	zones.clear()

func _step_boss_transition(player: Vector2, barrage_firing: bool = false) -> void:
	# Continue firing during cinematic beats with target acquisition disabled.
	if continuous_roster:
		_advance_companions(player)
		fire_guardian(player)
		fire_companions(player, false)
		_update_blade(player)
		_resolve_shots(false)
		_move_hostile(player, 0.45 if active("slow") else 1.0)
	elif boss_alert>0 or boss_entry>0:
		if not rushing():
			fire_guardian(player)
			fire_companions(player,false)
			_update_blade(player)
		_resolve_shots(false)
	else:
		shots.clear()
		blade.clear()
	if not continuous_roster:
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
		var t:=1.0-float(boss_entry)/float(lab_tuning.get("entrance_ticks",BOSS_ENTRY_TICKS))
		var ease_out:=1.0-pow(1.0-t,3)
		boss["pos"]=Vector2(240,lerpf(BOSS_ENTRY_Y,float(lab_tuning.get("boss_y",BOSS_ARENA_Y)),ease_out))
		return
	if boss_recovery>0:
		boss_recovery-=1
		if boss_recovery==int(lab_tuning.get("recovery_ticks",BOSS_RECOVERY_TICKS))-BOSS_DEATH_TICKS:
			_release_boss_rewards(fallen_boss["pos"])
		if boss_recovery==0:
			enemies.clear()
			fallen_boss.clear()
			last_row_tick=ticks
			next_row_tick=ticks+45
			rush_resume_tick = next_row_tick
			next_meteor_tick=ticks+Tuning.meteor_interval(bosses_defeated)
			if raid_boss>=0:
				defeat_cause="victory"
				defeated=true

func _spawn_boss(with_entrance: bool = false) -> void:
	var spec := boss_spec(_boss_slot())
	boss_count += 1
	if expanded_flight and raid_boss < 0 and boss_count % boss_order.size() == 0:
		_shuffle_bosses(boss_order.back())
	boss_ticks = 0
	cinematic_boss=with_entrance
	boss_entry=int(lab_tuning.get("entrance_ticks",BOSS_ENTRY_TICKS)) if with_entrance else 0
	next_boss_wave = wave + 6
	var hp:=410 if raid_boss>=0 else Tuning.boss_hp(boss_count)
	if balanced_roster:
		hp = Tuning.practice_boss_hp(spec["hp"], bosses_defeated if raid_boss<0 else 0, assist_relief if assisted else 0.0)
	if continuous_roster:
		hp = _encounter_hp(spec)
	boss_phase_shift=0
	boss = {"name":spec["name"],"pattern":spec["pattern"],"weakness":spec["weakness"],"hp":hp,"max_hp":hp,"pos":Vector2(240,BOSS_ENTRY_Y),"radius":float(lab_tuning.get("boss_radius",BOSS_RADIUS)),"phase":1,"warning":false,"flash":0,"attack_age":0,"target":Vector2.ZERO,"lane":-1,"attack_index":int(lab_tuning.get("attack_offset",0)),"attack_side":1}

	if original_roster:
		boss["spec"] = spec
		boss["special"] = {}
		boss["radius"] = float(lab_tuning.get("roster_boss_radius", spec["size"]))
		boss["flash"] = 0
		if layered_roster:
			RosterAttack.reset_schedule(self, boss)

func _encounter_hp(spec: Dictionary) -> int:
	# Estimate full-hit crew output from current fire intervals and per-hit damage.
	# Use a discounted share so upgrades retain an advantage over the HP curve.
	var output := 60.0 * Catalog.guardian_shot_damage(character_id, attack_level - 1) / guardian_interval()
	if character_id == "steampunk":
		output *= 1.45
	for slot in range(pet_ids.size()):
		var id := str(pet_ids[slot])
		var pet := Catalog.pet(id)
		if not pet.is_empty():
			var role := str(pet["role"])
			var projectiles := 1.65 if role in ["triple", "multi"] else 1.0
			output += 60.0 * basic_companion_damage(id, companion_power(slot)) * projectiles / practice_companion_interval(role)
	var progression := 34 * bosses_defeated + 4 * maxi(0, bosses_defeated - 6)
	var archetype := roundi((float(spec["hp"]) - 150.0) * 0.13)
	var relief := assist_relief if assisted else 0.0
	return roundi((280 + progression + archetype + 4.8 * output) * (1.0 - relief * 0.20))

# A cinematic encounter opens with a readable tell, then keeps its usual cadence.
func rehearse_phase(phase: int) -> void:
	boss_alert = 0
	_spawn_boss()
	boss["pos"] = Vector2(240,float(lab_tuning.get("boss_y",BOSS_ARENA_Y)))
	cinematic_boss = true
	if phase == 2:
		boss_ticks = 360 if continuous_roster else _boss_opening_ticks()+55
		_damage_boss(int(boss["max_hp"]))

func rehearse_attack() -> void:
	if boss.is_empty() or lab_attack.is_empty():
		return
	if bool(lab_attack.get("roster",false)):
		boss["special"] = lab_attack["timeline"].duplicate(true)
		boss["pos"] = lab_attack["pos"]
		boss_ticks = int(lab_attack["tick"])
		rng.state = int(lab_attack["rng"])
		if layered_roster:
			boss["schedule"] = lab_attack["schedule"].duplicate(true)
			boss["attack_index"] = int(lab_attack["index"])
			hostile.assign(lab_attack["hostile"].duplicate(true))
		else:
			hostile.clear()
		return
	boss_ticks = int(lab_attack["tick"])
	boss["attack_index"] = int(lab_attack["index"])
	boss["target"] = lab_attack["target"]
	boss["lane"] = lab_attack["lane"]
	boss["attack_side"] = lab_attack["side"]
	hostile.clear()
	zones.clear()

func _boss_opening_ticks() -> int:
	return 36+roundi(24.0*assist_relief) if assisted else 36

func _boss_opening_protected() -> bool:
	if continuous_roster:
		var state: String = boss["special"].get("state", "idle")
		return (not bool(boss.get("completed_signature", false)) and boss_ticks < 315) or (boss["phase"] == 1 and state in ["lock", "active"])
	# Prevent a high-DPS loadout from skipping the entire opening volley.
	# Allow the volley a brief travel window before a phase change/defeat.
	return cinematic_boss and boss_ticks<_boss_opening_ticks()+54

func _update_boss(player: Vector2) -> void:
	if boss.is_empty() or boss_entry>0:
		return
	boss["flash"]=maxi(0,int(boss["flash"])-1)
	if boss_phase_shift>0:
		boss_phase_shift-=1
		return
	if active("slow") and not rushing() and ticks%2==0:
		return
	boss_ticks+=1
	if original_roster:
		RosterAttack.step(self, boss, player)
		return
	var p: Vector2=boss["pos"]
	var pattern:=str(boss["pattern"])
	var phase_two:=int(boss["phase"])==2
	var late:=boss_count>=5
	var index:=int(boss.get("attack_index",0))
	var interval:=Tuning.boss_interval(pattern,boss_count,phase_two,assist_relief if assisted else 0.0)
	if pattern=="labyrinth" and phase_two:
		interval=maxi(interval,106)
	interval = roundi(interval*float(lab_tuning.get("boss_interval",1.0)))
	var tell := mini(int(lab_tuning.get("telegraph",24)),interval-4)
	var opening:=mini(interval,maxi(_boss_opening_ticks(),tell+1)) if cinematic_boss else interval
	var beat:=posmod(boss_ticks-opening,interval)
	# Before the first tell, don't show the previous cycle's warning.
	if boss_ticks<opening-tell:
		beat=0
	var target_y:=float(lab_tuning.get("boss_y",BOSS_ARENA_Y))
	var drift := sin(float(boss_ticks)*0.018)*float(lab_tuning.get("boss_drift",BOSS_DRIFT))
	match pattern:
		"split":
			target_y += sin(float(beat)/float(interval)*PI)*55.0
			drift = sin(float(boss_ticks)*0.041)*float(lab_tuning.get("boss_drift",BOSS_DRIFT))
		"arc","freeze":
			drift = float(boss["attack_side"])*float(lab_tuning.get("boss_drift",BOSS_DRIFT))
			target_y -= 18.0 if phase_two else 0.0
		"ice":
			target_y -= 32.0 * sin(float(beat)/float(interval)*PI)
		"mechanical":
			target_y += sin(float(boss_ticks)*0.028)*29.0
		"labyrinth":
			drift *= 0.5
		"summon":
			target_y -= 30.0
	p.y=move_toward(p.y,target_y,2.8)
	p.x=move_toward(p.x,240.0+drift,2.5)
	boss["pos"]=p
	var initial_tell := boss_ticks>=opening-tell and beat>=interval-tell
	var follow_tell := boss_ticks>=opening and (
		(pattern=="labyrinth" and phase_two and beat>=25 and beat<51)
		or (pattern=="freeze" and beat>=13 and beat<28)
	)
	boss["warning"] = initial_tell or follow_tell
	boss["attack_age"] = maxi(0,int(boss["attack_age"])-1)
	if beat == interval-tell and boss_ticks>=opening-tell:
		boss["target"] = player
		boss["attack_side"] = 1 if index%2==0 else -1
		if pattern=="labyrinth":
			boss["lane"] = rng.randi_range(1,4) if not phase_two else 1 + index%4
	if pattern=="labyrinth" and phase_two and beat==25 and boss_ticks>=opening:
		var current := int(boss["lane"])
		boss["lane"] = current+1 if current<4 else current-1
	if boss_ticks<opening:
		return
	if beat==0:
		if lab_active:
			lab_attack = {"index":index,"tick":boss_ticks-1,"target":boss["target"],"lane":boss["lane"],"side":boss["attack_side"]}
		boss["attack_age"] = 20
		boss["attack_index"] = index+1
		_boss_attack(p,pattern,index,phase_two,late)
	else:
		_boss_followup(p,pattern,index-1,beat,phase_two)

func _boss_attack(p: Vector2,pattern: String,index: int,phase_two: bool,late: bool) -> void:
	var origin := p + Vector2(0,76)
	var target: Vector2 = boss["target"]
	var direction := (target-origin).normalized()
	var side := int(boss["attack_side"])
	match pattern:
		"spread":
			match index%3:
				0:
					_fan(origin,Vector2.DOWN,7 if late or phase_two else 5,0.29,185.0,9.0,"spark")
				1:
					_fan(origin,direction,2,0.14,282.0,8.0,"ember")
				2:
					_fan(origin,Vector2.DOWN.rotated(side*0.39),3,0.22,215.0,8.0,"spark")
			if phase_two and index%3==0:
				emit_hostile(origin,direction*288.0,false,11.0,"ember")
		"arc":
			if index%3<2:
				_fan(origin+Vector2(side*55,-18),Vector2.DOWN.rotated(side*0.3),3,0.21,193.0,9.0,"arc")
			else:
				_fan(origin,Vector2.DOWN,5,0.24,191.0,8.0,"arc")
		"split":
			if not bool(boss.get("split_active",false)):
				_fan(origin,direction,3,0.37,197.0,8.0,"arc")
			else:
				_fragment_volley(target,index)
		"summon":
			_ensure_spirits(p,index)
			if phase_two or index%3==2:
				_zone(target,48.0 if phase_two else 42.0,52,55,"vortex")
			if index%3==1:
				_fan(origin,direction,3,0.27,176.0,8.0,"spirit_water")
		"ice":
			match index%3:
				0:
					emit_hostile(origin,Vector2(side*155,148),false,14.0,"ice_seed")
					if phase_two or late:
						emit_hostile(origin,Vector2(-side*155,148),false,14.0,"ice_seed")
				1:
					_zone(Vector2(target.x,HEIGHT-55),49.0,50,55,"ice_spire")
				2:
					warn_meteor(target.x,false,520.0)
			if phase_two and index%3<2:
				var opposite := clampf(target.x + (-125 if target.x > 240 else 125),50,430)
				_zone(Vector2(opposite,HEIGHT-96),45.0,59,45,"ice_spire")
		"freeze":
			if index%2==0:
				_fan(origin,Vector2.DOWN.rotated(side*0.22),5,0.21,169.0,9.0,"frost")
			else:
				_frost_barrier(1 if side<0 else 4)
		"labyrinth":
			_solar_volley(int(boss["lane"]))
		"mechanical":
			match index%3:
				0:
					for wing in [-1,1]:
						var muzzle := origin+Vector2(wing*45,0)
						emit_hostile(muzzle,(target-muzzle).normalized()*255.0,false,10.0,"missile")
				1:
					emit_hostile(origin+Vector2(side*38,0),Vector2(0,155),false,15.0,"drone")
				2:
					_fan(origin,Vector2.DOWN.rotated(side*0.30),4,0.24,211.0,8.0,"spark")

func _boss_followup(p: Vector2,pattern: String,index: int,beat: int,phase_two: bool) -> void:
	var origin := p+Vector2(0,76)
	var target: Vector2 = boss["target"]
	var side := int(boss["attack_side"])
	var aim := (target-origin).normalized()
	match pattern:
		"spread":
			if index%3==1 and (beat==13 or (phase_two and beat==26)):
				emit_hostile(origin,aim.rotated(side*0.08)*310.0,false,8.0,"ember")
			elif index%3==2 and beat in [12,24,36]:
				emit_hostile(origin,Vector2.DOWN.rotated(side*(0.45-float(beat)*0.023))*222.0,false,9.0,"spark")
		"arc":
			if (index%3==2 or phase_two) and beat in [16,32]:
				_fan(origin,Vector2.DOWN.rotated(side*(0.45-beat*0.025)),3,0.23,208.0,8.0,"arc")
		"split":
			if beat==29 and phase_two:
				_fragment_volley(target,index+1)
		"summon":
			if beat==26 and phase_two:
				var opposite := Vector2(WIDTH-target.x,maxf(580.0,target.y-96))
				if opposite.distance_to(target)>84.0:
					_zone(opposite,38.0,44,45,"vortex")
		"ice":
			if beat==22 and index%3==0:
				_fan(origin,Vector2.DOWN.rotated(-side*0.19),3,0.26,147.0,10.0,"frost")
		"freeze":
			if beat==28 and (phase_two or index%2==0):
				_frost_barrier(4 if side<0 else 1)
		"mechanical":
			if beat==24 and (phase_two or index%3==2):
				_fan(origin,Vector2.DOWN.rotated(-side*0.27),3,0.25,205.0,8.0,"spark")
		"labyrinth":
			if beat==51 and phase_two:
				_solar_volley(int(boss["lane"]))

func _fan(origin: Vector2, direction: Vector2, count: int, spacing: float, speed: float, radius: float, kind: String) -> void:
	for i in range(count):
		var angle := (float(i)-float(count-1)*0.5)*spacing
		emit_hostile(origin,direction.rotated(angle)*speed,false,radius,kind)

func _fragment_volley(target: Vector2,index: int) -> void:
	for fragment in enemies:
		if fragment["kind"]=="fragment" and (int(fragment["split_slot"])+index)%2==0:
			var origin: Vector2 = fragment["pos"]
			fragment["dive_until"] = ticks + 32
			emit_hostile(origin,(target-origin).normalized()*188.0,false,8.0,"spark")

func _frost_barrier(gap: int) -> void:
	for lane in range(6):
		if absi(lane-gap)>1:
			emit_hostile(Vector2(40+80*lane,445),Vector2(0,168),false,21.0,"frost_wall")

func _solar_volley(gap: int) -> void:
	for lane in range(6):
		if lane!=gap:
			emit_hostile(Vector2(40+80*lane,420),Vector2(0,220),false,27.0,"solar")

func _ensure_spirits(p: Vector2,index: int) -> void:
	var roles:=["fire","wind","water"]
	for slot in range(2):
		var present:=false
		var occupied: Array[String]=[]
		for e in enemies:
			if e.has("spirit_slot"):
				occupied.append(str(e.get("spirit_role","")))
				if int(e["spirit_slot"])==slot:
					present=true
		if present:
			continue
		var role: String=roles[(boss_count+slot+index)%3]
		if occupied.has(role):
			role=roles[(roles.find(role)+1)%3]
		spawn_enemy(p+Vector2(-115 if slot==0 else 115,100),6+mini(16,boss_count),0.0,false,"fire" if role=="fire" else ("ice" if role=="water" else "shadow"))
		var spirit: Dictionary=enemies.back()
		spirit["spirit_slot"]=slot
		spirit["spirit_role"]=role
		spirit["born"]=ticks
		spirit["next_attack"]=ticks+72+slot*24

func _spirit_attack(e: Dictionary,player: Vector2) -> void:
	if ticks<int(e["next_attack"]) or boss_phase_shift>0:
		return
	e["next_attack"]=ticks+maxi(90,150-mini(12,boss_count)*4)
	var origin: Vector2=e["pos"]
	var direction:=(player-origin).normalized()
	match str(e["spirit_role"]):
		"fire":
			for j in range(4):
				emit_hostile(origin,direction.rotated((float(j)-1.5)*0.14)*205.0,false,7.0,"ember")
		"wind":
			for side in [-1,1]:
				emit_hostile(origin,Vector2(side*38,125),false,9.0,"spirit_wind")
		"water":
			for side in [-1,1]:
				emit_hostile(origin,Vector2(side*95,60),false,9.0,"spirit_water")

func _zone(target: Vector2, radius: float, delay: int, life: int, kind: String) -> void:
	var p:=target.clamp(Vector2(radius,190),Vector2(WIDTH-radius,HEIGHT-radius))
	zones.append({"pos":p,"radius":radius,"delay":delay,"total_delay":delay,"life":life,"kind":kind})

func _fragment_anchor(depth: int,slot: int) -> Vector2:
	var count:=1<<depth
	return Vector2(32.0+416.0*(float(slot)+0.5)/float(count),BOSS_ARENA_Y+35.0+float(depth-1)*45.0)

func _spawn_fragment(budget: int,depth: int,slot: int) -> void:
	if budget<=0:
		return
	# Budget includes this body and all its descendants. A node spends roughly
	# half on itself; its remaining budget is split between two children.
	var node_hp:=budget if depth>=3 or budget<3 else maxi(1,floori(float(budget)*0.5))
	spawn_enemy(_fragment_anchor(depth,slot),node_hp,0.0,false,"fragment")
	var e: Dictionary=enemies.back()
	e["branch_budget"]=budget
	e["split_depth"]=depth
	e["split_slot"]=slot
	e["born"]=ticks
	e["radius"]=47.0 if depth==1 else (31.0 if depth==2 else 19.0)

func _hit_fragment(index: int,damage: int) -> void:
	if boss.is_empty() or boss_phase_shift>0 or not bool(boss.get("split_active",false)) or damage<=0:
		return
	var e: Dictionary=enemies[index]
	if not _enemy_targetable(e):
		return
	var actual:=mini(int(e["hp"]),damage)
	if _boss_opening_protected():
		actual=mini(actual,maxi(0,int(e["hp"])-1))
	e["hp"]=int(e["hp"])-actual
	e["flash"]=4
	boss["hp"]=maxi(0,int(boss["hp"])-actual)
	boss_damage+=actual
	if int(e["hp"])>0:
		return
	if capture_visuals and defeated_enemies.size()<48:
		defeated_enemies.append({"kind":"fragment","pos":e["pos"],"radius":e["radius"],"reward":false})
	var remainder:=int(e["branch_budget"])-int(e["max_hp"])
	var depth:=int(e["split_depth"])
	var slot:=int(e["split_slot"])
	enemies.remove_at(index)
	if remainder>0 and depth<3:
		var left:=floori(float(remainder)*0.5)
		_spawn_fragment(left,depth+1,slot*2)
		_spawn_fragment(remainder-left,depth+1,slot*2+1)
	if int(boss["hp"])==0:
		_finish_boss()

func _damage_boss(damage: int) -> void:
	if boss.is_empty() or boss_entry>0 or boss_phase_shift>0 or damage<=0 or bool(boss.get("split_active",false)) or (original_roster and not boss_targetable()):
		return
	var previous_hp:=int(boss["hp"])
	var next_hp:=maxi(0,previous_hp-damage)
	if _boss_opening_protected():
		var floor_hp:=floori(float(boss["max_hp"])*0.5)+1 if int(boss["phase"])==1 else 1
		next_hp=maxi(next_hp,mini(previous_hp,floor_hp))
	var change_phase:=int(boss["phase"])==1 and next_hp*2<=int(boss["max_hp"])
	if change_phase:
		next_hp=ceili(float(boss["max_hp"])*0.5)
		boss["phase"]=2
		lab_attack.clear()
		boss["warning"]=false
		boss["attack_age"]=0
		if original_roster:
			boss["special"] = {"state":"recover","age":0}
			if balanced_roster and not layered_roster:
				hostile.clear()
		boss["attack_index"]=int(lab_tuning.get("attack_offset",0))
		boss_phase_shift=int(lab_tuning.get("phase_ticks",BOSS_PHASE_TICKS))
		boss_ticks=0
		if layered_roster:
			RosterAttack.reset_schedule(self, boss)
		if not continuous_roster:
			for i in range(hostile.size()-1,-1,-1):
				if hostile[i]["kind"] in ["ice_seed","drone"]:
					hostile.remove_at(i)
		for i in range(zones.size()-1,-1,-1):
			if int(zones[i]["delay"])>0:
				zones.remove_at(i)
		warnings.clear()
		if boss["pattern"]=="split":
			boss["split_active"]=true
			var left:=floori(float(next_hp)*0.5)
			_spawn_fragment(left,1,0)
			_spawn_fragment(next_hp-left,1,1)
	boss["hp"]=next_hp
	boss["flash"]=5
	boss_damage+=previous_hp-next_hp
	if next_hp==0:
		_finish_boss()

func _finish_boss() -> void:
	if boss.is_empty():
		return
	bosses_defeated+=1
	if survival_flight and base_lives < BASE_LIVES:
		base_lives = BASE_LIVES
		heal_tick = ticks
	if assisted:
		assist_relief=maxf(0.10,assist_relief-0.025)
	last_boss_name=str(boss["name"])
	for i in range(enemies.size()-1,-1,-1):
		if enemies[i].has("spirit_slot"):
			enemies.remove_at(i)
	fallen_boss=boss.duplicate()
	boss.clear()
	if not continuous_roster:
		hostile.clear()
	zones.clear()
	warnings.clear()
	meteors.clear()
	if cinematic_boss:
		boss_recovery=int(lab_tuning.get("recovery_ticks",BOSS_RECOVERY_TICKS))
	else:
		_release_boss_rewards(fallen_boss["pos"])
		fallen_boss.clear()

func _release_boss_rewards(p: Vector2) -> void:
	for i in range(9):
		var launch:=Vector2((i-4)*82,-65-absf(i-4)*16)
		spawn_drop(p,(2+bosses_defeated)*(2 if practice_boost == "boss_reward" else 1),"coin",launch)
	spawn_drop(p,1,"energy",Vector2(-170,-170))
	spawn_drop(p,1,"gem20" if bosses_defeated>=3 else "gem",Vector2(170,-170))
	spawn_drop(p,1,"attack",Vector2(0,-200))

func _kill_enemy(index: int, cleared: bool = false) -> void:
	var e: Dictionary = enemies[index]
	# Keep all reward-producing kill paths behind the same entrance gate.
	if not _enemy_targetable(e):
		return
	var p: Vector2 = e["pos"]
	var kind := str(e["kind"])
	if kind == "bonus":
		if capture_visuals and defeated_enemies.size() < 48:
			defeated_enemies.append({"kind":kind, "pos":p, "radius":e["radius"], "reward":false})
		spawn_drop(p, BONUS_COIN, "bonus_coin")
		enemies.remove_at(index)
		if not cleared and bonus_chain.is_empty():
			bonus_chain.append(p)
		return
	if kind=="fragment" and e.has("branch_budget"):
		_hit_fragment(index,int(e["hp"]))
		return
	if capture_visuals and defeated_enemies.size()<48:
		defeated_enemies.append({"kind":kind,"pos":p,"radius":e["radius"],"reward":e["reward"]})
	enemy_kills+=1
	var value:=1+roundi(Catalog.passive(pet_ids,"loot"))
	match kind:
		"lantern":
			spawn_drop(p,1,"star")
		"armored":
			spawn_drop(p,1,"gem20",Vector2(-110,-90))
		"chest":
			spawn_drop(p,1,"gem",Vector2(135,-80))
	spawn_drop(p,value)
	if bool(e["reward"]) and not kind in ["chest","armored","lantern"]:
		var marked := Catalog.marked_drop(rng)
		if practice_boost == "rare_drops" and not marked in ["gem20","gem40"] and rng.randf() < 0.25:
			marked = "gem20"
		spawn_drop(p,1,marked,Vector2(0,-85))
		if character_id=="festival":
			spawn_drop(p,1,"star",Vector2(80,-65))
	var row:=int(e.get("row",0))
	if formation_kills.has(row):
		formation_kills[row]=int(formation_kills[row])+1
		if formation_kills[row]==5:
			formations_cleared+=1
			coins+=2*(2 if character_id=="treasurer" else 1)
			score+=2
	enemies.remove_at(index)
	if kind=="bomb" and not cleared and row>0:
		for j in range(enemies.size()-1,-1,-1):
			if _enemy_targetable(enemies[j]) and int(enemies[j].get("row",-1))==row and enemies[j]["kind"]!="armored":
				_kill_enemy(j,true)

# A target's center must enter the visible playfield before projectiles
# acquire it or deal damage. Spawned rows above the screen are not targets.
static func _visible_target(p: Vector2) -> bool:
	return p.x>=0.0 and p.x<=WIDTH and p.y>=0.0 and p.y<=HEIGHT

# The rendered enemy box is radius * 2.35. Require its top edge to
# enter the canonical arena, plus a small deterministic entrance margin.
static func _enemy_targetable(enemy: Dictionary) -> bool:
	var p: Vector2 = enemy["pos"]
	return _visible_target(p) and p.y >= float(enemy["radius"])*1.175+6.0

func collision_center(item: Dictionary) -> Vector2:
	var position: Vector2 = item["pos"]
	if item.has("max_hp") and item.has("id"):
		position.y += float(lab_tuning.get("enemy_offset_y",0))
	return position

func shot_radius(shot: Dictionary) -> float:
	return float(lab_tuning.get("shot_radius",3))*float(shot.get("size_scale",1.0))

func _shot_expired(shot: Dictionary, p: Vector2) -> bool:
	var margin := COMPANION_OFFSET if continuous_roster else 30.0
	return p.y < -25 or p.x < -margin or p.x > WIDTH + margin or (shot.has("expires") and ticks >= int(shot["expires"]))

func _visible_homing_target(shot: Dictionary, from: Vector2, allow_hits: bool) -> Vector2:
	var existing := int(shot.get("target_id", 0))
	shot.erase("target_id")
	if not allow_hits:
		return Vector2.INF
	var target := Vector2.INF
	var best_id := 0
	var distance := pow(float(shot.get("homing_range", 1000.0)), 2.0)
	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		if not _enemy_targetable(enemy) or p.y >= from.y:
			continue
		var id := int(enemy["id"])
		if id == existing:
			shot["target_id"] = id
			return p
		var square := from.distance_squared_to(p)
		if square < distance:
			target = p
			best_id = id
			distance = square
	if boss_targetable():
		var p: Vector2 = boss["pos"]
		if p.y < from.y and (existing == -boss_count or from.distance_squared_to(p) < distance):
			target = p
			best_id = -boss_count
	if best_id != 0:
		shot["target_id"] = best_id
	return target

func _resolve_shots(allow_hits: bool = true) -> void:
	for i in range(shots.size()-1,-1,-1):
		if boss_recovery>0 and not continuous_roster:
			return
		var s: Dictionary = shots[i]
		var p: Vector2 = s["pos"]
		var v: Vector2 = s.get("vel",Vector2(0,-780))
		var role := str(s.get("role",""))
		if continuous_roster and role == "homing":
			var target := _visible_homing_target(s, p, allow_hits)
			if target.is_finite():
				v = v.move_toward(p.direction_to(target) * float(s.get("homing_speed",780)), 100)
		elif allow_hits and role == "homing":
			var target := Vector2(-999,-999)
			var distance := pow(float(s["homing_range"]),2) if s.has("homing_range") else 999999.0
			for e in enemies:
				var ep: Vector2 = e["pos"]
				if _enemy_targetable(e) and ep.y < p.y and p.distance_squared_to(ep) < distance:
					target = ep
					distance = p.distance_squared_to(ep)
			if boss_targetable() and target.x < 0 and (not s.has("homing_range") or p.distance_squared_to(boss["pos"]) < distance):
				target = boss["pos"]
			if target.x >= 0 and target.y < p.y:
				v = v.move_toward((target-p).normalized()*float(s.get("homing_speed",780)),100)
		var previous:=p
		p += v*DT
		s["pos"] = p
		s["vel"] = v
		if not allow_hits:
			if _shot_expired(s, p):
				shots.remove_at(i)
			continue
		var hit := false
		if role=="power":
			for j in range(meteors.size()-1,-1,-1):
				var m: Dictionary=meteors[j]
				if not _visible_target(m["pos"]):
					continue
				if Geometry2D.get_closest_point_to_segment(m["pos"],previous,p).distance_squared_to(m["pos"])<=pow(float(m["radius"])+16.0,2):
					meteors.remove_at(j)
		for j in range(enemies.size()-1,-1,-1):
			var e: Dictionary = enemies[j]
			var ep := collision_center(e)
			if not _enemy_targetable(e):
				continue
			if Geometry2D.get_closest_point_to_segment(ep,previous,p).distance_squared_to(ep)>pow(float(e["radius"])+shot_radius(s),2):
				continue
			if role == "pierce" and s["hits"].has(e["id"]):
				continue
			if e.get("kind","")=="fragment" and e.has("branch_budget"):
				if role=="pierce":
					s["hits"].append(e["id"])
				_hit_fragment(j,_boss_shot_damage(s))
				hit=role!="pierce"
				break
			e["hp"] = int(e["hp"])-int(s["damage"])
			e["flash"] = 4
			if role=="poison":
				e["poison"]=120
				e["poison_rate"]=maxi(int(e.get("poison_rate",0)),5*int(s["damage"]))
			if role=="chill":
				e["chill"]=120
			if role=="charm":
				e["frozen"]=180
			if e["kind"]=="armored" and int(e["hp"])>0 and ticks>=int(e.get("loot_tick",0)):
				e["loot_tick"]=ticks+20
				spawn_drop(ep,1,"coin",Vector2(0,-65))
			if role == "pierce":
				s["hits"].append(e["id"])
				if character_id == "glacier" and s.get("element","") == "water":
					e["frozen"] = 120
			if int(e["hp"]) <= 0:
				_kill_enemy(j)
			if role == "dog":
				_dog_splash(ep,int(s["damage"]),int(e["id"]))
			hit = role != "pierce"
			break
		if not hit and boss_targetable():
			var bp: Vector2 = boss["pos"]
			if Geometry2D.get_closest_point_to_segment(bp,previous,p).distance_squared_to(bp)<=pow(float(boss["radius"])+shot_radius(s),2):
				_damage_boss(_boss_shot_damage(s))
				hit = true
		if hit or _shot_expired(s, p):
			shots.remove_at(i)

func _dog_splash(origin: Vector2,damage: int,source_id: int) -> void:
	for i in range(enemies.size()-1,-1,-1):
		var target := enemies[i]
		if int(target["id"]) == source_id or target["kind"] == "fragment":
			continue
		if _enemy_targetable(target) and origin.distance_squared_to(target["pos"]) <= pow(float(lab_tuning.get("dog_radius",40)),2):
			target["hp"] = int(target["hp"]) - maxi(1,damage / 2)
			target["flash"] = 4
			if int(target["hp"]) <= 0:
				_kill_enemy(i)
			return

func _poison_tick(e: Dictionary) -> bool:
	if not _enemy_targetable(e) or int(e.get("poison",0))<=0:
		return false
	e["poison"]=int(e["poison"])-1
	var units:=int(e.get("poison_remainder",0))+int(e.get("poison_rate",0))
	var damage:=floori(float(units)/120.0)
	e["poison_remainder"]=units%120
	e["hp"]=int(e["hp"])-damage
	if int(e["poison"])==0:
		e["poison_rate"]=0
		e["poison_remainder"]=0
	return damage>0

func _clear_companion_cone(origin: Vector2) -> void:
	for i in range(hostile.size()-1,-1,-1):
		var p: Vector2=hostile[i]["pos"]
		if p.y<=origin.y and p.y>=origin.y-260 and absf(p.x-origin.x)<=85:
			hostile.remove_at(i)
	for i in range(meteors.size()-1,-1,-1):
		var p: Vector2=meteors[i]["pos"]
		if p.y<=origin.y and p.y>=origin.y-260 and absf(p.x-origin.x)<=85:
			meteors.remove_at(i)

func _boss_shot_damage(s: Dictionary) -> int:
	var damage:=int(s["damage"])
	if str(s.get("role",""))=="boss":
		damage=ceili(float(damage)*1.5)
	if original_roster:
		var element := Elements.multiplier(str(s.get("element","neutral")), str(s.get("secondary","")), str(boss["spec"]["element"]))
		if balanced_roster:
			# Keep fractional damage across hits so a one-damage shot gets the same
			# elemental multiplier as an upgraded one in the long run.
			var total := int(boss.get("damage_fraction",0)) + roundi(damage * element * 1000.0)
			boss["damage_fraction"] = total % 1000
			return total / 1000
		return maxi(1, roundi(damage * element))
	if s.get("element","")==boss["weakness"] or s.get("element","")=="prismatic":
		damage=ceili(float(damage)*1.5)
	return damage

func _take_hit(cause: String = "collision") -> void:
	if (survival_flight and defeated) or invulnerable():
		return
	if active("shield"):
		effects["shield"] = 0
		effects["grace"] = 75
		_clear_field()
		return
	if survival_flight and base_lives > 0:
		base_lives -= 1
		life_loss_tick = ticks
		life_loss_number = BASE_LIVES - base_lives
		if base_lives > 0:
			effects["grace"] = HIT_GRACE
			return
	if spare_life or capy_heart:
		var was_crossbreed := spare_life
		spare_life = false
		capy_heart = false
		if pet_ids.has("capybara") and not capy_shield_used:
			_mark_companion("capybara")
			effects["capy_shield"] = int(lab_tuning.get("capy_duration",240))
		effects["grace"] = 90 if was_crossbreed else 55
		if was_crossbreed:
			_clear_field()
	elif active("capy_shield"):
		capy_shield_used = true
		effects.erase("capy_shield")
		effects["grace"] = 55
	elif practice_boost == "extra_revive" and not boost_revived:
		boost_revived = true
		effects["grace"] = 90
		_clear_field()
	else:
		defeated = true
		defeat_cause=cause

func _resolve_hazards(player: Vector2) -> void:
	if original_roster and not boss.is_empty():
		RosterAttack.collide(self, boss, player)
		if defeated or active("grace"):
			return
	for z in zones:
		if int(z["delay"]) <= 0 and player.distance_to(z["pos"]) <= float(z["radius"])+player_radius():
			_take_hit(str(z.get("kind","hazard")))
			return
	var body_contact := not boss.is_empty() and boss_entry == 0 and not bool(boss.get("split_active", false))
	if original_roster:
		body_contact = boss_targetable() and boss_phase_shift == 0 and not boss.get("special", {}).get("state", "") in ["active","recover"]
	if body_contact:
		var p: Vector2 = boss["pos"]
		if p.distance_squared_to(player) <= pow(float(boss["radius"])+player_radius(),2):
			_take_hit("boss")
			return
	for bucket in [[enemies,"enemy"],[meteors,"meteor"],[hostile,"projectile"]]:
		for e in bucket[0]:
			var p := collision_center(e)
			if original_roster and bucket[1] != "projectile" and not _visible_target(p):
				continue
			if p.distance_squared_to(player) <= pow(float(e["radius"])+player_radius(),2):
				if e.get("kind") == "stun_saliva":
					hostile.erase(e)
					if not active("boss_stun_guard"):
						effects["boss_stun"] = RosterAttack.STUN_TICKS
						effects["boss_stun_guard"] = RosterAttack.STUN_IMMUNITY
					return
				if bucket[1] == "meteor" and not invulnerable():
					meteor_impact_tick = ticks
					meteor_impact_pos = p
					meteors.erase(e)
				_take_hit(str(e.get("kind",bucket[1])))
				return

func _collect_drops(player: Vector2) -> void:
	for i in range(drops.size()-1,-1,-1):
		var p: Vector2 = drops[i]["pos"]
		if p.distance_squared_to(player) <= pow(float(lab_tuning.get("pickup_radius",PLAYER_RADIUS+10.0)),2):
			var kind := str(drops[i].get("kind","coin"))
			if (expanded_flight and not can_collect_power(kind)) or (
				not expanded_flight and kind in ["rush", "speed_rush"] and not rush_available()):
				continue
			pickup_serial+=1
			last_pickup=kind
			last_pickup_pos=p
			if kind in ["coin", "bonus_coin"]:
				var value: int = drops[i]["value"]
				coins += value * (2 if kind == "coin" and character_id == "treasurer" else 1)
				if kind == "coin":
					score += value
					charge = mini(10,charge+1)
				drops.remove_at(i)
			else:
				drops.remove_at(i)
				apply_boost(kind)

func _power_hit(kind: String, origin: Vector2, point: Vector2) -> void:
	if capture_visuals and power_hits.size() < 48:
		power_hits.append({"kind":kind, "from":origin, "point":point})

func _special_strikes(judgment: bool) -> void:
	var kind := "judgment" if judgment else "barrage"
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		if enemy["kind"] in ["fragment", "bonus"] or not _enemy_targetable(enemy):
			continue
		if judgment and enemy.has("spirit_slot"):
			continue
		var point: Vector2 = enemy["pos"]
		_power_hit(kind, Vector2(point.x, 0) if judgment else last_player, point)
		_kill_enemy(i, true)
	if judgment or not boss_targetable():
		return
	var point: Vector2 = boss["pos"]
	var cap := int(boss["max_hp"]) * BARRAGE_CAP / 100
	var remaining := cap - barrage_damage
	if remaining <= 0 or point.y >= last_player.y:
		return
	# Sample the same upward fan drawn at the fixed firing origin.
	for lane in range(9):
		var tip := Vector2(lane * WIDTH / 8.0, 0)
		var nearest := Geometry2D.get_closest_point_to_segment(point, last_player, tip)
		if nearest.distance_to(point) > float(boss["radius"]):
			continue
		var before := boss_damage
		_damage_boss(mini(remaining, maxi(1, ceili(cap / 12.0))))
		barrage_damage += boss_damage - before
		if boss_damage > before:
			_power_hit(kind, last_player, point)
		break

func _step_bonus() -> void:
	var age := BONUS_TICKS - int(effects["ricochet"])
	if age % BONUS_CADENCE == 1:
		for lane in range(BONUS_ROW):
			var shift := 47.0 if (age / BONUS_CADENCE) % 2 == 0 else -47.0
			var x := clampf((lane + 0.5) * WIDTH / BONUS_ROW + shift, 34.0, WIDTH - 34.0)
			spawn_enemy(Vector2(x, 80.0 + lane * 26.0), 1, 145.0, false, "bonus")
	if age % 10 != 0 or bonus_chain.is_empty():
		return
	var origin := bonus_chain.back() as Vector2
	var nearest := -1
	var distance := 185.0 * 185.0
	for i in range(enemies.size()):
		var enemy := enemies[i]
		if enemy["kind"] != "bonus" or not _enemy_targetable(enemy):
			continue
		var candidate := origin.distance_squared_to(enemy["pos"])
		if candidate < distance:
			distance = candidate
			nearest = i
	if nearest < 0:
		bonus_chain.clear()
		return
	var target: Vector2 = enemies[nearest]["pos"]
	_power_hit("ricochet", origin, target)
	_kill_enemy(nearest, true)
	bonus_chain.append(target)
	if bonus_chain.size() >= 4:
		bonus_chain.clear()

func _finish_bonus() -> void:
	bonus_chain.clear()
	for i in range(enemies.size() - 1, -1, -1):
		if enemies[i]["kind"] == "bonus":
			enemies.remove_at(i)
	for i in range(drops.size() - 1, -1, -1):
		if drops[i]["kind"] == "bonus_coin":
			coins += int(drops[i]["value"])
			drops.remove_at(i)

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

# Only called after a durable local continuation receipt. No reward-producing clear.
func resume_after_reward() -> bool:
	if not defeated or ranked or raid_boss>=0 or defeat_cause in ["time","victory"]:
		return false
	defeated=false
	defeat_cause=""
	hostile.clear()
	meteors.clear()
	warnings.clear()
	zones.clear()
	shots.clear()
	blade.clear()
	effects["grace"]=120
	if survival_flight:
		base_lives = BASE_LIVES
		_reset_target_history()
	next_meteor_tick=maxi(next_meteor_tick,ticks+WARNING_TICKS+120)
	last_player=Vector2(240,700)
	return true
