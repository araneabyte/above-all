extends Node2D

const RunState = preload("res://scripts/core/run_state.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const Art = preload("res://scripts/presentation/prototype_art.gd")
const Audio = preload("res://scripts/presentation/prototype_audio.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const OnlinePanel = preload("res://scripts/online/online_panel.gd")
const VisualTheme = preload("res://scripts/presentation/mobile_theme.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const FlightFX = preload("res://scripts/presentation/flight_fx.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const STAR_COUNT := 64

var online_panel: OnlinePanel
var online_run: bool=false
var online_mode: String="challenge"
var recorder := Replay.new()
var pending_skill: bool = false
var record_toggle: CheckButton
var status_dialog: AcceptDialog
var audio := Audio.new()
var sprite_bank:=SpriteBank.new()
var flight_scroll: float=0.0
var boost_banner: String=""
var boost_banner_ticks: int=0
var effects:=Effects.new()
var mobile_theme: Theme
var home_scroll: ScrollContainer
var crew_preview: TextureRect
var crew_dialog: AcceptDialog
var crew_details: Label
var mode_label: Label
var crew_name: Label
var home_panel: PanelContainer
var results_label: Label
var settings_dialog: AcceptDialog
var hud_back: Panel
var last_hud_tick: int=-1
var shop_dialog: AcceptDialog
var shop_items: VBoxContainer
var sfx_toggle: CheckButton
var music_toggle: CheckButton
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
	audio.sfx_enabled = bool(profile.data["sfx"])
	audio.music_enabled = bool(profile.data["music"])
	add_child(audio)
	best_score = int(profile.data["best"])
	mobile_theme=VisualTheme.create()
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
	online_run=false
	run.start(seed_value)
	run_id = "%s-%s-%s" % [str(Time.get_unix_time_from_system()), str(Time.get_ticks_usec()), str(seed_value)]
	settlement_ok = true
	var id := str(profile.data.get("character","fairy"))
	var xp := int(profile.data["xp"].get(id,0))
	combat.configure(id, profile.data["equipped"], profile.data["evolution"], mini(8,floori(float(xp)/200.0)), bool(profile.data["assist"]), Intelligence.relief(profile.data["history"],bool(profile.data["assist"])))
	combat.reset(seed_value)
	effects.reset()
	flight_scroll=0.0
	boost_banner=""
	boost_banner_ticks=0
	recorder.begin(seed_value,combat)
	pending_skill=false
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
	player_position = player_position.move_toward(target_position, (2200.0 if combat.rushing() else 1600.0) * delta)
	var old_pickup:=combat.pickup_serial
	var was_rushing:=combat.rushing()
	var was_blast:=combat.active("blast")
	var old_coins := combat.coins
	var old_score := combat.score
	var old_boss := combat.boss_count
	var old_alert := combat.boss_alert
	var old_entry := combat.boss_entry
	var old_wins := combat.bosses_defeated
	var old_phase := int(combat.boss.get("phase",0))
	var previous_boss_pos: Vector2= combat.boss.get("pos",Vector2(240,185))
	if online_run or bool(profile.data["record_replay"]):
		recorder.append_frame(player_position,pending_skill)
	if pending_skill:
		combat.activate_skill()
	pending_skill=false
	combat.step(player_position)
	flight_scroll+=3.2 if combat.rushing() else (0.45 if combat.active("slow") else 1.0)
	boost_banner_ticks=maxi(0,boost_banner_ticks-1)
	effects.advance()
	if combat.pickup_serial>old_pickup and combat.last_pickup!="coin":
		boost_banner=str(Catalog.BOOST_LABELS.get(combat.last_pickup,combat.last_pickup)).to_upper()
		boost_banner_ticks=66
		effects.emit(combat.last_pickup_pos,FlightFX.tint(combat.last_pickup),78)
	if not was_rushing and combat.rushing():
		boost_banner="SPEED RUSH" if combat.active("speed_rush") else "RUSH"
		boost_banner_ticks=78
		effects.emit(player_position,FlightFX.tint("rush"),110)
	elif not was_blast and combat.active("blast"):
		boost_banner="ARCANE BLAST"
		boost_banner_ticks=78
	if combat.bosses_defeated>old_wins:
		effects.emit(previous_boss_pos,Color("#ffdc89"),210)
	elif old_entry>0 and combat.boss_entry==0:
		effects.emit(Vector2(240,Combat.BOSS_ARENA_Y),Color("#e5b8ff"),155)
	elif combat.coins>old_coins:
		effects.emit(player_position,Color("#f8d375"),42)
	elif combat.boss_count>old_boss:
		effects.emit(Vector2(240,175),Color("#f09d9c"),120)
	elif combat.score>old_score:
		effects.emit(player_position,Color("#86c9f7"),24)
	if combat.bosses_defeated>old_wins:
		audio.cue("victory")
	elif old_alert==0 and combat.boss_alert>0:
		audio.cue("boss")
	elif old_entry>0 and combat.boss_entry==0:
		audio.cue("arrival")
	elif old_phase==1 and int(combat.boss.get("phase",0))==2:
		audio.cue("phase")
	elif not was_rushing and combat.rushing():
		audio.cue("rush")
	elif not was_blast and combat.active("blast"):
		audio.cue("blast")
	elif combat.pickup_serial>old_pickup and combat.last_pickup!="coin":
		audio.cue("boost")
	elif combat.coins>old_coins:
		audio.cue("coin")
	elif combat.score>old_score:
		audio.cue("hit")
	if combat.defeated:
		audio.cue("defeat")
		run.defeat()
		if online_run:
			online_panel.finish_challenge(recorder.export_run(combat))
		else:
			_settle_run()
		best_score = int(profile.data["best"])
		_clear_input()
	if run.phase==RunState.Phase.DEFEATED or combat.ticks%3==0:
		_sync_hud()
	queue_redraw()

func steer_by(relative: Vector2) -> void:
	if run.phase == RunState.Phase.RUNNING:
		target_position = (target_position + relative).clamp(MIN_POSITION, MAX_POSITION)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if run.phase == RunState.Phase.RUNNING:
			pending_skill=true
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
			_open_crew()
			return
		start_run(next_seed)
		next_seed += 1

func _sync_hud() -> void:
	match run.phase:
		RunState.Phase.READY:
			state_label.text = "THE SKY IS YOURS"
			action_button.text = "FLY"
		RunState.Phase.RUNNING:
			state_label.text = (("Raid" if online_mode=="raid" else "Online") if online_run else "Practice")+" | %d pts • %d coins • W%d" % [combat.score,combat.coins,combat.wave]
		RunState.Phase.PAUSED:
			state_label.text = "Paused"
			action_button.text = "Resume"
		RunState.Phase.DEFEATED:
			state_label.text = "Score %d   Coins %d   Best %d" % [combat.score, combat.coins, best_score]
			action_button.text = "FLY AGAIN"
	pause_button.disabled = run.phase != RunState.Phase.RUNNING and run.phase != RunState.Phase.PAUSED
	pause_button.text = "Resume" if run.phase == RunState.Phase.PAUSED else "Pause"
	action_button.visible = run.phase != RunState.Phase.RUNNING
	hint.visible = action_button.visible
	hint.text = ("Online run • submit replay in Online" if online_run else "Run ended • local rewards saved") if settlement_ok else "Save failed • Retry to save again"
	if run.phase != RunState.Phase.DEFEATED:
		hint.text = "Drag to steer • auto-fire"
	if is_instance_valid(menu):
		menu.visible = run.phase == RunState.Phase.READY or run.phase == RunState.Phase.DEFEATED
		home_panel.visible=menu.visible
		results_label.visible=run.phase==RunState.Phase.DEFEATED
		if results_label.visible:
			results_label.text="%d POINTS\n%d coins   ·   Wave %d   ·   %d bosses" % [combat.score,combat.coins,combat.wave,combat.bosses_defeated]
		pause_button.visible=run.phase==RunState.Phase.RUNNING or run.phase==RunState.Phase.PAUSED
		$HUD/Title.visible=menu.visible
		if not menu.visible:
			state_label.position=Vector2(20,23)
		else:
			state_label.position=Vector2(20,60)
		hud_back.visible=not menu.visible
		skill_button.visible = run.phase == RunState.Phase.RUNNING and combat.character_id in ["ascendant","echo","glacier","rebound"]
		skill_button.disabled = combat.charge < 10
		skill_button.text = "%d/10" % combat.charge if combat.charge < 10 else "Skill"
		boost_label.visible = run.phase == RunState.Phase.RUNNING or run.phase == RunState.Phase.PAUSED
		var parts: PackedStringArray = ["ATK %d" % combat.attack_level]
		if combat.assisted:
			parts.append("ASSIST")
		if combat.character_id=="festival":
			parts.append("STARS %d/5" % combat.festival_stars)
		for k in combat.effects:
			if combat.active(k):
				parts.append("%s %.1fs" % [str(k).to_upper(),float(combat.effects[k])/60])
		if combat.boss_alert>0 or combat.boss_entry>0:
			parts.append("INCOMING")
		elif combat.boss_recovery>0:
			parts.append("CLEAR")
		boost_label.text = "  ".join(parts)
		if menu.visible:
			_refresh_wallet()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#101a30"))
	for i in range(12):
		var y := float(i)*72.0
		var t := float(i)/12.0
		draw_rect(Rect2(0,y,480,72),Color("#101a30").lerp(Color("#233453"),t))
	for i in range(4):
		var y := fposmod(float(i)*250.0+flight_scroll*0.35,1100.0)-130.0
		var x := float((i*193+40)%480)
		var island := PackedVector2Array([Vector2(x-100,y),Vector2(x-48,y-35),Vector2(x+42,y-27),Vector2(x+95,y+4),Vector2(x+15,y+90),Vector2(x-18,y+110)])
		draw_colored_polygon(island,Color(0.12,0.21,0.34,0.42))
		draw_line(Vector2(x-48,y-35),Vector2(x+42,y-27),Color(0.48,0.72,0.78,0.18),3,true)
	for i in range(7):
		var y := fposmod(float(i)*145.0+flight_scroll*0.23,1000.0)-100.0
		draw_circle(Vector2(float((i*173)%480),y),95.0,Color(0.14,0.23,0.37,0.13))
	for i in range(stars.size()):
		var p := stars[i]
		var speed := 0.6 + float(i % 3) * 0.5
		p.y = fposmod(p.y + flight_scroll * speed, WORLD_SIZE.y)
		draw_circle(p, 1.0 + float(i % 3) * 0.5, Color("#546c90"))
	if run.phase==RunState.Phase.READY or run.phase==RunState.Phase.DEFEATED:
		_draw_home_sky()
		return
	if combat.rushing():
		for i in range(18):
			var x:=float((i*97+17)%480)
			var y:=fposmod(float(i*131)+flight_scroll*9.0,960.0)-60.0
			draw_line(Vector2(x,y),Vector2(x,y+64.0+float(i%3)*22.0),Color(1.0,0.82,0.47,0.16),2,true)
	_draw_combat()
	for effect_id in ["magnet","slow","shield","grace","blast"]:
		if combat.active(effect_id):
			FlightFX.aura(self,player_position,effect_id,run.ticks)
	if combat.rushing():
		FlightFX.aura(self,player_position,"speed_rush" if combat.active("speed_rush") else "rush",run.ticks)
	effects.paint(self)
	draw_circle(player_position, 42.0, Color(0.2, 0.6, 1.0, 0.13))
	var spec := Catalog.character(combat.character_id)
	var flap := sin(float(run.ticks)*0.15)*3.0
	if run.phase == RunState.Phase.DEFEATED:
		flap += 9.0
	var flight_state: String="rush" if combat.rushing() else ("blast" if combat.active("blast") else ("attack" if combat.ticks%8<3 else "flight"))
	_draw_object("guardian_"+str(spec["id"]),flight_state,str(spec["id"]),Color(spec["color"]),player_position+Vector2(0,flap),Combat.GUARDIAN_SIZE,int(run.ticks/(4 if combat.rushing() else 7)))
	for slot in range(combat.pet_ids.size()):
		var id := str(combat.pet_ids[slot])
		if not id.is_empty():
			_draw_object("companion_"+id,flight_state,"pet",Color("#eac981") if slot==0 else Color("#94ddff"),Combat.companion_position(player_position,slot)+Vector2(0,4+flap),Combat.COMPANION_SIZE,int(run.ticks/8)+slot)
	if boost_banner_ticks>0 and combat.boss_alert==0 and combat.boss_entry==0 and combat.boss_recovery==0:
		_center_text(boost_banner,470,24,Color(1.0,0.89,0.65,minf(1.0,float(boost_banner_ticks)/18.0)))
	if not combat.blade.is_empty():
		var pos: Vector2 = combat.blade["pos"]
		draw_arc(pos,15,0,TAU,20,Color("#ffc5ae"),4,true)

func _draw_combat() -> void:
	for shot in combat.shots:
		var p: Vector2 = shot["pos"]
		var element:=str(shot.get("element",""))
		var shot_tex:=sprite_bank.optional_texture("projectile_"+("normal" if element.is_empty() else element),"flight",int(run.ticks/4))
		if shot_tex!=null:
			draw_texture_rect(shot_tex,Rect2(p-Vector2(9,15),Vector2(18,30)),false)
		else:
			draw_line(p,p+Vector2(0,18),Color(0.25,0.8,1.0,0.2),9,true)
			draw_line(p,p+Vector2(0,13),Color("#86f3ff"),4.0,true)
	for enemy in combat.enemies:
		var p: Vector2 = enemy["pos"]
		var radius: float = enemy["radius"]
		var color := Color("#e88c75") if bool(enemy["reward"]) else Color("#bb8ce8")
		if int(enemy["flash"]) > 0:
			color = Color.WHITE
		_draw_object("enemy_"+str(enemy.get("kind","normal")),"hit" if int(enemy["flash"])>0 else "flight","enemy",color,p,Vector2(radius*2.3,radius*2.3),int(run.ticks/10))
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
		var meteor_tex:=sprite_bank.optional_texture("meteor","flight",int(run.ticks/5))
		if meteor_tex!=null:
			var size:=Vector2.ONE*(radius+5.0)*2.0
			draw_texture_rect(meteor_tex,Rect2(p-size*0.5,size),false)
		else:
			draw_circle(p,radius+5.0,Color("#e76d3c"))
			draw_circle(p,radius,Color("#733b43"))
			draw_circle(p+Vector2(-7,5),7,Color("#4b2b38"))
	for drop in combat.drops:
		var p: Vector2=drop["pos"]
		var kind:=str(drop.get("kind","coin"))
		var texture_value:=sprite_bank.optional_texture("pickup_"+kind,"idle",int(run.ticks/6))
		if texture_value!=null:
			var size:=Vector2(22,22) if kind=="coin" else Vector2(44,44)
			draw_texture_rect(texture_value,Rect2(p-size*0.5,size),false)
		else:
			FlightFX.pickup(self,p,kind,run.ticks)
	for zone in combat.zones:
		var pos: Vector2 = zone["pos"]
		var r: float = zone["radius"]
		draw_circle(pos,r,Color(0.95,0.25,0.3,0.12 if int(zone["delay"])>0 else 0.45))
		draw_arc(pos,r,0,TAU,36,Color("#ff8b91"),2,true)
	for bullet in combat.hostile:
		var p: Vector2 = bullet["pos"]
		var size:=Vector2.ONE*float(bullet["radius"])*2.5
		var hostile_tex:=sprite_bank.optional_texture("projectile_hostile","flight",int(run.ticks/4))
		if hostile_tex!=null:
			draw_texture_rect(hostile_tex,Rect2(p-size*0.5,size),false)
		else:
			draw_circle(p,float(bullet["radius"]),Color("#ff786f"))
	if not combat.boss.is_empty():
		var b: Dictionary = combat.boss
		var p: Vector2 = b["pos"]
		var colors: Dictionary={"spread":"#d7a66c","arc":"#cb8aed","split":"#79c9a8","summon":"#9f8be9","ice":"#83d8f3","freeze":"#b3c8ff","mechanical":"#d69c77","labyrinth":"#edbf71"}
		var tint:=Color(colors.get(str(b["pattern"]),"#e9a6b4"))
		if int(b.get("flash",0))>0:
			tint=Color.WHITE
		elif bool(b["warning"]):
			tint=tint.lerp(Color("#ff765f"),0.65)
		var entering:=combat.boss_entry>0
		var radius:=float(b["radius"])+18.0+sin(float(run.ticks)*0.08)*3.0
		draw_circle(p,Combat.BOSS_SIZE*0.54,Color(tint,0.10))
		draw_arc(p,radius,0,TAU,48,Color(tint,0.75),2,true)
		_draw_object("boss_"+str(b["pattern"]),"enter" if entering else ("hit" if int(b.get("flash",0))>0 else ("attack" if bool(b["warning"]) else ("phase2" if int(b["phase"])==2 else "idle"))),"boss",tint,p,Vector2(Combat.BOSS_SIZE,Combat.BOSS_SIZE),int(run.ticks/12))
		if entering:
			_boss_banner(str(b["name"]),"APPROACHING",580.0,tint)
		else:
			var ratio:=clampf(float(b["hp"])/float(b["max_hp"]),0,1)
			draw_rect(Rect2(40,104,400,42),Color(0.04,0.07,0.11,0.90))
			_center_text(str(b["name"]).to_upper()+"   /   PHASE "+str(b["phase"]),125,16,Color("#f5e6cb"))
			draw_rect(Rect2(55,133,370,7),Color("#394660"))
			draw_rect(Rect2(55,133,370*ratio,7),tint)
			draw_line(Vector2(240,133),Vector2(240,140),Color("#f5e6cb"),1,true)
			if bool(b["warning"]):
				draw_arc(p,Combat.BOSS_SIZE*0.53,-PI,0,48,Color("#ffab83"),3,true)
				_center_text("ATTACK INCOMING",p.y+Combat.BOSS_SIZE*0.5+16.0,14,Color("#ffbc94"))
	elif combat.boss_alert>0:
		_boss_banner("BOSS APPROACHING",combat.upcoming_boss_name(),280.0,Color("#f0bd7a"))
	elif combat.boss_recovery>0:
		_boss_banner("BOSS DEFEATED",combat.last_boss_name+"  ·  Collect your rewards",280.0,Color("#a2e3c2"))

func _center_text(value: String, y: float, size: int, color: Color) -> void:
	var font:=ThemeDB.fallback_font
	var width:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,Vector2((480-width)*0.5,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _boss_banner(heading: String, sub: String, y: float, color: Color) -> void:
	# No full-screen overlay: the player and pickups stay visible.
	draw_rect(Rect2(0,y-43,480,86),Color(0.045,0.075,0.11,0.91))
	draw_line(Vector2(24,y-43),Vector2(456,y-43),Color(color,0.60),1,true)
	draw_line(Vector2(24,y+43),Vector2(456,y+43),Color(color,0.60),1,true)
	_center_text(heading,y-5,24,color)
	_center_text(sub,y+22,16,Color("#f2e9d8"))

func _settle_run() -> void:
	settlement_ok = profile.settle(run_id,combat.score,combat.coins,combat.energy,combat.assisted,combat.character_id,combat.pet_ids,combat.wave,combat.ticks,recorder.export_run(combat) if bool(profile.data["record_replay"]) else {})
	_refresh_wallet()

func _build_menu() -> void:
	for node in [$HUD/Title,state_label,pause_button,action_button,hint]:
		node.theme=mobile_theme
	$HUD/Title.add_theme_color_override("font_color",VisualTheme.TEXT)
	VisualTheme.primary(action_button)
	hud_back=Panel.new()
	hud_back.position=Vector2(12,9)
	hud_back.size=Vector2(456,89)
	hud_back.add_theme_stylebox_override("panel",VisualTheme.style(Color(0.045,0.075,0.14,0.92),Color("#415c78"),6))
	hud_back.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(hud_back)
	$HUD.move_child(hud_back,0)
	home_panel=PanelContainer.new()
	home_panel.theme=mobile_theme
	home_panel.position=Vector2(20,108)
	home_panel.size=Vector2(440,510)
	var empty_style:=StyleBoxEmpty.new()
	home_panel.add_theme_stylebox_override("panel",empty_style)
	$HUD.add_child(home_panel)
	home_scroll=ScrollContainer.new()
	home_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	home_panel.add_child(home_scroll)
	menu=VBoxContainer.new()
	menu.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	home_scroll.add_child(menu)
	wallet_label=Label.new()
	wallet_label.add_theme_color_override("font_color",VisualTheme.GOLD)
	wallet_label.add_theme_font_size_override("font_size",16)
	wallet_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	wallet_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	menu.add_child(wallet_label)
	results_label=Label.new()
	results_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	results_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	results_label.add_theme_color_override("font_color",VisualTheme.GOLD)
	results_label.add_theme_font_size_override("font_size",21)
	menu.add_child(results_label)
	var preview_row:=CenterContainer.new()
	menu.add_child(preview_row)
	crew_preview=TextureRect.new()
	crew_preview.custom_minimum_size=Vector2(200,200)
	crew_preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	crew_preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_row.add_child(crew_preview)
	crew_name=Label.new()
	crew_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	crew_name.add_theme_font_size_override("font_size",29)
	menu.add_child(crew_name)
	crew_details=Label.new()
	crew_details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	crew_details.add_theme_color_override("font_color",VisualTheme.MUTED)
	menu.add_child(crew_details)
	mode_label=Label.new()
	mode_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mode_label.add_theme_color_override("font_color",VisualTheme.JADE)
	menu.add_child(mode_label)
	var navigation:=HBoxContainer.new()
	menu.add_child(navigation)
	for item in [["Crew",_open_crew],["Collection",_open_collection],["Online",_open_online]]:
		var button:=Button.new()
		button.text=item[0]
		button.custom_minimum_size.y=46
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		VisualTheme.quiet(button)
		button.pressed.connect(item[1])
		navigation.add_child(button)
	var utilities:=HBoxContainer.new()
	menu.add_child(utilities)
	for item in [["Quests",_open_crew],["Records",_show_records],["Settings",_open_settings]]:
		var button:=Button.new()
		button.text=item[0]
		button.custom_minimum_size.y=44
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		VisualTheme.quiet(button)
		button.pressed.connect(item[1])
		utilities.add_child(button)
	crew_dialog=AcceptDialog.new()
	crew_dialog.title="Flight crew"
	crew_dialog.theme=mobile_theme
	$HUD.add_child(crew_dialog)
	var crew_scroll:=ScrollContainer.new()
	crew_scroll.custom_minimum_size=Vector2(392,500)
	crew_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	crew_dialog.add_child(crew_scroll)
	var crew:=VBoxContainer.new()
	crew.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	crew_scroll.add_child(crew)
	for caption in ["Character"]:
		var label:=Label.new()
		label.text=caption
		label.add_theme_color_override("font_color",VisualTheme.MUTED)
		crew.add_child(label)
	character_picker=OptionButton.new()
	character_picker.custom_minimum_size.y=46
	character_picker.item_selected.connect(_preview_changed)
	crew.add_child(character_picker)
	for i in range(2):
		var label:=Label.new()
		label.text="Companion %d" % (i+1)
		label.add_theme_color_override("font_color",VisualTheme.MUTED)
		crew.add_child(label)
		var picker:=OptionButton.new()
		picker.custom_minimum_size.y=46
		picker.item_selected.connect(_preview_changed)
		pet_pickers.append(picker)
		crew.add_child(picker)
	assist_picker=CheckButton.new()
	assist_picker.text="Assist (separate record)"
	assist_picker.button_pressed=bool(profile.data["assist"])
	assist_picker.toggled.connect(_mode_changed)
	crew.add_child(assist_picker)
	var actions:=HBoxContainer.new()
	crew.add_child(actions)
	for entry in ["Hatch","Evolve 1","Quest"]:
		var button:=Button.new()
		button.text={"Hatch":"Hatch egg","Evolve 1":"Evolve","Quest":"Quest"}[entry]
		button.custom_minimum_size.y=46
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.pressed.connect(_menu_action.bind(entry))
		actions.add_child(button)
	menu_message=Label.new()
	menu_message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	menu_message.text="Hatch with an earned egg or 30 coins. Evolve the first companion slot."
	crew.add_child(menu_message)
	crew_dialog.confirmed.connect(_commit_crew)
	settings_dialog=AcceptDialog.new()
	settings_dialog.title="Settings"
	settings_dialog.theme=mobile_theme
	$HUD.add_child(settings_dialog)
	var settings:=VBoxContainer.new()
	settings.custom_minimum_size=Vector2(360,180)
	settings_dialog.add_child(settings)
	sfx_toggle=CheckButton.new()
	sfx_toggle.text="Sound effects"
	sfx_toggle.button_pressed=bool(profile.data["sfx"])
	settings.add_child(sfx_toggle)
	music_toggle=CheckButton.new()
	music_toggle.text="Music"
	music_toggle.button_pressed=bool(profile.data["music"])
	settings.add_child(music_toggle)
	record_toggle=CheckButton.new()
	record_toggle.text="Save last practice replay"
	record_toggle.button_pressed=bool(profile.data["record_replay"])
	settings.add_child(record_toggle)
	record_toggle.toggled.connect(_replay_consent)
	sfx_toggle.toggled.connect(_audio_change)
	music_toggle.toggled.connect(_audio_change)
	online_panel=OnlinePanel.new()
	online_panel.theme=mobile_theme
	$HUD.add_child(online_panel)
	online_panel.setup(profile)
	online_panel.challenge_ready.connect(_start_online)
	status_dialog=AcceptDialog.new()
	status_dialog.title="Flight records"
	status_dialog.theme=mobile_theme
	$HUD.add_child(status_dialog)
	shop_dialog=AcceptDialog.new()
	shop_dialog.title="Collection"
	shop_dialog.theme=mobile_theme
	$HUD.add_child(shop_dialog)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(408,540)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	shop_dialog.add_child(scroll)
	shop_items=VBoxContainer.new()
	shop_items.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(shop_items)
	boost_label=Label.new()
	boost_label.position=Vector2(20,72)
	boost_label.size=Vector2(440,28)
	boost_label.add_theme_font_size_override("font_size",12)
	boost_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(boost_label)
	skill_button=Button.new()
	skill_button.theme=mobile_theme
	skill_button.position=Vector2(376,754)
	skill_button.size=Vector2(86,58)
	skill_button.pressed.connect(_request_skill)
	$HUD.add_child(skill_button)
	action_button.position=Vector2(24,638)
	action_button.size=Vector2(432,65)
	hint.position=Vector2(24,713)
	hint.size=Vector2(432,52)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_rebuild_pickers()
	_refresh_wallet()
	_preview_changed(0)

func _open_crew() -> void:
	crew_dialog.popup_centered(Vector2i(426,570))

func _commit_crew() -> void:
	if not _save_loadout():
		menu_message.text="Choose an available character and two different companions."
		_open_crew()
	_preview_changed(0)

func _mode_changed(_enabled: bool) -> void:
	_preview_changed(0)

func _draw_home_sky() -> void:
	# Original astronomical flight chart behind the crew portrait.
	draw_rect(Rect2(0,0,480,854),Color(0.025,0.055,0.061,0.56))
	var center:=Vector2(240,277)
	for radius in [115.0,136.0,159.0]:
		draw_arc(center,radius,0,TAU,96,Color(0.64,0.77,0.65,0.20),1,true)
	for i in range(24):
		var angle:=TAU*float(i)/24.0
		var direction:=Vector2(cos(angle),sin(angle))
		draw_line(center+direction*151,center+direction*(164 if i%6==0 else 157),Color(0.89,0.75,0.46,0.40),1,true)
	for i in range(4):
		var angle:=PI*0.5*float(i)
		var p:=center+Vector2(cos(angle),sin(angle))*136.0
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-5),p+Vector2(4,0),p+Vector2(0,5),p+Vector2(-4,0)]),Color("#b99a68"))
	draw_line(Vector2(24,99),Vector2(456,99),Color(0.79,0.68,0.45,0.42),1,true)
	draw_line(Vector2(24,621),Vector2(456,621),Color(0.79,0.68,0.45,0.42),1,true)

func _open_settings() -> void:
	settings_dialog.popup_centered(Vector2i(396,260))

func _preview_changed(_index: int) -> void:
	if not is_instance_valid(crew_preview):
		return
	var item:=Catalog.character(_selected_id(character_picker))
	crew_preview.texture=sprite_bank.object_texture("guardian_"+str(item["id"]),"idle",Color(item["color"]),0,str(item["id"]))
	crew_name.text=str(item["name"])
	var companions: PackedStringArray=[]
	for picker in pet_pickers:
		var pet:=Catalog.pet(_selected_id(picker))
		if not pet.is_empty():
			companions.append(str(pet["name"]))
	crew_details.text=str(item["role"])+("  ·  "+" & ".join(companions) if not companions.is_empty() else "")
	mode_label.text="Assist flight" if assist_picker.button_pressed else "Challenge flight"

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
		if not profile.data["owned"].has(item["id"]) or profile.is_dispatched(str(item["id"])):
			continue
		character_picker.add_item("%s • %s" % [item["name"],item["role"]])
		var index := character_picker.item_count-1
		character_picker.set_item_metadata(index,item["id"])
		if item["id"] == previous_character or character_picker.selected < 0:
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
			if count < 1 or profile.is_dispatched(id):
				continue
			picker.add_item("%s • %s ×%d • Evo %d" % [pet["name"],pet["role"],count,int(profile.data["evolution"].get(id,1))])
			var index := picker.item_count-1
			picker.set_item_metadata(index,id)
			if previous == id:
				picker.select(index)
	_preview_changed(0)

func _save_loadout() -> bool:
	var pets: Array = [_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])]
	return profile.select_loadout(_selected_id(character_picker),pets,assist_picker.button_pressed)

func _refresh_wallet() -> void:
	if not is_instance_valid(wallet_label):
		return
	wallet_label.text = "%d coins   ·   %d eggs   ·   %d energy   ·   Best %d" % [int(profile.data["coins"]),int(profile.data["eggs"]),int(profile.data["energy"]),int(profile.data["best"])]

func _menu_action(action: String) -> void:
	var ok := false
	match action:
		"Hatch":
			ok = profile.hatch()
			menu_message.text = "Hatched companion." if ok else "Need 30 coins or an egg."
		"Evolve 1":
			ok = profile.evolve(_selected_id(pet_pickers[0]))
			menu_message.text = "Evolution complete." if ok else "Need duplicate and stage ×100 XP; max stage 3."
		"Collection":
			_open_collection()
			return
		"Quest":
			ok = profile.quest_action(int(Time.get_unix_time_from_system()),_selected_id(character_picker),[_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])])
			menu_message.text = "Quest dispatched; selected crew unavailable until claim." if ok and not profile.data["quest"].is_empty() else ("Claimed 25 coins." if ok else "Quest not ready.")
	_rebuild_pickers()
	_refresh_wallet()

func _draw_object(id: String,state: String,fallback: String,tint: Color,p: Vector2,dimensions: Vector2,frame: int=0) -> void:
	var texture_value:=sprite_bank.object_texture(id,state,tint,frame,fallback)
	if texture_value!=null:
		draw_texture_rect(texture_value,Rect2(p-dimensions*0.5,dimensions),false)
	else:
		draw_circle(p,dimensions.x*0.25,tint)

func _draw_sprite(kind: String, tint: Color, p: Vector2, dimensions: Vector2, frame: int=0) -> void:
	var texture_value:=sprite_bank.texture(kind,tint,frame)
	if texture_value!=null:
		draw_texture_rect(texture_value,Rect2(p-dimensions*0.5,dimensions),false)
	else:
		draw_circle(p,dimensions.x*0.25,tint)

func _audio_change(_enabled: bool) -> void:
	if profile.set_audio(sfx_toggle.button_pressed,music_toggle.button_pressed):
		audio.settings(sfx_toggle.button_pressed,music_toggle.button_pressed)
	else:
		menu_message.text = "Audio settings could not be saved."

func _open_collection() -> void:
	for child in shop_items.get_children():
		shop_items.remove_child(child)
		child.queue_free()
	var heading := Label.new()
	heading.text = "Characters"
	shop_items.add_child(heading)
	for item in Catalog.CHARACTERS:
		var b := Button.new()
		var id := str(item["id"])
		var owned: bool = profile.data["owned"].has(id)
		b.text = "%s • %s\n%s" % [item["name"],item["role"],"Owned" if owned else ("%d score + %d coins" % [int(item["gate"]),int(item["price"])])]
		b.icon=sprite_bank.object_texture("guardian_"+id,"idle",Color(item["color"]),0,id)
		b.add_theme_constant_override("icon_max_width",54)
		b.custom_minimum_size.y=68
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = owned or int(profile.data["best"])<int(item["gate"]) or int(profile.data["coins"])<int(item["price"])
		b.pressed.connect(_buy_character.bind(id))
		shop_items.add_child(b)
	var pets_header := Label.new()
	pets_header.text = "Companions"
	shop_items.add_child(pets_header)
	for pet in Catalog.PETS:
		var id := str(pet["id"])
		var counts: Array = profile.data["stacks"].get(id,[0,0,0])
		var card:=HBoxContainer.new()
		shop_items.add_child(card)
		var portrait:=TextureRect.new()
		portrait.custom_minimum_size=Vector2(48,48)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture=sprite_bank.object_texture("companion_"+id,"idle",Color("#b2c8fa") if pet["rarity"]=="Rare" else (Color("#e7b2f4") if pet["rarity"]=="Epic" else Color("#d7dfd0")),0,"pet")
		card.add_child(portrait)
		var label:=Label.new()
		label.text="%s • %s\n%s / stages %d · %d · %d" % [pet["name"],pet["rarity"],pet["role"],int(counts[0]),int(counts[1]),int(counts[2])]
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.add_child(label)
	shop_dialog.popup_centered(Vector2i(440,650))

func _buy_character(id: String) -> void:
	if profile.unlock_premium(id):
		menu_message.text = "Character unlocked."
	else:
		menu_message.text = "Purchase unavailable."
	_rebuild_pickers()
	_refresh_wallet()
	_open_collection()

func _request_skill() -> void:
	if run.phase == RunState.Phase.RUNNING:
		pending_skill=true

func _replay_consent(enabled: bool) -> void:
	if not profile.set_replay_consent(enabled):
		record_toggle.set_pressed_no_signal(bool(profile.data["record_replay"]))
		menu_message.text="Could not save replay preference."

func _show_records() -> void:
	var detail := "Challenge best: %d\nAssist best: %d\nRuns: %d\nPending local summaries: %d" % [int(profile.data["best"]),int(profile.data["assist_best"]),int(profile.data["runs"]),profile.pending_events().size()]
	detail += "\n\nLocal replay capture: "+("ON" if bool(profile.data["record_replay"]) else "OFF")
	detail += "\nPractice summaries upload only by explicit Online action. Turning capture off deletes the last saved practice replay. Online Challenge requires replay submission."
	if not profile.data["last_replay"].is_empty():
		var result := Replay.verify(profile.data["last_replay"])
		detail += "\nLast replay consistency: "+("PASS" if bool(result["ok"]) else "FAIL")
	status_dialog.dialog_text=detail
	status_dialog.popup_centered(Vector2i(410,300))

func _open_online() -> void:
	online_panel.popup_centered(Vector2i(438,740))

func _start_online(spec: Dictionary) -> void:
	if run.phase==RunState.Phase.RUNNING or run.phase==RunState.Phase.PAUSED:
		return
	if spec.get("ruleset","")!=Replay.RULESET or str(spec.get("character",""))!="fairy" or spec.get("pets",[])!=["spark","wisp"] or int(spec.get("damage",-1))!=0 or bool(spec.get("assist",true)):
		menu_message.text="Unsupported online ruleset."
		return
	var seed_value:=int(spec.get("seed",0))
	run.start(seed_value)
	online_run=true
	online_mode=str(spec.get("mode","challenge"))
	settlement_ok=true
	combat.configure("fairy",["spark","wisp"],{},0,false,0.0)
	combat.reset(seed_value)
	effects.reset()
	flight_scroll=0.0
	boost_banner=""
	boost_banner_ticks=0
	recorder.begin(seed_value,combat)
	pending_skill=false
	player_position=PLAYER_START
	_clear_input()
	_generate_stars(seed_value)
	_sync_hud()
	queue_redraw()
