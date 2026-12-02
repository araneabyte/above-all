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
	c._damage_boss(99999)
	check(not c.boss.is_empty() and int(c.boss["phase"])==2,"lethal hit cannot skip second phase")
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
	check(Replay.RULESET=="flight-0.8.4","new deterministic ruleset")
	if failures==0:
		print("PASS: boss entrance, telegraph and victory pacing tests")
	quit(0 if failures==0 else 1)
