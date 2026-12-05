extends RefCounted
# Local evidence format; NEVER trust a client replay or score without server validation.
const Combat = preload("res://scripts/combat/combat_world.gd")
const RULESET := "flight-0.9.2"
const PRIOR_ROSTER_RULESET := "flight-0.10.0"
const BALANCED_ROSTER_RULESET := "flight-0.10.1"
const LAYERED_ROSTER_RULESET := "flight-0.10.2"
const ROSTER_RULESET := "flight-0.10.3"
const EXPANDED_RULESET := "flight-0.11.0"
const SURVIVAL_RULESET := "flight-0.12.0"
const LOCAL_ROSTER_RULESETS := [PRIOR_ROSTER_RULESET, BALANCED_ROSTER_RULESET, LAYERED_ROSTER_RULESET, ROSTER_RULESET, EXPANDED_RULESET, SURVIVAL_RULESET]
const MAX_TICKS: int = Combat.RANKED_TICKS
const START := Vector2(240,700)
var config: Dictionary = {}
var frames: Array = []
var overflow: bool = false

static func ruleset_for(world: RefCounted) -> String:
	if world.survival_flight:
		return SURVIVAL_RULESET
	if world.expanded_flight:
		return EXPANDED_RULESET
	if world.continuous_roster:
		return ROSTER_RULESET
	if world.layered_roster:
		return LAYERED_ROSTER_RULESET
	if world.balanced_roster:
		return BALANCED_ROSTER_RULESET
	return PRIOR_ROSTER_RULESET if world.original_roster else RULESET

func begin(seed_value: int, world: RefCounted) -> void:
	config={"ruleset":ruleset_for(world),"seed":seed_value,"character":world.character_id,"pets":world.pet_ids.duplicate(),"stages":world.pet_stages.duplicate(),"damage":world.permanent_damage,"assist":world.assisted,"relief":world.assist_relief}
	if world.raid_boss>=0:
		config["raid_boss"]=world.raid_boss
	if world.expanded_flight and world.bonus_eligible:
		config["bonus_eligible"] = true
	if world.ranked:
		config["ranked"]=true
	frames.clear()
	overflow=false

func append_frame(p: Vector2, skill: bool) -> void:
	if frames.size()>=MAX_TICKS:
		overflow=true
		return
	frames.append([p.x,p.y,skill])

static func summary(world: RefCounted) -> Dictionary:
	var result := {"score":world.score,"coins":world.coins,"energy":world.energy,"wave":world.wave,"bosses":world.bosses_defeated,"ticks":world.ticks,"defeated":world.defeated}

	if world.survival_flight:
		result.merge({"base_lives":world.base_lives, "grace":int(world.effects.get("grace",0)),
			"last_heal":world.heal_tick, "spare_life":world.spare_life, "capy_heart":world.capy_heart,
			"capy_shield":int(world.effects.get("capy_shield",0)), "capy_shield_used":world.capy_shield_used})
	return result

func export_run(world: RefCounted) -> Dictionary:
	if overflow:
		return {}
	return {"config":config.duplicate(true),"frames":frames.duplicate(true),"result":summary(world)}

static func verify(record: Dictionary) -> Dictionary:
	var spec: Variant = record.get("config",{})
	var inputs: Variant = record.get("frames",[])
	var expected: Variant = record.get("result",{})
	if not spec is Dictionary or not inputs is Array or not expected is Dictionary:
		return {"ok":false,"reason":"format"}
	var ruleset: Variant = spec.get("ruleset")
	var modern: bool = ruleset in LOCAL_ROSTER_RULESETS
	if (ruleset != RULESET and not modern) or (modern and spec.get("ranked", false)) or inputs.size()>MAX_TICKS:
		return {"ok":false,"reason":"ruleset_or_length"}
	var world := Combat.new()
	var expanded: bool = ruleset in [EXPANDED_RULESET, SURVIVAL_RULESET]
	var continuous: bool = expanded or ruleset == ROSTER_RULESET
	var layered: bool = continuous or ruleset == LAYERED_ROSTER_RULESET
	world.configure(str(spec.get("character","fairy")), spec.get("pets",[]), spec.get("stages",{}),
		int(spec.get("damage",0)), bool(spec.get("assist",false)), float(spec.get("relief",0.0)),
		int(spec.get("raid_boss",-1)), bool(spec.get("ranked",false)), modern, ruleset != PRIOR_ROSTER_RULESET,
		layered, continuous, expanded, ruleset == SURVIVAL_RULESET)
	if not spec.get("bonus_eligible", false) is bool:
		return {"ok":false,"reason":"bonus_eligibility"}
	world.bonus_eligible = world.expanded_flight and world.raid_boss < 0 and bool(spec.get("bonus_eligible", false))
	world.reset(int(spec.get("seed",0)))
	var prev := START
	for frame in inputs:
		if not frame is Array or frame.size()!=3 or world.defeated:
			return {"ok":false,"reason":"frame"}
		if not (frame[0] is float or frame[0] is int) or not (frame[1] is float or frame[1] is int) or not frame[2] is bool:
			return {"ok":false,"reason":"frame_type"}
		var p := Vector2(float(frame[0]),float(frame[1]))
		if not p.is_finite() or p.x<24 or p.x>456 or p.y<106 or p.y>822 or p.distance_to(world.drift_position(prev))>world.steering_speed()*Combat.DT+0.005:
			return {"ok":false,"reason":"movement"}
		if frame[2]:
			world.activate_skill()
		world.step(p)
		prev=p
	var actual := summary(world)
	for k in actual:
		if not expected.has(k) or expected[k]!=actual[k]:
			return {"ok":false,"reason":"result_mismatch","actual":actual}
	actual["boss_damage"]=world.boss_damage
	return {"ok":true,"actual":actual}
