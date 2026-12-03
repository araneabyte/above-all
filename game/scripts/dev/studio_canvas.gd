extends Control

const Bank = preload("res://scripts/presentation/sprite_bank.gd")
const Skies = preload("res://scripts/presentation/sky_layers.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const ProjectileArt = preload("res://scripts/presentation/projectile_art.gd")

var bank: RefCounted
var sheet: Texture2D
var sprite_id := "guardian_fairy"
var state := "flight"
var draft: Dictionary = {}
var asset_size := Vector2(112,118)
var clock := 0.0
var playing := true
var frame := 0
var show_collision := false
var collision_radius := 14.0
var collision_offset := Vector2.ZERO
var mode := "asset"
var stage := 0
var bounds := Rect2(0,0,480,854)
var moving := false
var projectile_role := ""
var element := ""
var tuning: Dictionary = {}
var world := Combat.new()
var stars := PackedVector2Array([Vector2(20,98),Vector2(400,45),Vector2(142,548),Vector2(300,375),Vector2(460,658)])

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not playing:
		return
	clock += delta*60.0
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if mode == "projectile" and playing and is_visible_in_tree():
		step_projectiles()

func step_projectiles() -> void:
	world.ticks += 1
	var x := 240.0 + sin(world.ticks*0.045)*135.0 if moving else 240.0
	if world.enemies.is_empty():
		world.spawn_enemy(Vector2(x,340),160,0)
	var target: Dictionary = world.enemies.front()
	target["pos"] = Vector2(x,340)
	if world.ticks % int(tuning.get("interval",8)) == 1:
		var count := int(tuning.get("count",1))
		var origin := Vector2(240,680+float(tuning.get("shot_y",-21)))
		for i in range(count):
			var angle := deg_to_rad(float(tuning.get("spread",9))*(i-(count-1)*0.5))
			var damage := int(tuning.get("damage",1))
			var scale_factor := float(tuning.get("shot_scale",1.0))
			var critical := projectile_role == "critical"
			if critical:
				damage = roundi(damage*float(tuning.get("critical_multiplier",1.5)))
			world.fire(origin,damage,projectile_role,element,Vector2.UP.rotated(angle)*float(tuning.get("speed",780)),scale_factor,critical)
			world.shots[-1]["expires"] = world.ticks + int(tuning.get("lifetime",180))
			world.shots[-1]["homing_range"] = float(tuning.get("homing_range",900))
			world.shots[-1]["homing_speed"] = float(tuning.get("speed",780))
	world.lab_tuning = tuning
	world._resolve_shots()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#253848"))
	if not is_instance_valid(bank):
		return
	if mode == "asset":
		_draw_asset()
		return
	var zoom := minf(size.x/bounds.size.x,size.y/bounds.size.y)
	var transform := Transform2D(0,Vector2.ONE*zoom,0,size*0.5-bounds.get_center()*zoom)
	draw_set_transform_matrix(transform)
	if mode == "scenery":
		# The shared painter resets its draw transform. Draw through a scaled child instead.
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	for target in world.enemies:
		_scaled_sprite(transform, "enemy_normal", target["pos"], Vector2(46,46),Color("#E0989A"))
		draw_set_transform_matrix(transform)
		draw_arc(target["pos"],float(target["radius"]),0,TAU,24,Color("#F9D9AA"),2,true)
	_scaled_sprite(transform, "guardian_fairy", Vector2(240,680), Vector2(112,118),Color("#94E0CC"))
	for shot in world.shots:
		var copy := shot.duplicate(false)
		copy["pos"] = transform * (shot["pos"] as Vector2)
		copy["size_scale"] = float(shot["size_scale"])*zoom
		draw_set_transform_matrix(Transform2D.IDENTITY)
		ProjectileArt.paint(self,bank,copy,world.ticks)
		draw_arc(copy["pos"],float(tuning.get("shot_radius",3))*zoom,0,TAU,18,Color(1,1,1,0.52),1)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _scaled_sprite(transform: Transform2D, id: String, at: Vector2, dimensions: Vector2, tint: Color) -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var zoom := transform.get_scale().x
	var texture: Texture2D = bank.object_texture(id,"flight",tint,0,id.trim_prefix("guardian_"))
	var center := transform * at
	draw_texture_rect(texture,Rect2(center-dimensions*zoom*0.5,dimensions*zoom),false)

func _draw_asset() -> void:
	var center := size*0.5
	var elapsed := floori(clock)
	if sheet == null or draft.is_empty():
		if not bank.paint(self,sprite_id,state,elapsed,center,asset_size):
			var fallback: Texture2D = bank.texture(sprite_id.trim_prefix("guardian_"),Color("#9CDDC6"),elapsed/8)
			draw_texture_rect(fallback,Rect2(center-asset_size*0.5,asset_size),false)
	else:
		var durations: Array = []
		var total := 0
		for ticks in draft["durations"]:
			total += int(ticks)
			durations.append(total)
		var playhead := floori(clock*float(draft["speed"]))
		var next := str(draft.get("next",""))
		if playing and not bool(draft["loop"]) and playhead>=total and not next.is_empty() and next!=state:
			if bank.paint(self,sprite_id,next,playhead-total,center,asset_size):
				return
		var index := Bank.frame_at(durations, playhead,bool(draft["loop"]),bool(draft["ping_pong"])) if playing else clampi(frame,0,durations.size()-1)
		var cell := int(draft["sequence"][index])
		var columns := int(draft["columns"])
		var cell_size := Vector2(draft["width"],draft["height"])
		var source := Rect2(Vector2(cell%columns,cell/columns)*cell_size,cell_size)
		var box := asset_size*float(draft["scale"])
		var fit := cell_size * minf(box.x/cell_size.x,box.y/cell_size.y)
		var pivot := Vector2(draft["pivot_x"],draft["pivot_y"])
		draw_set_transform(center+Vector2(draft["offset_x"],draft["offset_y"]),deg_to_rad(draft["rotation"]),
			Vector2(-1,1) if bool(draft["mirror"]) else Vector2.ONE)
		draw_texture_rect_region(sheet,Rect2(-fit*pivot,fit),source)
		draw_set_transform(Vector2.ZERO)
		var marker := str(draft.get("markers",{}).get(str(index),""))
		if not marker.is_empty():
			draw_string(ThemeDB.fallback_font,Vector2(12,size.y-13),marker,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#FAE7AA"))
	if show_collision:
		draw_arc(center+collision_offset,collision_radius,0,TAU,36,Color("#FFB979"),2,true)
		draw_line(center-Vector2(5,0),center+Vector2(5,0),Color.WHITE,1)
		draw_line(center-Vector2(0,5),center+Vector2(0,5),Color.WHITE,1)
