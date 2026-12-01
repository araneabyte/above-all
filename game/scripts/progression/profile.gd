extends RefCounted

const Catalog = preload("res://scripts/data/catalog.gd")
const Receipts = preload("res://scripts/online/sync_receipts.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const SAVE_PATH := "user://above_all_profile_v1.json"
var path: String = SAVE_PATH
var data: Dictionary = {}
var last_error: String = ""

func defaults() -> Dictionary:
	return {"version":1,"coins":0,"best":0,"assist_best":0,"xp":{},"pet_xp":{},"owned":["fairy","mech","crossbreed","steampunk"],"pets":{"spark":1,"wisp":1},"evolution":{},"equipped":["spark","wisp"],"character":"fairy","eggs":0,"energy":0,"settled":{},"quest":{},"runs":0,"assist":false,"history":[],"stacks":{},"sfx":true,"music":true,"outbox":{},"last_replay":{},"record_replay":false,"online_attempts":{}}

func load_profile() -> void:
	data = defaults()
	_ensure_stacks()
	last_error = ""
	if not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or int(parsed.get("version", 0)) != 1:
		last_error = "Save unreadable or unsupported. Original preserved."
		return
	for key in data:
		if parsed.has(key) and typeof(parsed[key]) == typeof(data[key]):
			data[key] = parsed[key]
		elif key in ["coins","best","assist_best","eggs","energy","runs"] and parsed.has(key) and parsed[key] is float:
			data[key] = maxi(0, int(parsed[key]))
	if not parsed.has("stacks"):
		data["stacks"] = {}
	_ensure_stacks()

func save_profile() -> bool:
	if not last_error.is_empty():
		return false
	var temp := path + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.flush()
	f.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path)) == OK

func commit(previous: Dictionary) -> bool:
	if save_profile():
		return true
	data = previous
	return false

func settle(id: String, score: int, coins: int, energy: int, assisted: bool, character_id: String, pets: Array, wave: int = 0, ticks: int = 0, evidence: Dictionary = {}) -> bool:
	if data["settled"].has(id):
		return true
	var previous := data.duplicate(true)
	data["settled"][id] = true
	# A local receipt is provisional. Never treat it as a server credit.
	data["outbox"][id]={"id":id,"kind":"run_summary","ruleset":"offline-0.3.0","score":score,"coins":coins,"energy":energy,"assist":assisted,"character":character_id,"pets":pets.duplicate(),"wave":wave,"ticks":ticks,"status":"pending"}
	if bool(data["record_replay"]) and not evidence.is_empty():
		data["last_replay"]=evidence.duplicate(true)
	data["coins"] = int(data["coins"]) + maxi(0, coins)
	data["energy"] = int(data["energy"]) + maxi(0, energy)
	var best_key := "assist_best" if assisted else "best"
	data[best_key] = maxi(int(data[best_key]), score)
	data["runs"] = int(data["runs"]) + 1
	data["history"] = Intelligence.summarize(data["history"],wave,score,ticks)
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
	return commit(previous)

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
	return commit(previous)

func is_dispatched(id: String) -> bool:
	return not id.is_empty() and (data["quest"].get("character","") == id or data["quest"].get("pets",[]).has(id))

func quest_action(now: int, character_id: String = "", pets: Array = []) -> bool:
	var previous := data.duplicate(true)
	if data["quest"].is_empty():
		if character_id.is_empty():
			character_id = str(data["character"])
			pets = data["equipped"].duplicate()
		if not data["owned"].has(character_id):
			return false
		if pets.size()>2 or (pets.size()==2 and pets[0]==pets[1] and not str(pets[0]).is_empty()):
			return false
		for id in pets:
			if not str(id).is_empty() and int(data["pets"].get(id,0))<1:
				return false
		var duration := 150 if character_id == "scout" else 300
		duration = roundi(float(duration)*(1.0-0.25*Catalog.passive(pets,"quest")))
		data["quest"] = {"due":now+duration,"character":character_id,"pets":pets.duplicate()}
	elif now >= int(data["quest"]["due"]):
		var id := str(data["quest"].get("character","fairy"))
		data["xp"][id] = int(data["xp"].get(id,0))+25
		for pet in data["quest"].get("pets",[]):
			if not str(pet).is_empty():
				data["pet_xp"][pet] = int(data["pet_xp"].get(pet,0))+15
		data["quest"] = {}
		data["coins"] = int(data["coins"])+25
	else:
		return false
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
