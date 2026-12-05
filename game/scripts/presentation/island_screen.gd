extends Control

const Palette = preload("res://scripts/presentation/mobile_theme.gd")
const Art = preload("res://scripts/presentation/fantasy_art.gd")

var scroll := ScrollContainer.new()
var body := VBoxContainer.new()
var header := HBoxContainer.new()
var title := Label.new()
var balance := Label.new()
var icon := TextureRect.new()
var back_button := Button.new()
var accent: Color
var paper: Color
var landmark: String
var header_height := 73.0
var transition: Tween

func setup(id: String, caption: String, background: Color, ink: Color, wallet: bool, back: Callable) -> void:
	landmark = id
	paper = background
	accent = ink
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(header)
	header.add_theme_constant_override("separation", 12)
	back_button.text = "‹ Back"
	back_button.custom_minimum_size = Vector2(78, 48)
	Palette.quiet(back_button)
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
	title.add_theme_color_override("font_color", Palette.TEXT)
	Palette.heading(title)
	header.add_child(title)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	balance.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balance.size_flags_vertical = SIZE_SHRINK_CENTER
	balance.add_theme_font_size_override("font_size", 16)
	balance.theme_type_variation = &"ArcadeWallet"
	header.add_child(balance)
	balance.visible = wallet
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var scroll_bar := scroll.get_v_scroll_bar()
	for part in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var thumb := StyleBoxFlat.new()
		thumb.bg_color = Color(accent, 0.11 if part == "scroll" else 0.53)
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
	header_height = origin.y + 73.0
	scroll.position = Vector2(x, origin.y + 89.0)
	scroll.size = Vector2(width, maxf(0.0, safe.size.y - 105.0))
	queue_redraw()

func _draw() -> void:
	var fade := paper.lerp(accent, 0.17)
	Art.wash(self, Rect2(Vector2.ZERO, size), paper, fade)
	var center := Vector2(size.x * 0.5, size.y * 0.81)
	var wide := minf(size.x * 0.38, 260.0)
	_draw_landmark(center, wide)
	for i in range(11):
		var point := Vector2(size.x * (0.07 + 0.085 * i), size.y * (0.35 + 0.061 * (i * 7 % 9)))
		Art.glint(self, point, 3.0 + i % 3, Color(accent, 0.14))
	var banner := Rect2(0, 0, size.x, header_height)
	Art.wash(self, banner, accent.lerp(Palette.NIGHT, 0.43), Palette.NIGHT)
	draw_line(Vector2(0, header_height), Vector2(size.x, header_height), Color("#B88F5E"), 3)
	draw_line(Vector2(0, header_height + 3), Vector2(size.x, header_height + 3), Color(Palette.NIGHT, 0.18), 2)
	var left := header.position.x - 10.0
	var right := header.position.x + header.size.x + 10.0
	var y := header.position.y - 7.0
	var end_y := header.position.y + header.size.y + 7.0
	var edge := PackedVector2Array([Vector2(left,y+13), Vector2(left+14,y), Vector2(right-14,y),
		Vector2(right,y+13), Vector2(right,end_y-13), Vector2(right-14,end_y),
		Vector2(left+14,end_y), Vector2(left,end_y-13), Vector2(left,y+13)])
	var fill := Color(accent.darkened(0.15), 0.57)
	var face := PackedColorArray([fill, fill, fill, fill, Palette.NIGHT, Palette.NIGHT, Palette.NIGHT, Palette.NIGHT])
	draw_polygon(edge.slice(0, 8), face)
	draw_polyline(edge, Color("#C3A36E"), 1.5, true)
	for x in [left + 5.0, right - 5.0]:
		Art.diamond(self, Vector2(x, (y + end_y) * 0.5), 5, Color("#E2C382"), 1.4)
	var crest := Vector2(size.x * 0.5, header_height)
	Art.diamond(self, crest, 9, Color("#A27C55"), 0.78)
	Art.diamond(self, crest, 5, Color("#ECD19A"), 0.78)

func _draw_landmark(center: Vector2, radius: float) -> void:
	var line := Color(accent, 0.20)
	var soft := Color(accent, 0.08)
	match landmark:
		"events":
			for row in range(2):
				var y := center.y - radius * (1.0 + row * 0.41)
				var cord := PackedVector2Array()
				for i in range(13):
					var t := float(i) / 12.0
					var peg := Vector2(t * size.x, y + sin(t * PI) * 40.0)
					cord.append(peg)
					if i % 2 == row:
						draw_colored_polygon(PackedVector2Array([peg, peg + Vector2(22, 3), peg + Vector2(10, 24)]), line)
				draw_polyline(cord, line, 2, true)
		"quests":
			for side in [-1, 1]:
				var root := center + Vector2(float(side) * radius * 0.7, radius * 0.54)
				var crown := root + Vector2(float(side) * radius * 0.47, -radius * 1.62)
				draw_line(root, crown, line, 3, true)
				for i in range(1, 6):
					var leaf := root.lerp(crown, i / 6.0)
					Art.oval(self, leaf + Vector2(i % 2 * 24 - 12, 0), Vector2(18, 7), line)
			Art.halo(self, center - Vector2(0, radius * 0.22), radius * 0.62, Color(accent, 0.32))
		"ranks":
			Art.halo(self, center - Vector2(0, radius * 0.28), radius * 0.76, Color(accent, 0.36))
			var x := center.x
			var y := center.y - radius * 0.38
			draw_colored_polygon(PackedVector2Array([Vector2(x - 57, y - 23), Vector2(x - 30, y - 4),
				Vector2(x, y - 48), Vector2(x + 30, y - 4), Vector2(x + 57, y - 23),
				Vector2(x + 43, y + 35), Vector2(x - 43, y + 35)]), line)
		"raids", "trials":
			for ring in range(3):
				var size_factor := 1.0 - float(ring) * 0.16
				draw_arc(center, radius * size_factor, PI, TAU, 48, line, 6 if ring == 0 else 2, true)
			for side in [-1, 1]:
				var pillar := center + Vector2(radius * float(side) - 12, -3)
				draw_rect(Rect2(pillar, Vector2(24, radius * 0.68)), soft)
			Art.diamond(self, center - Vector2(0, radius * 0.35), radius * 0.28, line)
		"store", "inventory", "fruit":
			var roof_y := center.y - radius * 0.55
			for i in range(7):
				var x := center.x + (i - 3.5) * radius * 0.28
				var peg := Vector2(x, roof_y)
				draw_colored_polygon(PackedVector2Array([peg, peg + Vector2(radius * 0.28, 0),
					peg + Vector2(radius * 0.33, 42), peg + Vector2(-radius * 0.015, 42)]),
					line if i % 2 == 0 else soft)
			Art.diamond(self, center + Vector2(0, 31), 36, line)
		_:
			Art.halo(self, center - Vector2(0, radius * 0.30), radius * 0.85, Color(accent, 0.32))
			Art.diamond(self, center - Vector2(0, radius * 0.30), radius * 0.43, soft)

func enter(animate: bool) -> void:
	if transition != null and transition.is_valid():
		transition.kill()
	body.modulate.a = 0.72 if animate else 1.0
	show()
	if animate:
		transition = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		transition.tween_property(body, "modulate:a", 1.0, 0.17)

func restore_scroll(value: int) -> void:
	if is_visible_in_tree():
		scroll.set_deferred("scroll_vertical", value)

func section(parent: Control, caption: String) -> Label:
	var heading := label(parent, caption, 23, accent)
	Palette.heading(heading)
	return heading

func label(parent: Control, caption: String, font_size: int = 16, ink: Color = Palette.INK) -> Label:
	var widget := Label.new()
	widget.text = caption
	widget.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widget.add_theme_font_size_override("font_size", font_size)
	widget.add_theme_color_override("font_color", ink)
	parent.add_child(widget)
	return widget

func card(parent: Control, fill: Color = Palette.PAPER) -> VBoxContainer:
	var background := PanelContainer.new()
	background.size_flags_horizontal = SIZE_EXPAND_FILL
	var trim := (Color("#B9976A") if fill != Palette.PAPER else Color("#B4A389")).lerp(accent, 0.18)
	var box := Palette.frame(fill, trim)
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
