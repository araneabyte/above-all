extends RefCounted

const Affinity = preload("res://scripts/data/elements.gd")
const Art = preload("res://scripts/presentation/fantasy_art.gd")
const ELEMENTS := {
	"fire":"#FF936F","light":"#FFC950","nature":"#6CB843","water":"#249FB5",
	"shadow":"#A36CD1","prismatic":"#B456BA","bubble":"#76C6C7"
}

static func paint(canvas: CanvasItem, bank: RefCounted, shot: Dictionary, elapsed: int, motion: bool = true) -> void:
	var p: Vector2 = shot["pos"]
	var velocity: Vector2 = shot["vel"]
	var element := str(shot.get("element", ""))
	var factor := float(shot.get("size_scale", 1.0))
	var age := clampf((elapsed - int(shot.get("born", elapsed))) / 22.0, 0.0, 1.0)
	if motion:
		factor *= lerpf(0.88, 1.17, smoothstep(0.0, 1.0, age))
	var critical := bool(shot.get("critical", false))
	var guardian := str(shot.get("guardian",""))
	var tint := Color("#FFC24C") if critical else (Color(ELEMENTS.get(element, "#4CADC8")) if guardian.is_empty() else Affinity.color(element))
	var direction := velocity.normalized()
	if element != "bubble":
		var length := (26.0 if not guardian.is_empty() else 17.0) * factor
		var cross := direction.orthogonal() * factor * (4.5 if not guardian.is_empty() else 2.9)
		var points := PackedVector2Array([p + cross, p - direction * length, p - cross, p + direction * 3.0])
		canvas.draw_polygon(points, PackedColorArray([Color(tint, 0.4), Color(tint, 0.0), Color(tint, 0.4), Color(tint, 0.6)]))
	if not guardian.is_empty():
		if bank.paint_exact(canvas, "projectile_guardian_" + guardian, "flight",
				elapsed, p, Vector2(20, 32) * factor, Color.WHITE, velocity.angle() + PI * 0.5):
			return
		_guardian(canvas, guardian, p, velocity, tint, Affinity.color(str(shot.get("secondary",""))), factor)
		canvas.draw_circle(p + direction * 2.1, 1.8 * factor, Color("#FFF4DC"), true, -1, true)
		if critical:
			Art.glint(canvas, p, 11.0 * factor, Color(tint, 0.86))
		return
	if critical:
		Art.glint(canvas, p, 11.0 * factor, Color(tint, 0.86))
	if bank.paint(canvas, "projectile_" + ("normal" if element.is_empty() else element), "flight",
		elapsed, p, Vector2(18, 30) * factor, Color.WHITE, velocity.angle() + PI * 0.5):
		return
	if element == "bubble":
		canvas.draw_circle(p, 7, Color(tint, 0.32), true, -1, true)
		canvas.draw_arc(p, 7, 0, TAU, 18, tint, 1.5, true)
		canvas.draw_circle(p + Vector2(-2, -3), 1.5, Color.WHITE, true, -1, true)
		return
	var tail := p - velocity.normalized() * 19.0 * factor
	var stem := p.lerp(tail, 0.73)
	canvas.draw_line(p, tail, Color(tint, 0.24), 8.0 * factor, true)
	canvas.draw_line(p, stem, tint.darkened(0.41), 6.0 * factor, true)
	canvas.draw_line(p, stem, tint.lightened(0.35), 3.5 * factor, true)
	canvas.draw_circle(p, 1.7 * factor, Color("#FFF5D5"), true, -1, true)

static func _guardian(canvas: CanvasItem, id: String, p: Vector2, velocity: Vector2,
		tint: Color, second: Color, factor: float) -> void:
	canvas.draw_set_transform(p, velocity.angle() + PI * 0.5, Vector2.ONE * factor)
	var shade := tint.darkened(0.58)
	match id:
		"fairy":
			Art.glint(canvas, Vector2.ZERO, 9, shade)
			Art.glint(canvas, Vector2(0,-1), 6, tint)
		"mech":
			canvas.draw_rect(Rect2(-5,-11,10,20),shade)
			canvas.draw_line(Vector2(-2,4),Vector2(2,-7),second,3,true)
		"crossbreed":
			Art.diamond(canvas, Vector2.ZERO, 12, shade)
			Art.diamond(canvas, Vector2(0,-2), 7, tint)
			Art.diamond(canvas, Vector2(0,5), 5, second)
		"steampunk":
			for x in [-3,3]:
				canvas.draw_line(Vector2(x,-9),Vector2(x,10),shade,4,true)
				canvas.draw_line(Vector2(x,-7),Vector2(x,1),second,2,true)
		"ascendant":
			canvas.draw_circle(Vector2.ZERO,7,shade,true,-1,true)
			canvas.draw_arc(Vector2.ZERO,9,-PI,0,16,second,2,true)
		"mentor":
			canvas.draw_line(Vector2(0,-10),Vector2(0,14),shade,6,true)
			Art.glint(canvas,Vector2(0,-7),6,tint)
			canvas.draw_line(Vector2(0,3),Vector2(0,13),second,2,true)
		"scout":
			canvas.draw_polyline(PackedVector2Array([Vector2(-7,2),Vector2(0,-9),Vector2(7,2)]),shade,3,true)
			canvas.draw_polyline(PackedVector2Array([Vector2(-5,8),Vector2(0,2),Vector2(5,8)]),second,2,true)
		"treasurer":
			Art.oval(canvas,Vector2.ZERO,Vector2(6,9),shade)
			Art.diamond(canvas,Vector2.ZERO,6,second,0.74)
		"echo":
			for y in [-6,5]:
				canvas.draw_arc(Vector2(0,y),6,PI,TAU,14,shade,2,true)
				canvas.draw_arc(Vector2(0,y),4,PI,TAU,12,second,1.5,true)
		"glacier":
			Art.diamond(canvas,Vector2(0,2),13,shade,0.35)
			Art.diamond(canvas,Vector2(0,-2),9,second,0.31)
		_:
			Art.diamond(canvas,Vector2.ZERO,11,shade)
			Art.glint(canvas,Vector2(0,-2),6,second)
	canvas.draw_set_transform(Vector2.ZERO)
