extends Button

const Palette = preload("res://scripts/presentation/mobile_theme.gd")
const COLORS := ["#D99268", "#7465CE", "#699E6C", "#B18264", "#E0AE59", "#6056A1"]
const LABELS := ["Store", "Events", "Characters", "Ranks", "Quests", "Raids"]

const IDS := ["store","events","characters","ranks","quests","raids"]
var bank: RefCounted
var kind := 0
var has_reward := false
var motion := true
var age := 0.0
var press_amount := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(106, 112)
	size = custom_minimum_size
	flat = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	accessibility_name = LABELS[kind]
	tooltip_text = LABELS[kind]

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var next := move_toward(press_amount, float(is_pressed()), delta / 0.12)
	var bobbing := motion and not is_pressed()
	if bobbing:
		age += delta
	if bobbing or press_amount != next:
		press_amount = next
		queue_redraw()

func _draw() -> void:
	var bob := sin(age * (1.7 + kind * 0.1) + kind * 1.4) * 4.0 if motion else 0.0
	var emphasis := 1.0 - pow(1.0 - press_amount, 3.0)
	var anchor := Vector2(size.x * 0.5, 52 + bob)
	var accent := Color(COLORS[kind]).lightened(emphasis * 0.19)
	draw_set_transform(anchor, 0.0, Vector2.ONE * (1.0 + 0.12 * emphasis))
	if emphasis > 0.0:
		draw_circle(Vector2(0, -3), 47, Color(Palette.GOLD, 0.19 * emphasis), true, -1, true)
		draw_arc(Vector2(0, -3), 47, 0, TAU, 40, Color(Palette.GOLD, 0.8 * emphasis), 2, true)
	if bank == null or not bank.paint(self,"island_"+IDS[kind],"idle",floori(age*60),anchor,Vector2(96,94)*(1.0+0.12*emphasis)):
		_poly([Vector2(-45, 11), Vector2(41, 10), Vector2(32, 27), Vector2(9, 45),
			Vector2(-13, 45), Vector2(-34, 29)], Color("#66938C"))
		_poly([Vector2(-45, 11), Vector2(41, 10), Vector2(19, 23), Vector2(-7, 28),
			Vector2(-36, 20)], Color("#8CC181"))
		_poly([Vector2(-13, 30), Vector2(4, 27), Vector2(9, 44), Vector2(-5, 48)], Color("#527A7D"))
		_draw_landmark(accent)
	draw_set_transform(Vector2.ZERO)
	var label: String = LABELS[kind]
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var caption := Vector2((size.x - width) * 0.5, 105)
	draw_string_outline(font, caption, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Palette.TEXT)
	draw_string(font, caption, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.INK)
	if has_reward:
		draw_circle(Vector2(size.x - 17, 19), 8, Palette.TEXT, true, -1, true)
		draw_circle(Vector2(size.x - 17, 19), 5, Palette.GOLD, true, -1, true)

func _draw_landmark(accent: Color) -> void:
	match kind:
		0:
			draw_rect(Rect2(-25, -12, 50, 27), Palette.TEXT)
			draw_rect(Rect2(-18, -5, 12, 14), Palette.JADE)
			draw_rect(Rect2(6, -5, 12, 20), accent.darkened(0.18))
			_poly([Vector2(-32, -11), Vector2(-24, -32), Vector2(24, -32), Vector2(32, -11)], accent)
			for x in [-21, -7, 7, 21]:
				draw_line(Vector2(x * 0.78, -30), Vector2(x, -12), Palette.TEXT, 4, true)
		1:
			_crystal(Vector2(1, -17), 21, accent)
			_crystal(Vector2(-22, 0), 12, Palette.JADE)
			_crystal(Vector2(22, 3), 10, Color("#A5A5DF"))
		2:
			draw_rect(Rect2(-26, 6, 52, 9), Color("#BCD4AA"))
			draw_rect(Rect2(-20, -14, 40, 23), Palette.TEXT)
			_poly([Vector2(-31, -12), Vector2(0, -39), Vector2(31, -12)], accent)
			draw_arc(Vector2(0, 5), 8, PI, TAU, 18, Color("#4C6274"), 4, true)
			_crystal(Vector2(0, -19), 5, Palette.GOLD)
		3:
			draw_arc(Vector2(-18, -16), 10, 0, TAU, 20, accent, 4, true)
			draw_arc(Vector2(18, -16), 10, 0, TAU, 20, accent, 4, true)
			draw_rect(Rect2(-3, -4, 6, 15), accent.darkened(0.18))
			draw_rect(Rect2(-13, 9, 26, 6), accent)
			_poly([Vector2(-19, -30), Vector2(19, -30), Vector2(14, -7), Vector2(0, 1),
				Vector2(-14, -7)], Palette.GOLD)
			_crystal(Vector2(0, -18), 7, Palette.TEXT)
		4:
			draw_line(Vector2(-18, -14), Vector2(-18, 16), accent.darkened(0.25), 6, true)
			draw_line(Vector2(18, -14), Vector2(18, 16), accent.darkened(0.25), 6, true)
			draw_rect(Rect2(-27, -30, 54, 34), accent)
			draw_rect(Rect2(-20, -25, 40, 24), Palette.TEXT)
			for y in [-19, -12, -5]:
				draw_line(Vector2(-13, y), Vector2(12 if y < -5 else 2, y), accent, 2, true)
		5:
			draw_circle(Vector2(0, -10), 24, accent.darkened(0.3), true, -1, true)
			draw_arc(Vector2(0, -10), 23, 0, TAU, 32, accent.lightened(0.25), 5, true)
			draw_arc(Vector2(0, -10), 16, 0.7, 4.7, 24, Palette.JADE, 2, true)
			_crystal(Vector2(1, -10), 7, Palette.TEXT)

func _crystal(at: Vector2, extent: float, tint: Color) -> void:
	var tip := Vector2(0, extent)
	var edge := Vector2(extent * 0.55, 0)
	_poly([at - tip, at + edge, at + tip, at - edge], tint)
	_poly([at - tip, at, at + tip, at - edge], tint.lightened(0.32))

func _poly(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
