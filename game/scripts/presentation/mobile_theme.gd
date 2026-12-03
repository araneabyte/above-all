extends RefCounted

const INK := Color("#293D52")
const EDGE := Color("#A9CCC4")
const GOLD := Color("#FFC95C")
const TEXT := Color("#F6F4ED")
const MUTED := Color("#4C6575")
const JADE := Color("#5DC9BD")
const VIOLET := Color("#7465CE")
const LEAF := Color("#8ED45C")
const SKY := Color("#DDF3EF")

static func style(fill: Color, border: Color, radius: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box

static func create() -> Theme:
	var t := Theme.new()
	t.default_font_size = 17
	for type in ["Label", "CheckButton", "Button", "OptionButton", "LineEdit", "PopupMenu", "Window"]:
		t.set_color("font_color", type, INK)
		t.set_color("font_hover_color", type, INK)
		t.set_color("font_pressed_color", type, INK)
		t.set_color("font_focus_color", type, INK)
		t.set_color("font_disabled_color", type, Color("#617583"))
	t.set_color("title_color", "Window", INK)
	t.set_stylebox("normal", "Button", style(TEXT, EDGE))
	t.set_stylebox("hover", "Button", style(Color.WHITE, JADE))
	t.set_stylebox("pressed", "Button", style(SKY, JADE))
	t.set_stylebox("disabled", "Button", style(Color("#E7EEEA"), EDGE))
	t.set_stylebox("focus", "Button", style(Color.TRANSPARENT, VIOLET))
	t.set_stylebox("normal", "OptionButton", style(TEXT, EDGE))
	t.set_stylebox("hover", "OptionButton", style(Color.WHITE, JADE))
	t.set_stylebox("pressed", "OptionButton", style(SKY, JADE))
	t.set_stylebox("panel", "PopupMenu", style(TEXT, EDGE))
	t.set_stylebox("panel", "PanelContainer", style(TEXT, EDGE, 14))
	t.set_stylebox("panel", "AcceptDialog", style(TEXT, EDGE, 14))
	var window := style(TEXT, EDGE, 14)
	window.expand_margin_top = 30
	window.shadow_color = Color(INK, 0.17)
	window.shadow_size = 9
	t.set_stylebox("embedded_border", "Window", window)
	t.set_stylebox("embedded_unfocused_border", "Window", window)
	t.set_stylebox("normal", "LineEdit", style(Color.WHITE, EDGE))
	t.set_color("caret_color", "LineEdit", INK)
	t.set_constant("separation", "VBoxContainer", 9)
	t.set_constant("separation", "HBoxContainer", 8)
	return t

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal", style(GOLD, Color("#E8AD48")))
	button.add_theme_stylebox_override("hover", style(Color("#FFD889"), GOLD))
	button.add_theme_stylebox_override("pressed", style(Color("#F0BB57"), GOLD))

static func quiet(button: Button) -> void:
	button.add_theme_stylebox_override("normal", style(Color(TEXT, 0.84), Color(EDGE, 0.65)))
	button.add_theme_stylebox_override("hover", style(TEXT, JADE))
	button.add_theme_stylebox_override("pressed", style(SKY, JADE))
