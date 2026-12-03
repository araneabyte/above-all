extends Control

const Island = preload("res://scripts/presentation/island_shortcut.gd")
const Palette = preload("res://scripts/presentation/mobile_theme.gd")
const ANCHORS := [Vector2(0.17, 0.28), Vector2(0.83, 0.33), Vector2(0.17, 0.46),
	Vector2(0.83, 0.51), Vector2(0.17, 0.64), Vector2(0.83, 0.69)]

var islands: Array[Button] = []
var bank: RefCounted
var profile_button: Button
var coin_label: Label
var heading: Label
var direction: Label
var settings: Button
var actions: Tween
var field := Rect2(0, 0, 480, 854)
var open := true

func setup(destinations: Array, open_profile: Callable, open_settings: Callable) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	profile_button = Button.new()
	profile_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	profile_button.add_theme_constant_override("icon_max_width", 34)
	profile_button.add_theme_font_size_override("font_size", 14)
	profile_button.clip_text = true
	profile_button.pressed.connect(open_profile)
	add_child(profile_button)
	settings = Button.new()
	settings.text = "⚙"
	settings.accessibility_name = "Settings"
	settings.tooltip_text = "Settings"
	settings.add_theme_font_size_override("font_size", 24)
	settings.pressed.connect(open_settings)
	add_child(settings)
	coin_label = _label(18, Palette.INK)
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading = _label(56, Palette.INK)
	heading.text = "Above All"
	heading.add_theme_color_override("font_outline_color", Palette.TEXT)
	heading.add_theme_constant_override("outline_size", 10)
	var face := SystemFont.new()
	face.font_names = PackedStringArray(["Georgia", "Noto Serif", "serif"])
	face.font_weight = 700
	heading.add_theme_font_override("font", face)
	direction = _label(22, Palette.INK)
	direction.text = "‹   Drag to Move   ›"
	direction.add_theme_color_override("font_outline_color", Palette.TEXT)
	direction.add_theme_constant_override("outline_size", 6)
	for i in range(ANCHORS.size()):
		var island := Island.new()
		island.kind = i
		island.bank = bank
		island.pressed.connect(destinations[i])
		islands.append(island)
		add_child(island)
	layout(field)

func layout(safe: Rect2) -> void:
	field = safe
	var start := safe.position
	var end := safe.end
	var width := minf(safe.size.x, 740)
	var center_x := safe.get_center().x
	var upper := start.y + 15
	profile_button.position = Vector2(start.x + 16, upper)
	profile_button.size = Vector2(minf(width * 0.48, 216), 54)
	settings.position = Vector2(end.x - 63, upper)
	settings.size = Vector2(47, 54)
	coin_label.position = Vector2(settings.position.x - 130, upper)
	coin_label.size = Vector2(119, 54)
	heading.position = Vector2(center_x - 214, start.y + 75)
	heading.size = Vector2(428, 65)
	direction.position = Vector2(center_x - 122, minf(start.y + safe.size.y * 0.69, 616.0))
	direction.size = Vector2(244, 38)
	for i in range(islands.size()):
		var point := Vector2(center_x + width * (ANCHORS[i].x - 0.5), start.y + safe.size.y * ANCHORS[i].y)
		# Keep the lowest islands clear of the crew on very tall displays.
		point.y = minf(point.y, 607.0)
		islands[i].position = point - islands[i].size * 0.5

func set_idle(value: bool, animate: bool) -> void:
	if open == value:
		return
	open = value
	if actions != null and actions.is_valid():
		actions.kill()
	visible = value or animate
	modulate.a = 1.0
	layout(field)
	for control in [profile_button, settings]:
		control.disabled = not value
	for island in islands:
		island.disabled = not value
	if not animate:
		return
	actions = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if value:
		modulate.a = 0.0
		actions.tween_property(self, "modulate:a", 1.0, 0.24)
		return
	for i in range(islands.size()):
		var island := islands[i]
		var offset := -100.0 if ANCHORS[i].x < 0.5 else 100.0
		actions.tween_property(island, "position:x", island.position.x + offset, 0.23)
	actions.tween_property(self, "modulate:a", 0.0, 0.25)
	actions.finished.connect(hide)

func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label
