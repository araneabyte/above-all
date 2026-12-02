extends Control
# Minimal arcade HUD: only earned coins during normal flight. Pause is a separate button.
# Timed raids/trials retain the essential clock, not a dashboard.
var coins: int=0
var remaining_seconds: int=-1

func reset() -> void:
	coins=0
	remaining_seconds=-1
	queue_redraw()

func sync(world: RefCounted, seconds: int=-1) -> void:
	coins=world.coins
	remaining_seconds=seconds
	queue_redraw()

func _draw() -> void:
	var font:=ThemeDB.fallback_font
	var value:=str(coins)
	var width:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
	var at:=Vector2(414-width,32)
	draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,28,5,Color("#241b12"))
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color("#ffe27b"))
	draw_circle(Vector2(434,23),12,Color("#7d4921"))
	draw_circle(Vector2(434,22),10,Color("#edb649"))
	draw_arc(Vector2(434,22),7,0,TAU,24,Color("#fff1a2"),2,true)
	draw_line(Vector2(434,17),Vector2(434,27),Color("#fff1a2"),2,true)
	if remaining_seconds>=0:
		var clock: String="%d:%02d" % [remaining_seconds/60,remaining_seconds%60]
		var x:=228-font.get_string_size(clock,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x*0.5
		var pos:=Vector2(x,28)
		draw_string_outline(font,pos,clock,HORIZONTAL_ALIGNMENT_LEFT,-1,18,4,Color("#241b12"))
		draw_string(font,pos,clock,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#fff0d2"))
