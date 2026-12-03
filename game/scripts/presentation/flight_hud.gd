extends Control
# Minimal arcade HUD: local profile, previous best score, earned coins. No in-flight pause button.
# Timed raids/trials retain the essential clock, not a dashboard.
var avatar_texture: Texture2D
var best: int=0
var coins: int=0
var remaining_seconds: int=-1

func reset() -> void:
	best=0
	coins=0
	remaining_seconds=-1
	queue_redraw()

func sync(world: RefCounted, previous_best: int, seconds: int=-1) -> void:
	var next_best:=maxi(0,previous_best)
	var next_coins:=int(world.coins)
	if best==next_best and coins==next_coins and remaining_seconds==seconds:
		return
	best=next_best
	coins=next_coins
	remaining_seconds=seconds
	queue_redraw()

func _draw() -> void:
	var font:=ThemeDB.fallback_font
	# Original local profile emblem, no network image or account required.
	var avatar:=Vector2(24,23)
	draw_circle(avatar,21,Color("#25364c"))
	draw_circle(avatar,19,Color("#7292a3"))
	draw_circle(avatar+Vector2(0,-6),6,Color("#f2e1c2"))
	draw_arc(avatar+Vector2(0,12),11,PI,TAU,24,Color("#f2e1c2"),8,true)
	if avatar_texture!=null:
		draw_texture_rect(avatar_texture,Rect2(avatar-Vector2(17,17),Vector2(34,34)),false)
	draw_arc(avatar,20,0,TAU,32,Color("#d9bc79"),2,true)
	draw_string_outline(font,Vector2(52,15),"BEST",HORIZONTAL_ALIGNMENT_LEFT,-1,11,3,Color("#241b12"))
	draw_string(font,Vector2(52,15),"BEST",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#fff0d2"))
	var score_text:=str(best)
	var score_size:=24
	while score_size>12 and font.get_string_size(score_text,HORIZONTAL_ALIGNMENT_LEFT,-1,score_size).x>145.0:
		score_size-=1
	draw_string_outline(font,Vector2(52,38),score_text,HORIZONTAL_ALIGNMENT_LEFT,-1,score_size,4,Color("#241b12"))
	draw_string(font,Vector2(52,38),score_text,HORIZONTAL_ALIGNMENT_LEFT,-1,score_size,Color("#fff0d2"))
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
