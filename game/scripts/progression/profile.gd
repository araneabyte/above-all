extends RefCounted

const Catalog = preload("res://scripts/data/catalog.gd")
const Receipts = preload("res://scripts/online/sync_receipts.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const SAVE_PATH := "user://above_all_profile_v1.json"
var path: String = SAVE_PATH
var data: Dictionary = {}
var last_error: String = ""
var recovered_backup: bool = false
var last_hatch: String = ""
var last_evolved_stage: int = 0
const EXPEDITIONS := {
	"patrol":{"name":"Aerie patrol","duration":300,"coins":25,"xp":25,"eggs":0,"energy":0},
	"survey":{"name":"Glacier survey","duration":900,"coins":65,"xp":60,"eggs":1,"energy":0},
	"beacon":{"name":"Ember beacon","duration":2400,"coins":145,"xp":135,"eggs":1,"energy":2}
}
const MILESTONES := [
	{"id":"first_flight","title":"First flight","metric":"runs","goal":1,"coins":20,"eggs":0},
	{"id":"clear_skies","title":"Clear three formations","metric":"formations","goal":3,"coins":60,"eggs":1},
	{"id":"crown_keeper","title":"Defeat five bosses","metric":"bosses","goal":5,"coins":140,"eggs":1},
	{"id":"creature_keeper","title":"Hatch five companions","metric":"hatches","goal":5,"coins":100,"eggs":0},
	{"id":"field_research","title":"Complete three expeditions","metric":"expeditions","goal":3,"coins":120,"eggs":1},
	{"id":"sky_warden","title":"Score 5,000 in a free flight","metric":"best","goal":5000,"coins":230,"eggs":2}
]

func defaults() -> Dictionary:
	return {"version":1,"coins":0,"best":0,"assist_best":0,"xp":{},"pet_xp":{},"owned":["fairy","mech","crossbreed","steampunk"],"pets":{"spark":1,"wisp":1},"evolution":{},"equipped":["spark","wisp"],"character":"fairy","eggs":0,"energy":0,"settled":{},"quest":{},"runs":0,"assist":false,"history":[],"stacks":{},"sfx":true,"music":true,"outbox":{},"last_replay":{},"record_replay":false,"online_attempts":{},"records":[],"totals":{},"milestones":{},"upgrades":{},"seen_training":false,"motion":true,"trials":{}}

func _read_snapshot(location: String) -> Dictionary:
	if not FileAccess.file_exists(location):
		return {}
	var json:=JSON.new()
	if json.parse(FileAccess.get_file_as_string(location))!=OK:
		return {}
	var parsed: Variant=json.data
	if parsed is Dictionary and int(parsed.get("version",0))==1 and parsed.get("owned") is Array and parsed.get("pets") is Dictionary:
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
	if parsed.is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")):
		last_error="Flight journal unreadable. Both copies have been preserved."
	for key in data:
		if parsed.has(key) and typeof(parsed[key])==typeof(data[key]):
			data[key]=parsed[key]
		elif data[key] is int and parsed.get(key) is float:
			data[key]=maxi(0,int(parsed[key]))
	_ensure_stacks()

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
		return false
	var prior_path:=path+".bak" if recovered_backup else path
	var prior:=_read_snapshot(prior_path)
	if not prior.is_empty():
		if not bool(data["record_replay"]):
			prior["record_replay"]=false
			prior["last_replay"]={}
		var backup_temp:=path+".bak.tmp"
		if not _write_snapshot(backup_temp,JSON.stringify(prior)) or not _replace(backup_temp,path+".bak"):
			return false
	if not _replace(temp,path):
		return false
	recovered_backup=false
	return true

func commit(previous: Dictionary) -> bool:
	if save_profile():
		return true
	data = previous
	return false

func settle(id: String, score: int, coins: int, energy: int, assisted: bool, character_id: String, pets: Array, wave: int = 0, ticks: int = 0, evidence: Dictionary = {}, stats: Dictionary = {}) -> bool:
	if data["settled"].has(id):
		return true
	var previous := data.duplicate(true)
	data["settled"][id] = true
	# A local receipt is provisional. Never treat it as a server credit.
	data["outbox"][id]={"id":id,"kind":"run_summary","ruleset":Replay.RULESET,"score":score,"coins":coins,"energy":energy,"assist":assisted,"character":character_id,"pets":pets.duplicate(),"wave":wave,"ticks":ticks,"status":"pending"}
	if bool(data["record_replay"]) and not evidence.is_empty():
		data["last_replay"]=evidence.duplicate(true)
	data["coins"] = int(data["coins"]) + maxi(0, coins)
	data["energy"] = int(data["energy"]) + maxi(0, energy)
	var best_key := "assist_best" if assisted else "best"
	data[best_key] = maxi(int(data[best_key]), score)
	data["runs"] = int(data["runs"]) + 1
	data["history"] = Intelligence.summarize(data["history"],wave,score,ticks,assisted,stats)
	var records: Array=data["records"]
	records.append({"score":score,"coins":coins,"wave":wave,"ticks":ticks,"character":character_id,"assist":assisted})
	records.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return int(a["score"])>int(b["score"]))
	var retained: Array=[]
	var groups: Dictionary={true:0,false:0}
	for record in records:
		var is_assist:=bool(record["assist"])
		if int(groups[is_assist])<8:
			groups[is_assist]+=1
			retained.append(record)
	data["records"]=retained
	_add_total("bosses",int(stats.get("bosses",0)))
	_add_total("formations",int(stats.get("formations",0)))
	data["xp"][character_id] = int(data["xp"].get(character_id,0)) + maxi(1, score / 10)
	for pet_id in pets:
		if not str(pet_id).is_empty():
			data["pet_xp"][pet_id] = int(data["pet_xp"].get(pet_id,0)) + maxi(1, score / 20) * (2 if character_id == "mentor" else 1)
	if score >= 250:
		data["eggs"] = int(data["eggs"]) + 1
	return commit(previous)

func select_loadout(character_id: String, pet_ids: Array, assisted: bool) -> bool:
	if not data["owned"].has(character_id) or pet_ids.size() != 2 or is_dispatched(character_id):
		return false
	if pet_ids[0] == pet_ids[1] and not str(pet_ids[0]).is_empty():
		return false
	for id in pet_ids:
		if not str(id).is_empty() and (int(data["pets"].get(id,0)) < 1 or is_dispatched(str(id))):
			return false
	var previous := data.duplicate(true)
	data["character"] = character_id
	data["equipped"] = pet_ids.duplicate()
	data["assist"] = assisted
	return commit(previous)

func unlock_premium(id: String = "ascendant") -> bool:
	var item := Catalog.character(id)
	if item["id"] != id or int(item["price"]) <= 0 or data["owned"].has(id) or int(data["best"]) < int(item["gate"]) or int(data["coins"]) < int(item["price"]):
		return false
	var previous := data.duplicate(true)
	data["coins"] = int(data["coins"]) - int(item["price"])
	data["owned"].append(id)
	return commit(previous)

func hatch() -> bool:
	if int(data["eggs"]) < 1 and int(data["coins"]) < 30:
		return false
	last_hatch=""
	var previous := data.duplicate(true)
	if int(data["eggs"]) > 0:
		data["eggs"] = int(data["eggs"]) - 1
	else:
		data["coins"] = int(data["coins"]) - 30
	var roll := RandomNumberGenerator.new()
	roll.randomize()
	var id := Catalog.hatch_id(roll)
	var counts: Array = data["stacks"].get(id,[0,0,0])
	counts[0] = int(counts[0])+1
	data["stacks"][id] = counts
	_refresh_family(id)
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

func evolve(id: String) -> bool:
	if is_dispatched(id):
		return false
	var counts: Array = data["stacks"].get(id,[0,0,0])
	var stage := 1 if int(counts[1]) >= 2 and int(data["pet_xp"].get(id,0)) >= 200 else 0
	if int(counts[stage]) < 2 or int(data["pet_xp"].get(id,0)) < (stage+1)*100:
		return false
	var previous := data.duplicate(true)
	counts[stage] = int(counts[stage])-2
	counts[stage+1] = int(counts[stage+1])+1
	data["stacks"][id] = counts
	_refresh_family(id)
	if not commit(previous):
		return false
	last_evolved_stage=stage+2
	return true

func is_dispatched(id: String) -> bool:
	return not id.is_empty() and (data["quest"].get("character","") == id or data["quest"].get("pets",[]).has(id))

func quest_action(now: int, character_id: String = "", pets: Array = [], route: String = "patrol") -> bool:
	var previous := data.duplicate(true)
	if data["quest"].is_empty():
		if character_id.is_empty():
			character_id=str(data["character"])
			pets=data["equipped"].duplicate()
		if not EXPEDITIONS.has(route) or not data["owned"].has(character_id):
			return false
		if pets.size()>2 or (pets.size()==2 and pets[0]==pets[1] and not str(pets[0]).is_empty()):
			return false
		for id in pets:
			if not str(id).is_empty() and int(data["pets"].get(id,0))<1:
				return false
		var spec: Dictionary=EXPEDITIONS[route]
		var duration:=float(spec["duration"])*(0.5 if character_id=="scout" else 1.0)
		duration*=1.0-0.25*Catalog.passive(pets,"quest")
		data["quest"]={"route":route,"due":now+roundi(duration),"character":character_id,"pets":pets.duplicate()}
	elif now>=int(data["quest"]["due"]):
		var spec: Dictionary=EXPEDITIONS.get(str(data["quest"].get("route","patrol")),EXPEDITIONS["patrol"])
		var id:=str(data["quest"].get("character","fairy"))
		data["xp"][id]=int(data["xp"].get(id,0))+int(spec["xp"])
		for pet in data["quest"].get("pets",[]):
			if not str(pet).is_empty():
				data["pet_xp"][pet]=int(data["pet_xp"].get(pet,0))+roundi(0.6*float(spec["xp"]))
		data["quest"]={}
		for resource in ["coins","eggs","energy"]:
			data[resource]=int(data[resource])+int(spec[resource])
		_add_total("expeditions")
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
	return int(data.get(metric,0)) if metric in ["best","runs"] else int(data["totals"].get(metric,0))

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

func damage_upgrade_cost(id: String) -> int:
	var level:=int(data["upgrades"].get(id,0))
	return (level+1)*70 if level<3 else 0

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
	return mini(8,int(data["xp"].get(id,0))/200)+int(data["upgrades"].get(id,0))

func set_preference(key: String,value: bool) -> bool:
	if not key in ["motion","seen_training"]:
		return false
	var previous:=data.duplicate(true)
	data[key]=value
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
