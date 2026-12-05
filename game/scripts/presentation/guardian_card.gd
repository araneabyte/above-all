extends Button

const Art = preload("res://scripts/presentation/fantasy_art.gd")
const Palette = preload("res://scripts/presentation/mobile_theme.gd")

var portrait: Texture2D
var primary: Color
var secondary: Color
var landscape_seed: int
var frame: StyleBoxFlat

func setup(artwork: Texture2D, title: String, elements: String, status: String, gate: String,
		first: Color, second: Color, variant: int) -> void:
	portrait = artwork
	primary = first
	secondary = second
	landscape_seed = variant
	custom_minimum_size = Vector2(0, 260)
	size_flags_horizontal = SIZE_EXPAND_FILL
	accessibility_name = "%s, %s, %s" % [title, elements, status]
	accessibility_description = gate
	frame = Palette.frame(Color("#26213B"), Color("#B78953"), 13)
	frame.set_border_width_all(2)
	var clear := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, clear)
	var captions := VBoxContainer.new()
	captions.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(captions)
	captions.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	captions.offset_left = 8
	captions.offset_right = -8
	captions.offset_top = 159
	captions.offset_bottom = -8
	captions.add_theme_constant_override("separation", 2)
	var heading := _caption(captions, title, 18, Palette.TEXT)
	Palette.heading(heading)
	_caption(captions, elements, 13, Color("#DFD6F2"))
	_caption(captions, status, 15, Color("#FFCE79"))
	if not gate.is_empty():
		_caption(captions, gate, 12, Color("#DFD6F2"))
	for event in [mouse_entered, mouse_exited, focus_entered, focus_exited, button_down, button_up]:
		event.connect(queue_redraw)

func _caption(parent: Control, copy: String, font_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	parent.add_child(label)
	return label

func _draw() -> void:
	if frame == null:
		return
	draw_style_box(frame, Rect2(Vector2.ZERO, size))
	var scene := Rect2(8, 8, size.x - 16, 144)
	var moon := Vector2(size.x * (0.35 + 0.14 * (landscape_seed % 3)), 48)
	var rim := Color("#DFB275") if not has_focus() else Color("#FFE4AC")
	var sky := Color("#252249").lerp(primary, 0.36)
	var horizon := Color("#6C5180").lerp(secondary, 0.47)
	if is_hovered() or has_focus():
		sky = sky.lightened(0.14)
		horizon = horizon.lightened(0.13)
	Art.wash(self, scene, sky, horizon)
	Art.halo(self, moon, 33, Color(secondary.lightened(0.63), 0.69))
	for i in range(7):
		var x := scene.position.x + scene.size.x * (0.10 + ((i * 23 + landscape_seed * 9) % 83) * 0.01)
		var y := 21.0 + (i * 41 + landscape_seed * 11) % 68
		Art.glint(self, Vector2(x, y), 2 + i % 3, Color(Palette.TEXT, 0.70))
	for row in range(2):
		var ridge := PackedVector2Array([Vector2(scene.position.x, scene.end.y)])
		for i in range(9):
			var y := minf(scene.end.y - 2.0, 108.0 + row * 16 + (i * (15 + landscape_seed) % 23) - sin((i + row) * 2.1) * 12)
			ridge.append(Vector2(scene.position.x + scene.size.x * i / 8.0, y))
		ridge.append(scene.end)
		draw_colored_polygon(ridge, sky.darkened(0.26 + row * 0.16))
	if portrait != null:
		var dimensions := portrait.get_size()
		dimensions *= minf(139.0 / dimensions.y, (scene.size.x - 4.0) / dimensions.x)
		var center := scene.get_center() + Vector2(0, 2 if is_pressed() else 0)
		draw_texture_rect(portrait, Rect2(center - dimensions * 0.5, dimensions), false)
	draw_rect(scene, Color(rim, 0.72), false, 1)
	for side in [scene.position.x, scene.end.x]:
		for y in [scene.position.y, scene.end.y]:
			Art.diamond(self, Vector2(side, y), 5, rim, 0.78)
	Art.diamond(self, Vector2(size.x * 0.5, scene.end.y), 6, rim, 0.95)
