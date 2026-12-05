extends Control

const Palette = preload("res://scripts/presentation/mobile_theme.gd")
const Art = preload("res://scripts/presentation/fantasy_art.gd")

var avatar_texture: Texture2D
var coin_texture: Texture2D
var best := 0
var coins := 0
var remaining_seconds := -1
var skill_fill := -1
var skill_state := ""
var plaque := Palette.frame(Color(Palette.NIGHT, 0.93), Color("#BE9A69"), 15)

func reset() -> void:
	best = 0
	coins = 0
	remaining_seconds = -1
	skill_fill = -1
	skill_state = ""
	queue_redraw()

func sync(world: RefCounted, previous_best: int, seconds: int = -1) -> void:
	var next_best := maxi(0, previous_best)
	var next_coins := int(world.coins)
	var next_fill := -1
	var next_state := ""
	var effect: String = {"ascendant": "rush", "echo": "echo", "glacier": "slow", "rebound": "blade"}.get(world.character_id, "")
	if not effect.is_empty():
		next_fill = clampi(world.charge, 0, 10)
		var active: bool = not world.blade.is_empty() if effect == "blade" else world.active(effect)
		next_state = "Active" if active else ("Charging" if next_fill > 0 else "Depleted")
		if next_fill == 10 and not active:
			next_state = "Stored" if effect == "rush" and not world.rush_available() else "Ready"
	if best == next_best and coins == next_coins and remaining_seconds == seconds and skill_fill == next_fill and skill_state == next_state:
		return
	skill_fill = next_fill
	skill_state = next_state
	best = next_best
	coins = next_coins
	remaining_seconds = seconds
	queue_redraw()

func _draw() -> void:
	var body := ThemeDB.fallback_font
	var display := Palette.display_font()
	var avatar := Vector2(24, 23)
	var score := str(best)
	var score_size := 24 if score.length() < 8 else 19
	var score_width := display.get_string_size(score, HORIZONTAL_ALIGNMENT_LEFT, -1, score_size).x
	draw_style_box(plaque, Rect2(20, 2, 52 + maxf(39, score_width), 42))
	draw_circle(avatar, 22, Palette.NIGHT, true, -1, true)
	draw_circle(avatar, 19, Color("#476E7B"), true, -1, true)
	if avatar_texture != null:
		draw_texture_rect(avatar_texture, Rect2(avatar - Vector2(17, 17), Vector2(34, 34)), false)
	else:
		Art.diamond(self, avatar, 12, Palette.JADE, 0.78)
	draw_arc(avatar, 20, 0, TAU, 40, Color("#ECC687"), 2, true)
	draw_string(body, Vector2(52, 15), "BEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E4D3B5"))
	draw_string(display, Vector2(52, 35), score, HORIZONTAL_ALIGNMENT_LEFT, -1, score_size, Palette.TEXT)
	var value := str(coins)
	var width := display.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	var x := size.x - 42.0 - width
	draw_style_box(plaque, Rect2(x - 12.0, 4, 48.0 + width, 38))
	draw_string(display, Vector2(x, 32), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Palette.TEXT)
	var point := Vector2(size.x - 22, 23)
	if coin_texture != null:
		draw_texture_rect(coin_texture, Rect2(point - Vector2(14, 14), Vector2(28, 28)), false)
	else:
		draw_circle(point, 10, Palette.GOLD, true, -1, true)
		Art.diamond(self, point, 5, Palette.TEXT, 0.7)
	if skill_fill >= 0:
		var meter := Rect2(size.x - 101, 49, 97, 21)
		draw_style_box(plaque, meter)
		if skill_fill > 0:
			draw_rect(Rect2(meter.position + Vector2(7, 15), Vector2(skill_fill * 8.3, 2)), Color("#F4C476"))
		var ink := Color("#FCE0A2") if skill_state in ["Active", "Ready"] else Palette.TEXT
		draw_string(body, meter.position + Vector2(10, 13), skill_state, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ink)
	if remaining_seconds >= 0:
		var clock := "%d:%02d" % [remaining_seconds / 60, remaining_seconds % 60]
		var clock_width := display.get_string_size(clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var at := Vector2(size.x * 0.5 - clock_width * 0.5, 29)
		draw_string_outline(display, at, clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 4, Palette.NIGHT)
		draw_string(display, at, clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Palette.TEXT)
