extends RefCounted

# Original prototype tuning. IDs are stable save keys, not historical names.
const CHARACTERS = [
	{"id":"fairy","name":"Fairy","role":"Attraction","price":0,"gate":0,"color":"#9aeacb"},
	{"id":"mech","name":"Mech","role":"Heavy fire","price":0,"gate":0,"color":"#75b8ff"},
	{"id":"crossbreed","name":"Crossbreed","role":"Second chance","price":0,"gate":0,"color":"#ef9e9e"},
	{"id":"steampunk","name":"Steampunk","role":"Twin fire","price":0,"gate":0,"color":"#e9c17b"},
	{"id":"ascendant","name":"Ascendant","role":"Charged rush","price":250,"gate":1500,"color":"#c6a1ff"}
]
const PETS = [
	{"id":"spark","name":"Spark","role":"rapid","element":"fire","rarity":"Common"},
	{"id":"wisp","name":"Wisp","role":"homing","element":"light","rarity":"Common"},
	{"id":"thorn","name":"Thorn","role":"pierce","element":"nature","rarity":"Rare"},
	{"id":"mist","name":"Mist","role":"poison","element":"water","rarity":"Rare"},
	{"id":"shade","name":"Shade","role":"boss","element":"shadow","rarity":"Rare"},
	{"id":"gear","name":"Gear","role":"multi","element":"fire","rarity":"Epic"},
	{"id":"glint","name":"Glint","role":"loot","element":"light","rarity":"Epic"},
	{"id":"prism","name":"Prism","role":"clear","element":"prismatic","rarity":"Epic"}
]
const BOSSES = [
	{"name":"Storm Crown","pattern":"spread","weakness":"shadow"},
	{"name":"Arc Weaver","pattern":"arc","weakness":"fire"},
	{"name":"Fracture","pattern":"split","weakness":"nature"},
	{"name":"Hollow Regent","pattern":"summon","weakness":"light"},
	{"name":"Frost Spire","pattern":"ice","weakness":"fire"},
	{"name":"Winter Veil","pattern":"freeze","weakness":"fire"},
	{"name":"Iron Orbit","pattern":"mechanical","weakness":"water"}
]
const BOOSTS = ["attack","multi","magnet","rush","slow","blast","shield"]
const BOOST_LABELS = {"attack":"ATK","multi":"x3","magnet":"MAG","rush":"RUSH","slow":"SLOW","blast":"BLAST","shield":"SHIELD","gem":"GEM","energy":"ENERGY"}

static func character(id: String) -> Dictionary:
	for item in CHARACTERS:
		if item["id"] == id:
			return item
	return CHARACTERS[0]

static func pet(id: String) -> Dictionary:
	for item in PETS:
		if item["id"] == id:
			return item
	return {}
