extends Control

const Art = preload("res://scripts/presentation/fantasy_art.gd")
const REVEAL_FRAME := 27.0

var bank: RefCounted
var art_id: String
var art_state: String
var fallback: String
var tint := Color.WHITE
var age := 0.0
var reduced_motion := false
var effects := true
var showcase := Color.TRANSPARENT
var guardian_scene := false
var fruit_stage := false

func show_clip(id: String, state: String, kind: String, color: Color) -> void:
	art_id = id
	art_state = state
	fallback = kind
	tint = color
	age = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if is_visible_in_tree() and not reduced_motion and not art_id.is_empty():
		age += delta * 60.0
		queue_redraw()

func _draw() -> void:
	if bank == null or art_id.is_empty():
		return
	var center := size * 0.5
	var fit := Vector2.ONE * minf(size.x, size.y) * 0.93
	var elapsed := floori(age)
	var one_shot := art_state in ["hatch", "evolve", "victory"]
	var reveal_age := 60.0 if reduced_motion else age
	var radius := fit.x * 0.43
	var accent := showcase if showcase.a > 0.0 else tint
	if fruit_stage:
		_fruit_platform(center, fit.x, accent)
	elif guardian_scene:
		_draw_guardian_scene(center, fit.x, showcase)
	elif showcase.a > 0.0:
		Art.halo(self, center + Vector2(0, -3), radius, showcase)
		Art.oval(self, center + Vector2(0, fit.x * 0.42), Vector2(radius * 0.66, 8), Color("#372A53", 0.16))
	if one_shot and effects and not reduced_motion:
		var burst_age := age - (REVEAL_FRAME if art_state == "hatch" else 0.0)
		if burst_age >= 0.0 and burst_age < 35.0:
			_burst(center, radius, burst_age / 35.0, accent)
	if art_state == "hatch":
		var clip_frame := 80 if reduced_motion else elapsed
		if bank.paint_exact(self, art_id, "hatch", clip_frame, center, fit):
			return
		if reveal_age < REVEAL_FRAME:
			var rising := reveal_age / REVEAL_FRAME
			var fruit: Texture2D = bank.approved_drop("fruit_common", elapsed)
			if fruit == null:
				fruit = bank.texture("egg", tint, 0)
			var point := center + Vector2(sin(rising * TAU * 3.0) * rising * 8.0, 11.0 - rising * 21.0)
			var fruit_size := fit * (0.57 + rising * 0.21)
			draw_texture_rect(fruit, Rect2(point - fruit_size * 0.5, fruit_size), false)
			return
	if one_shot and not reduced_motion:
		var begin := REVEAL_FRAME if art_state == "hatch" else 0.0
		var progress := clampf((age - begin) / 22.0, 0.0, 1.0)
		fit *= 0.72 + 0.28 * progress + sin(progress * PI) * 0.14
	elif not reduced_motion and showcase.a > 0.0:
		center.y += sin(age * 0.075) * 4.0
	var state := "idle" if art_state == "hatch" else art_state
	if bank.paint(self, art_id, state, elapsed, center, fit):
		return
	var picture: Texture2D = bank.texture(fallback, tint, elapsed / 7, 3 if guardian_scene else 1)
	if picture != null:
		draw_texture_rect(picture, Rect2(center - fit * 0.5, fit), false)

func _draw_guardian_scene(center: Vector2, span: float, accent: Color) -> void:
	var halo_color := Color("#6C547D").lerp(accent, 0.42)
	var orb := center - Vector2(0, 16)
	for i in range(10, 0, -1):
		draw_circle(orb, span * (0.34 + i * 0.015), Color(accent, 0.032), true, -1, true)
	Art.halo(self, orb, span * 0.46, Color(halo_color, 0.53))
	for side in [-1.0, 1.0]:
		var wing := Vector2(side, 1)
		var hill := center + Vector2(0, span * 0.34)
		var edge := PackedVector2Array([hill + Vector2(18, 0) * wing, hill + Vector2(49, -11) * wing,
			hill + Vector2(83, -2) * wing, hill + Vector2(114, -24) * wing,
			hill + Vector2(145, -13) * wing, hill + Vector2(185, -35) * wing,
			hill + Vector2(185, 6) * wing, hill + Vector2(18, 8) * wing])
		var colors := PackedColorArray()
		for alpha in [0.0, 0.11, 0.22, 0.20, 0.14, 0.0, 0.0, 0.0]:
			colors.append(Color(halo_color, alpha))
		draw_polygon(edge, colors)
		for i in range(4):
			var star := center + Vector2((span * 0.36 + i * 15.0) * side, -72.0 + (i * 43) % 125)
			Art.glint(self, star, 4.0 + i % 3, Color(halo_color, 0.32 + i * 0.1))
	Art.oval(self, center + Vector2(0, span * 0.40), Vector2(span * 0.28, 9), Color(halo_color, 0.15))

func _fruit_platform(center: Vector2, span: float, accent: Color) -> void:
	var base := center + Vector2(0, span * 0.39)
	Art.halo(self, center, span * 0.51, Color(accent, 0.68))
	Art.oval(self, base + Vector2(0, 12), Vector2(span * 0.38, 13), Color("#4B3040", 0.23))
	Art.oval(self, base + Vector2(0, 5), Vector2(span * 0.34, 15), Color("#604264"))
	Art.oval(self, base, Vector2(span * 0.34, 13), Color("#D4A467"))
	Art.oval(self, base - Vector2(0, 3), Vector2(span * 0.29, 8), Color("#F7DC9A"))
	for i in range(5):
		var at := base + Vector2((i - 2) * span * 0.11, 7)
		Art.diamond(self, at, 3 if i != 2 else 5, Color("#FFF1C3"), 1.5)

func _burst(center: Vector2, radius: float, progress: float, accent: Color) -> void:
	var fade := 1.0 - progress
	draw_arc(center, radius * (0.5 + progress * 0.54), 0, TAU, 36, Color(accent, 0.73 * fade), 2, true)
	for i in range(12):
		var direction := Vector2.from_angle(i * TAU / 12.0 + 0.17)
		var at := center + direction * radius * (0.5 + progress * (0.34 + 0.09 * (i % 3)))
		var color := accent.lerp(Color("#FFF1AC"), 0.62 if i % 3 == 0 else 0.25)
		Art.glint(self, at, (4.0 + i % 3) * fade, Color(color, fade))
