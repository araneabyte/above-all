extends Node2D

const RunState = preload("res://scripts/core/run_state.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const STAR_COUNT := 64

var profile := Profile.new()
var run_id: String = ""
var settlement_ok: bool = true
var menu: VBoxContainer
var character_picker: OptionButton
var pet_pickers: Array[OptionButton] = []
var assist_picker: CheckButton
var wallet_label: Label
var menu_message: Label
var boost_label: Label
var skill_button: Button
var run := RunState.new()
var combat := Combat.new()
var best_score: int = 0
var next_seed: int = DEFAULT_SEED
var player_position: Vector2 = PLAYER_START
var target_position: Vector2 = PLAYER_START
var stars: PackedVector2Array = PackedVector2Array()
var active_touch: int = -1
var mouse_dragging: bool = false

@onready var state_label: Label = $HUD/StateLabel
@onready var pause_button: Button = $HUD/PauseButton
@onready var action_button: Button = $HUD/ActionButton
@onready var hint: Label = $HUD/Hint

func _ready() -> void:
	action_button.pressed.connect(_on_action)
	pause_button.pressed.connect(_toggle_pause)
	profile.load_profile()
	best_score = int(profile.data["best"])
	_build_menu()
	_generate_stars(DEFAULT_SEED)
	_sync_hud()

func _generate_stars(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	stars.clear()
	for i in range(STAR_COUNT):
		stars.append(Vector2(rng.randf_range(0.0, WORLD_SIZE.x), rng.randf_range(0.0, WORLD_SIZE.y)))

func start_run(seed_value: int = DEFAULT_SEED) -> void:
	run.start(seed_value)
	run_id = "%s-%s-%s" % [str(Time.get_unix_time_from_system()), str(Time.get_ticks_usec()), str(seed_value)]
	settlement_ok = true
	var id := str(profile.data.get("character","fairy"))
	var xp := int(profile.data["xp"].get(id,0))
	combat.configure(id, profile.data["equipped"], profile.data["evolution"], mini(8,floori(float(xp)/200.0)), bool(profile.data["assist"]))
	combat.reset(seed_value)
	player_position = PLAYER_START
	target_position = PLAYER_START
	_clear_input()
	_generate_stars(seed_value)
	_sync_hud()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if run.phase != RunState.Phase.RUNNING:
		return
	run.advance()
	player_position = player_position.move_toward(target_position, (2200.0 if combat.active("rush") else 1600.0) * delta)
	combat.step(player_position)
	if combat.defeated:
		run.defeat()
		_settle_run()
		best_score = int(profile.data["best"])
		_clear_input()
	_sync_hud()
	queue_redraw()

func steer_by(relative: Vector2) -> void:
	if run.phase == RunState.Phase.RUNNING:
		target_position = (target_position + relative).clamp(MIN_POSITION, MAX_POSITION)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if run.phase == RunState.Phase.RUNNING:
			combat.activate_skill()
		return
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if run.phase != RunState.Phase.RUNNING:
		return
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
		elif not event.pressed and active_touch == event.index:
			active_touch = -1
			target_position = player_position
	elif event is InputEventScreenDrag and event.index == active_touch:
		steer_by(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1:
		mouse_dragging = event.pressed
		if not mouse_dragging:
			target_position = player_position
	elif event is InputEventMouseMotion and event.device != -1 and mouse_dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		steer_by(event.relative)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and run.phase == RunState.Phase.RUNNING:
		_toggle_pause()

func _clear_input() -> void:
	active_touch = -1
	mouse_dragging = false
	target_position = player_position

func _toggle_pause() -> void:
	run.toggle_pause()
	_clear_input()
	_sync_hud()

func _on_action() -> void:
	if run.phase == RunState.Phase.PAUSED:
		_toggle_pause()
	else:
		if run.phase == RunState.Phase.DEFEATED and not settlement_ok:
			_settle_run()
			if not settlement_ok:
				_sync_hud()
				return
		if not _save_loadout():
			menu_message.text = "Invalid loadout or save failed."
			return
		start_run(next_seed)
		next_seed += 1

func _sync_hud() -> void:
	match run.phase:
		RunState.Phase.READY:
			state_label.text = "Offline gameplay • v0.1.0"
			action_button.text = "Start"
		RunState.Phase.RUNNING:
			state_label.text = "Score %d   Coins %d   Wave %d" % [combat.score, combat.coins, combat.wave]
		RunState.Phase.PAUSED:
			state_label.text = "Paused"
			action_button.text = "Resume"
		RunState.Phase.DEFEATED:
			state_label.text = "Score %d   Coins %d   Best %d" % [combat.score, combat.coins, best_score]
			action_button.text = "Retry"
	pause_button.disabled = run.phase != RunState.Phase.RUNNING and run.phase != RunState.Phase.PAUSED
	pause_button.text = "Resume" if run.phase == RunState.Phase.PAUSED else "Pause"
	action_button.visible = run.phase != RunState.Phase.RUNNING
	hint.visible = action_button.visible
	hint.text = "Run ended • rewards saved" if settlement_ok else "Save failed • Retry to save again"
	if run.phase != RunState.Phase.DEFEATED:
		hint.text = "Drag to steer • auto-fire"
	if is_instance_valid(menu):
		menu.visible = run.phase == RunState.Phase.READY or run.phase == RunState.Phase.DEFEATED
		skill_button.visible = run.phase == RunState.Phase.RUNNING and combat.character_id == "ascendant"
		skill_button.disabled = combat.charge < 10
		boost_label.visible = run.phase == RunState.Phase.RUNNING or run.phase == RunState.Phase.PAUSED
		var parts: PackedStringArray = ["ATK %d" % combat.attack_level]
		for k in combat.effects:
			if combat.active(k):
				parts.append("%s %.1fs" % [str(k).to_upper(),float(combat.effects[k])/60])
		if not combat.boss.is_empty():
			parts.append(str(combat.boss["name"]))
		boost_label.text = "  ".join(parts)
		if menu.visible:
			_refresh_wallet()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#101a30"))
	for i in range(stars.size()):
		var p := stars[i]
		var speed := 0.6 + float(i % 3) * 0.5
		p.y = fposmod(p.y + float(run.ticks) * speed, WORLD_SIZE.y)
		draw_circle(p, 1.0 + float(i % 3) * 0.5, Color("#546c90"))
	_draw_combat()
	draw_circle(player_position, 27.0, Color(0.2, 0.6, 1.0, 0.13))
	var hull := PackedVector2Array([player_position + Vector2(0, -22), player_position + Vector2(-18, 17), player_position + Vector2(0, 9), player_position + Vector2(18, 17)])
	draw_colored_polygon(hull, Color(Catalog.character(combat.character_id)["color"]))
	for slot in range(combat.pet_ids.size()):
		if not str(combat.pet_ids[slot]).is_empty():
			draw_circle(player_position + Vector2(-36 if slot == 0 else 36,4),10,Color("#f5c881"))
	if combat.active("rush") or combat.active("shield"):
		draw_arc(player_position,29,0,TAU,32,Color("#c7f9ff"),3,true)
	draw_line(player_position + Vector2(-30, 6), player_position + Vector2(-10, -5), Color("#a9b6ff"), 4.0, true)
	draw_line(player_position + Vector2(30, 6), player_position + Vector2(10, -5), Color("#a9b6ff"), 4.0, true)

func _draw_combat() -> void:
	for shot in combat.shots:
		var p: Vector2 = shot["pos"]
		draw_line(p, p + Vector2(0, 13), Color("#86f3ff"), 4.0, true)
	for enemy in combat.enemies:
		var p: Vector2 = enemy["pos"]
		var radius: float = enemy["radius"]
		var color := Color("#e88c75") if bool(enemy["reward"]) else Color("#bb8ce8")
		if int(enemy["flash"]) > 0:
			color = Color.WHITE
		draw_circle(p, radius, color)
		draw_circle(p + Vector2(-6, -2), 3.0, Color("#25314d"))
		draw_circle(p + Vector2(6, -2), 3.0, Color("#25314d"))
		if enemy.get("kind","normal") != "normal":
			var colors := {"ice":"#8fe3ff","toxic":"#94df77","shadow":"#9066d7","fire":"#f47d4e","bomb":"#ff5656","chest":"#ddaa44","armored":"#a6b2c2"}
			draw_arc(p,radius+3,0,TAU,24,Color(colors.get(enemy["kind"],"#ffffff")),3,true)
		if bool(enemy["reward"]):
			draw_circle(p + Vector2(0, 8), 4.0, Color("#ffe174"))
		var ratio := float(enemy["hp"]) / float(enemy["max_hp"])
		draw_rect(Rect2(p + Vector2(-16, -radius - 7), Vector2(32, 3)), Color("#394660"))
		draw_rect(Rect2(p + Vector2(-16, -radius - 7), Vector2(32 * ratio, 3)), Color("#f2a6a0"))
	for warning in combat.warnings:
		var x: float = warning["x"]
		draw_rect(Rect2(x - 26.0, 100.0, 52.0, 754.0), Color(1.0, 0.3, 0.2, 0.09))
		draw_line(Vector2(x, 108.0), Vector2(x, 160.0), Color("#ff8b69"), 3.0, true)
		draw_circle(Vector2(x, 104), 5, Color("#ff8b69"))
	for meteor in combat.meteors:
		var p: Vector2 = meteor["pos"]
		var radius: float = meteor["radius"]
		draw_line(p - Vector2(0, 66), p, Color(1.0, 0.36, 0.16, 0.45), 15.0, true)
		draw_circle(p, radius + 5.0, Color("#e76d3c"))
		draw_circle(p, radius, Color("#733b43"))
		draw_circle(p + Vector2(-7, 5), 7, Color("#4b2b38"))
	for drop in combat.drops:
		var p: Vector2 = drop["pos"]
		var kind := str(drop.get("kind","coin"))
		if kind == "coin":
			draw_circle(p,8,Color("#f6c85f"))
			draw_arc(p,5,0,TAU,16,Color("#fff1a8"),2,true)
		else:
			draw_circle(p,16,Color("#216e85"))
			draw_string(ThemeDB.fallback_font,p+Vector2(-15,4),str(Catalog.BOOST_LABELS.get(kind,kind)) ,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
	for bullet in combat.hostile:
		var p: Vector2 = bullet["pos"]
		draw_circle(p,float(bullet["radius"]),Color("#ff786f"))
	if not combat.boss.is_empty():
		var b: Dictionary = combat.boss
		var p: Vector2 = b["pos"]
		draw_circle(p,float(b["radius"]),Color("#f16d88") if bool(b["warning"]) else Color("#9367db"))
		draw_arc(p,48,0,TAU,32,Color("#ffe0b5"),3,true)
		var ratio := float(b["hp"])/float(b["max_hp"])
		draw_rect(Rect2(70,127,340,8),Color("#394660"))
		draw_rect(Rect2(70,127,340*ratio,8),Color("#f38a83"))
		draw_string(ThemeDB.fallback_font,p+Vector2(-35,4),"BOSS",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)

func _settle_run() -> void:
	settlement_ok = profile.settle(run_id,combat.score,combat.coins,combat.energy,combat.assisted,combat.character_id,combat.pet_ids)
	_refresh_wallet()

func _build_menu() -> void:
	menu = VBoxContainer.new()
	menu.position = Vector2(24,105)
	menu.size = Vector2(432,260)
	$HUD.add_child(menu)
	wallet_label = Label.new()
	menu.add_child(wallet_label)
	character_picker = OptionButton.new()
	menu.add_child(character_picker)
	for i in range(2):
		var picker := OptionButton.new()
		pet_pickers.append(picker)
		menu.add_child(picker)
	assist_picker = CheckButton.new()
	assist_picker.text = "Assist mode (separate best)"
	assist_picker.button_pressed = bool(profile.data["assist"])
	menu.add_child(assist_picker)
	var actions := HBoxContainer.new()
	menu.add_child(actions)
	for entry in ["Hatch","Evolve slot 1","Premium","Quest"]:
		var b := Button.new()
		b.text = entry
		b.pressed.connect(_menu_action.bind(entry))
		actions.add_child(b)
	menu_message = Label.new()
	menu_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_message.text = "Egg: 30 coins or earned egg. Equal chance for 8 pets."
	menu.add_child(menu_message)
	boost_label = Label.new()
	boost_label.position = Vector2(20,88)
	boost_label.add_theme_font_size_override("font_size",14)
	boost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(boost_label)
	skill_button = Button.new()
	skill_button.text = "Rush"
	skill_button.position = Vector2(382,760)
	skill_button.size = Vector2(80,52)
	skill_button.pressed.connect(combat.activate_skill)
	$HUD.add_child(skill_button)
	# Leave space for the menu and the retry button.
	action_button.position = Vector2(130,445)
	hint.position = Vector2(24,510)
	_rebuild_pickers()
	_refresh_wallet()

func _selected_id(picker: OptionButton) -> String:
	if picker.selected < 0:
		return ""
	return str(picker.get_item_metadata(picker.selected))

func _rebuild_pickers() -> void:
	var previous_character := _selected_id(character_picker)
	if previous_character.is_empty():
		previous_character = str(profile.data["character"])
	character_picker.clear()
	for item in Catalog.CHARACTERS:
		if not profile.data["owned"].has(item["id"]):
			continue
		character_picker.add_item("%s • %s" % [item["name"],item["role"]])
		var index := character_picker.item_count-1
		character_picker.set_item_metadata(index,item["id"])
		if item["id"] == previous_character:
			character_picker.select(index)
	for i in range(2):
		var picker := pet_pickers[i]
		var previous := _selected_id(picker) if picker.item_count > 0 else str(profile.data["equipped"][i])
		picker.clear()
		picker.add_item("Slot %d • Empty" % (i+1))
		picker.set_item_metadata(0,"")
		picker.select(0)
		for pet in Catalog.PETS:
			var id: String = pet["id"]
			var count := int(profile.data["pets"].get(id,0))
			if count < 1:
				continue
			picker.add_item("%s • %s ×%d • Evo %d" % [pet["name"],pet["role"],count,int(profile.data["evolution"].get(id,1))])
			var index := picker.item_count-1
			picker.set_item_metadata(index,id)
			if previous == id:
				picker.select(index)

func _save_loadout() -> bool:
	var pets: Array = [_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])]
	return profile.select_loadout(_selected_id(character_picker),pets,assist_picker.button_pressed)

func _refresh_wallet() -> void:
	if not is_instance_valid(wallet_label):
		return
	wallet_label.text = "Coins %d  Eggs %d  Energy %d  Best %d" % [int(profile.data["coins"]),int(profile.data["eggs"]),int(profile.data["energy"]),int(profile.data["best"])]

func _menu_action(action: String) -> void:
	var ok := false
	match action:
		"Hatch":
			ok = profile.hatch()
			menu_message.text = "Hatched companion." if ok else "Need 30 coins or an egg."
		"Evolve slot 1":
			ok = profile.evolve(_selected_id(pet_pickers[0]))
			menu_message.text = "Evolution complete." if ok else "Need duplicate and stage ×100 XP; max stage 3."
		"Premium":
			ok = profile.unlock_premium()
			menu_message.text = "Ascendant unlocked." if ok else "Need clean best 1500 + 250 coins (or already owned)."
		"Quest":
			ok = profile.quest_action(int(Time.get_unix_time_from_system()))
			menu_message.text = "Quest dispatched for 5 min." if ok and not profile.data["quest"].is_empty() else ("Claimed 25 coins." if ok else "Quest not ready.")
	_rebuild_pickers()
	_refresh_wallet()
