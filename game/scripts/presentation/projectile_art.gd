extends RefCounted

const ELEMENTS := {
	"fire":"#FF936F","light":"#FFC950","nature":"#6CB843","water":"#249FB5",
	"shadow":"#A36CD1","prismatic":"#B456BA","bubble":"#76C6C7"
}

static func paint(canvas: CanvasItem, bank: RefCounted, shot: Dictionary, elapsed: int) -> void:
	var p: Vector2 = shot["pos"]
	var velocity: Vector2 = shot["vel"]
	var element := str(shot.get("element", ""))
	var factor := float(shot.get("size_scale", 1.0))
	var critical := bool(shot.get("critical", false))
	var tint := Color("#FFC24C") if critical else Color(ELEMENTS.get(element, "#4CADC8"))
	if critical:
		canvas.draw_arc(p, 11.0 * factor, 0, TAU, 18, Color(tint, 0.65), 2, true)
	if bank.paint(canvas, "projectile_" + ("normal" if element.is_empty() else element), "flight",
		elapsed, p, Vector2(18, 30) * factor, Color.WHITE, velocity.angle() + PI * 0.5):
		return
	if element == "bubble":
		canvas.draw_circle(p, 7, Color(tint, 0.32), true, -1, true)
		canvas.draw_arc(p, 7, 0, TAU, 18, tint, 1.5, true)
		canvas.draw_circle(p + Vector2(-2, -3), 1.5, Color.WHITE, true, -1, true)
		return
	var tail := p - velocity.normalized() * 19.0 * factor
	canvas.draw_line(p, tail, Color(tint, 0.32), 9.0 * factor, true)
	canvas.draw_line(p, p.lerp(tail, 0.73), tint, 4.0 * factor, true)
