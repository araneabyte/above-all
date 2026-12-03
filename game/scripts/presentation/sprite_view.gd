extends Control

var bank: RefCounted
var art_id: String
var art_state: String
var fallback: String
var tint:=Color.WHITE
var age: float=0.0
var reduced_motion := false
var fruit_rarity := "common"

func show_clip(id: String,state: String,kind: String,color: Color) -> void:
	art_id=id
	art_state=state
	fallback=kind
	tint=color
	age=0.0
	queue_redraw()

func _process(delta: float) -> void:
	if is_visible_in_tree() and (not reduced_motion or (art_state in ["hatch","evolve"] and age<60.0)):
		age+=delta*60.0
		queue_redraw()

func _draw() -> void:
	if bank==null or art_id.is_empty():
		return
	var center:=size*0.5
	var fit:=Vector2.ONE*minf(size.x,size.y)*0.93
	var elapsed:=floori(age)
	var one_shot:=art_state in ["hatch","evolve","victory"]
	var t:=clampf(age/60.0,0.0,1.0)
	if one_shot:
		var glow:=Color(tint,0.26*(1.0-t))
		draw_circle(center,fit.x*(0.24+0.30*t),glow)
		for i in range(10):
			var spark:=Vector2.from_angle(TAU*float(i)/10.0+age*0.018)
			draw_circle(center+spark*fit.x*(0.21+t*0.31),2.0*(1.0-t),Color(tint,1.0-t))
	if bank.paint(self,art_id,art_state,elapsed,center,fit):
		return
	var kind:=fallback
	var scale_factor:=1.0
	if art_state=="hatch" and t<0.42:
		var fruit: Texture2D=bank.approved_drop("fruit_"+fruit_rarity)
		if fruit!=null:
			draw_texture_rect(fruit,Rect2(center-fit*0.38,fit*0.76),false)
			return
		kind="egg"
	if one_shot:
		scale_factor=0.74+sin(t*PI*0.5)*0.26+sin(t*TAU*2.0)*(1.0-t)*0.15
	var picture: Texture2D=bank.texture(kind,tint,elapsed/7)
	fit*=scale_factor
	if picture!=null:
		draw_texture_rect(picture,Rect2(center-fit*0.5,fit),false)
