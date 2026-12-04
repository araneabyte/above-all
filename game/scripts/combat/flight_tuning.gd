extends RefCounted
## Independent candidate tuning, not recovered EverWing constants.
const COMPANION_INTERVAL: int=6
const RAPID_COMPANION_INTERVAL: int=5
const WARNING_TICKS: int=75
const LOCK_TICKS: int=35
const FIRST_ROW_TICK: int=30

static func companion_interval(role: String) -> int:
	return RAPID_COMPANION_INTERVAL if role=="rapid" else COMPANION_INTERVAL

static func row_interval(cleared: int) -> int:
	return maxi(84,150-5*mini(14,maxi(0,cleared)))

static func meteor_interval(cleared: int) -> int:
	return maxi(210,420-22*mini(10,maxi(0,cleared)))

static func meteor_speed(cleared: int) -> float:
	return minf(820.0,490.0+32.0*maxi(0,cleared))

static func enemy_tier(wave: int, cleared: int) -> int:
	return mini(60,1+floori(float(maxi(0,wave-1))/4.0)+maxi(0,cleared))

static func enemy_speed(tier: int, cleared: int) -> float:
	return minf(305.0,104.0+float(tier)*5.0+float(maxi(0,cleared))*9.0)

static func boss_hp(count: int) -> int:
	var n:=clampi(count,1,100)
	# Candidate endurance curve, not measured original game values.
	return mini(16000,260+65*n+6*maxi(0,n-4)*mini(50,maxi(0,n-4)))

static func practice_boss_hp(base: int, cleared: int, assist: float) -> int:
	return roundi((base + mini(18, cleared)*17 + mini(25, maxi(0, cleared-18))*8) * (1.0-assist*0.25))

static func boss_interval(pattern: String,count: int,phase_two: bool,relief: float) -> int:
	var base: int=int({"spread":108,"arc":102,"split":110,"summon":126,"ice":118,"freeze":108,"mechanical":114,"labyrinth":108}.get(pattern,108))
	return maxi(66,base-3*mini(14,maxi(0,count-1))-(16 if phase_two else 0))+roundi(80.0*clampf(relief,0.0,0.45))

static func hostile_speed_factor(cleared: int) -> float:
	return minf(1.55,1.0+0.045*maxi(0,cleared))

static func environment(cleared: int) -> int:
	return floori(float(maxi(0,cleared))/3.0)
