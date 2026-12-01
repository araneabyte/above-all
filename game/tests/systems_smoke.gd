extends SceneTree
const Combat = preload("res://scripts/combat/combat_world.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
const Profile = preload("res://scripts/progression/profile.gd")
var failures: int = 0
func _initialize() -> void:
	call_deferred("_test")
func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	check(is_equal_approx(Catalog.passive(["breeze","zephyr"],"duration"),1.5),"duplicate passive diminishing")
	var c := Combat.new()
	c.configure("festival",[],{},0,false)
	c.reset(1)
	for i in range(5):
		c.apply_boost("star")
	check(c.active("rush") and c.festival_stars==0,"festival rush")
	c.configure("fairy",[],{},0,false)
	c.reset(1)
	c.boss_count=2
	c._spawn_boss()
	c.boss["hp"]=1
	c._update_boss(Vector2(240,700))
	c._damage_boss(1000)
	check(not c.boss.is_empty() and c.enemies.size()==2,"split fragments protect boss")
	c._clear_field()
	c._damage_boss(1000)
	check(c.boss.is_empty(),"split cleared")
	var first := Bot.run(42,false,1200)
	var again := Bot.run(42,false,1200)
	check(first["record"]==again["record"],"seeded bot deterministic")
	check(bool(Replay.verify(first["record"])["ok"]),"replay matches simulation")
	var bad: Dictionary=first["record"].duplicate(true)
	bad["result"]["score"]=int(bad["result"]["score"])+1
	check(not bool(Replay.verify(bad)["ok"]),"altered result rejected")
	check(int(first["peak_entities"])<1500,"entity count smoke bound")
	var p := Profile.new()
	p.path="user://above_all_systems_%s.json" % str(Time.get_ticks_usec())
	p.load_profile()
	check(p.set_replay_consent(true),"enable local capture")
	check(p.settle("local1",100,5,0,false,"fairy",["spark"],2,100,first["record"]),"settle and queue")
	check(p.settle("local1",100,5,0,false,"fairy",["spark"],2,100,first["record"]),"duplicate settle")
	check(p.pending_events().size()==1 and int(p.data["coins"])==5,"one provisional receipt")
	check(not p.data["last_replay"].is_empty(),"opt-in local evidence")
	check(p.set_replay_consent(false) and p.data["last_replay"].is_empty(),"opt-out deletes local replay")
	var q:=Profile.new()
	q.path=p.path
	q.load_profile()
	check(q.pending_events().size()==1,"outbox survives restart")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.path))
	var rng:=RandomNumberGenerator.new()
	rng.seed=777
	var counts: Dictionary={"Common":0,"Rare":0,"Epic":0}
	for i in range(5000):
		var pet:=Catalog.pet(Catalog.hatch_id(rng))
		counts[pet["rarity"]]=int(counts[pet["rarity"]])+1
	check(absf(float(counts["Common"])/5000-0.4)<0.04 and absf(float(counts["Rare"])/5000-0.45)<0.04 and absf(float(counts["Epic"])/5000-0.15)<0.04,"rarity distribution smoke")
	print("BOT SAMPLE: ",first["record"]["result"]," peak entities=",first["peak_entities"]," hatch counts=",counts)
	if failures==0:
		print("PASS: replay, economy and offline systems tests")
	quit(0 if failures==0 else 1)
