extends SceneTree
const Combat = preload("res://scripts/combat/combat_world.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
var failures: int=0
func _initialize() -> void:
	call_deferred("_test")
func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	var c:=Combat.new()
	c.configure("fairy",[],{},0,false)
	c.reset(42)
	c.wave=6
	c.ticks=929
	c.spawn_enemy(Vector2(240,700),3,0)
	c.emit_hostile(Vector2(240,700),Vector2.ZERO)
	c.step(Vector2(240,700))
	check(c.boss_alert==Combat.BOSS_ALERT_TICKS-1 and c.boss.is_empty(),"warning before boss")
	check(not c.defeated and c.hostile.is_empty() and c.score==0,"safe retreat without free score")
	for i in range(Combat.BOSS_ALERT_TICKS-1):
		c.step(Vector2(240,700))
	check(c.boss_entry==Combat.BOSS_ENTRY_TICKS and not c.boss.is_empty(),"boss enters from above")
	var start_hp:=int(c.boss["hp"])
	c._damage_boss(99)
	check(int(c.boss["hp"])==start_hp,"entrance protects boss")
	for i in range(Combat.BOSS_ENTRY_TICKS):
		c.step(Vector2(240,700))
	check(c.boss_entry==0 and c.boss_ticks==0 and c.hostile.is_empty(),"entrance completes before attack clock")
	check(is_equal_approx(float(c.boss["pos"].y),Combat.BOSS_ARENA_Y),"boss settles in arena")
	check(Combat.BOSS_SIZE>=Combat.WIDTH*0.78,"boss draw box fills most arena width")
	check(Combat.GUARDIAN_SIZE.x>=100 and Combat.COMPANION_SIZE.x>=55,"readable crew scale")
	check(Combat.companion_position(Vector2(24,700),0).x>=Combat.COMPANION_SIZE.x*0.5,"left companion stays in arena")
	check(Combat.companion_position(Vector2(456,700),1).x<=Combat.WIDTH-Combat.COMPANION_SIZE.x*0.5,"right companion stays in arena")
	check(is_equal_approx(float(c.boss["radius"]),Combat.BOSS_RADIUS),"larger collision core")
	check(Combat.BOSS_ARENA_Y-Combat.BOSS_SIZE*0.5>=146.0,"boss below HP bar")
	check(Combat.BOSS_DRIFT+Combat.BOSS_SIZE*0.5<=Combat.WIDTH*0.5-12.0,"boss stays within edges")
	for i in range(c._boss_opening_ticks()-25):
		c.step(Vector2(240,700))
	check(c.hostile.is_empty(),"no premature boss attack")
	c.step(Vector2(240,700))
	check(bool(c.boss["warning"]),"first attack warning")
	for i in range(24):
		c.step(Vector2(240,700))
	check(not c.hostile.is_empty(),"attack after warning")
	c._damage_boss(99999)
	check(int(c.boss["phase"])==1,"opening volley not erased by lethal damage")
	for i in range(54):
		c._update_boss(Vector2(240,700))
	c.emit_hostile(Vector2(48,555),Vector2.DOWN*170,false,8,"spark")
	c.emit_hostile(Vector2(75,565),Vector2.DOWN*170,false,8,"ice_seed")
	c._zone(Vector2(220,680),35,40,32,"vortex")
	c._damage_boss(99999)
	check(not c.boss.is_empty() and int(c.boss["phase"])==2,"lethal hit cannot skip second phase")
	check(c.hostile.any(func(shot: Dictionary) -> bool: return shot["pos"]==Vector2(48,555)),"compatible shot survives phase change")
	check(not c.hostile.any(func(shot: Dictionary) -> bool: return shot["kind"]=="ice_seed") and c.zones.is_empty(),"pending attacks are cancelled on phase change")
	c.boss_phase_shift=0
	c._damage_boss(99999)
	check(not c.boss.is_empty() and int(c.boss["hp"])==1,"second phase cannot die before opening volley")
	for i in range(c._boss_opening_ticks()+54):
		c._update_boss(Vector2(240,700))
	check(not c.hostile.is_empty(),"second phase fires")
	c._damage_boss(99999)
	check(c.boss.is_empty() and c.boss_recovery==Combat.BOSS_RECOVERY_TICKS and c.bosses_defeated==1,"victory recovery")
	var previous_wave:=c.wave
	for i in range(Combat.BOSS_RECOVERY_TICKS):
		c.step(Vector2(240,700))
	check(c.wave==previous_wave and c.boss_recovery==0,"no wave during recovery")
	c.reset(42)
	check(c.boss_entry==0 and c.boss_alert==0 and c.boss_recovery==0,"reset transitions")
	# Inspect distinct attack families without movement/collision randomness.
	c._spawn_boss()
	c.boss["pos"]=Vector2(240,Combat.BOSS_ARENA_Y)
	var interval:=Combat.Tuning.boss_interval("spread",1,false,0.0)
	for i in range(interval):
		c._update_boss(Vector2(240,700))
	check(c.hostile.size()==5 and str(c.hostile[0]["kind"])=="spark","first fan attack")
	c.hostile.clear()
	for i in range(interval):
		c._update_boss(Vector2(240,700))
	check(c.hostile.size()==2 and str(c.hostile[0]["kind"])=="ember","second aimed attack")
	c.reset(42)
	c.boss_count=3
	c._spawn_boss()
	c._ensure_spirits(Vector2(240,345),0)
	c._ensure_spirits(Vector2(240,345),1)
	check(c.enemies.size()==2 and c.enemies[0]["spirit_role"]!=c.enemies[1]["spirit_role"],"persistent distinct spirits")
	check(Replay.RULESET=="flight-0.9.2","new deterministic ruleset")
	_approach_projectiles()
	_all_boss_sequences()
	if failures==0:
		print("PASS: boss entrance, telegraph and victory pacing tests")
	quit(0 if failures==0 else 1)


func _all_boss_sequences() -> void:
	var player := Vector2(240,700)
	for slot in range(8):
		var world := Combat.new()
		world.configure("fairy",[],{},0,false,0.0,slot)
		world.reset(32+slot)
		world.boss_alert=0
		world._spawn_boss(true)
		world.boss_entry=0
		world.boss["pos"]=Vector2(240,345)
		for phase in [1,2]:
			if phase==2:
				world._damage_boss(100000)
				check(world.boss.get("phase")==2,"boss reaches phase two: "+world.upcoming_boss_name())
				for t in range(Combat.BOSS_PHASE_TICKS):
					world._update_boss(player)
				world.hostile.clear()
				world.zones.clear()
				world.warnings.clear()
			var observed: Dictionary = {}
			for t in range(430):
				world.ticks += 1
				world._move_entities(player)
				world._update_boss(player)
				world._update_zones()
				for shot in world.hostile:
					observed[shot["kind"]]=true
				for zone in world.zones:
					observed[zone["kind"]]=true
				if not world.meteors.is_empty():
					observed["meteor"]=true
			check(int(world.boss["attack_index"])>=3 and not observed.is_empty(),
				"%s phase %d keeps attacking through multiple sequences" % [world.upcoming_boss_name(),phase])
			if slot in [0,3,4,5,6]:
				check(observed.size()>=2,"multiple attack types: "+world.upcoming_boss_name())


func _approach_projectiles() -> void:
	var world := Combat.new()
	var player := Vector2(240,700)
	world.configure("fairy",["spark","wisp"],{},0,false)
	world.reset(42)
	world.fire(Vector2(240,650),1,"homing","light")
	var existing: Dictionary=world.shots[0]
	world.spawn_enemy(Vector2(240,625),1,0,true)
	world._begin_boss_alert()
	check(world.shots.size()==1,"warning retains existing player projectiles")
	world.step(player)
	check(world.shots.has(existing) and existing["pos"].y<650.0,"projectile travels during warning")
	check(world.enemy_kills==0 and world.drops.is_empty(),"retreat cannot grant projectile kills or rewards")
	world.boss_alert=1
	world.step(player)
	check(world.boss_entry>0 and world.shots.has(existing),"warning to entrance retains active shot")
	var hp:=int(world.boss["hp"])
	var crew_shots:=false
	for i in range(world.boss_entry):
		world.step(player)
		for shot in world.shots:
			if not str(shot["element"]).is_empty():
				crew_shots=true
	check(world.boss_entry==0 and int(world.boss["hp"])==hp,"boss immune through entire entrance")
	check(crew_shots and not world.shots.is_empty(),"Guardian and companions keep firing during approach")
	check(not world.shots.has(existing),"old projectile expires naturally")
	world.shots.clear()
	var bp: Vector2=world.boss["pos"]
	world.fire(bp+Vector2(0,13),1)
	world._resolve_shots()
	check(int(world.boss["hp"])<hp,"projectiles damage boss after entrance")
