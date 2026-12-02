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
	# Reach phase two through damage instead of manufacturing an impossible HP state.
	c.boss["pos"]=Vector2(240,Combat.BOSS_ARENA_Y)
	var initial_hp:=int(c.boss["hp"])
	c._damage_boss(ceili(float(initial_hp)*0.5))
	check(int(c.boss["phase"])==2 and c.boss_phase_shift==Combat.BOSS_PHASE_TICKS and c.enemies.size()==2,"split phase and fragments")
	var protected_hp:=int(c.boss["hp"])
	var protected_damage:=c.boss_damage
	c._damage_boss(1000)
	check(int(c.boss["hp"])==protected_hp and c.boss_damage==protected_damage,"phase transition invulnerable")
	for i in range(Combat.BOSS_PHASE_TICKS):
		c._update_boss(Vector2(240,700))
	check(c.boss_phase_shift==0,"phase transition completes")
	c._clear_field()
	check(c.enemies.size()==2,"ordinary clear preserves fragments")
	c._damage_boss(1000)
	check(not c.boss.is_empty() and int(c.boss["hp"])==protected_hp,"invisible root no longer takes damage")
	for generation in range(1,4):
		check(c.enemies.size()==(1<<generation),"binary split generation "+str(generation))
		var bodies: Array=c.enemies.duplicate()
		for body in bodies:
			# Isolate the current fixture body; new descendants remain live, but
			# aren't accidentally hit while checking this generation's budget.
			var original: Dictionary={}
			for other in c.enemies:
				if int(other["id"])!=int(body["id"]):
					original[other["id"]]=other["pos"]
					other["pos"]=Vector2(-1000,-1000)
			var pos: Vector2=body["pos"]
			c.fire(pos+Vector2(0,13),1000)
			c._resolve_shots()
			for other in c.enemies:
				if original.has(other["id"]):
					other["pos"]=original[other["id"]]
		if generation<3:
			check(not c.boss.is_empty(),"no victory before leaf generation")
	check(c.enemies.is_empty() and c.boss.is_empty() and c.bosses_defeated==1 and c.boss_damage==initial_hp,"recursive split clears with exact aggregate damage")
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
