extends SceneTree
const Combat = preload("res://scripts/combat/combat_world.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Art = preload("res://scripts/presentation/prototype_art.gd")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_test")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: "+message)

func _test() -> void:
	var low: Array = [{"wave":1}]
	var high: Array = [{"wave":12}]
	check(Intelligence.relief(low,true)>Intelligence.relief(high,true),"assist adjusts to recent performance")
	check(Intelligence.relief(low,false)==0.0 and Intelligence.relief(high,false)==0.0,"Challenge unaffected")
	var c := Combat.new()
	c.configure("echo",["spark"],{},0,false)
	c.reset(4)
	c.charge = 10
	c.activate_skill()
	check(c.active("echo") and c.charge==0,"echo charge")
	c.configure("rebound",[],{},0,false)
	c.reset(4)
	c.charge=10
	c.activate_skill()
	check(not c.blade.is_empty(),"returning blade starts")
	c.configure("treasurer",[],{},0,false)
	c.reset(4)
	c.spawn_drop(Vector2(240,700),5)
	c.step(Vector2(240,700))
	check(c.coins==10 and c.score==5,"coin specialist does not double score")
	c.configure("fairy",[],{},0,false)
	c.reset(4)
	c.zones.append({"pos":Vector2(240,700),"radius":30.0,"delay":2,"life":60})
	c.step(Vector2(240,700))
	check(not c.defeated,"telegraph not lethal")
	c.step(Vector2(240,700))
	check(c.defeated,"active hazard lethal")
	var legacy := Profile.new()
	legacy.path = "user://above_all_legacy_%s.json" % str(Time.get_ticks_usec())
	var legacy_data := legacy.defaults()
	legacy_data.erase("stacks")
	legacy_data["pets"]["spark"] = 3
	legacy_data["evolution"]["spark"] = 2
	legacy_data["best"]=1700
	legacy_data["coins"]=123
	legacy_data["pet_xp"]["spark"]=200
	var f := FileAccess.open(legacy.path,FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(legacy_data))
		f.close()
	legacy.load_profile()
	check(legacy.data["stacks"]["spark"] == [2,1,0],"legacy companion counts preserved")
	check(int(legacy.data["legacy_best"])==1700 and int(legacy.data["best"])==0 and int(legacy.data["coins"])==123,"legacy score archive preserves wallet")
	check(legacy.guardian_gate_met(Catalog.character("ascendant")),"legacy unlock eligibility preserved")
	check(legacy.data["crew_instances"].size()==4,"legacy copies migrate individually")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy.path))
	var p := Profile.new()
	p.path="user://above_all_advanced_%s.json" % str(Time.get_ticks_usec())
	p.load_profile()
	p.data["crew_instances"].clear()
	for i in range(4):
		p._create_instance("spark",1,Profile.XP_CAPS[0],3)
	p._create_instance("wisp",1,0,5)
	p.data["equipped_instances"]=[p._best_instance("spark"),p._best_instance("wisp")]
	p._rebuild_family_projections()
	check(p.evolve("spark") and p.evolve("spark"),"two matched first-stage pairs")
	for uid in p.data["crew_instances"]:
		if p.data["crew_instances"][uid]["family"]=="spark":
			p._award_instance_xp(str(uid),Profile.XP_CAPS[1])
	check(p.evolve("spark"),"two second-stage copies evolve")
	check(int(p.data["crew_instances"][p._best_instance("spark")]["trait_bonus"])==60,"matching trait bonus survives second evolution")
	check(p.data["stacks"]["spark"]==[0,0,1],"four base copies become one final copy")
	check(p.quest_action(100,"fairy",["spark","wisp"]),"dispatch crew")
	check(not p.select_loadout("fairy",["spark","wisp"],false),"dispatched crew locked")
	check(p.select_loadout("mech",["",""],false),"alternate crew can fly")
	check(p.quest_action(401),"quest claim")
	check(p.select_loadout("fairy",["spark","wisp"],false),"crew released")
	p.data["upgrades"]["fairy"]=41
	p.data["xp"]["fairy"]=1600
	p.data["coins"]=100000
	check(p.practice_damage("fairy")==49 and p.damage_upgrade_cost("fairy")==0 and not p.upgrade_damage("fairy"),"no purchase above effective firepower cap")
	check(p.save_profile() and p.save_profile(),"write valid backup")
	var damaged: Dictionary=p.data.duplicate(true)
	damaged["crew_instances"][p._best_instance("spark")]["stage"]=99
	var corrupt:=FileAccess.open(p.path,FileAccess.WRITE)
	if corrupt!=null:
		corrupt.store_string(JSON.stringify(damaged))
		corrupt.close()
	var recovered:=Profile.new()
	recovered.path=p.path
	recovered.load_profile()
	check(recovered.recovered_backup and recovered.data["stacks"]["spark"]==[0,0,1],"malformed nested crew falls back to valid backup")
	check(Art.texture("fairy",Color.WHITE)!=null,"procedural sprite generation")
	var rng := RandomNumberGenerator.new()
	rng.seed=21
	for i in range(100):
		check(not Catalog.pet(Catalog.hatch_id(rng)).is_empty(),"valid hatch")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path))
	if failures==0:
		print("PASS: advanced mechanics and adaptive progression tests")
	quit(0 if failures==0 else 1)
