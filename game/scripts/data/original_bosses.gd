extends RefCounted

const Elements = preload("res://scripts/data/elements.gd")
# Stable order for local trials. The last columns tune HP, projectile speed,
# idle cadence, tracking and recovery, in that order.
const ROSTER := [
	["octopus", "Octopus", "water", "Tentacle Slam", "ink", 66, 84, 0.019, 24, 32, 172, 220, 185, 32, 50],
	["tortoise", "Tortoise", "wind", "Neck Snap", "air", 70, 43, 0.010, 14, 28, 184, 261, 173, 30, 56],
	["jellyfish", "Jellyfish", "water", "Aerial Dive", "jelly", 57, 94, 0.023, 32, 60, 154, 191, 184, 37, 53],
	["fat_dragon", "Fat Dragon", "fire", "Focused Flame Sweep", "flame", 77, 64, 0.011, 42, 31, 208, 245, 193, 31, 61],
	["scorpio", "Scorpio", "earth", "Rising Spikes", "stinger", 65, 100, 0.015, 25, 34, 179, 265, 179, 29, 52],
	["black_cat", "Black Cat", "shadow", "Slice Rush", "claw", 53, 137, 0.028, 28, 31, 157, 280, 164, 26, 54],
	["banana_capybara", "Banana Capybara", "water", "Stun Saliva", "saliva", 70, 56, 0.012, 24, 30, 198, 216, 191, 34, 57],
	["frost_bear", "Frost Bear", "ice", "Frozen Field", "ice_crystal", 78, 61, 0.013, 106, 35, 215, 229, 197, 30, 64],
	["thornback_gorilla", "Thornback Gorilla", "plant", "Vine Trap", "thorn_seed", 76, 88, 0.016, 83, 32, 204, 231, 188, 28, 66],
	["thunder_butterfly", "Thunder Butterfly", "lightning", "Electric Wing Pulse", "spark", 59, 132, 0.026, 25, 34, 162, 273, 171, 27, 58],
	["toxic_toad", "Toxic Toad", "poison", "Toxic Pollution", "toxic_drop", 64, 104, 0.018, 128, 31, 193, 201, 195, 33, 55],
	["radiant_axolotl", "Radiant Axolotl", "light", "Flash Bloom", "light_orb", 59, 101, 0.017, 60, 30, 166, 237, 174, 31, 51],
	["steel_porcupine", "Steel Porcupine", "metal", "Iron Ball Rush", "quill", 65, 117, 0.022, 23, 32, 188, 254, 177, 29, 60],
	["astral_manta", "Astral Manta Ray", "gravity", "Gravity Vortex", "gravity_orb", 66, 124, 0.016, 98, 33, 181, 212, 187, 33, 56],
	["sonic_bat", "Sonic Bat", "sound", "Sonic Scream", "echo_wave", 50, 143, 0.032, 58, 34, 152, 249, 169, 28, 67],
]

static func at(slot: int) -> Dictionary:
	var row: Array = ROSTER[posmod(slot, ROSTER.size())]
	return {"pattern":row[0], "name":row[1], "element":row[2], "signature":row[3],
		"projectile":row[4], "size":row[5], "sway":row[6], "pace":row[7],
		"duration":row[8], "lock_ticks":row[9], "hp":row[10], "bolt_speed":row[11],
		"idle":row[12], "track":row[13], "recover":row[14], "weakness":Elements.WEAKNESS[row[2]]}

static func index(pattern: String) -> int:
	for i in range(ROSTER.size()):
		if ROSTER[i][0] == pattern:
			return i
	return -1
