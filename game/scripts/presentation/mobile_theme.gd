extends RefCounted

const DISPLAY_PATH := "res://assets/ui/NotoSerifDisplay-Bold.ttf"
static var _display_font: Font
const INK := Color("#253652")
const EDGE := Color("#A9CCC4")
const GOLD := Color("#FFC95C")
const TEXT := Color("#FFF4D8")
const MUTED := Color("#536578")
const JADE := Color("#5DC9BD")
const VIOLET := Color("#7465CE")
const LEAF := Color("#8ED45C")
const SKY := Color("#DDF3EF")
const PAPER := Color("#FFF7E9")
const NIGHT := Color("#263454")

# A git pull can add a font before the editor has imported it. Never make
# the UI scripts depend on that import at parse time.
static func display_font() -> Font:
	if _display_font == null:
		if ResourceLoader.exists(DISPLAY_PATH, "Font"):
			_display_font = ResourceLoader.load(DISPLAY_PATH, "Font") as Font
		if _display_font == null and FileAccess.file_exists(DISPLAY_PATH):
			var raw_font := FontFile.new()
			if raw_font.load_dynamic_font(DISPLAY_PATH) == OK:
				_display_font = raw_font
		if _display_font == null:
			_display_font = ThemeDB.fallback_font
	return _display_font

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

static func frame(fill: Color, trim: Color, radius: int = 15) -> StyleBoxFlat:
	var box := style(fill, trim, radius)
	box.border_width_bottom = 3
	box.shadow_color = Color(NIGHT, 0.16)
	box.shadow_size = 3
	box.shadow_offset = Vector2(0, 2)
	return box

static func create() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 17
	for type in ["Label", "CheckButton", "Button", "OptionButton", "LineEdit", "PopupMenu", "Window", "TooltipLabel"]:
		theme.set_color("font_color", type, INK)
		theme.set_color("font_hover_color", type, INK)
		theme.set_color("font_pressed_color", type, INK)
		theme.set_color("font_focus_color", type, INK)
		theme.set_color("font_disabled_color", type, Color("#53646E"))
	theme.set_color("title_color", "Window", INK)
	theme.set_font("title_font", "Window", display_font())
	theme.set_font_size("title_font_size", "Window", 18)
	theme.set_type_variation("ArcadeHeading", "Label")
	theme.set_font("font", "ArcadeHeading", display_font())
	theme.set_type_variation("ArcadeWallet", "Label")
	theme.set_color("font_color", "ArcadeWallet", TEXT)
	var badge := frame(NIGHT, Color("#AB865C"), 16)
	badge.content_margin_left = 9
	badge.content_margin_right = 10
	badge.content_margin_top = 5
	badge.content_margin_bottom = 5
	theme.set_stylebox("normal", "ArcadeWallet", badge)
	theme.set_type_variation("ArcadeCoinBalance", "ArcadeWallet")
	var coin_badge := badge.duplicate() as StyleBoxFlat
	coin_badge.content_margin_left = 32
	theme.set_stylebox("normal", "ArcadeCoinBalance", coin_badge)
	var disabled := frame(Color("#E2E8E5"), Color("#A6B3B1"))
	var focus := style(Color.TRANSPARENT, Color("#8E5ED1"), 14)
	focus.set_border_width_all(2)
	_theme_button(theme, "Button", Color("#FFF3D2"), Color("#D9E6DC"), Color("#8BA9A0"))
	_theme_button(theme, "ArcadePrimary", Color("#FFF0A4"), Color("#EEAF4E"), Color("#A57742"))
	_theme_button(theme, "ArcadeEquip", Color("#B9F0CB"), Color("#7BD3AC"), Color("#619486"))
	_theme_button(theme, "ArcadeViolet", Color("#EFE2FF"), Color("#C6B4EF"), Color("#8C71AA"))
	_theme_button(theme, "ArcadeQuiet", Color("#FFF4DA"), Color("#E8DABE"), Color("#AB9876"))
	for type in ["Button", "OptionButton"]:
		theme.set_stylebox("disabled", type, disabled)
		theme.set_stylebox("focus", type, focus)
	for state in ["normal", "hover", "pressed"]:
		theme.set_stylebox(state, "OptionButton", theme.get_stylebox(state, "Button"))
	theme.set_stylebox("panel", "PopupMenu", frame(PAPER, EDGE))
	theme.set_stylebox("panel", "PanelContainer", frame(PAPER, Color("#AE9876")))
	theme.set_stylebox("panel", "AcceptDialog", frame(PAPER, Color("#C3A16E"), 0))
	theme.set_stylebox("panel", "TooltipPanel", frame(PAPER, Color("#C3A16E"), 8))
	var window := frame(PAPER, Color("#BE9A67"))
	window.expand_margin_top = 31
	window.shadow_color = Color(NIGHT, 0.27)
	window.shadow_size = 9
	theme.set_stylebox("embedded_border", "Window", window)
	theme.set_stylebox("embedded_unfocused_border", "Window", window)
	theme.set_stylebox("normal", "LineEdit", style(Color.WHITE, EDGE))
	theme.set_color("caret_color", "LineEdit", INK)
	_meter(theme, "ProgressBar", JADE)
	_meter(theme, "ArcadeHealth", Color("#D691A6"))
	theme.set_constant("separation", "VBoxContainer", 9)
	theme.set_constant("separation", "HBoxContainer", 8)
	return theme

static func _meter(theme: Theme, type: StringName, fill: Color) -> void:
	if type != &"ProgressBar":
		theme.set_type_variation(type, "ProgressBar")
	for part in ["background", "fill"]:
		var track := style(NIGHT if part == "background" else fill, Color("#92775E"), 5)
		track.content_margin_left = 2
		track.content_margin_right = 2
		track.content_margin_top = 2
		track.content_margin_bottom = 2
		theme.set_stylebox(part, type, track)

static func _theme_button(theme: Theme, type: StringName, top: Color, base: Color, rim: Color) -> void:
	if type != &"Button":
		theme.set_type_variation(type, "Button")
	theme.set_stylebox("normal", type, _bevel(top, base, rim, false))
	theme.set_stylebox("hover", type, _bevel(top.lightened(0.28), base.lightened(0.17), rim, false))
	theme.set_stylebox("pressed", type, _bevel(base, base.lerp(rim, 0.24), rim, true))

# Small nine-slices keep the curved rim and pressed edge at every button width.
static func _bevel(top: Color, base: Color, rim: Color, pressed: bool) -> StyleBoxTexture:
	var image := Image.create_empty(46, 34, false, Image.FORMAT_RGBA8)
	var face_shift := 2.0 if pressed else 0.0
	for y in range(34):
		for x in range(46):
			var edge := _rounded_distance(Vector2(x, y), Vector2(22.5, 16.5), Vector2(22, 16), 10.0)
			var face := _rounded_distance(Vector2(x, y), Vector2(22.5, 15 + face_shift), Vector2(21, 13), 9.0)
			var color := rim.darkened(0.22)
			var shine := top.lerp(base, clampf((float(y) - face_shift) / 28.0, 0.0, 1.0))
			if y < 5 + face_shift:
				shine = shine.lightened(0.26)
			color = color.lerp(shine, clampf(0.5 - face, 0.0, 1.0))
			color.a = clampf(0.5 - edge, 0.0, 1.0)
			image.set_pixel(x, y, color)
	var box := StyleBoxTexture.new()
	box.texture = ImageTexture.create_from_image(image)
	box.set_texture_margin_all(12)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 8 + face_shift
	box.content_margin_bottom = 8 - face_shift
	return box

static func _rounded_distance(at: Vector2, center: Vector2, half_size: Vector2, radius: float) -> float:
	var edge := (at - center).abs() - half_size + Vector2.ONE * radius
	return edge.max(Vector2.ZERO).length() + minf(maxf(edge.x, edge.y), 0.0) - radius

static func primary(button: Button) -> void:
	button.theme_type_variation = &"ArcadePrimary"

static func quiet(button: Button) -> void:
	button.theme_type_variation = &"ArcadeQuiet"

static func heading(label: Label) -> void:
	label.theme_type_variation = &"ArcadeHeading"

static func coin_icon(label: Label, picture: Texture2D) -> void:
	if picture == null:
		return
	label.theme_type_variation = &"ArcadeCoinBalance"
	var coin := TextureRect.new()
	coin.texture = picture
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_child(coin)
	coin.set_anchor(SIDE_TOP, 0.5)
	coin.set_anchor(SIDE_BOTTOM, 0.5)
	coin.offset_left = 8
	coin.offset_right = 29
	coin.offset_top = -10.5
	coin.offset_bottom = 10.5

static func rarity(rarity_name: String) -> Color:
	match rarity_name.to_lower():
		"epic": return Color("#9960CF")
		"rare": return Color("#4C94CC")
		_: return Color("#538F77")
