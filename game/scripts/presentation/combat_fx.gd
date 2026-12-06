extends RefCounted
# Presentation-only ring effects, bounded allocation; never uses combat RNG.
const Art = preload("res://scripts/presentation/fantasy_art.gd")
const CommonEnemyArt = preload("res://scripts/presentation/common_enemy_art.gd")
const LIMIT:=24
var items: Array[Dictionary]=[]

func reset() -> void:
	items.clear()

func emit(p: Vector2, color: Color, radius: float=30.0,kind: String="impact") -> void:
	if items.size()>=LIMIT:
		items.pop_front()
	items.append({"pos":p,"color":color,"radius":radius,"age":0,"kind":kind})

func enemy_defeat(event: Dictionary) -> void:
	if items.size()>=LIMIT:
		items.pop_front()
	var tint:=Color("#ffdc83") if bool(event["reward"]) else Color("#d8a7ef")
	items.append({"pos":event["pos"],"color":tint,"radius":float(event["radius"]),"age":0,"kind":"enemy_defeat","object":"enemy_"+str(event["kind"])})

func power_hit(event: Dictionary, color: Color) -> void:
	emit(event["point"], color, 28, event["kind"])
	items.back()["from"] = event["from"]

func advance() -> void:
	for i in range(items.size()-1,-1,-1):
		items[i]["age"]=int(items[i]["age"])+1
		if int(items[i]["age"])>=24:
			items.remove_at(i)

func paint(canvas: Node2D,bank: RefCounted) -> void:
	for item in items:
		var t:=float(item["age"])/24.0
		var c: Color=item["color"]
		c.a=(1.0-t)*0.65
		if item.has("from"):
			var fade := maxf(0.0, 1.0 - 2.1 * t)
			if fade > 0:
				var from: Vector2 = item["from"]
				var point: Vector2 = item["pos"]
				canvas.draw_line(from, point, Color(c, fade * 0.34), 12, true)
				canvas.draw_line(from, point, Color("#FFF4FF", fade * 0.84), 3, true)
				Art.glint(canvas, point, 12 * fade, Color(c, fade))
			continue
		if item.has("object"):
			_paint_enemy(canvas,bank,item,t,c)
			continue
		if item["kind"] == "meteor_impact":
			_paint_meteor_impact(canvas, item["pos"], float(item["radius"]), t)
			continue
		var radius:=lerpf(8,float(item["radius"]),t)
		if not bank.paint(canvas,"fx_"+str(item["kind"]),"burst",int(item["age"]),item["pos"],Vector2.ONE*radius*2,Color(1,1,1,1-t)):
			canvas.draw_arc(item["pos"],radius,0,TAU,24,c,2,true)
			canvas.draw_arc(item["pos"], radius * 0.75, 0, TAU, 24, Color(c, c.a * 0.45), 1, true)
			if item["kind"] in ["rush_start", "shield_break", "boss_arrival", "boss_defeat", "boss_rewards", "coin_collect"]:
				for i in range(6):
					var ray := Vector2.from_angle(TAU * i / 6.0 + t * 0.2)
					Art.glint(canvas, item["pos"] + ray * radius * 0.69, 5.5 * (1.0 - t), c)

func _paint_enemy(canvas: Node2D,bank: RefCounted,item: Dictionary,t: float,color: Color) -> void:
	var p: Vector2=item["pos"]
	var radius:=float(item["radius"])
	var dimensions:=Vector2.ONE*(2.35*radius)
	if item["object"]=="enemy_chest" and bank.paint(canvas,"treasure_chest","open",int(item["age"]),p,dimensions,Color(1,1,1,1-t)):
		return
	if not CommonEnemyArt.supports(str(item["object"]).trim_prefix("enemy_")) and bank.paint_exact(canvas,str(item["object"]),"death",int(item["age"]),p,dimensions,Color(1,1,1,1-t)):
		return
	var phase := fposmod(p.x * 0.19 + p.y * 0.11, TAU)
	for i in range(6):
		var direction := Vector2.from_angle(i * TAU / 6.0 + phase)
		var at := p + direction * radius * (0.26 + t * 1.42)
		var size := radius * (0.32 + t * 0.52) * (1.0 + 0.16 * (i % 3))
		canvas.draw_circle(at, size, Color("#E4EEF1", 0.46 * (1.0 - t)), true, -1, true)
		canvas.draw_circle(at - Vector2(1, 2), size * 0.79, Color("#FFFAEA", 0.8 * (1.0 - t)), true, -1, true)
		if i % 2 == 0:
			Art.glint(canvas, at + direction * (size + 3.0), 5.0 * (1.0 - t), color)

func _paint_meteor_impact(canvas: Node2D, p: Vector2, radius: float, t: float) -> void:
	var fade := 1.0 - t
	var travel := 1.0 - pow(fade, 3.0)
	canvas.draw_arc(p, lerpf(9.0, radius, travel), 0.0, TAU, 32, Color("#FFB363", fade * 0.8), 2.5 * fade + 0.5, true)
	for i in range(10):
		var dir := Vector2.from_angle(TAU * float(i) / 10.0 + 0.3)
		var at := p + dir * radius * travel * (0.7 + 0.1 * float(i % 3))
		var size := (5.0 + 4.0 * float(i % 3)) * fade
		canvas.draw_circle(at, size, Color("#B65E39", fade * 0.7), true, -1.0, true)
		canvas.draw_line(at, at - dir * (8.0 + 10.0 * fade), Color("#FFDA8E", fade), maxf(1.0, 3.0 * fade), true)
	if t < 0.38:
		canvas.draw_circle(p, radius * (0.22 + t * 0.8), Color("#FFD68E", (1.0 - t / 0.38) * 0.8), true, -1.0, true)
