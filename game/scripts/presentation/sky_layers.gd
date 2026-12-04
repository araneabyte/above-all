extends RefCounted

const Art = preload("res://scripts/presentation/fantasy_art.gd")

const THEMES := [
	["forest","#C2EAE2","#E7F4E6","#73A693","#F6F4ED","canopy"],
	["canyon","#2b222b","#573d39","#a5694c","#e5b885","ridge"],
	["frost","#142d43","#396578","#63a4b4","#c1e7ec","shard"],
	["volcanic","#27182b","#713a49","#af6255","#ffc081","ridge"],
	["abyss","#17182f","#44365f","#735887","#ecc9e3","island"]
]
const FIELD := Vector2(480,854)

static func paint(canvas: Node2D, bank: RefCounted, stars: PackedVector2Array, scroll: float, stage: int, next_stage_weight: float, bounds: Rect2 = Rect2(Vector2.ZERO, FIELD), tuning: Dictionary = {}) -> void:
	var theme_data: Array=THEMES[posmod(stage,THEMES.size())]
	var upcoming: Array=THEMES[posmod(stage+1,THEMES.size())]
	var id: String=theme_data[0]
	var dark:=Color(theme_data[1]).lerp(Color(upcoming[1]),next_stage_weight)
	var light:=Color(theme_data[2]).lerp(Color(upcoming[2]),next_stage_weight)
	var foreground:=Color(theme_data[3]).lerp(Color(upcoming[3]),next_stage_weight)
	var glow:=Color(theme_data[4]).lerp(Color(upcoming[4]),next_stage_weight)
	var corners:=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,Vector2(bounds.position.x,bounds.end.y)])
	canvas.draw_polygon(corners,PackedColorArray([dark,dark,light,light]))
	var whole:=floori(scroll)
	var tile_height := FIELD.y * float(tuning.get("sky_repetition",1.0))
	var travel := fposmod(scroll*float(tuning.get("sky_speed",0.12)),tile_height)
	var sky_width := maxf(FIELD.x,bounds.size.x) + maxf(0,float(tuning.get("overscan",0)))*2
	var tile := Vector2(sky_width,tile_height)
	var old_sky := "sky_"+id
	var next_sky := "sky_"+str(upcoming[0])
	var start_y := bounds.position.y+travel-tile_height
	var tiles := ceili(bounds.size.y/tile_height)+2
	if bank.optional_texture(old_sky,"idle",0)!=null:
		for index in range(tiles):
			bank.paint(canvas,old_sky,"idle",whole,Vector2(bounds.get_center().x,start_y+(index+0.5)*tile_height),tile)
	if next_stage_weight>0.0 and bank.optional_texture(next_sky,"idle",0)!=null:
		for index in range(tiles):
			bank.paint(canvas,next_sky,"idle",whole,Vector2(bounds.get_center().x,start_y+(index+0.5)*tile_height),tile,Color(1,1,1,next_stage_weight))
	var middle:=id+"_"+str(theme_data[5])
	for i in range(int(tuning.get("decorations",6))):
		var edge := bounds.position.x + 31.0 - float(tuning.get("overscan",0)) if i%2==0 else bounds.end.x - 31.0 + float(tuning.get("overscan",0))
		var origin:=Vector2(edge,bounds.position.y+fposmod(i*267.0+scroll*float(tuning.get("landmark_speed",0.27)),bounds.size.y+248.0)-124.0)
		if not bank.paint(canvas,middle,"idle",whole+i,origin,Vector2(224,155)*float(tuning.get("layer_scale",1.0)),Color(1,1,1,0.5)):
			_landmark(canvas,origin,foreground,glow,str(theme_data[5]),i%2==0)
	var has_motes: bool=bank.optional_texture("sky_mote","idle",0)!=null
	for i in range(stars.size()):
		var p:=stars[i]
		p.x=bounds.position.x+p.x/FIELD.x*bounds.size.x
		p.y=bounds.position.y+fposmod(p.y+scroll*(0.35+float(i%3)*0.42),bounds.size.y)
		var size:=1.0+float(i%3)*0.4
		if has_motes:
			bank.paint(canvas,"sky_mote","idle",whole+i,p,Vector2.ONE*size*2,Color(glow,0.6))
		else:
			canvas.draw_circle(p,size,Color(glow,0.45))
	for i in range(5):
		var p:=Vector2(bounds.position.x + 24 if i%2==0 else bounds.end.x - 24,bounds.position.y+fposmod(i*216.0+scroll*float(tuning.get("cloud_speed",0.72)),bounds.size.y+228.0)-114)
		if not bank.paint(canvas,"sky_cloud","idle",whole+i,p,Vector2(260,62)*float(tuning.get("layer_scale",1.0)),Color(glow,0.2)):
			canvas.draw_set_transform(p,0,Vector2(1,0.22))
			canvas.draw_circle(Vector2.ZERO,120,Color(glow,0.06))
			canvas.draw_set_transform(Vector2.ZERO)

static func home(canvas: Node2D, bank: RefCounted, stars: PackedVector2Array, age: float, bounds: Rect2, effects: bool) -> void:
	if bank.optional_texture("sky_forest", "idle", 0) != null:
		paint(canvas, bank, stars, age, 0, 0.0, bounds)
		return
	Art.wash(canvas, bounds, Color("#75BBB9"), Color("#C4E4DB"))
	var sun := bounds.position + bounds.size * Vector2(0.57, 0.18)
	Art.oval(canvas, sun, Vector2(184, 136), Color("#FDF1C3", 0.20))
	Art.oval(canvas, sun, Vector2(128, 103), Color("#FFF1C0", 0.23))
	Art.wash(canvas, Rect2(bounds.position + Vector2(0, bounds.size.y * 0.48),
		Vector2(bounds.size.x, bounds.size.y * 0.52)), Color("#F2E8C4", 0.0), Color("#E6E9C2", 0.85))
	for i in range(8):
		var point := bounds.position + bounds.size * Vector2(-0.10 if i % 2 == 0 else 1.10, 0.24 + i * 0.10)
		_cloud(canvas, point + Vector2(18.0 * sin(float(i) * 1.3 + age * 0.008), 0),
			152.0 - i % 3 * 19.0, Color("#F0F5DB", 0.45))
		_cloud(canvas, point + Vector2(0, 30), 191.0 - i % 3 * 19.0, Color("#447F84", 0.14))
	for i in range(5):
		var point := bounds.position + bounds.size * Vector2(0.12 + i * 0.21, 0.84 + 0.084 * sin(i * 2.1))
		var width := 33.0 + (i * 43 % 74)
		var top := Color("#519894", 0.22)
		canvas.draw_colored_polygon(PackedVector2Array([point - Vector2(width, 0),
			point + Vector2(-width * 0.42, -23), point + Vector2(width * 0.32, -16),
			point + Vector2(width, 0), point + Vector2(width * 0.21, 65),
			point + Vector2(-width * 0.31, 54)]), top)
		Art.oval(canvas, point, Vector2(width * 0.78, 11), Color("#E2F3D7", 0.42))
	for i in range(18):
		var mote := bounds.position + bounds.size * (stars[i] / FIELD)
		var glow := 0.33 + 0.20 * sin(float(i) + age * 0.025)
		if effects:
			Art.glint(canvas, mote, 2.0 + float(i % 3), Color("#FFF8D2", glow))
		else:
			canvas.draw_circle(mote, 1.2, Color("#FFF8D2", 0.48))

static func _cloud(canvas: Node2D, center: Vector2, width: float, tint: Color) -> void:
	Art.oval(canvas, center, Vector2(width, 26), tint)
	Art.oval(canvas, center + Vector2(width * 0.10, -13), Vector2(width * 0.73, 28), tint)
	Art.oval(canvas, center + Vector2(-width * 0.19, -25), Vector2(width * 0.41, 27), tint)

static func _landmark(canvas: Node2D,p: Vector2,color: Color,glow: Color,kind: String,left: bool) -> void:
	var vertices:=PackedVector2Array()
	var accent:=PackedVector2Array()
	match kind:
		"canopy":
			canvas.draw_circle(p+Vector2(0,12),86,Color(color,0.22))
			canvas.draw_circle(p+Vector2(23 if left else -23,-61),55,Color(color,0.27))
			canvas.draw_circle(p+Vector2(-20 if left else 20,62),65,Color(glow,0.08))
			return
		"ridge":
			vertices=PackedVector2Array([Vector2(-114,31),Vector2(-66,-21),Vector2(-46,-13),Vector2(-14,-63),Vector2(21,-27),Vector2(71,-44),Vector2(113,28),Vector2(65,84),Vector2(-77,75)])
			accent=PackedVector2Array([Vector2(-66,-21),Vector2(-46,-13),Vector2(-14,-63),Vector2(21,-27),Vector2(71,-44)])
		"shard":
			vertices=PackedVector2Array([Vector2(-105,39),Vector2(-40,-23),Vector2(-24,6),Vector2(13,-76),Vector2(60,-26),Vector2(108,22),Vector2(54,56),Vector2(3,110)])
			accent=PackedVector2Array([Vector2(13,-76),Vector2(28,-1),Vector2(3,110)])
		_:
			vertices=PackedVector2Array([Vector2(-111,1),Vector2(-45,-34),Vector2(35,-27),Vector2(108,9),Vector2(45,62),Vector2(-6,109),Vector2(-64,63)])
			accent=PackedVector2Array([Vector2(-111,1),Vector2(-45,-34),Vector2(35,-27),Vector2(108,9)])
	canvas.draw_set_transform(p,0,Vector2(1 if left else -1,1))
	canvas.draw_colored_polygon(vertices,Color(color,0.32))
	canvas.draw_polyline(accent,Color(glow,0.28),2,true)
	canvas.draw_set_transform(Vector2.ZERO)
