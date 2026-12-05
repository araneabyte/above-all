extends RefCounted
# Original vector effects; animation is presentation-only and does not consume combat RNG.
const COLORS := {"attack":"#a3e7a0","multi":"#ee9aba","magnet":"#a6b9ff","rush":"#ffd477","speed_rush":"#ff9b50","slow":"#a7ecff","blast":"#f7b4ff","shield":"#85efd1","coin":"#f6c85f","gem":"#c4a4ff","gem20":"#ff9991","gem40":"#7de8e1","energy":"#8bbef8","star":"#ffe28b","grace":"#c7f9ff"}
static func tint(id: String) -> Color:
	return Color(COLORS.get(id,"#d9ecff"))

static func pickup(canvas: Node2D,p: Vector2,id: String,ticks: int) -> void:
	var color:=tint(id)
	var f:=float(ticks)*0.10
	if id=="coin":
		var width:=5.0+absf(sin(f))*5.0
		canvas.draw_circle(p,10,Color(color,0.18))
		var poly:=PackedVector2Array()
		for i in range(20):
			var a:=TAU*float(i)/20.0
			poly.append(p+Vector2(cos(a)*width,sin(a)*9))
		canvas.draw_colored_polygon(poly,color)
		canvas.draw_line(p+Vector2(0,-5),p+Vector2(0,5),Color("#fff0ae"),2,true)
		return
	canvas.draw_circle(p,20,Color(color,0.12))
	canvas.draw_arc(p,17,0,TAU,32,Color(color,0.8),2,true)
	var diamond:=PackedVector2Array([p+Vector2(0,-12),p+Vector2(11,0),p+Vector2(0,12),p+Vector2(-11,0)])
	if id in ["gem","gem20","gem40","energy","star"]:
		canvas.draw_colored_polygon(diamond,color)
		canvas.draw_line(p+Vector2(0,-12),p+Vector2(0,12),Color.WHITE,1,true)
	elif id in ["rush","speed_rush"]:
		for i in range(2):
			var y:=float(i)*9-4
			canvas.draw_polyline(PackedVector2Array([p+Vector2(-9,y+4),p+Vector2(0,y-4),p+Vector2(9,y+4)]),color,3,true)
	elif id=="attack":
		canvas.draw_line(p+Vector2(0,-9),p+Vector2(0,9),color,4,true)
		canvas.draw_line(p+Vector2(-9,0),p+Vector2(9,0),color,4,true)
	elif id=="multi":
		for x in [-5,5]:
			canvas.draw_line(p+Vector2(x,-9),p+Vector2(x,9),color,4,true)
	elif id=="magnet":
		canvas.draw_arc(p,8,0,PI,24,color,4,true)
		for x in [-8,8]:
			canvas.draw_line(p+Vector2(x,0),p+Vector2(x,-8),color,4,true)
	elif id=="slow":
		canvas.draw_arc(p,10,0,TAU,24,color,2,true)
		canvas.draw_polyline(PackedVector2Array([p+Vector2(0,-7),p,p+Vector2(5,3)]),color,2,true)
	elif id=="blast":
		canvas.draw_line(p+Vector2(0,-12),p+Vector2(0,12),color,7,true)
		canvas.draw_line(p+Vector2(0,-12),p+Vector2(0,12),Color.WHITE,2,true)
	else:
		canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-8),p+Vector2(9,-8),p+Vector2(7,4),p+Vector2(0,11),p+Vector2(-7,4)]),color)

static func aura(canvas: Node2D,p: Vector2,kind: String,ticks: int) -> void:
	var color:=tint(kind)
	var phase:=float(ticks%60)/60.0
	if kind in ["rush","speed_rush"]:
		canvas.draw_circle(p, 50, Color(color, 0.16), true, -1, true)
		canvas.draw_arc(p, 49, -PI * 0.5 - 1.18, -PI * 0.5 + 1.18, 32, Color("#FFF2B8", 0.87), 3, true)
		for side in [-1.0, 1.0]:
			var edge := p + Vector2(side * 44, -4)
			var stream := PackedVector2Array([edge, p + Vector2(side * 41, 34), p + Vector2(side * 23, 62 + phase * 17)])
			canvas.draw_polyline(stream, Color(color, 0.69), 3, true)
	elif kind=="blast":
		canvas.draw_line(p+Vector2(0,-20),Vector2(p.x,-30),Color(color,0.18),85,true)
		canvas.draw_line(p+Vector2(0,-20),Vector2(p.x,-30),Color(color,0.64),42,true)
		canvas.draw_line(p+Vector2(0,-20),Vector2(p.x,-30),Color("#fff3fc"),13,true)
	elif kind=="magnet":
		canvas.draw_arc(p,62+phase*30,0,TAU,48,Color(color,(1.0-phase)*0.45),2,true)
	elif kind in ["shield","grace"]:
		canvas.draw_circle(p,55,Color(color,0.09))
		canvas.draw_arc(p,55,0,TAU,48,Color(color,0.85),3,true)
	elif kind=="slow":
		for i in range(4):
			var a:=TAU*float(i)/4.0+float(ticks)*0.025
			canvas.draw_circle(p+Vector2(cos(a),sin(a))*58,4,Color(color,0.75))

# Bounded presentation-only choreography; no combat RNG or time scaling.
static func boss_victory_tint(pattern: String) -> Color:
	return Color({"spread":"#ffd477","arc":"#f5acff","split":"#b9a4ff","summon":"#9ee5ac","ice":"#bceeff","freeze":"#8ecbff","mechanical":"#ffb482","labyrinth":"#e6c6ff"}.get(pattern,"#ffe1a4"))

static func boss_destruction(canvas: Node2D,p: Vector2,pattern: String,elapsed: int,duration: int,motion: bool) -> void:
	var t:=clampf(float(elapsed)/maxf(1.0,float(duration)),0.0,1.0)
	var color:=boss_victory_tint(pattern)
	var slot:=maxi(0,["spread","arc","split","summon","ice","freeze","mechanical","labyrinth"].find(pattern))
	canvas.draw_circle(p,lerpf(38.0,125.0,t),Color(color,0.16*(1.0-t)))
	canvas.draw_arc(p,35.0+t*205.0,0,TAU,32,Color(color,1.0-t),3,true)
	if not motion:
		return
	for pulse in range(3):
		var age:=float(elapsed-pulse*12)
		if age<0.0 or age>30.0:
			continue
		var f:=age/30.0
		var angle:=float(slot)*0.71+float(pulse)*2.1
		var origin:=p+Vector2.from_angle(angle)*float(pulse)*34.0
		for i in range(5):
			var at := origin + Vector2.from_angle(i * TAU / 5.0) * (8.0 + f * 39.0)
			canvas.draw_circle(at, 15.0 + f * 34.0, Color("#FFF4E7", 0.41 * (1.0 - f)), true, -1, true)
		canvas.draw_arc(origin,18.0+f*78.0,0,TAU,24,Color(color,0.8*(1.0-f)),3,true)
	for i in range(12):
		var angle:=TAU*float(i)/12.0+float(slot)*0.23
		var direction:=Vector2.from_angle(angle)
		var distance:=18.0+t*(100.0+float((i+slot)%4)*22.0)
		var start:=p+direction*distance
		canvas.draw_line(start,start+direction*(8.0+18.0*(1.0-t)),Color(color,1.0-t),3,true)

static func dash_weapon(canvas: CanvasItem,p: Vector2,id: String,color: Color,raise_amount: float) -> void:
	if raise_amount<=0.0:
		return
	var right: float=-1.0 if id in ["crossbreed","rebound","glacier"] else 1.0
	var machine:=id in ["mech","spectrum","steampunk"]
	var hilt:=p+Vector2(right*lerpf(35.0,23.0,raise_amount),lerpf(12.0,-23.0,raise_amount))
	var tip:=hilt+Vector2(right*lerpf(38.0,-9.0,raise_amount),lerpf(-19.0,-56.0,raise_amount))
	canvas.draw_line(p+Vector2(right*17,4),hilt,Color("#f2dfc4"),5,true)
	canvas.draw_line(hilt,tip,Color(color,0.42),13,true)
	canvas.draw_line(hilt,tip,Color("#fff1c9"),7 if machine else 3,true)
	canvas.draw_circle(tip,6 if machine else 4,Color("#fff7e5"))
