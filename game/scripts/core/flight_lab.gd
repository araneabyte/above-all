extends AcceptDialog

const RosterAttack = preload("res://scripts/combat/roster_attack.gd")
const Project = preload("res://scripts/dev/studio_project.gd")
const Canvas = preload("res://scripts/dev/studio_canvas.gd")
const Timeline = preload("res://scripts/dev/studio_timeline.gd")
const Economy = preload("res://scripts/dev/economy_model.gd")
const Skies = preload("res://scripts/presentation/sky_layers.gd")

var game: Node2D
var hitboxes := false
var immune := false
var zone := -1
var hold := false
var stride := 1
var ticks_until_step := 0
var project := Project.new()
var values: Dictionary = {}
var fields: Dictionary = {}
var numbers: Label
var status: Label
var asset_preview: Canvas
var shot_preview: Canvas
var timeline: Timeline
var category: OptionButton
var entity: OptionButton
var clip_state: OptionButton
var asset_source: Image
var asset_path := ""
var clip_fields: Dictionary = {}
var editing_frame := 0
var frame_ticks: SpinBox
var frame_marker: LineEdit
var asset_counts: Label
var report_dialog: AcceptDialog
var report_text: TextEdit
var indexed_assets: Dictionary
var choosing := ""
var file_picker: FileDialog
var scenery: Control
var scenery_nodes: Array[Node2D] = []
var blend_preview := false
var scenery_clock := 0.0
var rehearsal_boss: OptionButton
var rehearsal_phase: OptionButton
var crew: Array[OptionButton] = []

func setup(owner: Node2D) -> void:
	game = owner
	title = "Above All · Content Studio"
	ok_button_text = "Close Studio"
	min_size = Vector2i(400,520)
	var layout := VBoxContainer.new()
	add_child(layout)
	var toolbar := HBoxContainer.new()
	layout.add_child(toolbar)
	_button(toolbar,"Save tuning",func() -> void: _write_preset(project.root.path_join("tuning.json")))
	_button(toolbar,"Import tuning",_choose.bind("load_tuning"))
	_button(toolbar,"Export tuning",_choose.bind("save_tuning"))
	_button(toolbar,"Defaults",func() -> void: _set_tuning({}))
	status = _label(layout,"Draft workspace · isolated profile and combat")
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(tabs)
	_build_assets(_tab(tabs,"Assets & animation"))
	_build_rehearsal(_tab(tabs,"Combat rehearsal"))
	_build_projectile(_tab(tabs,"Projectiles"))
	_build_scenery(_tab(tabs,"Backgrounds"))
	_build_economy(_tab(tabs,"Economy"))
	report_dialog = AcceptDialog.new()
	report_dialog.title = "Asset report"
	add_child(report_dialog)
	report_text = TextEdit.new()
	report_text.editable = false
	report_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	report_dialog.add_child(report_text)
	file_picker = FileDialog.new()
	file_picker.access = FileDialog.ACCESS_FILESYSTEM
	add_child(file_picker)
	file_picker.file_selected.connect(_selected_file)
	file_picker.dir_selected.connect(_export_clip)
	get_tree().root.files_dropped.connect(_dropped)
	files_dropped.connect(_dropped)
	game.sprite_bank.preview_root = project.root.path_join("sprites")
	if FileAccess.file_exists(project.root.path_join("tuning.json")):
		_load_preset(project.root.path_join("tuning.json"))
	else:
		_set_tuning({})

func _build_assets(page: VBoxContainer) -> void:
	indexed_assets = Project.catalog()
	var selectors := HBoxContainer.new()
	page.add_child(selectors)
	category = _picker(selectors,indexed_assets.keys())
	entity = _picker(selectors,[])
	var states := Project.STATES
	clip_state = _picker(selectors,states)
	for picker in [category,entity,clip_state]:
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	category.item_selected.connect(_category_changed)
	entity.item_selected.connect(func(_index: int) -> void: _load_clip())
	clip_state.item_selected.connect(func(_index: int) -> void: _load_clip())
	asset_counts = _label(page,"")
	var actions := HBoxContainer.new()
	page.add_child(actions)
	_button(actions,"Import PNG / WebP",_choose.bind("image"))
	_button(actions,"Save clip",_save_clip)
	_button(actions,"Export clip",_choose.bind("export_clip"))
	_button(actions,"Asset report",_asset_report)
	asset_preview = _canvas(page,"asset",Vector2(0,246))
	var playback := HBoxContainer.new()
	page.add_child(playback)
	_button(playback,"Play / pause",func() -> void: asset_preview.playing = not asset_preview.playing)
	_button(playback,"Previous frame",_step_frame.bind(-1))
	_button(playback,"Next frame",_step_frame.bind(1))
	var collision := CheckButton.new()
	collision.text = "Hitbox"
	collision.toggled.connect(func(enabled: bool) -> void:
		asset_preview.show_collision = enabled
		asset_preview.queue_redraw()
	)
	playback.add_child(collision)
	_button(page,"Fill timeline from grid",_fill_frames)
	timeline = Timeline.new()
	timeline.custom_minimum_size.y = 126
	timeline.fixed_icon_size = Vector2i(34,34)
	timeline.item_selected.connect(func(index: int) -> void:
		asset_preview.playing = false
		_select_frame(index)
	)
	timeline.moved.connect(_move_frame)
	page.add_child(timeline)
	var frames := HBoxContainer.new()
	page.add_child(frames)
	var cell := SpinBox.new()
	cell.min_value = 1
	cell.max_value = 64
	cell.custom_minimum_size.x = 80
	frames.add_child(cell)
	_button(frames,"Add cell",func() -> void: _add_frame(int(cell.value)-1,6))
	_button(frames,"Remove",func() -> void:
		if timeline.item_count > 1:
			timeline.remove_item(editing_frame)
			_select_frame(clampi(editing_frame,0,timeline.item_count-1))
	)
	frame_ticks = _spin(frames,"Frame ticks",6,1,240,1,_change_frame)
	frame_marker = LineEdit.new()
	frame_marker.placeholder_text = "Selected frame event marker"
	frame_marker.max_length = 48
	frame_marker.text_changed.connect(_change_frame)
	page.add_child(frame_marker)
	var properties := GridContainer.new()
	properties.columns = 2
	page.add_child(properties)
	for property in [["columns","Grid columns",1,1,64,1],["rows","Grid rows",1,1,64,1],
		["scale","Scale",1.0,0.1,4.0,0.01],["speed","Playback speed",1.0,0.1,4.0,0.01],
		["offset_x","Offset X",0, -300,300,1],["offset_y","Offset Y",0,-300,300,1],
		["pivot_x","Pivot X",0.5,0.0,1.0,0.01],["pivot_y","Pivot Y",0.5,0.0,1.0,0.01],
		["rotation","Rotation",0,-180,180,1]]:
		clip_fields[property[0]] = _spin(properties,property[1],property[2],property[3],property[4],property[5],_preview_clip.unbind(1))
	for property in [["loop","Loop",true],["ping_pong","Ping-pong",false],["mirror","Mirror left / right",false]]:
		var toggle := CheckButton.new()
		toggle.text = property[1]
		toggle.button_pressed = property[2]
		toggle.toggled.connect(_preview_clip.unbind(1))
		page.add_child(toggle)
		clip_fields[property[0]] = toggle
	_label(page,"After a one-shot clip")
	clip_fields["next"] = _picker(page,["Hold last frame"] + states)
	clip_fields["next"].item_selected.connect(_preview_clip.unbind(1))
	_category_changed(0)

func _build_rehearsal(page: VBoxContainer) -> void:
	numbers = _label(page,"")
	var tools := HBoxContainer.new()
	page.add_child(tools)
	_button(tools,"Pause / play",func() -> void: hold = not hold)
	_button(tools,"Step tick",step_game)
	_button(tools,"Watch flight",hide)
	var rate := _picker(page,["Real time","Half speed","Quarter speed"])
	rate.item_selected.connect(func(index: int) -> void: stride = [1,2,4][index])
	var controls := HBoxContainer.new()
	page.add_child(controls)
	var boxes := CheckButton.new()
	boxes.text = "Hitboxes"
	boxes.toggled.connect(func(enabled: bool) -> void:
		hitboxes = enabled
		game.queue_redraw()
	)
	controls.add_child(boxes)
	var guarantee := CheckButton.new()
	guarantee.text = "Invincible"
	guarantee.toggled.connect(func(enabled: bool) -> void: immune = enabled)
	controls.add_child(guarantee)
	var bosses: Array = []
	for slot in range(game.OriginalBosses.ROSTER.size()):
		bosses.append(game.OriginalBosses.at(slot)["name"])
	rehearsal_boss = _picker(page,bosses)
	rehearsal_phase = _picker(page,["Full entrance","Phase 1","Phase 2"])
	_button(page,"Rehearse selected phase",_rehearse)
	_button(page,"Replay preceding attack",func() -> void:
		if not game.combat.boss.is_empty():
			game.combat.rehearse_attack()
			game.queue_redraw()
	)
	var enemies := _picker(page,Project.ENEMIES)
	_button(page,"Spawn selected enemy",func() -> void:
		_ensure_flight()
		game.combat.spawn_enemy(Vector2(240,245),35,70,false,Project.ENEMIES[enemies.selected])
		hide()
	)
	var power_names: Array = game.Catalog.BOOST_LABELS.keys()
	var power := _picker(page,power_names)
	_button(page,"Trigger selected pickup",func() -> void:
		_ensure_flight()
		var selected: String = power_names[power.selected]
		if selected == "ricochet" and not game.combat.boss_encounter():
			game.combat.bonus_eligible = true
		game.combat.apply_boost(selected)
		hide()
	)
	_label(page,"Companion pairing")
	for index in range(2):
		crew.append(_picker(page,["Empty","mouse","cat","dog","bird","capybara","spark","wisp"]))
	crew[0].select(1)
	crew[1].select(5)
	_button(page,"Preview selected companions",_rehearse_crew)
	_button(page,"Apply one controlled hit",func() -> void:
		_ensure_flight()
		game.combat.effects.erase("grace")
		game.combat._take_hit("studio")
		game.queue_redraw()
	)
	for section in ["Collision","Companion","Boss"]:
		_label(page,section)
		_build_fields(page,section)

func _build_projectile(page: VBoxContainer) -> void:
	shot_preview = _canvas(page,"projectile",Vector2(0,320))
	var actions := HBoxContainer.new()
	page.add_child(actions)
	_button(actions,"Pause / play",func() -> void: shot_preview.playing = not shot_preview.playing)
	_button(actions,"Step tick",shot_preview.step_projectiles)
	_button(actions,"Clear preview",func() -> void: shot_preview.world.reset(42))
	var role := _picker(page,["Straight","homing","pierce","dog","critical"])
	role.item_selected.connect(func(index: int) -> void: shot_preview.projectile_role = "" if index==0 else role.get_item_text(index))
	var element := _picker(page,["normal","fire","light","nature","water","shadow","prismatic","bubble"])
	element.item_selected.connect(func(index: int) -> void: shot_preview.element = "" if index==0 else element.get_item_text(index))
	var moving := CheckButton.new()
	moving.text = "Moving target"
	moving.toggled.connect(func(value: bool) -> void: shot_preview.moving = value)
	page.add_child(moving)
	_build_fields(page,"Projectile")

func _build_scenery(page: VBoxContainer) -> void:
	scenery = Control.new()
	scenery.custom_minimum_size.y = 304
	scenery.clip_contents = true
	page.add_child(scenery)
	for width in [128,154]:
		var viewport := SubViewport.new()
		viewport.size = Vector2i(width,288)
		viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		scenery.add_child(viewport)
		var canvas := Node2D.new()
		viewport.add_child(canvas)
		scenery_nodes.append(canvas)
		canvas.draw.connect(func() -> void:
			var scale_factor := viewport.size.x/480.0
			var field := Rect2(0,0,480,viewport.size.y/scale_factor)
			Skies.paint(canvas,game.sprite_bank,PackedVector2Array([Vector2(45,160),Vector2(410,600)]),
				scenery_clock, maxi(zone,0),fposmod(scenery_clock/float(values.get("zone_blend",190)),1.0) if blend_preview else 0.0,field,values)
		)
		# Camera sets a true gameplay coordinate scale, without altering draw calls.
		var camera := Camera2D.new()
		viewport.add_child(camera)
		var zoom_factor := viewport.size.x/480.0
		camera.zoom = Vector2.ONE*zoom_factor
		camera.position = Vector2(240,viewport.size.y/(zoom_factor*2))
		var picture := TextureRect.new()
		picture.position = Vector2(0 if width==128 else 144,8)
		picture.size = Vector2(viewport.size)
		picture.texture = viewport.get_texture()
		scenery.add_child(picture)
	var environment := _picker(page,["Automatic","Forest","Canyon","Frost","Volcanic","Abyss"])
	environment.item_selected.connect(func(index: int) -> void:
		zone=index-1
		game.queue_redraw()
	)
	var transition := CheckButton.new()
	transition.text = "Preview zone transition"
	transition.toggled.connect(func(enabled: bool) -> void: blend_preview = enabled)
	page.add_child(transition)
	_build_fields(page,"Background")

func _build_economy(page: VBoxContainer) -> void:
	var duration := _picker(page,["7 days","30 days","90 days"])
	var pace := _picker(page,["New pilot","Regular pilot","Veteran"])
	var flights := _spin(page,"Flights per play day",3,1,12,1,Callable())
	var days := _spin(page,"Play days per week",5,1,7,1,Callable())
	var result := _label(page,"")
	_button(page,"Run economy simulation",func() -> void:
		var report := Economy.run([7,30,90][duration.selected], int(flights.value),int(days.value),pace.selected,42)
		result.text = JSON.stringify(report,"  ")
	)

func _build_fields(parent: VBoxContainer, section: String) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	parent.add_child(grid)
	for field in Project.FIELDS[section]:
		var key: String = field[0]
		fields[key] = _spin(grid,field[1],field[2],field[3],field[4],1.0 if field[2] is int else 0.01,
			func(value: float) -> void:
				values[key] = int(value) if field[2] is int else value
				_apply_preview()
		)

func _tab(tabs: TabContainer, caption: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = caption
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var panel := VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(panel)
	return panel

func _canvas(parent: VBoxContainer, mode: String, dimensions: Vector2) -> Canvas:
	var preview := Canvas.new()
	preview.bank = game.sprite_bank
	preview.mode = mode
	preview.custom_minimum_size = dimensions
	preview.clip_contents = true
	parent.add_child(preview)
	return preview

func _label(parent: Control, caption: String) -> Label:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Control, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(callback)
	parent.add_child(button)

func _picker(parent: Control, options: Array) -> OptionButton:
	var picker := OptionButton.new()
	for option in options:
		picker.add_item(str(option))
	parent.add_child(picker)
	return picker

func _spin(parent: Control, caption: String, value: float, low: float, high: float, step: float, callback: Callable) -> SpinBox:
	_label(parent,caption).autowrap_mode = TextServer.AUTOWRAP_OFF
	var spin := SpinBox.new()
	spin.min_value = low
	spin.max_value = high
	spin.step = step
	spin.value = value
	spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if callback.is_valid():
		spin.value_changed.connect(callback)
	parent.add_child(spin)
	return spin

func _active_id() -> String:
	return entity.get_item_text(entity.selected)

func _active_state() -> String:
	return clip_state.get_item_text(clip_state.selected)

func _category_changed(index: int) -> void:
	entity.clear()
	for id in indexed_assets[category.get_item_text(index)]:
		entity.add_item(id)
	if entity.item_count>0:
		entity.select(0)
		_load_clip()

func _load_clip() -> void:
	asset_source = null
	asset_path = ""
	asset_preview.sheet = null
	timeline.clear()
	var config := ConfigFile.new()
	var folder := project.clip_path(_active_id(),_active_state())
	var saved := config.load(folder.path_join("clip.cfg")) == OK
	for key in clip_fields:
		var field: Control = clip_fields[key]
		var existing: Variant = config.get_value("clip",key,"")
		if field is SpinBox:
			var initial: float = {"columns":1,"rows":1,"scale":1,"speed":1,"pivot_x":0.5,"pivot_y":0.5}.get(key,0)
			field.set_value_no_signal(float(existing) if existing is float or existing is int else initial)
		elif field is CheckButton:
			field.set_pressed_no_signal(bool(existing) if existing is bool else key=="loop")
		else:
			field.select(Project.STATES.find(str(existing))+1)
	if saved:
		var filename := str(config.get_value("clip","sheet_file","sheet.png"))
		if filename == filename.get_file():
			asset_path = folder.path_join(filename)
			asset_source = project.read_image(asset_path)
	if asset_source != null:
		asset_preview.sheet = ImageTexture.create_from_image(asset_source)
		var cells: Array = config.get_value("clip","sequence",[])
		var durations: Array = config.get_value("clip","durations",[])
		var markers: Dictionary = config.get_value("clip","markers",{})
		for i in range(cells.size()):
			_add_frame(int(cells[i]),int(durations[i]),str(markers.get(str(i),"")),false)
	if timeline.item_count == 0:
		_add_frame(0,6,"",false)
	_select_frame(0)
	var exists: bool = game.sprite_bank.exact_texture(_active_id(),_active_state()) != null
	var approved: bool = game.sprite_bank.approved_drop(str(game.sprite_bank.DROP_ART.get(_active_id(),_active_id()))) != null
	asset_counts.text = "Draft clip" if saved else ("Repository artwork" if exists else ("Approved atlas" if approved else "Missing authored clip · fallback preview"))

func _draft() -> Dictionary:
	var clip: Dictionary = {"sequence":[],"durations":[],"markers":{}}
	for key in clip_fields:
		var field: Control = clip_fields[key]
		if field is SpinBox:
			clip[key] = field.value
		elif field is CheckButton:
			clip[key] = field.button_pressed
		else:
			clip[key] = field.get_item_text(field.selected) if field.selected > 0 else ""
	for i in range(timeline.item_count):
		var entry: Dictionary = timeline.get_item_metadata(i)
		clip["sequence"].append(entry["cell"])
		clip["durations"].append(entry["ticks"])
		if not str(entry["marker"]).is_empty():
			clip["markers"][str(i)] = entry["marker"]
	return clip

func _preview_clip() -> void:
	if not is_instance_valid(asset_preview):
		return
	var draft := _draft()
	asset_preview.sprite_id = _active_id()
	asset_preview.state = _active_state()
	asset_preview.draft = project.build_clip(asset_source,draft) if asset_source != null else {}
	var id := _active_id()
	asset_preview.asset_size = Vector2(112,118)
	asset_preview.collision_radius = float(values.get("guardian_radius",14))
	asset_preview.collision_offset = Vector2.ZERO
	if id.begins_with("enemy_"):
		asset_preview.asset_size = Vector2(48,48)
		asset_preview.collision_radius = 20.0*float(values.get("enemy_scale",1))
		asset_preview.collision_offset.y = float(values.get("enemy_offset_y",0))
	elif id.begins_with("boss_"):
		asset_preview.asset_size = Vector2(384,384)
		asset_preview.collision_radius = float(values.get("boss_radius",132))
	elif id.begins_with("companion_"):
		asset_preview.asset_size = Vector2(58,58)
		asset_preview.collision_radius = 0.0
	elif id.begins_with("projectile_"):
		asset_preview.asset_size = Vector2(18,30)
		asset_preview.collision_radius = float(values.get("shot_radius",3))
	elif id.begins_with("pickup_"):
		asset_preview.asset_size = Vector2(44,44)
		asset_preview.collision_radius = float(values.get("pickup_radius",24))
	asset_preview.queue_redraw()

func _add_frame(cell: int, ticks: int, marker: String = "", select: bool = true) -> void:
	if timeline.item_count >= 64:
		return
	var icon: Texture2D = null
	var columns := int(clip_fields["columns"].value)
	var rows := int(clip_fields["rows"].value)
	if asset_source != null and asset_preview.sheet != null and cell>=0 and cell<columns*rows:
		var tile := AtlasTexture.new()
		tile.atlas = asset_preview.sheet
		var dimensions := Vector2(asset_source.get_width()/float(columns),asset_source.get_height()/float(rows))
		tile.region = Rect2(Vector2(cell%columns,cell/columns)*dimensions,dimensions)
		tile.filter_clip = true
		icon = tile
	var index := timeline.add_item("%02d   ·   %d ticks%s" % [cell+1,ticks,"  ·  "+marker if not marker.is_empty() else ""],icon)
	timeline.set_item_metadata(index,{"cell":cell,"ticks":ticks,"marker":marker})
	if select:
		_select_frame(index)

func _fill_frames() -> void:
	var count := int(clip_fields["columns"].value*clip_fields["rows"].value)
	if count > 64:
		status.text = "Use at most 64 cells."
		return
	timeline.clear()
	for i in range(count):
		_add_frame(i,6,"",false)
	_select_frame(0)

func _select_frame(index: int) -> void:
	editing_frame = index
	timeline.select(index)
	var data: Dictionary = timeline.get_item_metadata(index)
	frame_ticks.set_value_no_signal(data["ticks"])
	frame_marker.text = data["marker"]
	asset_preview.frame = index
	asset_preview.sheet = ImageTexture.create_from_image(asset_source) if asset_source != null and asset_preview.sheet == null else asset_preview.sheet
	_preview_clip()

func _change_frame(_value: Variant) -> void:
	var data: Dictionary = timeline.get_item_metadata(editing_frame)
	data["ticks"] = int(frame_ticks.value)
	data["marker"] = frame_marker.text.strip_edges()
	timeline.set_item_text(editing_frame,"%02d   ·   %d ticks%s" % [int(data["cell"])+1,int(data["ticks"]),
		"  ·  "+str(data["marker"]) if not str(data["marker"]).is_empty() else ""])
	_preview_clip()

func _move_frame(from: int, to: int) -> void:
	timeline.move_item(from,to)
	_select_frame(to)

func _step_frame(direction: int) -> void:
	asset_preview.playing = false
	_select_frame(posmod(editing_frame+direction,timeline.item_count))

func _choose(action: String) -> void:
	choosing = action
	file_picker.clear_filters()
	match action:
		"export_clip": file_picker.file_mode = FileDialog.FILE_MODE_OPEN_DIR
		"save_tuning":
			file_picker.file_mode = FileDialog.FILE_MODE_SAVE_FILE
			file_picker.add_filter("*.json","Tuning presets")
			file_picker.current_file = "above-all-tuning.json"
		"load_tuning":
			file_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			file_picker.add_filter("*.json","Tuning presets")
		_:
			file_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			file_picker.add_filter("*.png, *.webp","Sprite images")
	file_picker.popup_centered_ratio(0.78)

func _selected_file(path: String) -> void:
	match choosing:
		"load_tuning": _load_preset(path)
		"save_tuning": _write_preset(path)
		_: _import_asset(path)

func _dropped(paths: PackedStringArray) -> void:
	if visible and paths.size() == 1:
		_import_asset(paths[0])
	elif visible and paths.size() > 1:
		status.text = "Drop one image or sheet at a time."

func _import_asset(path: String) -> void:
	var imported := project.read_image(path)
	if imported == null:
		status.text = project.errors
		return
	var filename := path.get_file().get_basename().to_lower().replace("-","_")
	for group in range(category.item_count):
		var ids: Array = indexed_assets[category.get_item_text(group)]
		if ids.has(filename):
			category.select(group)
			_category_changed(group)
			entity.select(ids.find(filename))
			_load_clip()
			break
	asset_path = path
	asset_source = imported
	asset_preview.sheet = ImageTexture.create_from_image(imported)
	_fill_frames()
	asset_counts.text = "%s · %d × %d%s" % [_active_id(),imported.get_width(),imported.get_height(),
		" · transparent" if imported.detect_alpha() != Image.ALPHA_NONE else ""]
	status.text = "Draft loaded. Set the grid and save to assign it."
	_preview_clip()

func _save_clip() -> void:
	if project.save_clip(_active_id(),_active_state(),asset_source,_draft()):
		game.sprite_bank.invalidate()
		game._refresh_screen_icons()
		status.text = "Saved draft for %s / %s." % [_active_id(),_active_state()]
		game.queue_redraw()
	else:
		status.text = project.errors

func _export_clip(path: String) -> void:
	status.text = "Exported the selected clip." if project.export_clip(_active_id(),_active_state(),path) else project.errors

func _asset_report() -> void:
	var missing := PackedStringArray()
	var duplicates := PackedStringArray()
	var seen := {}
	for ids in indexed_assets.values():
		for id in ids:
			var owned := false
			for state in Project.STATES:
				var folder := project.clip_path(id,state)
				var config := ConfigFile.new()
				if config.load(folder.path_join("clip.cfg")) == OK:
					var file := folder.path_join(str(config.get_value("clip","sheet_file","sheet.png")).get_file())
					var hash := FileAccess.get_sha256(file)
					if not hash.is_empty():
						var clip := "%s / %s" % [id,state]
						if seen.has(hash):
							duplicates.append("%s matches %s" % [clip,seen[hash]])
						else:
							seen[hash] = clip
				if game.sprite_bank.exact_texture(id,state) != null:
					owned = true
			if not owned and game.sprite_bank.approved_drop(str(game.sprite_bank.DROP_ART.get(id,id))) == null:
				missing.append(id)
	report_text.text = "Fallback artwork (%d)\n%s\n\nDuplicate drafts (%d)\n%s" % [
		missing.size(),"\n".join(missing),duplicates.size(),"\n".join(duplicates)]
	report_dialog.popup_centered(Vector2i(560,430))

func _write_preset(path: String) -> void:
	status.text = "Saved experimental tuning." if project.save_preset(path,values) else project.errors

func _load_preset(path: String) -> void:
	var preset := project.read_preset(path)
	if preset.is_empty():
		status.text = project.errors
	else:
		_set_tuning(preset["values"])
		status.text = "Loaded tuning into the Studio preview."

func _set_tuning(next: Dictionary) -> void:
	values = next
	for section in Project.FIELDS.values():
		for field in section:
			fields[field[0]].set_value_no_signal(float(values.get(field[0],field[2])))
	_apply_preview()

func _apply_preview() -> void:
	game.combat.lab_active = true
	game.combat.lab_tuning = values
	if is_instance_valid(shot_preview):
		shot_preview.tuning = values
	_preview_clip()

func _ensure_flight() -> void:
	if game.run.phase != game.RunState.Phase.RUNNING:
		game.start_run(42)

func _rehearse() -> void:
	game.start_run(42,rehearsal_boss.selected)
	if rehearsal_phase.selected>0:
		game.combat.rehearse_phase(rehearsal_phase.selected)
	game.queue_redraw()
	hide()

func _rehearse_crew() -> void:
	game.start_run(42)
	game.combat.configure("fairy",[crew[0].get_item_text(crew[0].selected).replace("Empty",""),crew[1].get_item_text(crew[1].selected).replace("Empty","")],{},0,false,0.0,-1,false,true,true,true,true,true,true)
	game.combat.reset(42)
	hide()

func step_game() -> void:
	_ensure_flight()
	hold = true
	game._advance_flight(1.0/60.0)

func allows_tick() -> bool:
	ticks_until_step = (ticks_until_step+1)%stride
	return not hold and ticks_until_step==0

func _process(delta: float) -> void:
	if not visible:
		return
	if is_instance_valid(scenery) and scenery.is_visible_in_tree():
		scenery_clock += delta*60.0
		for canvas in scenery_nodes:
			canvas.queue_redraw()
	if is_instance_valid(numbers) and numbers.is_visible_in_tree():
		var world: RefCounted = game.combat
		numbers.text = "%d FPS · Tick %d · Attack %d · %d friendly / %d hostile shots" % [
			Engine.get_frames_per_second(),world.ticks,int(world.boss.get("attack_index",0)),world.shots.size(),world.hostile.size()]

func open() -> void:
	var viewport := get_tree().root.get_visible_rect().size
	popup_centered(Vector2i(clampi(int(viewport.x)-20,400,900),clampi(int(viewport.y)-65,520,810)))

func paint(canvas: Node2D) -> void:
	if not hitboxes:
		return
	var world: RefCounted = game.combat
	canvas.draw_arc(game.player_position,world.player_radius(),0,TAU,32,Color.WHITE,2,true)
	for group in [world.enemies,world.hostile,world.meteors,world.zones]:
		for item in group:
			canvas.draw_arc(world.collision_center(item),float(item["radius"]),0,TAU,24,Color("#F49A74"),2,true)
	for shot in world.shots:
		canvas.draw_arc(shot["pos"],world.shot_radius(shot),0,TAU,18,Color("#FBE7A7"),1,true)
	for drop in world.drops:
		canvas.draw_arc(drop["pos"],float(values.get("pickup_radius",24)),0,TAU,20,Color("#9DE1CF"),1,true)
	if world.active("shield") or world.active("capy_shield"):
		canvas.draw_arc(game.player_position,float(values.get("shield_radius",34)),0,TAU,30,Color("#93DFF9"),2,true)
	if not world.boss.is_empty() and not bool(world.boss.get("split_active",false)):
		canvas.draw_arc(world.boss["pos"],float(world.boss["radius"]),0,TAU,32,Color("#F49A74"),2,true)
		if world.original_roster and world.boss.get("special",{}).get("state","") == "active":
			for region in RosterAttack.active_regions(world.boss):
				var point: Vector2 = region["point"]
				var radius: float = region["radius"]
				match region["shape"]:
					"disc": canvas.draw_arc(point,radius,0,TAU,32,Color("#F49A74"),2,true)
					"path": canvas.draw_line(region["from"],point,Color("#F49A74",0.24),radius*2,true)
					"lane": canvas.draw_rect(Rect2(point.x-radius,point.y,radius*2,854-point.y),Color("#F49A74"),false,2)
