extends RefCounted

const Art = preload("res://scripts/presentation/prototype_art.gd")
const ROOT := "res://assets/sprites/"
const MAX_CLIP_FRAMES := 64
const MAX_TEXTURES := 192
const FRAME_COUNT := 4
const DROP_ART := {
	"pickup_coin":"coin", "pickup_gem":"gem_green", "pickup_gem20":"gem_blue", "pickup_gem40":"gem_purple",
	"pickup_attack":"clover", "pickup_multi":"mushroom", "pickup_magnet":"magnet",
	"pickup_rush":"meteor", "pickup_speed_rush":"meteor", "pickup_slow":"freeze", "pickup_blast":"kaboom",
	"pickup_shield":"shield", "pickup_star":"star", "pickup_energy":"diamond",
	"enemy_chest":"treasure_chest"
}
var approved_drops: ConfigFile
var preview_root := ""


var cache: Dictionary={}
var clips: Dictionary={}
var resolved_clips: Dictionary={}

func _valid(value: String) -> bool:
	if value.is_empty():
		return false
	for i in range(value.length()):
		var n:=value.unicode_at(i)
		if not ((n>=97 and n<=122) or (n>=48 and n<=57) or n==95):
			return false
	return true

func _clip(folder: String) -> Dictionary:
	if clips.has(folder):
		return clips[folder]
	var config:=ConfigFile.new()
	config.load(folder+"/clip.cfg")
	var count:=0
	var region:=Vector2i(
		int(config.get_value("clip","width",0)),
		int(config.get_value("clip","height",0))
	)
	var columns:=1
	var sheet_name := str(config.get_value("clip","sheet_file","sheet.png"))
	if sheet_name != sheet_name.get_file() or sheet_name.get_extension() != "png":
		sheet_name = "sheet.png"
	var has_sheet := _has_texture(folder + "/" + sheet_name) and region.x > 0 and region.y > 0
	if has_sheet:
		var sheet:=_load_texture(folder+"/"+sheet_name)
		if sheet!=null and region.x<=sheet.get_width() and region.y<=sheet.get_height():
			var rows:=sheet.get_height()/region.y
			columns=maxi(1,sheet.get_width()/region.x)
			count=clampi(int(config.get_value("clip","frames",columns*rows)),1,MAX_CLIP_FRAMES)
	else:
		for i in range(MAX_CLIP_FRAMES):
			if not ResourceLoader.exists(folder+"/%02d.png" % i,"Texture2D"):
				break
			count+=1
	var durations: Array=[]
	var ticks:=0
	var configured: Variant=config.get_value("clip","durations",[])
	var default_ticks:=clampi(int(config.get_value("clip","frame_ticks",6)),1,240)
	for i in range(count):
		ticks+=clampi(int(configured[i]),1,240) if configured is Array and i<configured.size() else default_ticks
		durations.append(ticks)
	var pivot:=Vector2(
		clampf(float(config.get_value("clip","pivot_x",0.5)),0.0,1.0),
		clampf(float(config.get_value("clip","pivot_y",0.5)),0.0,1.0)
	)
	var sequence: Variant = config.get_value("clip","sequence",[])
	var capacity := 0
	if has_sheet:
		var sheet := _load_texture(folder+"/"+sheet_name)
		if sheet != null:
			capacity = columns * (sheet.get_height() / region.y)
		if not sequence is Array or sequence.size() != count or sequence.any(func(frame: Variant) -> bool: return not frame is int or frame < 0 or frame >= capacity):
			sequence = []
			count = mini(count,capacity)
	clips[folder]={"count":count,"sheet":has_sheet,"sheet_name":sheet_name,"region":region,"columns":columns,"sequence":sequence,
		"durations":durations,"ticks":ticks,"pivot":pivot,"scale":clampf(float(config.get_value("clip","scale",1.0)),0.1,4.0),
		"loop":bool(config.get_value("clip","loop",true)),"next":str(config.get_value("clip","next","")),
		"ping_pong":bool(config.get_value("clip","ping_pong",false)),
		"speed":clampf(float(config.get_value("clip","speed",1.0)),0.1,4.0),
		"offset":Vector2(config.get_value("clip","offset_x",0.0),config.get_value("clip","offset_y",0.0)).clamp(Vector2(-300,-300),Vector2(300,300)),
		"rotation":deg_to_rad(clampf(float(config.get_value("clip","rotation",0.0)),-180,180)),
		"mirror":bool(config.get_value("clip","mirror",false)), "fit":bool(config.get_value("clip","fit",false)),
		"underlay":_has_layer(folder+"/underlay"),"overlay":_has_layer(folder+"/overlay")}
	return clips[folder]

func _has_layer(folder: String) -> bool:
	return ResourceLoader.exists(folder+"/sheet.png","Texture2D") or ResourceLoader.exists(folder+"/00.png","Texture2D")

func _remember(key: String, value: Texture2D) -> Texture2D:
	if cache.size()>=MAX_TEXTURES:
		cache.erase(cache.keys()[0])
	cache[key]=value
	return value

func _has_texture(path: String) -> bool:
	return FileAccess.file_exists(path) if path.begins_with("user://") else ResourceLoader.exists(path,"Texture2D")

func _load_texture(path: String) -> Texture2D:
	if cache.has(path):
		return cache[path]
	if not _has_texture(path):
		return null
	if path.begins_with("user://"):
		var image := Image.load_from_file(path)
		return _remember(path,ImageTexture.create_from_image(image)) if image != null and not image.is_empty() else null
	return _remember(path,load(path) as Texture2D)

func _frame(folder: String, clip: Dictionary, index: int, layer: String = "") -> Texture2D:
	var source:=folder if layer.is_empty() else folder+"/"+layer
	if not bool(clip["sheet"]):
		return _load_texture(source+"/%02d.png" % index)
	var key:="%s#%d" % [source,index]
	if cache.has(key):
		return cache[key]
	var sheet_file := str(clip["sheet_name"]) if layer.is_empty() else "sheet.png"
	var sheet:=_load_texture(source+"/"+sheet_file)
	if sheet==null:
		return null
	var size: Vector2i=clip["region"]
	var columns:=int(clip["columns"])
	var sequence: Array = clip["sequence"]
	var cell := int(sequence[index]) if not sequence.is_empty() else index
	var rect:=Rect2(Vector2(cell%columns,cell/columns)*Vector2(size),Vector2(size))
	if not Rect2(Vector2.ZERO,sheet.get_size()).encloses(rect):
		return null
	var atlas:=AtlasTexture.new()
	atlas.atlas=sheet
	atlas.region=rect
	atlas.filter_clip=true
	return _remember(key,atlas)

func _find(id: String, state: String) -> String:
	if not _valid(id) or not _valid(state):
		return ""
	var key:=id+":"+state
	if resolved_clips.has(key):
		return str(resolved_clips[key])
	var root:=ROOT+id
	var folders := [_exact_folder(id,state), _exact_folder(id,"idle"), root]
	for folder in folders:
		if folder.is_empty():
			continue
		if int(_clip(folder)["count"])>0:
			resolved_clips[key]=folder
			return folder
	resolved_clips[key]=""
	return ""

func _exact_folder(id: String,state: String) -> String:
	if not preview_root.is_empty():
		var draft := preview_root.path_join(id).path_join(state)
		if int(_clip(draft)["count"]) > 0:
			return draft
	var shipped := ROOT + id + "/" + state
	return shipped if int(_clip(shipped)["count"]) > 0 else ""

static func frame_at(durations: Array, tick: int, loop: bool, ping_pong: bool) -> int:
	if durations.is_empty():
		return 0
	var forward := int(durations.back())
	var start := int(durations[0])
	var end := int(durations[-2]) if durations.size() > 2 else forward
	var cycle := forward + end - start if ping_pong and durations.size() > 2 else forward
	var playhead := posmod(tick, cycle) if loop else clampi(tick,0,cycle-1)
	if playhead >= forward:
		playhead = end - 1 - (playhead - forward)
	for i in range(durations.size()):
		if playhead < int(durations[i]):
			return i
	return 0

func _animated_frame(clip: Dictionary, elapsed: int) -> int:
	return frame_at(clip["durations"], floori(elapsed * float(clip["speed"])), bool(clip["loop"]), bool(clip["ping_pong"]))

func exact_texture(id: String,state: String,frame: int = 0) -> Texture2D:
	if not _valid(id) or not _valid(state):
		return null
	var folder := _exact_folder(id,state)
	if folder.is_empty():
		return null
	var clip := _clip(folder)
	return _frame(folder,clip,posmod(frame,int(clip["count"])))

func optional_texture(id: String,state: String,frame: int) -> Texture2D:
	var folder:=_find(id,state)
	if folder.is_empty():
		return null
	var clip:=_clip(folder)
	return _frame(folder,clip,posmod(frame,int(clip["count"])))

func object_texture(id: String,state: String,tint: Color,frame: int,fallback: String,raster_scale: int = 1) -> Texture2D:
	var value:=optional_texture(id,state,frame)
	if value==null:
		value=approved_drop(str(DROP_ART.get(id,id)),frame*8,state)
	return value if value!=null else texture(fallback,tint,frame,raster_scale)

func texture(kind: String,tint: Color,frame: int=0,raster_scale: int = 1) -> Texture2D:
	# Boss and coin procedural art have no frame-dependent geometry.
	var index:=0 if kind=="boss" or kind.begins_with("boss_") or kind=="coin" else posmod(frame,FRAME_COUNT)
	var key:=kind+":"+tint.to_html()+":"+str(index)+":"+str(raster_scale)
	if cache.has(key):
		return cache[key]
	var value:=optional_texture(kind,"idle",frame)
	return value if value!=null else _remember(key,Art.texture(kind,tint,index,raster_scale))

# Returns false so the caller can draw an original procedural effect in place.
func paint_exact(canvas: CanvasItem,id: String,state: String,elapsed: int,p: Vector2,size: Vector2,modulate: Color=Color.WHITE,rotation: float=0.0) -> bool:
	if not _valid(id) or not _valid(state):
		return false
	var folder:=_exact_folder(id,state)
	return not folder.is_empty() and _paint_clip(canvas,id,folder,elapsed,p,size,modulate,rotation)

func paint(canvas: CanvasItem,id: String,state: String,elapsed: int,p: Vector2,size: Vector2,modulate: Color=Color.WHITE,rotation: float=0.0) -> bool:
	if _paint_clip(canvas,id,_find(id,state),elapsed,p,size,modulate,rotation):
		return true
	var texture:=approved_drop(str(DROP_ART.get(id,id)),elapsed,state)
	if texture==null:
		return false
	canvas.draw_set_transform(p,rotation)
	canvas.draw_texture_rect(texture,Rect2(-size*0.5,size),false,modulate)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

func approved_pose(id: String, pose: int) -> Texture2D:
	return approved_drop(id, clampi(pose, 0, 2) * 8)

func approved_drop(id: String,elapsed: int=0,state: String="idle") -> Texture2D:
	if approved_drops==null:
		approved_drops=ConfigFile.new()
		approved_drops.load(ROOT+"approved_drops.cfg")
	if not approved_drops.has_section_key("frames",id):
		return null
	var frames: Array=approved_drops.get_value("frames",id+":"+state,approved_drops.get_value("frames",id))
	var index:=int(frames[posmod(floori(elapsed/8.0),frames.size())])
	var key:="approved_drop:%d" % index
	if cache.has(key):
		return cache[key]
	var sheet:=_load_texture(ROOT+"approved_drops.png")
	if sheet==null:
		return null
	var cell:=int(approved_drops.get_value("atlas","cell"))
	var columns:=int(approved_drops.get_value("atlas","columns"))
	var value:=AtlasTexture.new()
	value.atlas=sheet
	value.region=Rect2(Vector2(index%columns,floori(float(index)/columns))*cell,Vector2.ONE*cell)
	value.filter_clip=true
	return _remember(key,value)

func _paint_clip(canvas: CanvasItem,id: String,folder: String,elapsed: int,p: Vector2,size: Vector2,modulate: Color,rotation: float) -> bool:
	if folder.is_empty():
		return false
	var clip:=_clip(folder)
	var next_state:=str(clip["next"])
	var first_duration := ceili(float(clip["ticks"]) / float(clip["speed"]))
	if not bool(clip["loop"]) and elapsed>=first_duration and _valid(next_state):
		var next_folder:=_exact_folder(id,next_state)
		if not next_folder.is_empty() and next_folder!=folder:
			var next_clip:=_clip(next_folder)
			elapsed-=first_duration
			folder=next_folder
			clip=next_clip
	var index:=_animated_frame(clip,elapsed)
	var base_texture:=_frame(folder,clip,index)
	if base_texture==null:
		return false
	var draw_size:=size*float(clip["scale"])
	if bool(clip["fit"]):
		var original := base_texture.get_size()
		draw_size = original * minf(draw_size.x / original.x, draw_size.y / original.y)
	var pivot: Vector2=clip["pivot"]
	var offset: Vector2=clip["offset"]
	canvas.draw_set_transform(p+offset,rotation+float(clip["rotation"]),Vector2(-1,1) if bool(clip["mirror"]) else Vector2.ONE)
	var rect:=Rect2(-draw_size*pivot,draw_size)
	if bool(clip["underlay"]):
		_paint_layer(canvas,_frame(folder,clip,index,"underlay"),rect,modulate)
	_paint_layer(canvas,base_texture,rect,modulate)
	if bool(clip["overlay"]):
		_paint_layer(canvas,_frame(folder,clip,index,"overlay"),rect,modulate)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

func _paint_layer(canvas: CanvasItem,value: Texture2D,rect: Rect2,modulate: Color) -> void:
	if value!=null:
		canvas.draw_texture_rect(value,rect,false,modulate)

func invalidate() -> void:
	approved_drops=null
	cache.clear()
	clips.clear()
	resolved_clips.clear()
