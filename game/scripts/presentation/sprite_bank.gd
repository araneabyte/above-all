extends RefCounted
# Optional owner-approved transparent PNG frames. Fallback is always local original vector art.
const Art = preload("res://scripts/presentation/prototype_art.gd")
const ROOT := "res://assets/sprites/"
const FRAME_COUNT := 4
var cache: Dictionary={}
const MAX_TEXTURES:=128

func texture(kind: String,tint: Color,frame: int=0) -> Texture2D:
	var index:=posmod(frame,FRAME_COUNT)
	var key:=kind+":"+tint.to_html()+":"+str(index)
	if cache.has(key):
		return cache[key]
	if cache.size()>=MAX_TEXTURES:
		cache.clear()
	var safe:=RegEx.new()
	safe.compile("^[a-z0-9_]+$")
	var texture_value: Texture2D
	if safe.search(kind)!=null:
		var path:=ROOT+kind+"/%02d.png" % index
		if ResourceLoader.exists(path,"Texture2D"):
			texture_value=load(path) as Texture2D
	if texture_value==null:
		texture_value=Art.texture(kind,tint,index)
	cache[key]=texture_value
	return texture_value
