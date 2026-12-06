extends RefCounted
# One stable meteor image, with a continuously animated aerodynamic wake.
const BODY = preload("res://assets/meteor_playtest/meteor.png")

static func paint(canvas: CanvasItem, p: Vector2, radius: float, tick: int, motion: bool) -> void:
	var phase := float(tick) * 0.20 + p.x * 0.021 if motion else 0.0
	var k := radius / 23.0
	# Wake trails upward, never touches ground and never changes collision bounds.
	for side_value in [-1.0, 1.0]:
		var side := float(side_value)
		var points := PackedVector2Array()
		points.append(p + Vector2(side * 22.0, 6.0) * k)
		for i in range(9):
			var u := float(i) / 8.0
			var x := side * (23.0 + 5.0 * sin(u * PI) - 15.0 * u + 1.8 * sin(phase + u * 6.0))
			points.append(p + Vector2(x, -8.0 - 83.0 * u) * k)
		for i in range(8, -1, -1):
			var u := float(i) / 8.0
			var x := side * (23.0 + 5.0 * sin(u * PI) - 15.0 * u + 1.8 * sin(phase + u * 6.0) - 8.0 * (1.0 - u))
			points.append(p + Vector2(x, -8.0 - 83.0 * u) * k)
		canvas.draw_colored_polygon(points, Color("#EC7834", 0.34))
		for i in range(3):
			var u := fposmod(float(i) / 3.0 + float(tick if motion else 0) * 0.037, 1.0)
			var a := p + Vector2(side * (27.0 - 13.0 * u), -9.0 - 78.0 * u) * k
			canvas.draw_line(a, a - Vector2(side * 2.0, 17.0 + 9.0 * u) * k, Color("#FFE2A3", 0.58 * sin(PI * u)), 1.7 * k, true)
	var size := Vector2(76.0, 84.3) * k
	canvas.draw_texture_rect(BODY, Rect2(p - Vector2(size.x * 0.5, size.y * 0.72), size), false)
