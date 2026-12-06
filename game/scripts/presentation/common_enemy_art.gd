extends RefCounted
# Visual-only common enemy roster. No combat RNG or collision changes.
const ATLAS = preload("res://assets/common_enemies/atlas.webp")
const TILE := 44
const ROSTER := ["green_dragon", "electric_beetle", "pufferfish", "cyclops_bat", "pumpkin", "carnivorous_flower", "blue_dragon", "slime", "clock_golem", "arcane_bat", "armored_turtle"]

static func supports(kind: String) -> bool:
	return kind == "normal" or kind == "armored"

static func variant(enemy: Dictionary) -> int:
	if str(enemy.get("kind", "")) == "armored":
		return 10
	return posmod(int(enemy.get("id", 0)) + int(enemy.get("row", 0)), ROSTER.size())

static func paint(canvas: CanvasItem, enemy: Dictionary, p: Vector2, radius: float, elapsed: int, motion: bool) -> bool:
	if not supports(str(enemy.get("kind", ""))):
		return false
	var index := variant(enemy)
	var phase := float(elapsed) * 0.21 + float(index) * 0.62 if motion else 0.0
	var wave := sin(phase) if motion else 0.0
	var size := Vector2.ONE * radius * 2.48
	var scale := Vector2(1.0 + 0.025 * wave, 1.0 - 0.035 * wave)
	if index == 7 or index == 2:
		scale = Vector2(1.0 + 0.065 * wave, 1.0 - 0.085 * wave)
	var turn := 0.0
	if motion and index in [0, 3, 6, 9]:
		turn = wave * 0.035
	var flash := clampf(float(enemy.get("flash", 0)) / 4.0, 0.0, 1.0)
	if flash > 0.0 and motion:
		scale *= Vector2(1.0 + flash * 0.07, 1.0 - flash * 0.09)
	var tint := Color(1.0 + 0.55 * flash, 1.0 + 0.55 * flash, 1.0 + 0.55 * flash, 1.0)
	var region := Rect2(Vector2((index % 4) * TILE, floori(float(index) / 4.0) * TILE), Vector2.ONE * TILE)
	canvas.draw_set_transform(p, turn, scale)
	canvas.draw_texture_rect_region(ATLAS, Rect2(-size * 0.5, size), region, tint, false, true)
	canvas.draw_set_transform(Vector2.ZERO)
	return true
