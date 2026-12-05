extends RefCounted

# Body motion is offset from the simulation's attachment and collision anchors.
static func hover(tick: int, slot: int, motion: bool) -> Vector2:
	if not motion:
		return Vector2.ZERO
	var phase := tick * (0.13 if slot < 0 else 0.19) + (slot + 1) * 2.1
	return Vector2(0, sin(phase) * (2.2 if slot < 0 else 3.6))

static func recoil(age: int, motion: bool) -> Vector2:
	if not motion or age < 0 or age >= 5:
		return Vector2.ZERO
	return Vector2(0, (1.0 - age / 5.0) * 3.4)

static func bank(steering: float, slot: int, tick: int, motion: bool) -> float:
	if not motion:
		return 0.0
	return steering if slot < 0 else steering * 0.65 + sin(tick * 0.12 + slot * 2.8) * 0.045
