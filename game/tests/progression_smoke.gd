extends SceneTree
const Profile = preload("res://scripts/progression/profile.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
var failures := 0
func _initialize() -> void:
	call_deferred("_test")
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: "+label)
func _test() -> void:
	var c := Combat.new()
	c.reset(7)
	c.apply_boost("attack")
	check(c.attack_level==2,"attack pickup")
	c.apply_boost("multi")
	check(c.active("multi"),"multi duration")
	c.spawn_meteor(100)
	c.emit_hostile(Vector2.ZERO,Vector2.DOWN)
	c.apply_boost("rush")
	check(c.meteors.is_empty() and c.hostile.is_empty(),"rush clears hazards")
	c.effects["rush"]=1
	c.step(Vector2(240,700))
	check(not c.active("rush"),"rush expiry")
	c.reset(7)
	for i in range(7):
		c._spawn_boss()
		check(not c.boss.is_empty(),"boss spawn")
		c._damage_boss(99999)
		if c.boss.get("pattern","")=="split":
			check(c.boss_phase_shift==Combat.BOSS_PHASE_TICKS and c.enemies.size()==2,"split transition")
			c.boss_phase_shift=0
			for generation in range(3):
				for j in range(c.enemies.size()-1,-1,-1):
					c._hit_fragment(j,99999)
		else:
			c.boss_phase_shift=0
			c._damage_boss(99999)
		check(c.boss.is_empty(),"boss defeated")
	check(c.boss_count==7,"boss rotation")
	c.configure("crossbreed",[],{},0,false)
	c.reset(7)
	c._take_hit()
	check(not c.defeated and not c.spare_life,"second chance")
	c.configure("fairy",[],{},0,false)
	c.reset(7)
	c._take_hit()
	check(c.defeated,"normal defeat")
	var p := Profile.new()
	p.path = "user://above_all_test_%s.json" % str(Time.get_ticks_usec())
	p.load_profile()
	check(not bool(p.data["entry_seen"]),"fresh guest entry not yet seen")
	check(p.set_preference("entry_seen",true),"guest entry saved")
	check(p.set_local_name("  Sky Pilot  "),"local name saved")
	check(not p.set_local_name(" "),"blank local name refused")
	var avatar:=Image.create_empty(128,128,false,Image.FORMAT_RGBA8)
	avatar.fill(Color.CYAN)
	check(p.set_local_avatar(Marshalls.raw_to_base64(avatar.save_png_to_buffer())),"local avatar saved")
	check(p.settle("test",2000,300,1,false,"fairy",["spark","wisp"]),"settlement saved")
	check(p.settle("test",2000,300,1,false,"fairy",["spark","wisp"]),"settlement repeat")
	check(int(p.data["coins"])==300,"no duplicate wallet")
	check(p.unlock_premium(),"premium gate")
	check(int(p.data["coins"])==50,"premium cost")
	check(not p.select_loadout("fairy",["spark","spark"],false),"duplicate slots rejected")
	check(p.hatch(),"earned egg hatch")
	check(p.quest_action(100),"dispatch")
	check(not p.quest_action(200),"early claim rejected")
	check(p.quest_action(401),"claim")
	var q := Profile.new()
	q.path=p.path
	q.load_profile()
	check(bool(q.data["entry_seen"]) and q.data["local_name"]=="Sky Pilot" and not str(q.data["local_avatar"]).is_empty(),"entry and local identity persist")
	check(q.set_local_avatar(""),"local avatar removal saved")
	check(q.data["owned"].has("ascendant") and int(q.data["coins"])==75,"save reload")
	check(q.claim_milestone("first_flight") and not q.claim_milestone("first_flight"),"milestone claim idempotent")
	check(q.set_preference("motion",false),"save creates previous snapshot")
	var broken:=FileAccess.open(p.path,FileAccess.WRITE)
	if broken!=null:
		broken.store_string("{")
		broken.close()
	var recovered:=Profile.new()
	recovered.path=p.path
	recovered.load_profile()
	check(recovered.recovered_backup and int(recovered.data["coins"])==95,"reads previous journal after interrupted save")
	check(not recovered.claim_milestone("first_flight"),"fallback preserves settled milestone")
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path+suffix))
	if failures == 0:
		print("PASS: progression and boss smoke tests")
	quit(0 if failures==0 else 1)
