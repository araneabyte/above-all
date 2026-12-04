extends RefCounted

static func wash(canvas: CanvasItem, rect: Rect2, top: Color, bottom: Color) -> void:
	var points := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])
	canvas.draw_polygon(points, PackedColorArray([top, top, bottom, bottom]))

static func diamond(canvas: CanvasItem, point: Vector2, radius: float, color: Color, width: float = 0.52) -> void:
	var vertical := Vector2(0, radius)
	var horizontal := Vector2(radius * width, 0)
	canvas.draw_colored_polygon(PackedVector2Array([point - vertical, point + horizontal,
		point + vertical, point - horizontal]), color)

static func glint(canvas: CanvasItem, point: Vector2, radius: float, color: Color) -> void:
	if radius < 0.9:
		return
	var inner := radius * 0.21
	var points := PackedVector2Array([Vector2(0, -radius), Vector2(inner, -inner),
		Vector2(radius, 0), Vector2(inner, inner), Vector2(0, radius),
		Vector2(-inner, inner), Vector2(-radius, 0), Vector2(-inner, -inner)])
	for i in range(points.size()):
		points[i] += point
	canvas.draw_colored_polygon(points, color)

static func oval(canvas: CanvasItem, center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		points.append(center + Vector2.from_angle(TAU * i / 32.0) * radius)
	canvas.draw_colored_polygon(points, color)

static func halo(canvas: CanvasItem, center: Vector2, radius: float, tint: Color) -> void:
	canvas.draw_circle(center, radius * 0.92, Color(tint, tint.a * 0.13), true, -1, true)
	canvas.draw_arc(center, radius, 0, TAU, 64, Color(tint, tint.a * 0.54), 1.5, true)
	canvas.draw_arc(center, radius * 0.83, 0, TAU, 56, Color(tint, tint.a * 0.28), 1, true)
	for i in range(8):
		var at := center + Vector2.from_angle(TAU * i / 8.0) * radius
		diamond(canvas, at, 5 if i % 2 == 0 else 3, Color(tint, tint.a * 0.87), 0.62)
