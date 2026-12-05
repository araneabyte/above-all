extends RefCounted

# Tiled silhouettes extend past both ends of the viewport before wrapping.
const Art = preload("res://scripts/presentation/fantasy_art.gd")
const REPEAT := 332.0
const ATLAS_PATH := "res://assets/sprites/biome_terrain.png"
const CELL := Vector2(184, 352)
const PIVOT := Vector2(32, 176)
const BIOMES := ["forest", "canyon", "frost", "volcanic", "abyss"]
static var atlas: Texture2D

static func terrain(canvas: Node2D, bounds: Rect2, scroll: float, biome: String, ground: Color, light: Color, opacity: float = 1.0) -> void:
	if atlas == null and ResourceLoader.exists(ATLAS_PATH, "Texture2D"):
		atlas = load(ATLAS_PATH) as Texture2D
	var zone := BIOMES.find(biome)
	for depth in range(2):
		var offset := fposmod(scroll * (0.24 + depth * 0.29), REPEAT)
		var midpoint := bounds.get_center().x
		var width := minf(bounds.size.x * (0.28 - depth * 0.07), 148)
		var shade := Color(ground.darkened(0.45 if depth == 1 else 0.22), 0.24 + depth * 0.22)
		for side: float in [-1.0, 1.0]:
			var edge := bounds.position.x if side < 0 else bounds.end.x
			for row in range(-2, ceili(bounds.size.y / REPEAT) + 1):
				var start := bounds.position.y + row * REPEAT + offset
				var a := (0.19 if side < 0 else 0.63) * REPEAT + depth * 109.0
				var p := Vector2(edge, start + a)
				if p.y + 150.0 < bounds.position.y or p.y - 150.0 > bounds.end.y:
					continue
				var facing := signf(midpoint - edge)
				if atlas != null and zone >= 0:
					var scale_x := width / (134.4 - depth * 33.6)
					canvas.draw_set_transform(p, 0, Vector2(facing * scale_x, 1))
					var source := Rect2(Vector2(zone, depth) * CELL, CELL)
					canvas.draw_texture_rect_region(atlas, Rect2(-PIVOT, CELL), source, Color(1, 1, 1, opacity))
				else:
					canvas.draw_set_transform(p, 0, Vector2(facing, 1))
					_draw_terrain(canvas, biome, width, Color(shade, shade.a * opacity), Color(light, (0.15 + depth * 0.13) * opacity))
	canvas.draw_set_transform(Vector2.ZERO)

static func _draw_terrain(canvas: Node2D, biome: String, width: float, shade: Color, light: Color) -> void:
	match biome:
		"forest":
			_polygon(canvas, [Vector2(-8,-133), Vector2(36,-105), Vector2(32,-22), Vector2(14,48), Vector2(36,111), Vector2(-8,144)], shade.darkened(0.15))
			for i in range(5):
				var at := Vector2(9 + sin(i * 1.72) * width * 0.32, i * 54 - 110)
				Art.oval(canvas, at, Vector2(width * 0.55, 38), shade)
				Art.oval(canvas, at - Vector2(4, 13), Vector2(width * 0.29, 16), light)
				canvas.draw_arc(at + Vector2(13, 0), width * 0.22, -0.8, 1.2, 12, light, 1.5, true)
		"frost":
			for i in range(4):
				var p := Vector2(-8, i * 64 - 111)
				var peak := p + Vector2(width * (0.67 + 0.3 * sin(i * 2.3)), -52 + i * 4)
				_polygon(canvas, [p - Vector2(0, 40), peak, p + Vector2(37, 38), p + Vector2(0, 59)], shade)
				_polygon(canvas, [p - Vector2(0, 40), peak, p + Vector2(20, 12)], light)
				canvas.draw_line(peak, p + Vector2(37, 38), light, 1.5, true)
		"abyss":
			for i in range(3):
				var p := Vector2(-3, i * 91 - 103)
				var out := width * (0.84 + 0.16 * sin(i * 2.0))
				_polygon(canvas, [p + Vector2(0,-40), p + Vector2(out * 0.58,-32), p + Vector2(out,0), p + Vector2(out * 0.37,57), p + Vector2(0,42)], shade)
				canvas.draw_line(p + Vector2(0,-28), p + Vector2(out * 0.88,0), light, 2, true)
				Art.diamond(canvas, p + Vector2(out * 0.53, 6), 11, light, 0.62)
				Art.glint(canvas, p + Vector2(out * 0.91, -15), 4, light)
		_:
			var cliff := PackedVector2Array([Vector2(-8,-138), Vector2(width * 0.63,-124), Vector2(width,-70),
				Vector2(width * 0.75,-28), Vector2(width * 0.91,27), Vector2(width * 0.49,97), Vector2(-8,133)])
			canvas.draw_colored_polygon(cliff, shade)
			canvas.draw_polyline(cliff.slice(1, 6), light, 2, true)
			for i in range(5):
				var y := -97.0 + i * 41.0
				var lip := width * (0.47 + 0.17 * sin(i * 1.2))
				canvas.draw_polyline(PackedVector2Array([Vector2(-2,y), Vector2(lip * 0.64,y + 8), Vector2(lip,y + 1)]), light, 2, true)
			if biome == "volcanic":
				var vein := PackedVector2Array([Vector2(14,-124), Vector2(width * 0.53,-63), Vector2(width * 0.37,-15),
					Vector2(width * 0.58,25), Vector2(15,89)])
				canvas.draw_polyline(vein, Color("#D98765", shade.a * 0.62), 6, true)
				canvas.draw_polyline(vein, Color("#FFD694", shade.a * 0.72), 2, true)

static func _polygon(canvas: Node2D, points: Array[Vector2], tint: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array(points), tint)

static func cloud_mask(canvas: Node2D, bounds: Rect2, progress: float, tint: Color) -> void:
	if progress <= 0.0 or progress >= 1.0:
		return
	var fade := sin(progress * PI)
	for side: float in [-1.0, 1.0]:
		for row in range(4):
			var width := bounds.size.x * (0.27 + 0.04 * (row % 2))
			var x := bounds.get_center().x + side * bounds.size.x * lerpf(0.69, 0.16, fade)
			var y := bounds.position.y + bounds.size.y * (0.13 + 0.25 * row)
			for lobe in range(3):
				var center := Vector2(x + side * lobe * 25, y + lobe * 24)
				Art.oval(canvas, center, Vector2(width * (1.0 - lobe * 0.12), 44 + lobe * 10), Color(tint, fade * 0.21))

static func arena(canvas: Node2D, bounds: Rect2, age: float, color: Color, opacity: float) -> void:
	for side: float in [-1.0, 1.0]:
		var left := side < 0.0
		var x := bounds.position.x if left else bounds.end.x
		var edge := Rect2(x if left else x - 23, bounds.position.y, 23, bounds.size.y)
		var fill := Color(color.darkened(0.40), opacity * 0.41)
		var clear := Color(fill, 0)
		var points := PackedVector2Array([edge.position, Vector2(edge.end.x, edge.position.y), edge.end, Vector2(edge.position.x, edge.end.y)])
		canvas.draw_polygon(points, PackedColorArray([fill, clear, clear, fill] if left else [clear, fill, fill, clear]))
		for i in range(11):
			var y := bounds.position.y + fposmod(i * 93.0 + age * 0.22, bounds.size.y)
			var point := Vector2(x - side * (7 + i % 3 * 2), y)
			Art.diamond(canvas, point, 3.2 + i % 4, Color(color.lightened(0.23), opacity * 0.73), 1.3)
