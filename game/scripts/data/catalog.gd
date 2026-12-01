extends RefCounted

# Original prototype tuning. IDs are stable save keys, not historical names.
const CHARACTERS = [
	{"id":"fairy","name":"Fairy","role":"Attraction","price":0,"gate":0,"color":"#9aeacb"},
	{"id":"mech","name":"Mech","role":"Heavy fire","price":0,"gate":0,"color":"#75b8ff"},
	{"id":"crossbreed","name":"Crossbreed","role":"Second chance","price":0,"gate":0,"color":"#ef9e9e"},
	{"id":"steampunk","name":"Steampunk","role":"Twin fire","price":0,"gate":0,"color":"#e9c17b"},
	{"id":"ascendant","name":"Ascendant","role":"Charged rush","price":250,"gate":1500,"color":"#c6a1ff"},
	{"id":"mentor","name":"Mentor","role":"Companion XP","price":120,"gate":500,"color":"#9af0d0"},
	{"id":"scout","name":"Scout","role":"Faster quests","price":120,"gate":600,"color":"#ecba82"},
	{"id":"treasurer","name":"Treasurer","role":"Double coins","price":180,"gate":900,"color":"#ffd36d"},
	{"id":"echo","name":"Echo","role":"Companion echo","price":220,"gate":1200,"color":"#cba8fc"},
	{"id":"spectrum","name":"Spectrum","role":"Prismatic fire","price":240,"gate":1300,"color":"#8edfff"},
	{"id":"glacier","name":"Glacier","role":"Piercing frost","price":240,"gate":1400,"color":"#a8d9ff"},
	{"id":"rebound","name":"Rebound","role":"Returning blade","price":280,"gate":1700,"color":"#f4a7bc"}
]
const PETS = [
	{"id":"spark","name":"Spark","role":"rapid","element":"fire","rarity":"Common"},
	{"id":"wisp","name":"Wisp","role":"homing","element":"light","rarity":"Common"},
	{"id":"thorn","name":"Thorn","role":"pierce","element":"nature","rarity":"Rare"},
	{"id":"mist","name":"Mist","role":"poison","element":"water","rarity":"Rare"},
	{"id":"shade","name":"Shade","role":"boss","element":"shadow","rarity":"Rare"},
	{"id":"gear","name":"Gear","role":"multi","element":"fire","rarity":"Epic"},
	{"id":"glint","name":"Glint","role":"loot","element":"light","rarity":"Epic"},
	{"id":"prism","name":"Prism","role":"clear","element":"prismatic","rarity":"Epic"},
	{"id":"breeze","name":"Breeze","role":"duration","element":"nature","rarity":"Rare"},
	{"id":"beacon","name":"Beacon","role":"magnet","element":"light","rarity":"Rare"},
	{"id":"trail","name":"Trail","role":"quest","element":"water","rarity":"Rare"},
	{"id":"ember","name":"Ember","role":"spawn","element":"fire","rarity":"Epic"}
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

# Probability by rarity: Common 40%, Rare 45%, Epic 15%. Uniform within a tier.
static func hatch_id(rng: RandomNumberGenerator) -> String:
	var roll := rng.randi_range(1,100)
	var rarity := "Common" if roll <= 40 else ("Rare" if roll <= 85 else "Epic")
	var pool: Array[String] = []
	for item in PETS:
		if item["rarity"] == rarity:
			pool.append(str(item["id"]))
	return pool[rng.randi_range(0,pool.size()-1)]
