extends AcceptDialog

const ENEMIES := ["normal","armored","shadow","fire","toxic","ice","bomb","chest","lantern"]
const STATES := ["idle","flight","attack","hit","rush","death","hatch","evolve","enter","tell","phase2"]
var game: Node2D
var hitboxes := false
var immune := false
var zone := -1
var numbers: Label

func setup(owner: Node2D) -> void:
	game=owner
	title="Flight Lab"
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(406,580)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var panel:=VBoxContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(panel)
	numbers=Label.new()
	panel.add_child(numbers)
	var enemies:=_picker(panel,ENEMIES)
	_button(panel,"Spawn enemy",func() -> void:
		game.combat.spawn_enemy(Vector2(240,230),35,70,false,ENEMIES[enemies.selected])
		hide()
	)
	var bosses: Array=[]
	for boss in game.Catalog.BOSSES:
		bosses.append(boss["name"])
	var boss_slot:=_picker(panel,bosses)
	_button(panel,"Start boss encounter",func() -> void:
		game.start_run(42,boss_slot.selected)
		hide()
	)
	var powers: Array=game.Catalog.BOOST_LABELS.keys()
	var power:=_picker(panel,powers)
	_button(panel,"Activate pickup",func() -> void:
		game.combat.apply_boost(powers[power.selected])
		hide()
	)
	var zones:=_picker(panel,["Automatic","Forest","Canyon","Frost","Volcanic","Abyss"])
	zones.item_selected.connect(func(index: int) -> void:
		zone=index-1
		game.queue_redraw()
	)
	var wave:=SpinBox.new()
	wave.min_value=1
	wave.max_value=500
	wave.value=1
	var wave_label:=Label.new()
	wave_label.text="Wave number"
	panel.add_child(wave_label)
	panel.add_child(wave)
	_button(panel,"Spawn wave",func() -> void:
		game.combat.wave=int(wave.value)-1
		game.combat.spawn_row()
		hide()
	)
	var view_boxes:=CheckButton.new()
	view_boxes.text="Collision hitboxes"
	view_boxes.toggled.connect(func(enabled: bool) -> void: hitboxes=enabled)
	panel.add_child(view_boxes)
	var invincible:=CheckButton.new()
	invincible.text="Practice shield"
	invincible.toggled.connect(func(enabled: bool) -> void: immune=enabled)
	panel.add_child(invincible)
	_button(panel,"Add 1,000 test coins and 100 Guardian XP",func() -> void:
		var id: String=game.profile.data["character"]
		game.profile.data["coins"]+=1000
		game.profile.data["xp"][id]=int(game.profile.data["xp"].get(id,0))+100
		game._refresh_wallet()
	)
	var preview_state:=_picker(panel,STATES)
	var preview_id:=LineEdit.new()
	preview_id.placeholder_text="Sprite ID, e.g. guardian_fairy"
	panel.add_child(preview_id)
	var preview:=TextureRect.new()
	preview.custom_minimum_size=Vector2(160,140)
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var frame:=SpinBox.new()
	frame.max_value=63
	panel.add_child(frame)
	_button(panel,"Preview sprite and selected frame",func() -> void:
		var id:=preview_id.text.strip_edges()
		var state: String=STATES[preview_state.selected]
		preview.texture=game.sprite_bank.optional_texture(id,state,int(frame.value))
		if preview.texture==null:
			preview.texture=game.sprite_bank.approved_drop(id,int(frame.value)*8,state)
	)
	panel.add_child(preview)
	_button(panel,"Reset test journal and show welcome",func() -> void:
		game._leave_flight()
		for suffix in ["",".bak",".tmp",".bak.tmp"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.profile.path+suffix))
		game.profile.load_profile()
		game._rebuild_pickers()
		game._refresh_identity()
		game._sync_hud()
		hide()
		game.welcome_dialog.popup_centered(Vector2i(410,260))
	)

func _picker(parent: VBoxContainer,values: Array) -> OptionButton:
	var picker:=OptionButton.new()
	for value in values:
		picker.add_item(str(value))
	parent.add_child(picker)
	return picker

func _button(parent: VBoxContainer,caption: String,callback: Callable) -> void:
	var button:=Button.new()
	button.text=caption
	button.pressed.connect(callback)
	parent.add_child(button)

func open() -> void:
	numbers.text="%d FPS · %d enemies · %d shots · %d hazards" % [Engine.get_frames_per_second(),game.combat.enemies.size(),game.combat.shots.size(),game.combat.hostile.size()+game.combat.meteors.size()]
	popup_centered(Vector2i(436,666))

func paint(canvas: Node2D) -> void:
	if not hitboxes:
		return
	var world: RefCounted=game.combat
	canvas.draw_arc(game.player_position,game.Combat.PLAYER_RADIUS,0,TAU,24,Color.WHITE,2)
	for group in [world.enemies,world.hostile,world.meteors]:
		for item in group:
			canvas.draw_arc(item["pos"],float(item["radius"]),0,TAU,18,Color("#ee987d"),2)
	if not world.boss.is_empty() and not bool(world.boss.get("split_active",false)):
		canvas.draw_arc(world.boss["pos"],float(world.boss["radius"]),0,TAU,24,Color("#ee987d"),2)
