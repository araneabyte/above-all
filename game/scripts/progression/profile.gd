extends RefCounted

const Market = preload("res://scripts/data/market_catalog.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Receipts = preload("res://scripts/online/sync_receipts.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const BACKUP_FIELDS := ["version","coins","energy","eggs","best","assist_best","legacy_best",
	"legacy_assist_best","prior_collection_best","prior_collection_assist_best","revived_best","revived_assist_best",
	"legacy_revived_best","legacy_revived_assist_best","score_ruleset","xp","owned","pets","settled","equipped",
	"equipped_instances","character","quest","runs","history","records","totals","milestones","upgrades",
	"seen_training","trials","crew_instances","crew_serial","crew_migrated","objectives","market_grants","market_skins","market_resources","boosted_best"]
const SAVE_PATH := "user://above_all_profile_v1.json"
var path: String = SAVE_PATH
var data: Dictionary = {}
var last_error: String = ""
var recovered_backup: bool = false
var last_hatch: String = ""
var last_evolved_stage: int = 0
const XP_CAPS=[214,628,1258] # Scaled original curve; not historical XP units.
const TRAITS=["Dawn","Ember","Tide","Grove","Gale","Dusk","Quartz","Frost","Sun","Moon","Storm","Star"]
const EXPEDITIONS := {
	"patrol":{"name":"Aerie patrol","duration":300,"coins":25,"xp":25,"eggs":0,"energy":0},
	"survey":{"name":"Glacier survey","duration":900,"coins":65,"xp":60,"eggs":1,"energy":0},
	"beacon":{"name":"Ember beacon","duration":2400,"coins":145,"xp":135,"eggs":1,"energy":2},
	"voyage":{"name":"Twilight voyage","duration":7200,"coins":340,"xp":250,"eggs":2,"energy":2},
	"sanctuary":{"name":"Celestial sanctuary","duration":28800,"coins":850,"xp":620,"eggs":3,"energy":4},
	"odyssey":{"name":"Skyward odyssey","duration":86400,"coins":1800,"xp":1250,"eggs":5,"energy":6}
}
const MILESTONES := [
	{"id":"first_flight","title":"First flight","metric":"runs","goal":1,"coins":20,"eggs":0},
	{"id":"clear_skies","title":"Clear three formations","metric":"formations","goal":3,"coins":60,"eggs":1},
	{"id":"crown_keeper","title":"Defeat five bosses","metric":"bosses","goal":5,"coins":140,"eggs":1},
	{"id":"creature_keeper","title":"Hatch five companions","metric":"hatches","goal":5,"coins":100,"eggs":0},
	{"id":"field_research","title":"Complete three expeditions","metric":"expeditions","goal":3,"coins":120,"eggs":1},
	{"id":"sky_warden","title":"Score 500 in a free flight","metric":"best","goal":500,"coins":230,"eggs":2},
	{"id":"air_time","title":"Fly for five minutes total","metric":"flight_ticks","goal":18000,"coins":80,"eggs":0},
	{"id":"guardian_training","title":"Raise a Guardian to level 5","metric":"guardian_level","goal":5,"coins":100,"eggs":0},
	{"id":"first_evolution","title":"Evolve a companion","metric":"evolutions","goal":1,"coins":90,"eggs":1},
	{"id":"companion_roster","title":"Discover ten companion families","metric":"companion_families","goal":10,"coins":120,"eggs":1}
]

const PERIOD_OBJECTIVES := [
	{"id":"daily_gift","period":"daily","title":"Daily reward","metric":"runs","goal":0,"coins":10,"eggs":0},
	{"id":"daily_flights","period":"daily","title":"Complete 3 flights","metric":"runs","goal":3,"coins":25,"eggs":0},
	{"id":"daily_formations","period":"daily","title":"Clear 4 formations","metric":"formations","goal":4,"coins":30,"eggs":0},
	{"id":"weekly_bosses","period":"weekly","title":"Defeat 6 bosses","metric":"bosses","goal":6,"coins":90,"eggs":1},
	{"id":"weekly_expeditions","period":"weekly","title":"Complete 3 expeditions","metric":"expeditions","goal":3,"coins":65,"eggs":1}
]

static func period_objectives() -> Array:
	return PERIOD_OBJECTIVES

func defaults() -> Dictionary:
	return {"version":1,"coins":0,"best":0,"assist_best":0,"xp":{},"pet_xp":{},"owned":["fairy","mech","crossbreed","steampunk"],"pets":{"spark":1,"wisp":1},"evolution":{},"equipped":["spark","wisp"],"character":"fairy","eggs":0,"energy":0,"settled":{},"quest":{},"runs":0,"assist":false,"history":[],"stacks":{},"sfx":true,"music":true,"master_volume":100,"music_volume":100,"sfx_volume":100,"outbox":{},"last_replay":{},"record_replay":false,"online_attempts":{},"records":[],"totals":{},"milestones":{},"upgrades":{},"seen_training":false,"entry_seen":false,"local_name":"Player","local_avatar":"","local_emblem":"fairy","motion":true,"visual_effects":true,"trials":{},"crew_instances":{},"crew_serial":0,"crew_migrated":false,"equipped_instances":["",""],"score_ruleset":"","legacy_best":0,"legacy_assist_best":0,"prior_collection_best":0,"prior_collection_assist_best":0,"revived_best":0,"revived_assist_best":0,"legacy_revived_best":0,"legacy_revived_assist_best":0,"pending_continuation":{},"active_flight":{},"ricochet_progress":0,"aime_metrics":false,"aime_experiments":false,"aime_install_id":"","backup_scope":"","backup_revision":0,"reminders":true,"notice_keys":[],"objectives":{},"pending_backup":{},"reminder_categories":{},
		"market_wallets":{},"market_grants":{},"market_applied":{},"market_after":{},"market_pending":{},
		"market_device":"","market_skins":{},"market_resources":{},"companion_skin":"","armed_boost":"","boosted_best":0}

func _read_snapshot(location: String) -> Dictionary:
	if not FileAccess.file_exists(location):
		return {}
	var json:=JSON.new()
	if json.parse(FileAccess.get_file_as_string(location))!=OK:
		return {}
	var parsed: Variant=json.data
	if parsed is Dictionary and _valid_snapshot(parsed):
		return parsed
	return {}

func load_profile() -> void:
	data=defaults()
	last_error=""
	recovered_backup=false
	var parsed:=_read_snapshot(path)
	if parsed.is_empty():
		parsed=_read_snapshot(path+".bak")
		recovered_backup=not parsed.is_empty()
	if parsed.is_empty() and not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		parsed=_read_snapshot(path+".tmp")
		recovered_backup=not parsed.is_empty()
	if parsed.is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")):
		last_error="Flight journal unreadable. Both copies have been preserved."
	for key in data:
		if parsed.has(key) and typeof(parsed[key])==typeof(data[key]):
			data[key]=parsed[key]
		elif data[key] is int and parsed.get(key) is float:
			data[key]=maxi(0,int(parsed[key]))
	# Existing journals predate the welcome screen; do not interrupt returning players.
	if not parsed.is_empty() and not parsed.has("entry_seen"):
		data["entry_seen"]=true
	_ensure_stacks()
	_ensure_instances()
	_ensure_score_version()

func _write_snapshot(location: String,contents: String) -> bool:
	var f:=FileAccess.open(location,FileAccess.WRITE)
	if f==null:
		return false
	f.store_string(contents)
	f.flush()
	var result:=f.get_error()
	f.close()
	return result==OK

func _replace(from_path: String,to_path: String) -> bool:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(from_path),ProjectSettings.globalize_path(to_path))==OK

func save_profile() -> bool:
	if not last_error.is_empty():
		return false
	var temp:=path+".tmp"
	if not _write_snapshot(temp,JSON.stringify(data)) or _read_snapshot(temp).is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		return false
	var prior_path:=path+".bak" if recovered_backup else path
	var prior:=_read_snapshot(prior_path)
	if not prior.is_empty():
		if not bool(data["record_replay"]):
			prior["record_replay"]=false
			prior["last_replay"]={}
		if str(data["local_avatar"]).is_empty():
			prior["local_avatar"]=""
		var backup_temp:=path+".bak.tmp"
		if not _write_snapshot(backup_temp,JSON.stringify(prior)) or not _replace(backup_temp,path+".bak"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
			return false
	if not _replace(temp,path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		return false
	recovered_backup=false
	return true

func commit(previous: Dictionary) -> bool:
	if save_profile():
		return true
	data = previous
	return false

func checkpoint_flight(id: String, coins: int, score: int, wave: int, ticks: int, guardian: String, assisted: bool, bonus_spent: bool, ruleset: String = Replay.EXPANDED_RULESET, bosses: int = 0) -> bool:
	var active: Dictionary = data["active_flight"]
	if id.is_empty() or coins < 0 or data["settled"].has(id) or (not active.is_empty() and active["id"] != id):
		return false
	var previous := data.duplicate(true)
	if bonus_spent and not bool(active.get("bonus_spent", false)):
		if int(data["ricochet_progress"]) < 3:
			return false
		data["ricochet_progress"] = 0
	data["active_flight"] = {"id":id, "coins":coins, "score":score, "wave":wave, "ticks":ticks,
		"character":guardian, "assist":assisted, "bonus_spent":bonus_spent, "ruleset":ruleset, "bosses":bosses}
	return commit(previous)

func terminate_flight() -> bool:
	var active: Dictionary = data["active_flight"]
	if active.is_empty():
		return true
	var previous := data.duplicate(true)
	var id: String = active["id"]
	if not data["settled"].has(id):
		data["coins"] += int(active["coins"])
		data["settled"][id] = true
		var record := active.duplicate()
		record["ruleset"] = active.get("ruleset", Replay.EXPANDED_RULESET)
		record["outcome"] = "terminated"
		var records: Array = data["records"]
		records.push_front(record)
		var count := 0
		for i in range(records.size()):
			if records[i].get("outcome") == "terminated":
				count += 1
				if count > 8:
					records.remove_at(i)
					break
	if data["pending_continuation"].get("id") == id:
		data["pending_continuation"] = {}
	data["active_flight"] = {}
	return commit(previous)

func settle(id: String, score: int, coins: int, energy: int, assisted: bool, character_id: String, pets: Array, wave: int = 0, ticks: int = 0, evidence: Dictionary = {}, stats: Dictionary = {}) -> bool:
	if id.is_empty() or score<0 or coins<0 or energy<0:
		return false
	if data["settled"].has(id):
		if data["pending_continuation"].get("id","")==id:
			var before:=data.duplicate(true)
			data["pending_continuation"]={}
			return commit(before)
		return true
	var previous := data.duplicate(true)
	data["settled"][id] = true
	# A local receipt is provisional. Never treat it as a server credit.
	var revived:=int(stats.get("revives",0))>0
	var tracked: bool = data["active_flight"].get("id") == id
	var completed := not revived and str(stats.get("cause", "")) not in ["time", "victory", ""]
	if tracked:
		data["active_flight"] = {}
		if completed:
			data["ricochet_progress"] = mini(3, int(data["ricochet_progress"]) + 1)
	var source_ruleset:=str(stats.get("recovered_ruleset",Replay.RULESET))
	var boost := str(stats.get("practice_boost",""))
	var current:=source_ruleset == Replay.RULESET or source_ruleset in Replay.LOCAL_ROSTER_RULESETS
	if boost.is_empty() and not revived and current and source_ruleset not in [Replay.EXPANDED_RULESET, Replay.SURVIVAL_RULESET]:
		data["outbox"][id]={"id":id,"kind":"run_summary","ruleset":source_ruleset,"score":score,"coins":coins,"energy":energy,"assist":assisted,"character":character_id,"pets":pets.duplicate(),"wave":wave,"ticks":ticks,"status":"pending"}
	if boost.is_empty() and not revived and current and bool(data["record_replay"]) and not evidence.is_empty():
		data["last_replay"]=evidence.duplicate(true)
	data["coins"] = int(data["coins"]) + maxi(0, coins)
	data["energy"] = int(data["energy"]) + maxi(0, energy)
	var best_key:="revived_assist_best" if revived and assisted else ("revived_best" if revived else ("assist_best" if assisted else "best"))
	if not current:
		best_key=("legacy_revived_assist_best" if assisted else "legacy_revived_best") if revived else ("prior_collection_assist_best" if assisted else "prior_collection_best")
	if not boost.is_empty():
		best_key = "boosted_best"
	data[best_key] = maxi(int(data[best_key]), score)
	if not tracked or completed:
		data["runs"] = int(data["runs"]) + 1
	if boost.is_empty() and not revived and current:
		data["history"]=Intelligence.summarize(data["history"],wave,score,ticks,assisted,stats)
	var records: Array=data["records"]
	records.append({"score":score,"coins":coins,"wave":wave,"ticks":ticks,"character":character_id,"assist":assisted,"ruleset":source_ruleset,"revived":revived,"boost":boost,"bosses":int(stats.get("bosses",0)),"outcome":"revived" if revived else ("completed" if not tracked or completed else "ended")})
	records.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return int(a["score"])>int(b["score"]))
	var retained: Array=[]
	var groups: Dictionary={}
	for record in records:
		var group:=str(record.get("outcome","completed"))+":"+str(record.get("ruleset","legacy"))+":"+str(bool(record["assist"]))+":"+str(bool(record.get("revived",false)))+":"+str(not str(record.get("boost","")).is_empty())
		if int(groups.get(group,0))<8:
			groups[group]=int(groups.get(group,0))+1
			retained.append(record)
	data["records"]=retained
	_add_total("bosses",int(stats.get("bosses",0)))
	_add_total("formations",int(stats.get("formations",0)))
	_add_total("kills",int(stats.get("kills",0)))
	_add_total("flight_ticks",ticks)
	_record_objectives(int(stats.get("now", Time.get_unix_time_from_system())),
		{"runs":int(not tracked or completed),"formations":int(stats.get("formations",0)),"bosses":int(stats.get("bosses",0))})
	var xp_factor := 2 if boost == "double_xp" else 1
	data["xp"][character_id] = int(data["xp"].get(character_id,0)) + maxi(1, score / 10)*xp_factor
	var earned_xp: int = (maxi(0,int(stats.get("kills",0)))+50*maxi(0,int(stats.get("bosses",0))))*xp_factor
	var selected: Array=stats.get("instances",data["equipped_instances"])
	for uid in selected:
		var unit: Dictionary=data["crew_instances"].get(str(uid),{})
		if not unit.is_empty() and pets.has(unit["family"]):
			_award_instance_xp(str(uid),earned_xp*(2 if character_id=="mentor" else 1))
	if score >= 60:
		data["eggs"] = int(data["eggs"]) + 1
	if data["pending_continuation"].get("id","")==id:
		data["pending_continuation"]={}
	return commit(previous)

func select_loadout(character_id: String,pet_ids: Array,assisted: bool) -> bool:
	if not data["owned"].has(character_id) or pet_ids.size()!=2 or is_dispatched(character_id):
		return false
	var units:=_resolve_crew(pet_ids)
	if units.size()!=2:
		return false
	var families:=_families(units)
	var previous:=data.duplicate(true)
	data["character"]=character_id
	data["equipped"]=families
	data["equipped_instances"]=units
	data["assist"]=assisted
	return commit(previous)

func unlock_premium(id: String = "ascendant") -> bool:
	var item := Catalog.character(id)
	if item["id"] != id or int(item["price"]) <= 0 or data["owned"].has(id) or not guardian_gate_met(item) or int(data["coins"]) < int(item["price"]):
		return false
	var previous := data.duplicate(true)
	data["coins"] = int(data["coins"]) - int(item["price"])
	data["owned"].append(id)
	return commit(previous)

func hatch(roll: RandomNumberGenerator = null) -> bool:
	if int(data["eggs"]) < 1:
		return false
	last_hatch=""
	var previous := data.duplicate(true)
	data["eggs"] = int(data["eggs"]) - 1
	if roll == null:
		roll = RandomNumberGenerator.new()
		roll.randomize()
	var id := Catalog.hatch_id(roll)
	_create_instance(id,1,0,roll.randi_range(0,TRAITS.size()-1))
	_rebuild_family_projections()
	_add_total("hatches")
	if not commit(previous):
		return false
	last_hatch=id
	return true

func _ensure_stacks() -> void:
	# Migrate the old per-family stage into one highest-stage copy, plus base copies.
	for id in data["pets"]:
		if not data["stacks"].has(id):
			var count := maxi(0,int(data["pets"][id]))
			var stage := clampi(int(data["evolution"].get(id,1)),1,3)
			var counts: Array = [count,0,0]
			if count > 0 and stage > 1:
				counts[0] = count-1
				counts[stage-1] = 1
			data["stacks"][id] = counts
		_refresh_family(str(id))

func _refresh_family(id: String) -> void:
	var counts: Array = data["stacks"].get(id,[0,0,0])
	data["pets"][id] = int(counts[0])+int(counts[1])+int(counts[2])
	data["evolution"][id] = 3 if int(counts[2])>0 else (2 if int(counts[1])>0 else 1)

func evolve(id: String,uid: String = "") -> bool:
	var pair:=evolution_pair(id,uid)
	if pair.size()!=2:
		return false
	var previous:=data.duplicate(true)
	var primary: Dictionary=data["crew_instances"][pair[0]]
	var partner: Dictionary=data["crew_instances"][pair[1]]
	var next := evolved_companion(primary,partner)
	data["crew_instances"][pair[0]] = next
	data["crew_instances"].erase(pair[1])
	for i in range(2):
		if data["equipped_instances"][i]==pair[1]:
			data["equipped_instances"][i] = "" if data["equipped_instances"].has(pair[0]) else pair[0]
	_rebuild_family_projections()
	_add_total("evolutions")
	if not commit(previous):
		return false
	last_evolved_stage=int(next["stage"])
	return true

func evolved_companion(primary: Dictionary,partner: Dictionary) -> Dictionary:
	var next := primary.duplicate()
	var stage := int(next["stage"])
	var matched := int(next["trait"]) == int(partner["trait"])
	next["trait_bonus"] = 25 if stage == 1 and matched else (60 if stage == 2 and matched and int(next.get("trait_bonus",0)) == 25 else 0)
	next["stage"] = stage + 1
	next["xp"] = XP_CAPS[stage-1]
	return next

func flight_guardian() -> String:
	var id := str(data["character"])
	if not is_dispatched(id):
		return id
	for item in data["owned"]:
		if not is_dispatched(str(item)):
			return str(item)
	return "fairy"

func flight_instances() -> Array:
	var units: Array = data["equipped_instances"].duplicate()
	for slot in range(units.size()):
		if _instance_dispatched(str(units[slot])):
			units[slot] = ""
	return units

func flight_families() -> Array:
	return _families(flight_instances())

func is_dispatched(id: String) -> bool:
	return not id.is_empty() and (data["quest"].get("character","") == id or data["quest"].get("pets",[]).has(id))

func quest_action(now: int,character_id: String="",pets: Array=[],route: String="patrol") -> bool:
	var previous:=data.duplicate(true)
	if data["quest"].is_empty():
		if character_id.is_empty():
			character_id=str(data["character"])
			pets=data["equipped_instances"].duplicate()
		if not EXPEDITIONS.has(route) or not data["owned"].has(character_id) or pets.size()>2:
			return false
		var units:=_resolve_crew(pets)
		if units.size()!=pets.size():
			return false
		var families:=_families(units)
		var spec: Dictionary=EXPEDITIONS[route].duplicate(true)
		var rate:=1.0+(1.0 if character_id=="scout" else 0.0)+0.25*Catalog.passive(families,"quest")
		var duration:=ceili(float(spec["duration"])/rate)
		data["quest"]={"route":route,"due":now+duration,"character":character_id,"pets":families,"instances":units,"reward":spec}
	elif now>=int(data["quest"]["due"]):
		var quest: Dictionary=data["quest"]
		var spec: Dictionary=quest.get("reward",EXPEDITIONS.get(str(quest.get("route","patrol")),EXPEDITIONS["patrol"]))
		var id:=str(quest.get("character","fairy"))
		data["xp"][id]=int(data["xp"].get(id,0))+int(spec["xp"])
		for uid in quest.get("instances",[]):
			_award_instance_xp(str(uid),roundi(0.6*float(spec["xp"]))*(2 if id=="mentor" else 1))
		data["quest"]={}
		for resource in ["coins","eggs","energy"]:
			data[resource]=int(data[resource])+int(spec[resource])
		_add_total("expeditions")
		_record_objectives(now,{"expeditions":1})
	else:
		return false
	return commit(previous)

func record_trial(slot: int,damage: int,won: bool) -> bool:
	if slot<0 or slot>=Catalog.BOSSES.size():
		return false
	var id:=str(Catalog.BOSSES[slot]["pattern"])
	var current: Dictionary=data["trials"].get(id,{})
	var improved:=maxi(damage,int(current.get("damage",0)))
	var cleared:=won or bool(current.get("cleared",false))
	if current=={"damage":improved,"cleared":cleared}:
		return true
	var previous:=data.duplicate(true)
	data["trials"][id]={"damage":improved,"cleared":cleared}
	return commit(previous)

func _add_total(id: String,amount: int=1) -> void:
	data["totals"][id]=int(data["totals"].get(id,0))+maxi(0,amount)

func milestone_value(metric: String) -> int:
	if metric=="companion_families":
		return data["pets"].size()
	if metric=="guardian_level":
		var highest := 1
		for id in data["owned"]:
			highest = maxi(highest,1+practice_damage(id))
		return highest
	if metric=="best":
		return maxi(maxi(int(data["best"]),int(data["prior_collection_best"])),floori(float(data["legacy_best"])/10.0))
	return int(data.get(metric,0)) if metric=="runs" else int(data["totals"].get(metric,0))

func claim_milestone(id: String) -> bool:
	if data["milestones"].has(id):
		return false
	for spec in MILESTONES:
		if spec["id"]==id and milestone_value(str(spec["metric"]))>=int(spec["goal"]):
			var previous:=data.duplicate(true)
			data["milestones"][id]=true
			data["coins"]=int(data["coins"])+int(spec["coins"])
			data["eggs"]=int(data["eggs"])+int(spec["eggs"])
			return commit(previous)
	return false

static func objective_period(kind: String, now: int) -> int:
	var day := floori(float(now)/86400.0)
	return (day+3)/7 if kind=="weekly" else day

func _objective_bucket(kind: String, now: int, write: bool) -> Dictionary:
	var number := objective_period(kind,now)
	var journal: Dictionary = data["objectives"]
	var bucket: Dictionary = journal.get(kind,{})
	var previous := int(bucket.get("period",-1))
	if previous>number:
		return {}
	if previous<number:
		if write and previous>=0:
			var history: Array = journal.get("history",[])
			history.append({"kind":kind,"period":previous,"claimed":bucket["claimed"].keys()})
			if history.size()>32:
				history.pop_front()
			journal["history"] = history
		bucket = {"period":number,"counts":{},"claimed":{}}
		if write:
			journal[kind] = bucket
	return bucket

func _record_objectives(now: int, changes: Dictionary) -> void:
	for kind in ["daily","weekly"]:
		var bucket := _objective_bucket(kind,now,true)
		if bucket.is_empty():
			continue
		for metric in changes:
			bucket["counts"][metric] = mini(1000000,int(bucket["counts"].get(metric,0))+maxi(0,int(changes[metric])))

func objective_status(spec: Dictionary, now: int) -> Dictionary:
	var bucket := _objective_bucket(spec["period"],now,false)
	var count := int(bucket.get("counts",{}).get(spec["metric"],0))
	var claimed: bool = bucket.get("claimed",{}).has(spec["id"])
	return {"progress":count,"claimed":claimed,"ready":not bucket.is_empty() and not claimed and count>=int(spec["goal"])}

func claim_objective(id: String, now: int) -> bool:
	for spec in PERIOD_OBJECTIVES:
		if spec["id"] != id or not objective_status(spec,now)["ready"]:
			continue
		var before := data.duplicate(true)
		var bucket := _objective_bucket(spec["period"],now,true)
		bucket["claimed"][id] = true
		data["coins"] = int(data["coins"]) + int(spec["coins"])
		data["eggs"] = int(data["eggs"]) + int(spec["eggs"])
		return commit(before)
	return false

func damage_upgrade_cost(id: String) -> int:
	var level:=int(data["upgrades"].get(id,0))
	return (level+1)*70 if practice_damage(id)<49 else 0

func upgrade_damage(id: String) -> bool:
	var cost:=damage_upgrade_cost(id)
	var level:=int(data["upgrades"].get(id,0))
	if not data["owned"].has(id) or is_dispatched(id) or cost==0 or int(data["coins"])<cost or int(data["xp"].get(id,0))<(level+1)*100:
		return false
	var previous:=data.duplicate(true)
	data["coins"]=int(data["coins"])-cost
	data["upgrades"][id]=level+1
	return commit(previous)

func practice_damage(id: String) -> int:
	return mini(49,mini(8,floori(float(data["xp"].get(id,0))/200.0))+int(data["upgrades"].get(id,0)))

func remove_online_account_data(scope: String) -> bool:
	if scope.is_empty():
		return false
	var previous:=data.duplicate(true)
	data["online_attempts"].erase(scope)
	if data["pending_backup"].get("scope","")==scope:
		data["pending_backup"] = {}
	for id in data["outbox"].keys():
		if data["outbox"][id].get("scope","")==scope:
			data["outbox"].erase(id)
	return commit(previous)

func set_preference(key: String,value: bool) -> bool:
	if not key in ["motion","visual_effects","seen_training","entry_seen","assist","reminders"]:
		return false
	var previous:=data.duplicate(true)
	data[key]=value
	return commit(previous)

func set_local_name(value: String) -> bool:
	var cleaned:=value.strip_edges()
	if cleaned.is_empty() or cleaned.length()>24 or cleaned.contains("\n") or cleaned.contains("\r"):
		return false
	var previous:=data.duplicate(true)
	data["local_name"]=cleaned
	return commit(previous)

func set_local_emblem(id: String) -> bool:
	if not id in ["fairy","mech","crossbreed","steampunk"]:
		return false
	var previous:=data.duplicate(true)
	data["local_emblem"]=id
	return commit(previous)

func set_volumes(master: int, music: int, sfx: int) -> bool:
	var previous:=data.duplicate(true)
	data["master_volume"]=clampi(master,0,100)
	data["music_volume"]=clampi(music,0,100)
	data["sfx_volume"]=clampi(sfx,0,100)
	return commit(previous)

func set_local_avatar(value: String) -> bool:
	if not _valid_avatar(value):
		return false
	var previous:=data.duplicate(true)
	data["local_avatar"]=value
	return commit(previous)

func _valid_avatar(value: String) -> bool:
	if value.is_empty():
		return true
	if value.length()>100000:
		return false
	var bytes := Marshalls.base64_to_raw(value)
	if bytes.size()<33:
		return false
	if bytes.slice(0,24).hex_encode()!="89504e470d0a1a0a0000000d494844520000008000000080":
		return false
	var decoded := Image.new()
	return decoded.load_png_from_buffer(bytes)==OK and decoded.get_size()==Vector2i(128,128)

func profile_for_sync() -> Dictionary:
	return {"display_name":data["local_name"],"emblem":data["local_emblem"],"avatar_png":data["local_avatar"]}

func apply_online_profile(payload: Dictionary) -> bool:
	var name := str(payload.get("display_name","")).strip_edges()
	var emblem := str(payload.get("emblem",""))
	var avatar := str(payload.get("avatar_png",""))
	if name.is_empty() or name.length()>24 or name.contains("\n") or name.contains("\r"):
		return false
	if not emblem in ["fairy","mech","crossbreed","steampunk"] or not _valid_avatar(avatar):
		return false
	var previous := data.duplicate(true)
	data["local_name"] = name
	data["local_emblem"] = emblem
	data["local_avatar"] = avatar
	return commit(previous)

func backup_payload() -> Dictionary:
	var journal: Dictionary = {}
	for key in BACKUP_FIELDS:
		journal[key] = data[key]
	return journal.duplicate(true)

func backup_revision_for(scope: String) -> int:
	return int(data["backup_revision"]) if data["backup_scope"]==scope else 0

func prepare_backup(scope: String, replace_revision: int = -1) -> Dictionary:
	if scope.is_empty() or (not str(data["backup_scope"]).is_empty() and data["backup_scope"]!=scope):
		return {}
	var pending: Dictionary = data["pending_backup"]
	if not pending.is_empty() and pending.get("scope")!=scope:
		return {}
	if not pending.is_empty() and replace_revision<0:
		return pending["request"].duplicate(true)
	var request := {"expected_revision":backup_revision_for(scope) if replace_revision<0 else replace_revision,
		"journal":backup_payload()}
	if JSON.stringify(request["journal"]).to_utf8_buffer().size()>565000:
		return {}
	var before := data.duplicate(true)
	data["pending_backup"] = {"scope":scope,"request":request}
	return request.duplicate(true) if commit(before) else {}

func reminder_enabled(kind: String) -> bool:
	return bool(data["reminders"]) and bool(data["reminder_categories"].get(kind,true))

func set_reminder_category(kind: String, enabled: bool) -> bool:
	if not kind in ["expeditions","rewards","raids","events","announcements"]:
		return false
	var before := data.duplicate(true)
	data["reminder_categories"][kind]=enabled
	return commit(before)

func record_backup(scope: String,revision: int) -> bool:
	if scope.is_empty() or revision<1 or (not str(data["backup_scope"]).is_empty() and data["backup_scope"]!=scope):
		return false
	var previous := data.duplicate(true)
	data["backup_scope"] = scope
	data["backup_revision"] = maxi(int(data["backup_revision"]),revision)
	data["pending_backup"] = {}
	return commit(previous)

func restore_backup(scope: String, backup: Dictionary) -> bool:
	var journal: Variant = backup.get("journal")
	var revision: Variant = backup.get("revision")
	if scope.is_empty() or not data["active_flight"].is_empty() or not data["pending_continuation"].is_empty() or not _whole_number(revision,1,1000000000):
		return false
	if not str(data["backup_scope"]).is_empty() and data["backup_scope"]!=scope:
		return false
	if not journal is Dictionary or not _valid_snapshot(journal) or not journal.get("crew_migrated",false):
		return false
	var empty := defaults()
	var restored: Dictionary = {}
	for key in BACKUP_FIELDS:
		var value: Variant = journal.get(key)
		if key in ["objectives","market_grants","market_skins","market_resources","boosted_best"] and value == null:
			continue
		if key=="settled":
			if not value is Dictionary:
				return false
			restored[key] = value.duplicate()
			restored[key].merge(data["settled"])
		elif typeof(value)==typeof(empty[key]):
			restored[key] = value
		elif empty[key] is int and _whole_number(value,0,9007199254740991):
			restored[key] = int(value)
		else:
			return false
	for id in restored["owned"]:
		if not id is String or Catalog.character(id)["id"]!=id:
			return false
	if not restored["owned"].has(restored["character"]):
		return false
	var quest: Dictionary = restored["quest"]
	if not quest.is_empty() and (not EXPEDITIONS.has(quest.get("route")) or not _whole_number(quest.get("due"),0,9007199254740991)
		or not quest.get("instances") is Array or not quest.get("pets") is Array or not quest.get("reward") is Dictionary):
		return false
	var previous := data.duplicate(true)
	data.merge(restored,true)
	data["market_grants"] = restored.get("market_grants", {}).duplicate(true)
	for receipt in previous["market_grants"]:
		if not data["market_grants"].has(receipt):
			var reward: Dictionary = previous["market_grants"][receipt]
			_grant_market_reward(reward, restored.has("market_resources"))
			data["market_grants"][receipt] = reward
	data["backup_scope"] = scope
	data["backup_revision"] = int(revision)
	data["pending_backup"] = {}
	_rebuild_family_projections()
	_ensure_score_version()
	# Keep a manual restore point even after the automatic previous copy rotates.
	if not _write_snapshot(path+".before_cloud_restore",JSON.stringify(previous)):
		data = previous
		return false
	return commit(previous)

func market_request(scope: String, action: String, offer: String) -> Dictionary:
	if scope.is_empty():
		return {}
	var stored: Dictionary = data["market_pending"].get(scope, {})
	if not stored.is_empty():
		return stored
	var before := data.duplicate(true)
	if str(data["market_device"]).is_empty():
		data["market_device"] = Crypto.new().generate_random_bytes(16).hex_encode()
	var request := {"action":action,"offer":offer,"request":Crypto.new().generate_random_bytes(16).hex_encode(),
		"device":data["market_device"]}
	data["market_pending"][scope] = request
	return request if commit(before) else {}

func apply_market(scope: String, body: Dictionary, from_feed: bool, finish_request: bool) -> bool:
	if scope.is_empty():
		return false
	var before := data.duplicate(true)
	var wallet: Variant = body.get("wallet")
	if wallet is Dictionary and not str(wallet.get("account","")).is_empty() and wallet.get("items") is Dictionary:
		for key in ["coins","gems","raid_tokens","revision"]:
			if not _whole_number(wallet.get(key),0,9007199254740991):
				return false
		var old: Dictionary = data["market_wallets"].get(scope,{})
		if old.get("account",wallet["account"]) != wallet["account"]:
			data = before
			return false
		if int(old.get("revision",-1)) <= int(wallet["revision"]):
			data["market_wallets"][scope] = wallet.duplicate(true)
	var receipts: Array = body.get("receipts", []) if from_feed else []
	if body.get("receipt") is Dictionary:
		receipts = [body["receipt"]]
	for receipt in receipts:
		if not receipt is Dictionary or not receipt.get("details") is Dictionary or not _whole_number(receipt.get("seq"),1,9007199254740991):
			data = before
			return false
		var id := str(receipt.get("receipt",""))
		if id.length()!=36:
			data = before
			return false
		var details: Dictionary = receipt["details"]
		if not _market_bundle_valid(details.get("reward",{})):
			data = before
			return false
		var bundle: Dictionary = details.get("reward",{})
		if not data["market_grants"].has(id) and not bundle.is_empty():
			_grant_market_reward(bundle)
			data["market_grants"][id] = bundle.duplicate(true)
		if not data["market_applied"].has(id):
			var armed := str(details.get("activate",""))
			if not armed.is_empty() and Market.SEPARATE_SCORES.has(armed) and details.get("device") == data["market_device"]:
				if not str(data["armed_boost"]).is_empty():
					data = before
					return false
				data["armed_boost"] = armed
			data["market_applied"][id] = true
		if from_feed:
			data["market_after"][scope] = maxi(int(data["market_after"].get(scope,0)),int(receipt["seq"]))
	if finish_request:
		data["market_pending"].erase(scope)
	return commit(before) if before != data else true

func _market_bundle_valid(bundle: Variant) -> bool:
	if not bundle is Dictionary:
		return false
	for key in bundle:
		if not key is String or not _whole_number(bundle[key],1,999999):
			return false
	return true

func _grant_market_reward(bundle: Dictionary, include_cosmetics: bool = true) -> void:
	for key in bundle:
		var count := int(bundle[key])
		if count <= 0:
			continue
		if key == "coins":
			data["coins"] = int(data["coins"]) + count
		elif key == "fruit":
			data["eggs"] = int(data["eggs"]) + count
		elif str(key).begins_with("pet_"):
			var id := str(key).trim_prefix("pet_")
			if not Catalog.pet(id).is_empty():
				for i in range(mini(count, 10)):
					_create_instance(id, 1, 0, i % TRAITS.size())
		elif str(key).begins_with("skin_") and include_cosmetics:
			data["market_skins"][key] = true
		elif key in ["guardian_shard","companion_shard","xp_orb","evolution_stone"] and include_cosmetics:
			data["market_resources"][key] = int(data["market_resources"].get(key,0)) + count
	_rebuild_family_projections()

func equip_market_skin(id: String) -> bool:
	if not id.is_empty() and not data["market_skins"].has(id):
		return false
	var before := data.duplicate(true)
	data["companion_skin"] = id
	return commit(before)

func consume_armed_boost() -> String:
	var boost := str(data["armed_boost"])
	if boost.is_empty():
		return ""
	var before := data.duplicate(true)
	data["armed_boost"] = ""
	return boost if commit(before) else ""

func acknowledge_notice(key: String) -> bool:
	if data["notice_keys"].has(key):
		return false
	var previous := data.duplicate(true)
	data["notice_keys"].append(key)
	if data["notice_keys"].size()>48:
		data["notice_keys"].pop_front()
	return commit(previous)

func set_audio(sfx: bool, music: bool) -> bool:
	var previous := data.duplicate(true)
	data["sfx"] = sfx
	data["music"] = music
	return commit(previous)

func set_replay_consent(enabled: bool) -> bool:
	var previous := data.duplicate(true)
	data["record_replay"]=enabled
	if not enabled:
		data["last_replay"]={}
	return commit(previous)

func pending_events() -> Array:
	return data["outbox"].values().duplicate(true)

# Bind practice events to the chosen account before sending; never silently
# upload an event previously associated with a different account/project.
func prepare_sync(scope: String) -> Array:
	if scope.is_empty():
		return []
	var previous := data.duplicate(true)
	var batch: Array=[]
	for id in data["outbox"]:
		var event: Dictionary=data["outbox"][id]
		if str(event.get("status","pending"))!="pending":
			continue
		if not str(event.get("scope","")).is_empty() and event["scope"]!=scope:
			continue
		event["scope"]=scope
		var payload:=event.duplicate(true)
		payload.erase("scope")
		batch.append(payload)
		if batch.size()>=50:
			break
	if batch.is_empty():
		return []
	return batch if commit(previous) else []

func store_sync_receipts(scope: String, submitted: Array, receipts: Array) -> bool:
	if scope.is_empty():
		return false
	var ids: Array=[]
	for event in submitted:
		ids.append(str(event.get("id","")))
	var filtered: Array=[]
	for receipt in receipts:
		if receipt is Dictionary:
			var id:=str(receipt.get("id",""))
			if ids.has(id) and data["outbox"].has(id) and data["outbox"][id].get("scope","")==scope:
				filtered.append(receipt)
	var previous:=data.duplicate(true)
	data["outbox"]=Receipts.apply(data["outbox"],filtered)
	return commit(previous)

# No session token, PIN or recovery code is stored here. Online evidence is
# intentionally saved only after the user explicitly starts an online run.
func save_online_attempt(scope: String, id: String, record: Dictionary) -> bool:
	if scope.is_empty() or id.is_empty() or record.is_empty():
		return false
	var previous:=data.duplicate(true)
	data["online_attempts"][scope]={"id":id,"record":record.duplicate(true),"status":"ready"}
	return commit(previous)

func online_attempt(scope: String) -> Dictionary:
	if scope.is_empty():
		return {}
	return data["online_attempts"].get(scope,{}).duplicate(true)

func update_online_attempt(scope: String, id: String, status: String) -> bool:
	var item:=online_attempt(scope)
	if item.is_empty() or item.get("id","")!=id or not status in ["submitted","verified","rejected"]:
		return false
	var previous:=data.duplicate(true)
	item["status"]=status
	if status!="ready":
		item["record"]={}
	data["online_attempts"][scope]=item
	return commit(previous)

func discard_online_attempt(scope: String) -> bool:
	if scope.is_empty():
		return false
	var previous:=data.duplicate(true)
	data["online_attempts"].erase(scope)
	return commit(previous)

# Additive migration: preserve the old family projections for compatibility.
# Every existing copy gets a stable ID and its prior stage/training entitlement.
func _ensure_instances() -> void:
	if bool(data["crew_migrated"]):
		_rebuild_family_projections()
		return
	for family in data["stacks"]:
		var counts: Array=data["stacks"][family]
		var old_xp:=maxi(0,int(data["pet_xp"].get(family,0)))
		for stage in range(1,4):
			for i in range(maxi(0,int(counts[stage-1]))):
				var lower:=0 if stage==1 else int(XP_CAPS[stage-2])
				var xp:=clampi(roundi(float(old_xp)/float(stage*100)*float(XP_CAPS[stage-1])),lower,int(XP_CAPS[stage-1]))
				_create_instance(str(family),stage,xp,int(data["crew_serial"])%TRAITS.size())
	var selected: Array=[]
	for family in data["equipped"]:
		selected.append(_best_instance(str(family),true))
	data["equipped_instances"]=selected
	if not data["quest"].is_empty() and not data["quest"].has("instances"):
		var dispatched: Array=[]
		for family in data["quest"].get("pets",[]):
			dispatched.append(_best_instance(str(family),true))
		data["quest"]["instances"]=dispatched
		var route:=str(data["quest"].get("route","patrol"))
		data["quest"]["reward"]=EXPEDITIONS.get(route,EXPEDITIONS["patrol"]).duplicate(true)
	data["crew_migrated"]=true
	_rebuild_family_projections()

func _create_instance(family: String,stage: int,xp: int,trait_index: int) -> String:
	data["crew_serial"]=int(data["crew_serial"])+1
	var uid:="crew_%d" % int(data["crew_serial"])
	while data["crew_instances"].has(uid):
		data["crew_serial"]=int(data["crew_serial"])+1
		uid="crew_%d" % int(data["crew_serial"])
	data["crew_instances"][uid]={"family":family,"stage":stage,"xp":xp,"trait":trait_index,"trait_bonus":0}
	return uid

func _rebuild_family_projections() -> void:
	data["stacks"]={}
	data["pets"]={}
	data["evolution"]={}
	data["pet_xp"]={}
	for uid in data["crew_instances"]:
		var unit: Dictionary=data["crew_instances"][uid]
		var family:=str(unit["family"])
		var stage:=clampi(int(unit["stage"]),1,3)
		var counts: Array=data["stacks"].get(family,[0,0,0])
		counts[stage-1]=int(counts[stage-1])+1
		data["stacks"][family]=counts
		data["pet_xp"][family]=maxi(int(data["pet_xp"].get(family,0)),int(unit["xp"]))
	for family in data["stacks"]:
		_refresh_family(str(family))
	data["equipped"]=_families(data["equipped_instances"])

func _families(units: Array) -> Array:
	var result: Array=[]
	for uid in units:
		var item: Dictionary=data["crew_instances"].get(str(uid),{})
		result.append(str(item.get("family","")))
	return result

func _instance_dispatched(uid: String) -> bool:
	return not uid.is_empty() and data["quest"].get("instances",[]).has(uid)

func _best_instance(family: String,include_dispatched: bool=false) -> String:
	var best:=""
	var rating:=-1
	for uid in data["crew_instances"]:
		var unit: Dictionary=data["crew_instances"][uid]
		if unit["family"]!=family or (not include_dispatched and _instance_dispatched(str(uid))):
			continue
		var candidate:=int(unit["stage"])*100000+int(unit["xp"])*10+int(unit.get("trait_bonus",0))
		if candidate>rating:
			best=str(uid)
			rating=candidate
	return best

func _resolve_crew(ids: Array) -> Array:
	var result: Array=[]
	for raw in ids:
		var id:=str(raw)
		if id.is_empty():
			result.append("")
			continue
		var uid:=id if data["crew_instances"].has(id) else _best_instance(id)
		if uid.is_empty() or result.has(uid) or _instance_dispatched(uid):
			return []
		result.append(uid)
	return result

func companion_level(unit: Dictionary) -> int:
	var stage:=clampi(int(unit.get("stage",1)),1,3)
	var lower:=0 if stage==1 else int(XP_CAPS[stage-2])
	var upper:=int(XP_CAPS[stage-1])
	var level:=floori(10.0*float(int(unit.get("xp",0))-lower)/float(upper-lower))
	return clampi((stage-1)*10+level,1,stage*10)

func _award_instance_xp(uid: String,amount: int) -> void:
	if not data["crew_instances"].has(uid):
		return
	var unit: Dictionary=data["crew_instances"][uid]
	unit["xp"]=mini(int(XP_CAPS[int(unit["stage"])-1]),int(unit["xp"])+maxi(0,amount))
	var family := str(unit["family"])
	data["pet_xp"][family] = maxi(int(data["pet_xp"].get(family,0)),int(unit["xp"]))

func companion_power(unit: Dictionary) -> int:
	var base := int(unit.get("stage",1)) + floori(float(companion_level(unit)-1)/5.0)
	return maxi(1,roundi(float(base)*(1.0+float(unit.get("trait_bonus",0))/100.0)))

func equipped_combat_stages() -> Dictionary:
	var result: Dictionary = {}
	var units := flight_instances()
	for slot in range(units.size()):
		var unit: Dictionary = data["crew_instances"].get(str(units[slot]),{})
		if unit.is_empty():
			continue
		var family := str(unit["family"])
		var stage := int(unit["stage"])
		result[family] = stage
		result["power:"+family] = companion_power(unit)
		result["slot:"+str(slot)] = stage
		result["power:slot:"+str(slot)] = companion_power(unit)
	return result

func evolution_pair(family: String,primary_uid: String = "") -> Array:
	var best: Array=[]
	var best_rating:=-1
	for stage in [2,1]:
		for uid in data["crew_instances"]:
			if not primary_uid.is_empty() and uid != primary_uid:
				continue
			var unit: Dictionary=data["crew_instances"][uid]
			if unit["family"]!=family or int(unit["stage"])!=stage or int(unit["xp"])<int(XP_CAPS[stage-1]) or _instance_dispatched(str(uid)):
				continue
			for other in data["crew_instances"]:
				var partner: Dictionary=data["crew_instances"][other]
				if other==uid or partner["family"]!=family or int(partner["stage"])!=stage or int(partner["xp"])<int(XP_CAPS[stage-1]) or _instance_dispatched(str(other)):
					continue
				var rating: int=100*int(stage)+(30 if int(unit["trait"])==int(partner["trait"]) else 0)+(20 if int(unit.get("trait_bonus",0))==25 else 0)+(5 if data["equipped_instances"].has(uid) else 0)
				if rating>best_rating:
					best_rating=rating
					best=[uid,other]
	return best

func _ensure_score_version() -> void:
	if data["score_ruleset"]==Replay.RULESET:
		return
	if str(data["score_ruleset"]) in ["flight-0.8.2","flight-0.8.3","flight-0.8.4","flight-0.8.6","flight-0.9.0","flight-0.9.1"]:
		data["prior_collection_best"]=maxi(int(data["prior_collection_best"]),int(data["best"]))
		data["prior_collection_assist_best"]=maxi(int(data["prior_collection_assist_best"]),int(data["assist_best"]))
	else:
		data["legacy_best"]=maxi(int(data["legacy_best"]),int(data["best"]))
		data["legacy_assist_best"]=maxi(int(data["legacy_assist_best"]),int(data["assist_best"]))
	for record in data["records"]:
		if not record.has("ruleset"):
			record["ruleset"]="legacy"
	data["legacy_revived_best"]=maxi(int(data["legacy_revived_best"]),int(data["revived_best"]))
	data["legacy_revived_assist_best"]=maxi(int(data["legacy_revived_assist_best"]),int(data["revived_assist_best"]))
	data["revived_best"]=0
	data["revived_assist_best"]=0
	data["best"]=0
	data["assist_best"]=0
	data["score_ruleset"]=Replay.RULESET

func guardian_gate_met(item: Dictionary) -> bool:
	return maxi(int(data["best"]),int(data["prior_collection_best"]))>=Catalog.score_gate(item) or int(data["legacy_best"])>=int(item["gate"])

# Crash recovery settles the last durable defeat summary, not the combat state.
func checkpoint_defeat(summary: Dictionary) -> bool:
	var id:=str(summary.get("id",""))
	if id.is_empty() or data["settled"].has(id):
		return false
	var old: Dictionary=data["pending_continuation"]
	if not old.is_empty() and old.get("id")!=id:
		return false
	var previous:=data.duplicate(true)
	data["pending_continuation"]=summary.duplicate(true)
	return commit(previous)

func checkpoint_reward(id: String,attempt: String,revives: int) -> bool:
	var pending: Dictionary=data["pending_continuation"]
	if pending.get("id")!=id or attempt!=id+":"+str(revives) or data["settled"].has(id) or pending.get("receipt","")==attempt or not pending.get("stats") is Dictionary or revives!=int(pending["stats"].get("revives",0))+1:
		return false
	var previous:=data.duplicate(true)
	pending["receipt"]=attempt
	pending["stats"]["revives"]=revives
	return commit(previous)

func recover_pending_defeat() -> bool:
	if not terminate_flight():
		return false
	var pending: Dictionary=data["pending_continuation"]
	if pending.is_empty():
		return true
	var ruleset := str(pending.get("ruleset",""))
	if ruleset not in Replay.LOCAL_ROSTER_RULESETS and ruleset not in [Replay.RULESET,"flight-0.8.2","flight-0.8.3","flight-0.8.4","flight-0.8.6","flight-0.9.0","flight-0.9.1"]:
		return false
	var id:=str(pending.get("id",""))
	if id.is_empty() or not pending.get("pets") is Array or not pending.get("stats") is Dictionary:
		return false
	var stats: Dictionary=pending["stats"].duplicate(true)
	stats["recovered_ruleset"]=str(pending["ruleset"])
	return settle(id,int(pending.get("score",0)),int(pending.get("coins",0)),int(pending.get("energy",0)),bool(pending.get("assist",false)),str(pending.get("character","fairy")),pending["pets"],int(pending.get("wave",0)),int(pending.get("ticks",0)),{},stats)

func discard_continuation(id: String) -> bool:
	if data["pending_continuation"].is_empty():
		return true
	if data["pending_continuation"].get("id")!=id:
		return false
	var previous:=data.duplicate(true)
	data["pending_continuation"]={}
	return commit(previous)

func set_aime_metrics(enabled: bool) -> bool:
	var previous:=data.duplicate(true)
	data["aime_metrics"]=enabled
	return commit(previous)

func set_aime_experiments(enabled: bool) -> bool:
	var previous:=data.duplicate(true)
	data["aime_experiments"]=enabled
	if enabled and str(data["aime_install_id"]).is_empty():
		data["aime_install_id"]=Crypto.new().generate_random_bytes(16).hex_encode()
	if not enabled:
		data["aime_install_id"]=""
	return commit(previous)

# JSON syntax alone is not enough: a damaged nested crew can otherwise replace
# the valid backup, or fail during migration after the file was accepted.
func _valid_snapshot(snapshot: Dictionary) -> bool:
	if not _whole_number(snapshot.get("version"),1,1) or not snapshot.get("owned") is Array or not snapshot.get("pets") is Dictionary:
		return false
	for key in ["market_grants","market_skins","market_resources","market_applied","market_after","market_pending","market_wallets"]:
		if snapshot.has(key) and not snapshot[key] is Dictionary:
			return false
	for id in snapshot.get("market_grants",{}):
		if not id is String or id.length()!=36 or not _market_bundle_valid(snapshot["market_grants"][id]):
			return false
	for key in ["master_volume","music_volume","sfx_volume"]:
		if snapshot.has(key) and not _whole_number(snapshot[key],0,100):
			return false
	for key in ["coins","energy","eggs","best","assist_best","runs","crew_serial"]:
		if snapshot.has(key) and not _whole_number(snapshot[key],0,9007199254740991):
			return false
	for key in ["stacks","evolution","pet_xp","xp","settled","outbox","quest","upgrades","crew_instances","pending_continuation","online_attempts"]:
		if snapshot.has(key) and not snapshot[key] is Dictionary:
			return false
	if not _valid_objectives(snapshot.get("objectives",{})):
		return false
	var upload: Variant = snapshot.get("pending_backup",{})
	if not upload is Dictionary:
		return false
	if not upload.is_empty():
		var request: Variant = upload.get("request")
		if not upload.get("scope") is String or not request is Dictionary or not request.get("journal") is Dictionary:
			return false
		if not _whole_number(request.get("expected_revision"),0,999999999):
			return false
	for key in ["equipped","equipped_instances"]:
		if snapshot.has(key) and (not snapshot[key] is Array or snapshot[key].size()!=2):
			return false
	for key in ["history","records"]:
		if snapshot.has(key):
			if not snapshot[key] is Array:
				return false
			for entry in snapshot[key]:
				if not entry is Dictionary:
					return false
	for counts in snapshot.get("stacks",{}).values():
		if not counts is Array or counts.size()!=3:
			return false
		for count in counts:
			if not _whole_number(count,0,100000):
				return false
	if bool(snapshot.get("crew_migrated",false)):
		if not snapshot.has("crew_instances") or not snapshot.has("equipped_instances"):
			return false
		var units: Dictionary=snapshot["crew_instances"]
		for uid in units:
			var unit: Variant=units[uid]
			if not uid is String or not unit is Dictionary or not unit.get("family") is String or Catalog.pet(str(unit.get("family",""))).is_empty():
				return false
			if not _whole_number(unit.get("stage"),1,3) or not _whole_number(unit.get("trait"),0,TRAITS.size()-1):
				return false
			var stage:=int(unit["stage"])
			var lower:=0 if stage==1 else int(XP_CAPS[stage-2])
			if not _whole_number(unit.get("xp"),lower,int(XP_CAPS[stage-1])) or not _whole_number(unit.get("trait_bonus",0),0,60):
				return false
		for uid in snapshot["equipped_instances"]:
			if not uid is String or (not uid.is_empty() and not units.has(uid)):
				return false
	if not _whole_number(snapshot.get("ricochet_progress",0),0,3):
		return false
	var active: Variant = snapshot.get("active_flight", {})
	if not active is Dictionary:
		return false
	if not active.is_empty():
		if not active.get("id") is String or str(active["id"]).is_empty() or not active.get("character") is String or not active.get("assist") is bool or not active.get("bonus_spent") is bool:
			return false
		for key in ["coins", "score", "wave", "ticks"]:
			if not _whole_number(active.get(key),0,9007199254740991):
				return false
	var pending: Dictionary=snapshot.get("pending_continuation",{})
	if not pending.is_empty():
		if not pending.get("id") is String or str(pending["id"]).is_empty() or not pending.get("ruleset") is String or not pending.get("pets") is Array or not pending.get("stats") is Dictionary:
			return false
		for key in ["score","coins","energy","wave","ticks"]:
			if not _whole_number(pending.get(key),0,9007199254740991):
				return false
	return true

static func _valid_objectives(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	if value.has("history"):
		if not value["history"] is Array or value["history"].size()>32:
			return false
		for entry in value["history"]:
			if not entry is Dictionary or not entry.get("kind") in ["daily","weekly"] or not _whole_number(entry.get("period"),0,3000000) or not entry.get("claimed") is Array:
				return false
	for kind in ["daily","weekly"]:
		if not value.has(kind):
			continue
		var bucket: Variant = value[kind]
		if not bucket is Dictionary or not _whole_number(bucket.get("period"),0,3000000):
			return false
		if not bucket.get("counts") is Dictionary or not bucket.get("claimed") is Dictionary:
			return false
		for metric in bucket["counts"]:
			if not metric in ["runs","formations","bosses","expeditions"] or not _whole_number(bucket["counts"][metric],0,1000000):
				return false
		for claim in bucket["claimed"]:
			if not PERIOD_OBJECTIVES.any(func(spec: Dictionary) -> bool: return spec["period"]==kind and spec["id"]==claim):
				return false
	return true

static func _whole_number(value: Variant,minimum: int,maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floor(float(value)) and float(value)>=float(minimum) and float(value)<=float(maximum)
