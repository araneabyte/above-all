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
	{"id":"rebound","name":"Rebound","role":"Returning blade","price":280,"gate":1700,"color":"#f4a7bc"},
	{"id":"festival","name":"Festival","role":"Five star drops trigger rush","price":200,"gate":1100,"color":"#ffc780"}
]
const Elements = preload("res://scripts/data/elements.gd")
const GUARDIAN_ELEMENTS := {
	"fairy":["neutral",""], "mech":["wind","lightning"], "crossbreed":["fire","earth"],
	"steampunk":["metal","fire"], "ascendant":["gravity","sound"], "mentor":["light","water"],
	"scout":["shadow","wind"], "treasurer":["plant","poison"], "echo":["light","shadow"],
	"glacier":["water","ice"], "spectrum":["light","lightning"], "rebound":["metal","sound"],
	"festival":["fire","light"],
}
const RELEASE_GUARDIANS := ["fairy","mech","crossbreed","steampunk","ascendant","mentor","scout",
	"treasurer","echo","glacier"]

static func guardian_elements(id: String) -> Array:
	return GUARDIAN_ELEMENTS.get(id, GUARDIAN_ELEMENTS["fairy"])

const FIRE_TICKS := {"fairy":8,"mech":10,"crossbreed":8,"steampunk":10,"ascendant":8,"mentor":8,
	"scout":7,"treasurer":9,"echo":8,"spectrum":9,"glacier":10,"rebound":8,"festival":7}

static func guardian_fire_interval(id: String, balanced: bool = true) -> int:
	if balanced:
		return int({"mech":11,"steampunk":10,"glacier":9,"crossbreed":9}.get(id,FIRE_TICKS.get(id,8)))
	return int(FIRE_TICKS.get(id,8))

static func guardian_shot_damage(id: String, upgrade: int) -> int:
	return 1 + upgrade + int(id == "mech")

static func guardian_available(id: String, owned: Array) -> bool:
	return RELEASE_GUARDIANS.has(id) or owned.has(id)

const ANIMALS := {
	"mouse":"Charges a three-shot homing burst and briefly speeds up Guardian fire.",
	"cat":"Widens Guardian shots by 8% and grants a 5% chance for a critical hit.",
	"dog":"Basic strikes hit a nearby enemy. Its bark briefly boosts Guardian damage.",
	"bird":"Improves steering by 5% and reduces the Guardian hit radius by 8%.",
	"capybara":"Fires bubbles while asleep. Provides emergency protection once base lives are spent. Crossbreed shares the first rescue."
}
const ANIMAL_COLORS := {"mouse":"#B39ACF","cat":"#EAAC69","dog":"#CC916F","bird":"#7FBCA8","capybara":"#BB9274"}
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
	{"id":"ember","name":"Ember","role":"spawn","element":"fire","rarity":"Epic"},
	{"id":"zephyr","name":"Zephyr","role":"duration","element":"water","rarity":"Rare"},
	{"id":"lumen","name":"Lumen","role":"magnet","element":"fire","rarity":"Rare"},
	{"id":"mosaic","name":"Mosaic","role":"loot","element":"nature","rarity":"Epic"},
	{"id":"rune","name":"Rune","role":"quest","element":"shadow","rarity":"Rare"},
	{"id":"harvest","name":"Harvest","role":"spawn","element":"nature","rarity":"Epic"},
	{"id":"comet","name":"Comet","role":"homing","element":"prismatic","rarity":"Epic"},
	{"id":"quill","name":"Quill","role":"pierce","element":"light","rarity":"Rare"},
	{"id":"onyx","name":"Onyx","role":"boss","element":"shadow","rarity":"Epic"},
	{"id":"rime","name":"Rime","role":"chill","element":"water","rarity":"Rare"},
	{"id":"siren","name":"Siren","role":"charm","element":"light","rarity":"Epic"},
	{"id":"moss","name":"Moss","role":"aura","element":"nature","rarity":"Rare"},
	{"id":"bolt","name":"Bolt","role":"power","element":"fire","rarity":"Epic"},
	{"id":"trine","name":"Trine","role":"triple","element":"shadow","rarity":"Epic"},
	{"id":"mouse","name":"Mouse","role":"mouse","element":"light","rarity":"Common"},
	{"id":"cat","name":"Cat","role":"cat","element":"nature","rarity":"Common"},
	{"id":"dog","name":"Dog","role":"dog","element":"fire","rarity":"Rare"},
	{"id":"bird","name":"Bird","role":"bird","element":"nature","rarity":"Rare"},
	{"id":"capybara","name":"Capybara","role":"capybara","element":"water","rarity":"Epic"}
]
const BOSSES = [
	{"name":"Storm Crown","pattern":"spread","weakness":"shadow"},
	{"name":"Arc Weaver","pattern":"arc","weakness":"fire"},
	{"name":"Fracture","pattern":"split","weakness":"nature"},
	{"name":"Hollow Regent","pattern":"summon","weakness":"light"},
	{"name":"Frost Spire","pattern":"ice","weakness":"fire"},
	{"name":"Winter Veil","pattern":"freeze","weakness":"fire"},
	{"name":"Iron Orbit","pattern":"mechanical","weakness":"water"},
	{"name":"Solar Labyrinth","pattern":"labyrinth","weakness":"water"}
]
const BOOSTS = ["attack","multi","magnet","rush","slow","blast","shield","speed_rush"]
const BOOST_LABELS = {
	"attack":"Firepower up","multi":"Twin volley","magnet":"Magnetic field","rush":"Storm Rush","speed_rush":"Storm Rush",
	"grace":"Recovery","slow":"Time slow","blast":"Arcane Laser","barrage":"Arcane Barrage","judgment":"Celestial Judgment","ricochet":"Ricochet Bonus","shield":"Aegis","gem":"Crystal +10",
	"gem20":"Crystal +20","gem40":"Crystal +40","energy":"Raid energy","star":"Festival star"
}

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

static func companion_description(spec: Dictionary) -> String:
	return str(ANIMALS.get(spec["id"],{
		"rapid":"Fires at a faster cadence.", "homing":"Shots steer toward visible enemies.",
		"pierce":"Shots pass through multiple enemies.", "poison":"Hits apply damage over time.",
		"boss":"Deals extra damage to bosses.", "multi":"Fires another angled shot.",
		"loot":"Improves loot drops.", "clear":"Occasionally clears nearby hostile shots.",
		"duration":"Extends timed boosts.", "magnet":"Improves pickup attraction.",
		"quest":"Speeds up expeditions.", "spawn":"Draws out a reward-bearing enemy.",
		"chill":"Shots slow enemies.", "charm":"Shots briefly immobilize enemies.",
		"aura":"Slows nearby enemies.", "power":"Periodically fires a heavy meteor-breaking shot.",
		"triple":"Fires two angled side shots."
	}.get(spec["role"],"Fires alongside the Guardian.")))

const HATCH_ODDS := {"Common": 40, "Rare": 45, "Epic": 15}

# Draw by tier, then uniformly within its pool.
static func hatch_id(rng: RandomNumberGenerator) -> String:
	var roll := rng.randi_range(1,100)
	var rarity := "Common" if roll <= HATCH_ODDS["Common"] else ("Rare" if roll <= HATCH_ODDS["Common"] + HATCH_ODDS["Rare"] else "Epic")
	var pool: Array[String] = []
	for item in PETS:
		if item["rarity"] == rarity:
			pool.append(str(item["id"]))
	return pool[rng.randi_range(0,pool.size()-1)]

# First passive contributes fully; the second matching role contributes half.
static func passive(pets: Array, role: String) -> float:
	var count := 0
	for id in pets:
		var item := pet(str(id))
		if not item.is_empty() and item["role"] == role:
			count += 1
	return 0.0 if count==0 else (1.0 if count==1 else 1.5)

# Candidate weights, not recovered EverWing drop probabilities. One marked drop.
static func marked_drop(rng: RandomNumberGenerator) -> String:
	var roll:=rng.randi_range(1,100)
	if roll<=30: return "attack"
	if roll<=45: return "multi"
	if roll<=57: return "magnet"
	if roll<=67: return "rush"
	if roll<=75: return "slow"
	if roll<=81: return "blast"
	if roll<=86: return "shield"
	if roll<=95: return "gem"
	if roll<=99: return "gem20"
	return "gem40"

static func score_gate(item: Dictionary) -> int:
	return ceili(float(item.get("gate",0))/10.0)
