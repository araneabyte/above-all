extends Button

const Palette = preload("res://scripts/presentation/mobile_theme.gd")
const Art = preload("res://scripts/presentation/fantasy_art.gd")
const COLORS := ["#CF7755", "#976FCE", "#478F81", "#C08A4D", "#5B9471", "#6652A0"]
const LABELS := ["Store", "Events", "Characters", "Ranks", "Quests", "Raids"]
const IDS := ["store", "events", "characters", "ranks", "quests", "raids"]

var bank: RefCounted
var kind := 0
var has_reward := false
var motion := true
var age := 0.0
var press_amount := 0.0
var label_plate := Palette.frame(Color("#2B4B5C"), Color("#DBB77D"), 9)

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
	var next := move_toward(press_amount, float(is_pressed()), delta / 0.12) if motion else float(is_pressed())
	var bobbing := motion and not is_pressed()
	if bobbing:
		age += delta
	if bobbing or press_amount != next:
		press_amount = next
		queue_redraw()

func _draw() -> void:
	var bob := sin(age * (1.7 + kind * 0.1) + kind * 1.4) * 4.0 if motion else 0.0
	var emphasis := 1.0 - pow(1.0 - press_amount, 3.0)
	var anchor := Vector2(size.x * 0.5, 45 + bob)
	var accent := Color(COLORS[kind]).lightened(emphasis * 0.19)
	var zoom := 1.0 + 0.12 * emphasis
	if has_focus():
		draw_arc(anchor, 49, 0, TAU, 32, Color("#FFF1B3"), 2, true)
	Art.oval(self, Vector2(anchor.x + 3, 88), Vector2(40 - bob, 8), Color("#24465D", 0.16))
	if emphasis > 0.0:
		draw_circle(anchor, 48, Color(Palette.GOLD, 0.24 * emphasis), true, -1, true)
		draw_arc(anchor, 48, 0, TAU, 40, Color(Palette.GOLD, 0.9 * emphasis), 2, true)
	if bank == null or not bank.paint(self, "island_" + IDS[kind], "idle", floori(age * 60), anchor + Vector2(0, 7), Vector2(96, 94) * zoom):
		draw_set_transform(anchor, 0.0, Vector2.ONE * zoom)
		_draw_island(accent)
		draw_set_transform(Vector2.ZERO)
	var label: String = LABELS[kind]
	var font := Palette.display_font()
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var x := (size.x - width) * 0.5
	draw_style_box(label_plate, Rect2(x - 10, 86, width + 20, 24))
	draw_string(font, Vector2(x, 102), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.TEXT)
	if has_reward:
		var marker := Vector2(size.x - 14, 16)
		draw_circle(marker, 9, Color("#2B4B5C"), true, -1, true)
		draw_circle(marker, 7, Palette.GOLD, true, -1, true)
		Art.glint(self, marker, 5, Palette.TEXT)

func _draw_island(accent: Color) -> void:
	var stone := Color("#3B5F68").lerp(accent, 0.28)
	var grass := Color("#94C678").lerp(accent, 0.24)
	_poly([Vector2(-47, 8), Vector2(-38, 25), Vector2(-15, 40), Vector2(0, 47),
		Vector2(18, 38), Vector2(39, 24), Vector2(47, 9), Vector2(21, 3), Vector2(-24, 2)], stone)
	_poly([Vector2(-40, 14), Vector2(-19, 21), Vector2(-15, 40), Vector2(-35, 27)], Color("#597A7F"))
	_poly([Vector2(-7, 21), Vector2(20, 19), Vector2(15, 37), Vector2(0, 47)], Color("#4B656F"))
	_poly([Vector2(20, 19), Vector2(47, 9), Vector2(39, 24), Vector2(18, 38)], Color("#5B7E78"))
	Art.oval(self, Vector2(0, 8), Vector2(46, 14), Color("#3E8169"))
	Art.oval(self, Vector2(-1, 5), Vector2(44, 11), grass)
	Art.oval(self, Vector2(2, 4), Vector2(26, 7), Color("#BBD588"))
	Art.oval(self, Vector2(0, 7), Vector2(25, 5), Color("#547F6A", 0.34))
	for i in range(3):
		var x := -27.0 + i * 26.0
		draw_polyline(PackedVector2Array([Vector2(x, 15), Vector2(x + 6, 22), Vector2(x + 5, 31 - absf(x) * 0.19)]),
			Color(stone.lightened(0.25), 0.61), 1, true)
	if kind in [2, 4]:
		draw_polyline(PackedVector2Array([Vector2(22, 6), Vector2(29, 14), Vector2(25, 26), Vector2(23, 37)]),
			Color("#C0EBE3", 0.83), 3, true)
	_draw_landmark(accent)
	for side in [-1, 1]:
		var x := int(side) * (33 + kind % 2 * 4)
		draw_circle(Vector2(x, 4), 4.5, Color("#4F966F"), true, -1, true)
		draw_circle(Vector2(x - 2, 2), 3, Color("#B6D879"), true, -1, true)
		draw_line(Vector2(x + 2, 12), Vector2(x + 4, 22), Color("#70A875"), 1.5, true)
		Art.diamond(self, Vector2(x * 0.57, 26), 3.5, Color("#9BB7A3"), 0.75)

func _draw_landmark(accent: Color) -> void:
	match kind:
		0:
			_poly([Vector2(-25, -13), Vector2(24, -13), Vector2(22, 10), Vector2(-23, 10)], Color("#FFE8B2"))
			draw_rect(Rect2(4, -9, 13, 19), Color("#94664B"))
			draw_rect(Rect2(-18, -7, 16, 12), Color("#356F76"))
			draw_line(Vector2(-11, -7), Vector2(-11, 5), Palette.TEXT, 1)
			_poly([Vector2(-32, -13), Vector2(-24, -34), Vector2(19, -34), Vector2(31, -13)], accent)
			for x in [-22, -8, 7, 22]:
				draw_line(Vector2(x * 0.70, -33), Vector2(x, -14), Color("#FFE6B7"), 5, true)
			draw_line(Vector2(-29, -13), Vector2(29, -13), accent.darkened(0.26), 2, true)
		1:
			draw_dashed_line(Vector2(-29, -26), Vector2(28, -16), Color("#FFF3C3"), 1, 5)
			for x in [-23, 0, 22]:
				var tip := Vector2(x, -22 + x * 0.11)
				_poly([tip, tip + Vector2(9, 1), tip + Vector2(5, 9)], accent.lightened(0.28))
			_crystal(Vector2(1, -15), 23, accent)
			_crystal(Vector2(-23, -1), 10, Color("#5DBFA8"))
			_crystal(Vector2(23, 0), 12, Color("#E68CBC"))
		2:
			draw_rect(Rect2(-28, 4, 56, 6), Color("#83A496"))
			for x in [-22, 22]:
				draw_rect(Rect2(x - 5, -19, 10, 24), Color("#E8D6A9"))
				_poly([Vector2(x - 9, -18), Vector2(x, -33), Vector2(x + 9, -18)], accent)
			draw_rect(Rect2(-16, -21, 32, 26), Color("#F2E0BD"))
			_poly([Vector2(-22, -20), Vector2(0, -43), Vector2(22, -20)], accent.darkened(0.13))
			draw_line(Vector2(-21, -20), Vector2(0, -41), Color("#A5DBB8"), 2, true)
			draw_rect(Rect2(-7, -5, 14, 10), Color("#506978"))
			draw_circle(Vector2(0, -5), 7, Color("#506978"), true, -1, true)
			_crystal(Vector2(0, -25), 5, Palette.GOLD)
		3:
			draw_arc(Vector2(-18, -15), 11, 0, TAU, 24, accent.darkened(0.21), 4, true)
			draw_arc(Vector2(18, -15), 11, 0, TAU, 24, accent.darkened(0.21), 4, true)
			draw_rect(Rect2(-4, -4, 8, 14), accent.darkened(0.14))
			draw_rect(Rect2(-16, 6, 32, 6), Color("#92684E"))
			_poly([Vector2(-20, -32), Vector2(20, -32), Vector2(14, -9),
				Vector2(3, -1), Vector2(-6, -3), Vector2(-15, -11)], Palette.GOLD)
			_poly([Vector2(-20, -32), Vector2(-10, -30), Vector2(-9, -12), Vector2(-4, -3), Vector2(-15, -11)], Color("#F6DD86"))
			Art.glint(self, Vector2(2, -18), 8, Palette.TEXT)
		4:
			for x in [-22, 22]:
				draw_line(Vector2(x, -21), Vector2(x, 11), accent.darkened(0.32), 5, true)
			_poly([Vector2(-31, -17), Vector2(-23, -34), Vector2(23, -34), Vector2(31, -17)], accent)
			draw_line(Vector2(-22, -33), Vector2(23, -33), Color("#AAC68A"), 2, true)
			draw_rect(Rect2(-21, -18, 42, 22), Color("#936D52"))
			draw_rect(Rect2(-18, -15, 36, 17), Color("#FFE1AC"))
			for y in [-11, -6, -1]:
				draw_line(Vector2(-10, y), Vector2(11 if y < -1 else 3, y), Color("#A9855C"), 1.5, true)
		5:
			draw_rect(Rect2(-26, 0, 52, 7), Color("#878190"))
			draw_circle(Vector2(0, -14), 25, accent.darkened(0.31), true, -1, true)
			draw_arc(Vector2(0, -14), 24, PI, TAU, 30, accent.lightened(0.34), 5, true)
			draw_arc(Vector2(0, -14), 20, 0, TAU, 36, Color("#B69BDF"), 2.5, true)
			draw_arc(Vector2(0, -14), 15, 0.1, 5.0, 27, Color("#70CCC2"), 2, true)
			_crystal(Vector2(0, -14), 8, Color("#E8C9FF"))
			Art.glint(self, Vector2(15, -28), 5, Palette.TEXT)

func _crystal(at: Vector2, extent: float, tint: Color) -> void:
	Art.diamond(self, at, extent, tint.darkened(0.11))
	_poly([at - Vector2(0, extent), at + Vector2(extent * 0.52, 0),
		at + Vector2(0, extent), at + Vector2(2, 0)], tint.lightened(0.33))

func _poly(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
