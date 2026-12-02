extends SceneTree
const Profile = preload("res://scripts/progression/profile.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Verify = preload("res://scripts/intelligence/server_verify.gd")
var failures: int=0
func _initialize() -> void:
	call_deferred("_test")
func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	var c:=Combat.new()
	c.reset(42)
	c._spawn_boss()
	var hp:=int(c.boss["hp"])
	c._damage_boss(5)
	check(c.boss_damage==5,"actual boss damage")
	c._damage_boss(99999)
	check(not c.boss.is_empty() and c.boss_damage<hp,"overkill cannot skip phase")
	c.boss_phase_shift=0
	c._damage_boss(99999)
	check(c.boss_damage==hp,"overkill excluded")
	c.reset(43)
	check(c.boss_damage==0,"damage reset")
	c.configure("fairy",["spark","wisp"],{},0,false,0.0,6)
	c.reset(52)
	check(c.upcoming_boss_name()=="Iron Orbit" and c.boss_alert>0,"server-selected raid opponent")
	var raid:=Replay.new()
	raid.begin(52,c)
	for tick in range(Combat.RAID_TICKS):
		raid.append_frame(Replay.START,false)
		c.step(Replay.START)
		if c.defeated:
			break
	var evidence:=raid.export_run(c)
	check(c.wave==0 and c.boss_damage>0 and c.defeated,"raid plays one timed encounter")
	check(bool(Verify.verify_attempt(evidence["config"],evidence)["ok"]),"trusted worker replays the raid")
	var sample:=Bot.run(42,false,1200)
	var verified:=Replay.verify(sample["record"])
	check(bool(verified["ok"]) and verified["actual"].has("boss_damage"),"server computed damage")
	var p:=Profile.new()
	p.path="user://above_all_raid_%s.json" % str(Time.get_ticks_usec())
	p.load_profile()
	check(p.save_online_attempt("project#alice","attempt1",sample["record"]),"durable replay")
	var q:=Profile.new()
	q.path=p.path
	q.load_profile()
	check(q.online_attempt("project#bob").is_empty(),"scope isolated")
	check(q.online_attempt("project#alice").get("id","")=="attempt1","replay reload")
	check(not q.update_online_attempt("project#alice","other","submitted"),"wrong attempt refused")
	check(q.update_online_attempt("project#alice","attempt1","submitted"),"receipt saved")
	check(q.online_attempt("project#alice")["record"].is_empty(),"submitted replay removed")
	check(q.update_online_attempt("project#alice","attempt1","verified"),"verified state")
	check(q.discard_online_attempt("project#alice"),"discard")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path))
	if failures==0:
		print("PASS: raid damage and durable online attempt tests")
	quit(0 if failures==0 else 1)
