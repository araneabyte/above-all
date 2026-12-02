extends Control
# Presentation snapshot only; does not own combat, progression or input.
const FX=preload("res://scripts/presentation/flight_fx.gd")
const LABELS={"rush":"RUSH","speed_rush":"SPEED","blast":"BLAST","multi":"TWIN","magnet":"MAG","slow":"SLOW","shield":"AEGIS","grace":"SAFE","echo":"ECHO"}
const ORDER=["rush","speed_rush","blast","multi","magnet","slow","shield","grace","echo"]
var mode_text: String=""
var score: int=0
var coins: int=0
var power: int=1
var timers: Dictionary={}
var peaks: Dictionary={}

func reset() -> void:
	timers.clear()
	peaks.clear()
	queue_redraw()

func sync(world: RefCounted, mode: String) -> void:
	mode_text=mode
	score=world.score
	coins=world.coins
	power=world.attack_level
	for id in ORDER:
		var ticks:=int(world.effects.get(id,0))
		if ticks<=0:
			timers.erase(id)
			peaks.erase(id)
		else:
			timers[id]=ticks
			peaks[id]=maxi(ticks,int(peaks.get(id,0)))
	queue_redraw()

func _draw() -> void:
	var font:=ThemeDB.fallback_font
	draw_string(font,Vector2(8,19),mode_text,HORIZONTAL_ALIGNMENT_LEFT,330,13,Color("#b8d0db"))
	draw_string(font,Vector2(8,45),"%d" % score,HORIZONTAL_ALIGNMENT_LEFT,155,25,Color("#fff2d3"))
	draw_circle(Vector2(177,37),7,Color("#e9c477"))
	draw_arc(Vector2(177,37),4,0,TAU,16,Color("#fff2b8"),1.4,true)
	draw_string(font,Vector2(190,44),str(coins),HORIZONTAL_ALIGNMENT_LEFT,140,20,Color("#f3d190"))
	if timers.is_empty():
		draw_string(font,Vector2(8,77),"FIREPOWER  %02d" % power,HORIZONTAL_ALIGNMENT_LEFT,420,14,Color("#98d9c8"))
		return
	var count:=timers.size()+1
	var width:=floorf(440.0/float(count))
	var x:=8.0
	draw_string(font,Vector2(x,65),"ATK",HORIZONTAL_ALIGNMENT_LEFT,width-4,11,Color("#a1c9bf"))
	draw_string(font,Vector2(x,79),str(power),HORIZONTAL_ALIGNMENT_LEFT,width-4,13,Color("#c7f2dc"))
	x+=width
	for id in ORDER:
		if not timers.has(id):
			continue
		var left:=int(timers[id])
		var fraction:=clampf(float(left)/maxf(1.0,float(peaks[id])),0.0,1.0)
		var color:=FX.tint(id)
		draw_string(font,Vector2(x,65),str(LABELS[id]),HORIZONTAL_ALIGNMENT_LEFT,width-3,10,color)
		draw_string(font,Vector2(x,79),"%.1fs" % (float(left)/60.0),HORIZONTAL_ALIGNMENT_LEFT,width-3,11,Color("#e6f0ed"))
		draw_rect(Rect2(x,83,width-4,3),Color("#34495c"))
		draw_rect(Rect2(x,83,(width-4)*fraction,3),color)
		x+=width
