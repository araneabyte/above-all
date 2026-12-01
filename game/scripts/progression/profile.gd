extends RefCounted

const Catalog = preload("res://scripts/data/catalog.gd")
const SAVE_PATH := "user://above_all_profile_v1.json"
var path: String = SAVE_PATH
var data: Dictionary = {}
var last_error: String = ""

func defaults() -> Dictionary:
	return {"version":1,"coins":0,"best":0,"assist_best":0,"xp":{},"pet_xp":{},"owned":["fairy","mech","crossbreed","steampunk"],"pets":{"spark":1,"wisp":1},"evolution":{},"equipped":["spark","wisp"],"character":"fairy","eggs":0,"energy":0,"settled":{},"quest":{},"runs":0,"assist":false}

func load_profile() -> void:
	data = defaults()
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

func settle(id: String, score: int, coins: int, energy: int, assisted: bool, character_id: String, pets: Array) -> bool:
	if data["settled"].has(id):
		return true
	var previous := data.duplicate(true)
	data["settled"][id] = true
	data["coins"] = int(data["coins"]) + maxi(0, coins)
	data["energy"] = int(data["energy"]) + maxi(0, energy)
	var best_key := "assist_best" if assisted else "best"
	data[best_key] = maxi(int(data[best_key]), score)
	data["runs"] = int(data["runs"]) + 1
	data["xp"][character_id] = int(data["xp"].get(character_id,0)) + maxi(1, score / 10)
	for pet_id in pets:
		if not str(pet_id).is_empty():
			data["pet_xp"][pet_id] = int(data["pet_xp"].get(pet_id,0)) + maxi(1, score / 20)
	if score >= 250:
		data["eggs"] = int(data["eggs"]) + 1
	return commit(previous)

func select_loadout(character_id: String, pet_ids: Array, assisted: bool) -> bool:
	if not data["owned"].has(character_id) or pet_ids.size() != 2:
		return false
	if pet_ids[0] == pet_ids[1] and not str(pet_ids[0]).is_empty():
		return false
	for id in pet_ids:
		if not str(id).is_empty() and int(data["pets"].get(id,0)) < 1:
			return false
	var previous := data.duplicate(true)
	data["character"] = character_id
	data["equipped"] = pet_ids.duplicate()
	data["assist"] = assisted
	return commit(previous)

func unlock_premium() -> bool:
	var item := Catalog.character("ascendant")
	if data["owned"].has("ascendant") or int(data["best"]) < int(item["gate"]) or int(data["coins"]) < int(item["price"]):
		return false
	var previous := data.duplicate(true)
	data["coins"] = int(data["coins"]) - int(item["price"])
	data["owned"].append("ascendant")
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
	var id: String = Catalog.PETS[roll.randi_range(0,Catalog.PETS.size()-1)]["id"]
	data["pets"][id] = int(data["pets"].get(id,0)) + 1
	return commit(previous)

func evolve(id: String) -> bool:
	var stage := int(data["evolution"].get(id,1))
	if int(data["pets"].get(id,0)) < 2 or stage >= 3 or int(data["pet_xp"].get(id,0)) < stage * 100:
		return false
	var previous := data.duplicate(true)
	data["pets"][id] = int(data["pets"][id]) - 1
	data["evolution"][id] = stage + 1
	return commit(previous)

func quest_action(now: int) -> bool:
	var previous := data.duplicate(true)
	if data["quest"].is_empty():
		data["quest"] = {"due":now+300}
	elif now >= int(data["quest"]["due"]):
		data["quest"] = {}
		data["coins"] = int(data["coins"]) + 25
	else:
		return false
	return commit(previous)
