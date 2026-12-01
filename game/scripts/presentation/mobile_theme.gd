extends RefCounted
# Visual styling only: no gameplay state or collision changes.
const INK := Color("#101c31")
const EDGE := Color("#4b657e")
const GOLD := Color("#e9c47d")
const TEXT := Color("#e6f0fb")

static func style(fill: Color, border: Color, radius: int = 14) -> StyleBoxFlat:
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
	t.set_color("font_disabled_color","Button",Color("#8291a5"))
	t.set_stylebox("normal","Button",style(Color("#263953"),EDGE))
	t.set_stylebox("hover","Button",style(Color("#36506d"),GOLD))
	t.set_stylebox("pressed","Button",style(Color("#1b2c45"),GOLD))
	t.set_stylebox("disabled","Button",style(Color("#1b2739"),Color("#354459")))
	t.set_stylebox("focus","Button",style(Color(0,0,0,0),GOLD))
	t.set_stylebox("normal","OptionButton",style(Color("#23354d"),EDGE))
	t.set_stylebox("panel","PanelContainer",style(Color("#17243a"),EDGE))
	t.set_stylebox("panel","AcceptDialog",style(INK,EDGE))
	t.set_stylebox("normal","LineEdit",style(Color("#1a2941"),EDGE))
	t.set_color("font_color","LineEdit",TEXT)
	t.set_constant("separation","VBoxContainer",9)
	t.set_constant("separation","HBoxContainer",8)
	return t

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal",style(Color("#a77c39"),GOLD,18))
	button.add_theme_stylebox_override("hover",style(Color("#c09a58"),Color("#fff0c3"),18))
	button.add_theme_stylebox_override("pressed",style(Color("#785729"),GOLD,18))
	button.add_theme_font_size_override("font_size",23)
