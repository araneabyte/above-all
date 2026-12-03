extends RefCounted

const Profile = preload("res://scripts/progression/profile.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
const START := 1796256000

class Journal extends Profile:
	func save_profile() -> bool:
		return true

static func run(days: int, plays: int, frequency: int, tier: int, seed: int) -> Dictionary:
	var progress := Journal.new()
	progress.path = "user://economy_simulation_" + Crypto.new().generate_random_bytes(12).hex_encode()
	progress.load_profile()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var deck := _sample_flights(tier, seed)
	var collected := 0
	var spent := 0
	var found_fruit := 0
	var opened_fruit := 0
	var upgrades := 0
	var first_unlock := {}
	var number := 0
	var last_exp := 0
	for day in range(1,clampi(days,1,90)+1):
		if (day-1)%7>=clampi(frequency,1,7):
			continue
		var now := START + day*86400
		var before := int(progress.data["coins"])
		var old_fruit := int(progress.data["eggs"])
		if not progress.data["quest"].is_empty() and progress.quest_action(now):
			last_exp += 1
		for i in range(clampi(plays,1,12)):
			var sample: Dictionary = deck[rng.randi_range(0,deck.size()-1)]
			number += 1
			progress.settle("sim_%d" % number,sample["score"],sample["coins"],sample["energy"],false,"fairy",
				progress.flight_families(),sample["wave"],sample["ticks"],{},sample["stats"].merged({"now":now}))
			progress.data["outbox"].clear()
		for goal in Profile.MILESTONES:
			progress.claim_milestone(goal["id"])
		for goal in Profile.period_objectives():
			progress.claim_objective(goal["id"],now)
		collected += int(progress.data["coins"])-before
		found_fruit += int(progress.data["eggs"])-old_fruit
		before = int(progress.data["coins"])
		for item in Catalog.CHARACTERS:
			if progress.unlock_premium(str(item["id"])):
				first_unlock[item["id"]] = day
		if progress.upgrade_damage("fairy"):
			upgrades += 1
		while int(progress.data["eggs"])>0 and progress.hatch(rng):
			opened_fruit += 1
		# Prefer the equipped families for expedition XP. The second-slot candidate
		# stays equipped long enough to reach the evolution threshold.
		var current := progress.flight_instances()
		if number%3==0 or str(current[1]).is_empty():
			for uid in progress.data["crew_instances"]:
				var unit: Dictionary = progress.data["crew_instances"][uid]
				if uid!=current[0] and int(unit["stage"])==1 and int(unit["xp"])<Profile.XP_CAPS[0]:
					current[1] = uid
					break
		progress.select_loadout("fairy",current,false)
		for family in progress.data["pets"].keys():
			progress.evolve(family)
		for slot in progress.flight_instances():
			if not str(slot).is_empty() and not progress.data["crew_instances"].has(slot):
				push_error("Simulation crew assignment disappeared.")
		progress.quest_action(now,"fairy",progress.flight_instances(),"voyage" if tier==2 else ("survey" if tier==1 else "patrol"))
		spent += before-int(progress.data["coins"])
	var evolved := 0
	var companion_level := 0
	for unit in progress.data["crew_instances"].values():
		if int(unit["stage"])>1:
			evolved += 1
		companion_level = maxi(companion_level,progress.companion_level(unit))
	return {"days":days,"flights":number,"coins_earned":collected,"coins_spent":spent,"coins_balance":progress.data["coins"],
		"guardian_level":1+progress.practice_damage("fairy"),"guardian_upgrades":upgrades,
		"highest_companion_level":companion_level,"evolved_companions":evolved,"guardians":progress.data["owned"].size(),
		"guardian_roster":Catalog.CHARACTERS.size(),"companion_families":progress.data["pets"].size(),
		"companion_roster":Catalog.PETS.size(),"fruit_found":found_fruit,"fruit_opened":opened_fruit,
		"expeditions_completed":last_exp,"unlock_days":first_unlock}

static func _sample_flights(tier: int, seed: int) -> Array:
	var profile_index := clampi(tier,0,2)
	var samples := []
	for sample in range(6):
		var world := Combat.new()
		world.configure("fairy",["spark","wisp"],{},profile_index*2,false)
		world.reset(seed+sample*13)
		var player := Vector2(240,700)
		for tick in range([840,1650,2800][profile_index]):
			if tick%([7,3,1][profile_index])==0:
				player = Bot.choose(world,player)
			world.step(player)
			if world.defeated:
				break
		samples.append({"score":world.score,"coins":world.coins,"energy":world.energy,"wave":world.wave,"ticks":world.ticks,
			"stats":{"kills":world.enemy_kills,"bosses":world.bosses_defeated,"formations":world.formations_cleared}})
	return samples
