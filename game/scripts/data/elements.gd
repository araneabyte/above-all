extends RefCounted

const WEAKNESS := {
	"water":"lightning", "wind":"ice", "fire":"water", "earth":"plant", "shadow":"light",
	"ice":"fire", "plant":"fire", "lightning":"earth", "poison":"wind", "light":"shadow",
	"metal":"fire", "gravity":"sound", "sound":"metal",
}
const TINT := {
	"neutral":"#CFD7DB", "water":"#58BDEC", "wind":"#83D6BB", "fire":"#FF9163",
	"earth":"#DEAF71", "shadow":"#9870CF", "ice":"#94E6F9", "plant":"#8ACC6D",
	"lightning":"#EAC35C", "poison":"#ACD462", "light":"#FFE19A", "metal":"#ACBEDA",
	"gravity":"#AC86E1", "sound":"#E5A0D9",
}
const ADVANTAGE := 1.50
const NEUTRAL := 1.00
const DISADVANTAGE := 0.75
const PRIMARY_WEIGHT := 0.70

static func normalize(element: String) -> String:
	return str({"nature":"plant", "bubble":"water"}.get(element, element))

static func matchup(attacker: String, defender: String) -> float:
	attacker = normalize(attacker)
	defender = normalize(defender)
	if attacker == defender:
		return NEUTRAL
	# A direct advantage takes precedence when the weakness is mutual.
	if WEAKNESS.get(defender) == attacker:
		return ADVANTAGE
	if WEAKNESS.get(attacker) == defender:
		return DISADVANTAGE
	return NEUTRAL

static func multiplier(primary: String, secondary: String, defender: String) -> float:
	var first := matchup(primary, defender)
	if secondary.is_empty() or secondary == primary:
		return first
	return first * PRIMARY_WEIGHT + matchup(secondary, defender) * (1.0 - PRIMARY_WEIGHT)

static func label(primary: String, secondary: String = "") -> String:
	return primary.capitalize() if secondary.is_empty() else primary.capitalize() + " + " + secondary.capitalize()

static func color(element: String) -> Color:
	return Color(TINT.get(normalize(element), TINT["neutral"]))
