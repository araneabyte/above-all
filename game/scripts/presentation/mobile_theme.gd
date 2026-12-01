extends RefCounted
# Celestial expedition: ink, parchment, brass, jade. Avoid uniform dashboard cards.
const INK := Color("#111b23")
const EDGE := Color("#42514f")
const GOLD := Color("#e9c47d")
const TEXT := Color("#f0e7d4")
const MUTED := Color("#a1b8b3")
const JADE := Color("#81c9b4")

static func style(fill: Color, border: Color, radius: int = 5) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left=12
	box.content_margin_right=12
	box.content_margin_top=8
	box.content_margin_bottom=8
	return box

static func create() -> Theme:
	var t:=Theme.new()
	t.default_font_size=17
	t.set_color("font_color","Label",TEXT)
	t.set_color("font_color","Button",TEXT)
	t.set_color("font_hover_color","Button",Color.WHITE)
	t.set_color("font_disabled_color","Button",Color("#a2ada7"))
	t.set_stylebox("normal","Button",style(Color("#1c2c31"),EDGE))
	t.set_stylebox("hover","Button",style(Color("#2e4243"),JADE))
	t.set_stylebox("pressed","Button",style(Color("#162326"),JADE))
	t.set_stylebox("disabled","Button",style(Color("#192328"),Color("#34443e")))
	t.set_stylebox("focus","Button",style(Color(0,0,0,0),JADE))
	t.set_stylebox("normal","OptionButton",style(Color("#1d3034"),EDGE))
	t.set_stylebox("hover","OptionButton",style(Color("#304745"),JADE))
	t.set_stylebox("panel","PanelContainer",style(INK,EDGE))
	t.set_stylebox("panel","AcceptDialog",style(INK,EDGE))
	t.set_stylebox("normal","LineEdit",style(Color("#19282e"),EDGE))
	t.set_color("font_color","LineEdit",TEXT)
	t.set_constant("separation","VBoxContainer",9)
	t.set_constant("separation","HBoxContainer",8)
	return t

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal",style(Color("#e9c47d"),Color("#f7dfa4"),6))
	button.add_theme_stylebox_override("hover",style(Color("#f5d799"),Color("#fff0c3"),6))
	button.add_theme_stylebox_override("pressed",style(Color("#be985e"),GOLD,6))
	button.add_theme_color_override("font_color",INK)
	button.add_theme_color_override("font_hover_color",INK)
	button.add_theme_color_override("font_pressed_color",INK)
	button.add_theme_font_size_override("font_size",24)

static func quiet(button: Button) -> void:
	button.add_theme_stylebox_override("normal",style(Color(0,0,0,0),Color("#485953"),3))
	button.add_theme_stylebox_override("hover",style(Color("#263c3a"),JADE,3))
	button.add_theme_stylebox_override("pressed",style(Color("#192b29"),JADE,3))
