extends RefCounted
# Object-specific, state-specific clips; no gameplay data in the art registry.
const Art = preload("res://scripts/presentation/prototype_art.gd")
const ROOT := "res://assets/sprites/"
const FRAME_COUNT := 4
const MAX_CLIP_FRAMES := 16
const MAX_TEXTURES := 128
var cache: Dictionary={}
var clip_counts: Dictionary={}

func _valid(value: String) -> bool:
	if value.is_empty():
		return false
	for i in range(value.length()):
		var n:=value.unicode_at(i)
		if not ((n>=97 and n<=122) or (n>=48 and n<=57) or n==95):
			return false
	return true

func _clip_count(folder: String) -> int:
	if clip_counts.has(folder):
		return int(clip_counts[folder])
	var count:=0
	for i in range(MAX_CLIP_FRAMES):
		if not ResourceLoader.exists(folder+"/%02d.png" % i,"Texture2D"):
			break
		count+=1
	clip_counts[folder]=count
	return count

func _remember(key: String, value: Texture2D) -> Texture2D:
	if cache.size()>=MAX_TEXTURES:
		cache.erase(cache.keys()[0])
	cache[key]=value
	return value

func _imported(folder: String, frame: int) -> Texture2D:
	var count:=_clip_count(folder)
	if count==0:
		return null
	var path:=folder+"/%02d.png" % posmod(frame,count)
	if cache.has(path):
		return cache[path]
	return _remember(path,load(path) as Texture2D)

# Legacy API retained for existing art folders and tests.
func texture(kind: String,tint: Color,frame: int=0) -> Texture2D:
	var index:=posmod(frame,FRAME_COUNT)
	var key:=kind+":"+tint.to_html()+":"+str(index)
	if cache.has(key):
		return cache[key]
	var value: Texture2D
	if _valid(kind):
		value=_imported(ROOT+kind,frame)
	if value!=null:
		return value
	return _remember(key,Art.texture(kind,tint,index))

func optional_texture(id: String,state: String,frame: int) -> Texture2D:
	if not _valid(id) or not _valid(state):
		return null
	var value:=_imported(ROOT+id+"/"+state,frame)
	if value==null and state!="idle":
		value=_imported(ROOT+id+"/idle",frame)
	if value==null:
		value=_imported(ROOT+id,frame)
	return value

# Stable object IDs: guardian_fairy, companion_spark, enemy_ice, boss_spread,
# pickup_rush, projectile_fire, meteor, etc. Exact state -> idle -> legacy -> vector.
func object_texture(id: String,state: String,tint: Color,frame: int,fallback: String) -> Texture2D:
	if _valid(id) and _valid(state):
		var value:=_imported(ROOT+id+"/"+state,frame)
		if value!=null:
			return value
		if state!="idle":
			value=_imported(ROOT+id+"/idle",frame)
			if value!=null:
				return value
		value=_imported(ROOT+id,frame)
		if value!=null:
			return value
	return texture(fallback,tint,frame)

# Call after an editor-side asset import if hot reloading is desired.
func invalidate() -> void:
	cache.clear()
	clip_counts.clear()
