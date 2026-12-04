extends RefCounted

const OriginalBosses = preload("res://scripts/data/original_bosses.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Bank = preload("res://scripts/presentation/sprite_bank.gd")
const ROOT := "user://content_studio"
const MAX_IMAGE_BYTES := 32 * 1024 * 1024
const STATES := ["idle","collection","flight","attack","charged","activation","empowered","recovery","hit","shield","rush",
	"skill","enter","tell","phase_transition","phase2","death","victory","hatch","evolve","active","burst","windup","open"]
const ENEMIES := ["normal","armored","shadow","fire","toxic","ice","bomb","chest","lantern","fragment"]
const ZONES := ["forest","canyon","frost","volcanic","abyss"]
const ISLANDS := ["store","events","characters","ranks","quests","raids"]
const FIELDS := {
	"Collision": [
		["guardian_radius","Guardian radius",14,4,32], ["enemy_scale","Enemy hurtbox scale",1.0,0.3,2.0],
		["boss_radius","Boss radius",132,40,165], ["shot_radius","Projectile radius",3,1,22],
		["pickup_radius","Pickup radius",24,5,85], ["dog_radius","Bark area radius",40,8,85],
		["shield_radius","Shield overlay radius",34,10,85], ["enemy_offset_y","Enemy hurtbox Y",0,-55,55]
	],
	"Projectile": [
		["damage","Damage",1,1,50], ["speed","Speed",780,90,1500], ["interval","Interval (ticks)",8,2,120],
		["count","Shots per volley",1,1,7], ["spread","Spread / shot (degrees)",9,0,45],
		["shot_scale","Visual scale",1.0,0.2,3.0], ["lifetime","Life (ticks)",180,10,600],
		["shot_y","Spawn Y",-21,-90,20], ["homing_range","Homing range",900,40,1200],
		["critical_multiplier","Critical multiplier",1.5,1.0,2.5]
	],
	"Companion": [
		["mouse_passive","Mouse passive (%)",5,0,12], ["mouse_charge","Mouse charge (ticks)",360,60,900],
		["mouse_duration","Mouse burst (ticks)",180,20,300], ["mouse_bonus","Mouse burst speed (%)",15,0,25],
		["cat_size","Cat shot scale",1.08,1.0,1.25], ["cat_crit","Cat critical chance (%)",5,0,15],
		["dog_cooldown","Dog cooldown (ticks)",300,240,900], ["dog_duration","Dog damage boost (ticks)",240,20,240],
		["dog_bonus","Dog damage boost (%)",10,0,25], ["bird_speed","Bird movement (%)",5,0,12],
		["bird_radius","Bird radius reduction (%)",8,0,18], ["capy_duration","Capybara shield (ticks)",240,20,420]
	],
	"Boss": [
		["entrance_ticks","Entrance (ticks)",90,24,210], ["boss_y","Arena Y",345,218,480],
		["boss_drift","Horizontal travel",32,0,44], ["telegraph","Telegraph (ticks)",24,12,44],
		["boss_interval","Attack interval scale",1.0,0.7,2.0], ["hostile_speed","Projectile speed scale",1.0,0.6,1.45],
		["phase_ticks","Phase transition (ticks)",36,12,120], ["recovery_ticks","Victory recovery (ticks)",190,86,360],
		["attack_offset","Start at sequence index",0,0,14],
		["roster_origin_x","Original boss shot X",0,-90,90],
		["roster_origin_y","Original boss shot Y",48,-90,110],
		["roster_boss_radius","Original boss collision radius",64,24,116]
	],
	"Background": [
		["sky_speed","Distant layer speed",0.12,0.0,1.6], ["landmark_speed","Landmark speed",0.27,0.0,2.2],
		["cloud_speed","Cloud speed",0.72,0.0,3.0], ["layer_scale","Layer scale",1.0,0.5,2.0],
		["sky_repetition","Vertical repeat factor",1.0,0.5,2.0], ["decorations","Landmark count",6,0,12],
		["dash_scroll","Rush scroll multiplier",3.2,1.0,8.0], ["overscan","Side overscan",0,-80,120],
		["zone_blend","Transition length (ticks)",190,30,360]
	]
}
var root := ROOT
var errors := ""
var assets := catalog()

static func catalog() -> Dictionary:
	var ids := {"Guardians":[], "Companions":[], "Enemies":[], "Bosses":[], "Projectiles":[], "Islands":[],
		"Drops / power-ups":[], "Backgrounds":[], "Effects / icons":[]}
	for guardian in Catalog.CHARACTERS:
		ids["Guardians"].append("guardian_" + str(guardian["id"]))
		ids["Projectiles"].append("projectile_guardian_" + str(guardian["id"]))
	for pet in Catalog.PETS:
		for suffix in ["", "_s2", "_s3"]:
			ids["Companions"].append("companion_" + str(pet["id"]) + suffix)
	for name in ENEMIES:
		ids["Enemies"].append("enemy_" + name)
	for boss in Catalog.BOSSES:
		ids["Bosses"].append("boss_" + str(boss["pattern"]))
	for spec in OriginalBosses.ROSTER:
		ids["Bosses"].append("boss_" + str(spec[0]))
		var shot := "projectile_" + str(spec[4])
		if not ids["Projectiles"].has(shot):
			ids["Projectiles"].append(shot)
	ids["Bosses"].append_array(["boss_tortoise_neck","boss_octopus_tentacle","hazard_living_meteor"])
	ids["Projectiles"].append_array(["projectile_stun_saliva","projectile_sonic_wave"])
	for name in ["normal","fire","light","nature","water","shadow","prismatic","bubble","blade","hostile","spark","ember",
		"arc","ice_seed","frost","frost_wall","solar","missile","spirit_wind","spirit_water","drone"]:
		if not ids["Projectiles"].has("projectile_" + name):
			ids["Projectiles"].append("projectile_" + name)
	for name in ISLANDS:
		ids["Islands"].append("island_" + name)
		ids["Effects / icons"].append("icon_" + name)
	ids["Drops / power-ups"] = Bank.DROP_ART.keys()
	for name in ["fruit_common","fruit_rare","fruit_epic","fruit_legendary","boss_chest","meteor"]:
		ids["Drops / power-ups"].append(name)
	ids["Backgrounds"] = ["sky_cloud","sky_mote","forest_canopy","canyon_ridge","frost_shard","volcanic_ridge","abyss_island"]
	for name in ZONES:
		ids["Backgrounds"].append("sky_" + name)
	for name in ["magnet","slow","shield","grace","blast","rush","speed_rush","echo","vortex","ice_spire","impact",
		"meteor_warning","meteor_trail","rush_start","skill","shield_break","boss_defeat","boss_arrival","boss_rewards"]:
		ids["Effects / icons"].append("fx_" + name)
	for pickup in Catalog.BOOST_LABELS:
		ids["Effects / icons"].append("fx_pickup_" + str(pickup))
	return ids

func clip_path(id: String, state: String) -> String:
	for ids in assets.values():
		if ids.has(id) and STATES.has(state):
			return root.path_join("sprites").path_join(id).path_join(state)
	return ""

func read_image(path: String) -> Image:
	errors = ""
	var handle := FileAccess.open(path, FileAccess.READ)
	if handle == null or handle.get_length() < 12 or handle.get_length() > MAX_IMAGE_BYTES:
		errors = "Choose an image smaller than 32 MB."
		return null
	var data := handle.get_buffer(handle.get_length())
	var image := Image.new()
	var err := ERR_FILE_UNRECOGNIZED
	match path.get_extension().to_lower():
		"png":
			if data.size() < 24 or data.slice(0,8).hex_encode() != "89504e470d0a1a0a" or _png_axis(data,16) > 4096 or _png_axis(data,20) > 4096:
				errors = "PNG dimensions must fit 4096 × 4096."
				return null
			err = image.load_png_from_buffer(data)
		"webp":
			var dimensions := _webp_dimensions(data)
			if dimensions.x<1 or dimensions.y<1 or maxi(dimensions.x,dimensions.y)>4096:
				errors = "WebP dimensions must fit 4096 × 4096."
				return null
			err = image.load_webp_from_buffer(data)
	if err != OK or image.is_empty() or maxi(image.get_width(),image.get_height()) > 4096:
		errors = "Choose a PNG or WebP image up to 4096 × 4096."
		return null
	image.convert(Image.FORMAT_RGBA8)
	return image

static func _png_axis(data: PackedByteArray, offset: int) -> int:
	return (int(data[offset]) << 24) | (int(data[offset+1]) << 16) | (int(data[offset+2]) << 8) | int(data[offset+3])

static func _webp_dimensions(data: PackedByteArray) -> Vector2i:
	if data.size()<30 or data.slice(0,4).get_string_from_ascii()!="RIFF" or data.slice(8,12).get_string_from_ascii()!="WEBP":
		return Vector2i.ZERO
	match data.slice(12,16).get_string_from_ascii():
		"VP8X":
			return Vector2i(1+(data.decode_u32(24)&0xFFFFFF),1+int(data[27])+(int(data[28])<<8)+(int(data[29])<<16))
		"VP8L":
			var packed := data.decode_u32(21)
			return Vector2i(1+(packed&0x3FFF),1+((packed>>14)&0x3FFF)) if data[20]==0x2F else Vector2i.ZERO
		"VP8 ":
			if data.slice(23,26).hex_encode()=="9d012a":
				return Vector2i(data.decode_u16(26)&0x3FFF,data.decode_u16(28)&0x3FFF)
	return Vector2i.ZERO

func validate_clip(image: Image, draft: Dictionary) -> bool:
	errors = ""
	if image == null or image.is_empty():
		errors = "Import an image first."
		return false
	var columns := int(draft.get("columns", 0))
	var rows := int(draft.get("rows", 0))
	if columns < 1 or rows < 1 or columns * rows > 64 or image.get_width() % columns or image.get_height() % rows:
		errors = "The grid must divide the image evenly and contain at most 64 cells."
		return false
	var sequence: Array = draft.get("sequence", [])
	var durations: Array = draft.get("durations", [])
	if sequence.is_empty() or sequence.size() > 64 or durations.size() != sequence.size():
		errors = "Set 1–64 frames, with one duration per frame."
		return false
	for index in range(sequence.size()):
		if int(sequence[index]) < 0 or int(sequence[index]) >= columns * rows or int(durations[index]) < 1 or int(durations[index]) > 240:
			errors = "A frame must reference a grid cell and last 1–240 ticks."
			return false
	return true

func build_clip(image: Image, draft: Dictionary) -> Dictionary:
	if not validate_clip(image, draft):
		return {}
	var clip := draft.duplicate(true)
	clip["width"] = image.get_width() / int(clip["columns"])
	clip["height"] = image.get_height() / int(clip["rows"])
	clip["frames"] = clip["sequence"].size()
	clip["fit"] = true
	return clip

func save_clip(id: String, state: String, image: Image, draft: Dictionary) -> bool:
	var folder := clip_path(id, state)
	var clip := build_clip(image, draft)
	if clip.is_empty() or folder.is_empty():
		return false
	DirAccess.make_dir_recursive_absolute(folder)
	var config := ConfigFile.new()
	for key in clip:
		config.set_value("clip", key, clip[key])
	# Publish metadata last. An interrupted write keeps the preceding metadata and image usable.
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(str(image.get_size()).to_utf8_buffer())
	digest.update(image.get_data())
	var hash := digest.finish().hex_encode().left(20)
	var filename := "sheet_"+hash+".png"
	var old := ConfigFile.new()
	old.load(folder.path_join("clip.cfg"))
	var previous := str(old.get_value("clip","sheet_file","sheet.png")).get_file()
	config.set_value("clip","sheet_file",filename)
	if not FileAccess.file_exists(folder.path_join(filename)):
		if image.save_png(folder.path_join("sheet.tmp.png")) != OK or DirAccess.rename_absolute(folder.path_join("sheet.tmp.png"),folder.path_join(filename)) != OK:
			errors = "The draft image could not be written."
			return false
	if config.save(folder.path_join("clip.tmp")) != OK or DirAccess.rename_absolute(folder.path_join("clip.tmp"),folder.path_join("clip.cfg")) != OK:
		errors = "The draft metadata could not be replaced."
		return false
	if previous != filename and previous.begins_with("sheet_") and previous.get_extension()=="png":
		DirAccess.remove_absolute(folder.path_join(previous))
	return true

func export_clip(id: String, state: String, destination: String) -> bool:
	var source := clip_path(id, state)
	var target := destination.path_join(id).path_join(state)
	if source.is_empty() or not FileAccess.file_exists(source.path_join("clip.cfg")):
		errors = "Save the clip before exporting."
		return false
	if FileAccess.file_exists(target.path_join("clip.cfg")) or FileAccess.file_exists(target.path_join("sheet.png")):
		errors = "A clip already exists there. Choose a separate export folder."
		return false
	if DirAccess.make_dir_recursive_absolute(target) != OK:
		errors = "Could not create the export directory."
		return false
	var config := ConfigFile.new()
	if config.load(source.path_join("clip.cfg")) != OK:
		errors = "Could not read saved metadata."
		return false
	var filename := str(config.get_value("clip","sheet_file","sheet.png")).get_file()
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(source.path_join(filename)),target.path_join("sheet.png")) != OK:
		errors = "Could not export the sprite sheet."
		return false
	config.erase_section_key("clip","sheet_file")
	if config.save(target.path_join("clip.cfg")) != OK:
		errors = "Could not export clip metadata."
		return false
	return true

func validate_preset(value: Variant) -> Dictionary:
	errors = ""
	if not value is Dictionary:
		errors = "Expected a versioned JSON object."
		return {}
	if value.get("version") != 1 or not value.get("values") is Dictionary:
		errors = "Unsupported preset version."
		return {}
	var supplied: Dictionary = value["values"]
	var result := {}
	for entries in FIELDS.values():
		for field in entries:
			var key: String = field[0]
			if not supplied.has(key):
				continue
			var number: Variant = supplied[key]
			if not (number is int or number is float) or not is_finite(float(number)) or number < field[3] or number > field[4] or (field[2] is int and number != floorf(number)):
				errors = "%s must be between %s and %s." % [field[1], field[3], field[4]]
				return {}
			result[key] = number
	if result.size() != supplied.size():
		errors = "Unknown setting in preset."
		return {}
	return {"version": 1, "values": result}

func read_preset(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 32768:
		errors = "Preset could not be opened."
		return {}
	return validate_preset(JSON.parse_string(file.get_as_text()))

func save_preset(path: String, values: Dictionary) -> bool:
	var clean := validate_preset({"version": 1, "values": values})
	if clean.is_empty():
		return false
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		errors = "Could not create the preset directory."
		return false
	var output := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if output == null:
		errors = "Could not write the preset."
		return false
	output.store_string(JSON.stringify(clean, "  "))
	output.flush()
	var status := output.get_error()
	output.close()
	if status != OK or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		errors = "Could not replace the preset."
		return false
	return true
