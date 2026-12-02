extends RefCounted
# Bounded and replay-independent display state.
const TRAIL_LIMIT:=9
const POPUP_LIMIT:=6
var trail: Array[Vector2]=[]
var popups: Array[Dictionary]=[]
var boss_hp: float=0.0
var boss_display_hp: float=0.0
var boss_id: String=""
var bank_angle: float=0.0
var reward_total: int=0
var reward_age: int=0
var damage_total: int=0
var damage_age: int=0
var damage_pos:=Vector2.ZERO

func reset() -> void:
	trail.clear()
	popups.clear()
	boss_id=""
	boss_hp=0
	boss_display_hp=0
	bank_angle=0
	reward_total=0
	reward_age=0
	damage_total=0
	damage_age=0

func advance(pos: Vector2, velocity: Vector2, rushing: bool, motion: bool) -> void:
	bank_angle=lerpf(bank_angle,clampf(velocity.x/120.0,-0.13,0.13) if motion else 0.0,0.2)
	if rushing and motion:
		trail.push_front(pos)
		if trail.size()>TRAIL_LIMIT:
			trail.pop_back()
	else:
		trail.clear()
	for i in range(popups.size()-1,-1,-1):
		popups[i]["age"]=int(popups[i]["age"])+1
		if int(popups[i]["age"])>=48:
			popups.remove_at(i)
	if reward_age>0:
		reward_age-=1
		if reward_age==0:
			reward_total=0
	if damage_age>0:
		damage_age-=1
		if damage_age==0:
			damage_total=0
	boss_display_hp=move_toward(boss_display_hp,boss_hp,0.012)

func observe_boss(id: String, fraction: float) -> void:
	if id!=boss_id:
		boss_id=id
		boss_display_hp=fraction
	boss_hp=clampf(fraction,0.0,1.0)
	if boss_display_hp<boss_hp:
		boss_display_hp=boss_hp

func reward(value: int) -> void:
	if value<=0:
		return
	reward_total+=value
	reward_age=40

func damage(value: int, pos: Vector2) -> void:
	if value<=0:
		return
	damage_total+=value
	damage_age=24
	damage_pos=pos

func notice(value: String, pos: Vector2, color: Color) -> void:
	if popups.size()>=POPUP_LIMIT:
		popups.pop_front()
	popups.append({"text":value,"pos":pos,"color":color,"age":0})

func paint_trail(canvas: CanvasItem, color: Color) -> void:
	for i in range(trail.size()-1,0,-1):
		var t:=float(i)/TRAIL_LIMIT
		var p:=trail[i]+Vector2(0,14+float(i)*9)
		canvas.draw_line(p,p+Vector2(0,28+float(i)*6),Color(color,(1.0-t)*0.18),maxf(3.0,34.0*(1.0-t)),true)

func _label(canvas: CanvasItem,value: String,p: Vector2,color: Color,size: int) -> void:
	var font:=ThemeDB.fallback_font
	var width:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var at:=Vector2(clampf(p.x-width*0.5,12.0,maxf(12.0,468.0-width)),clampf(p.y,158.0,824.0))
	canvas.draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(0.04,0.08,0.12,color.a))
	canvas.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func paint(canvas: CanvasItem,player: Vector2,motion: bool) -> void:
	if reward_age>0:
		var rise:=float(40-reward_age)*0.55 if motion else 0.0
		_label(canvas,"+%d coins" % reward_total,player+Vector2(0,-77-rise),Color(1.0,0.85,0.46,minf(1.0,reward_age/12.0)),19)
	if damage_age>0:
		var rise:=float(24-damage_age)*0.85 if motion else 0.0
		_label(canvas,"-%d" % damage_total,damage_pos+Vector2(0,-32-rise),Color(1.0,0.94,0.83,minf(1.0,damage_age/8.0)),22)
	for entry in popups:
		var age:=int(entry["age"])
		var color: Color=entry["color"]
		color.a=minf(1.0,float(48-age)/15.0)
		var p: Vector2=entry["pos"]
		_label(canvas,str(entry["text"]),p+Vector2(0,-float(age)*0.45 if motion else 0.0),color,15)
