extends RefCounted

const CATEGORIES := ["Guardians", "Pets", "Skins", "Mystic Fruits", "Boosts"]
# Shared offer IDs mirror the staged server catalog. The server owns all prices and settlement.
const OFFERS := [
	["pet_mouse",1,"Mouse","Gems",24,"companion_mouse"],
	["pet_dog",1,"Dog","Gems",36,"companion_dog"],
	["pet_capybara",1,"Capybara","Gems",54,"companion_capybara"],
	["skin_mouse_twilight",2,"Twilight Mouse","Gems",32,"companion_mouse"],
	["fruit",3,"Mystic Fruit","Gems",18,"fruit_common"],
	["boost_double_coins",4,"Double Coins","Raid Tokens",4,"coin"],
	["boost_double_score",4,"Double Score","Raid Tokens",4,"star"],
	["boost_double_xp",4,"Double XP","Raid Tokens",4,"xp_orb"],
	["boost_rare_drops",4,"Rare Drop Chance","Raid Tokens",5,"fruit_rare"],
	["boost_head_start",4,"Head Start","Raid Tokens",5,"meteor"],
	["boost_extra_revive",4,"Additional Revive","Raid Tokens",6,"heart"],
	["boost_boss_reward",4,"Boss Reward Boost","Raid Tokens",6,"boss_chest"],
]
const SEPARATE_SCORES := ["double_score","head_start","extra_revive","double_coins","double_xp","rare_drops","boss_reward"]

static func offer(id: String) -> Array:
	for row in OFFERS:
		if row[0] == id:
			return row
	return []
