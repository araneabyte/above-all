extends Control

const Palette = preload("res://scripts/presentation/mobile_theme.gd")

var scroll := ScrollContainer.new()
var body := VBoxContainer.new()
var header := HBoxContainer.new()
var title := Label.new()
var balance := Label.new()
var icon := TextureRect.new()
var back_button := Button.new()
var backdrop := ColorRect.new()
var header_fill := ColorRect.new()
var accent: Color
var transition: Tween

func setup(caption: String, paper: Color, ink: Color, wallet: bool, back: Callable) -> void:
	accent = ink
	backdrop.color = paper
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	header_fill.color = Color.WHITE.lerp(paper, 0.36)
	header_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(header_fill)
	add_child(header)
	header.add_theme_constant_override("separation", 12)
	back_button.text = "‹ Back"
	back_button.custom_minimum_size = Vector2(78, 48)
	back_button.pressed.connect(back)
	header.add_child(back_button)
	icon.custom_minimum_size = Vector2(30,30)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.hide()
	header.add_child(icon)
	title.text = caption
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", accent)
	header.add_child(title)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	balance.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balance.add_theme_font_size_override("font_size", 16)
	header.add_child(balance)
	balance.visible = wallet
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var scroll_bar := scroll.get_v_scroll_bar()
	for part in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var thumb := StyleBoxFlat.new()
		thumb.bg_color = Color(accent, 0.11 if part == "scroll" else 0.43)
		thumb.set_corner_radius_all(3)
		thumb.content_margin_left = 2
		thumb.content_margin_right = 2
		scroll_bar.add_theme_stylebox_override(part, thumb)
	add_child(scroll)
	scroll.add_child(body)
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	hide()

func layout(display: Rect2, safe: Rect2) -> void:
	position = display.position
	size = display.size
	var origin := safe.position - display.position
	var width := minf(safe.size.x - 36.0, 640.0)
	var x := origin.x + (safe.size.x - width) * 0.5
	header.position = Vector2(x, origin.y + 12.0)
	header.size = Vector2(width, 48)
	header_fill.size = Vector2(size.x, origin.y + 73.0)
	scroll.position = Vector2(x, origin.y + 89.0)
	scroll.size = Vector2(width, maxf(0.0, safe.size.y - 105.0))

func enter(animate: bool) -> void:
	if transition != null and transition.is_valid():
		transition.kill()
	# Keep the background opaque as destinations change.
	body.modulate.a = 0.82 if animate else 1.0
	show()
	if animate:
		transition = create_tween()
		transition.tween_property(body, "modulate:a", 1.0, 0.14)

func restore_scroll(value: int) -> void:
	if is_visible_in_tree():
		scroll.set_deferred("scroll_vertical", value)

func section(parent: Control, caption: String) -> Label:
	return label(parent, caption, 21, accent)

func label(parent: Control, caption: String, font_size: int = 16, ink: Color = Palette.INK) -> Label:
	var widget := Label.new()
	widget.text = caption
	widget.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widget.add_theme_font_size_override("font_size", font_size)
	widget.add_theme_color_override("font_color", ink)
	parent.add_child(widget)
	return widget

func card(parent: Control, fill: Color = Color.WHITE) -> VBoxContainer:
	var background := PanelContainer.new()
	background.size_flags_horizontal = SIZE_EXPAND_FILL
	var box := Palette.style(fill, fill.lerp(accent, 0.16), 15)
	box.content_margin_left = 17
	box.content_margin_right = 17
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	background.add_theme_stylebox_override("panel", box)
	parent.add_child(background)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	background.add_child(content)
	return content

func picture(parent: Control, texture: Texture2D, dimensions: Vector2) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.custom_minimum_size = dimensions
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(art)
	return art
