extends Node2D

const Lab = preload("res://scripts/core/flight_lab.gd")
const Tutorial = preload("res://scripts/core/flight_tutorial.gd")
const RunState = preload("res://scripts/core/run_state.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const Intelligence = preload("res://scripts/intelligence/player_model.gd")
const Art = preload("res://scripts/presentation/prototype_art.gd")
const Audio = preload("res://scripts/presentation/prototype_audio.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Policy = preload("res://scripts/intelligence/aime/policy_registry.gd")
const ReviveDirector = preload("res://scripts/intelligence/aime/revive_director.gd")
const AimeMetrics = preload("res://scripts/intelligence/aime/telemetry.gd")
const PolicyStore = preload("res://scripts/intelligence/aime/policy_store.gd")
const OnlinePanel = preload("res://scripts/online/online_panel.gd")
const VisualTheme = preload("res://scripts/presentation/mobile_theme.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const FlightFX = preload("res://scripts/presentation/flight_fx.gd")
const FlightHUD = preload("res://scripts/presentation/flight_hud.gd")
const Feedback = preload("res://scripts/presentation/flight_feedback.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const Skies = preload("res://scripts/presentation/sky_layers.gd")
const SpriteView = preload("res://scripts/presentation/sprite_view.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const STAR_COUNT := 64
const PAST_TENSE := {"victory":"Boss defeated","time":"Time is up","meteor":"Struck by a meteor","boss":"Hit the boss","vortex":"Caught in a vortex","ice_spire":"Caught by an ice spire","impact":"Caught in a blast","normal":"Hit by a formation"}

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
var feedback:=Feedback.new()
var flight_hud: FlightHUD
var mobile_theme: Theme
var home_scroll: ScrollContainer
var crew_preview: SpriteView
var companion_portraits: Array[SpriteView]=[]
var trial_slot: int=-1
var formation_banner: int=0
var skill_at: int=-120
var dash_pose: float=0.0
var defeat_age: int=0
var hit_at: int=-120
var crew_dialog: AcceptDialog
var crew_details: Label
var mode_label: Label
var crew_name: Label
var home_panel: PanelContainer
var results_label: Label
var leave_flight: Button
var leave_dialog: ConfirmationDialog
var hud_notice: String=""
var settings_dialog: AcceptDialog
var welcome_dialog: AcceptDialog
var player_dialog: AcceptDialog
var player_button: Button
var player_name: LineEdit
var avatar_preview: TextureRect
var avatar_picker: FileDialog
var profile_status: Label
var purchase_dialog: ConfirmationDialog
var purchase_id: String=""
var fruit_purchase: ConfirmationDialog
var quest_dialog: AcceptDialog
var trial_dialog: AcceptDialog
var trial_items: VBoxContainer
var quest_items: VBoxContainer
var quest_refresh_at: int=-1
var quest_timer: Label
var quest_claim: Button
var collection_tabs: OptionButton
var collection_mode: int=0
var collection_scroll: ScrollContainer
var reveal_dialog: AcceptDialog
var reveal_art: SpriteView
var reveal_label: Label
var training_dialog: ConfirmationDialog
var tutorial: Tutorial
var lab: Lab
var tutorial_tip: Label
var tutorial_skip: Button
var new_record: bool=false
var hud_back: Panel
var hangar_fade: Tween
var shop_dialog: AcceptDialog
var shop_items: VBoxContainer
var sfx_toggle: CheckButton
var music_toggle: CheckButton
var profile := Profile.new()
var run_id: String = ""
var run_instances: Array=[]
var policy_store:=PolicyStore.new()
var revive:=ReviveDirector.new()
var aime_metrics:=AimeMetrics.new()
var test_policy: Dictionary={}
var session_started_ms: int=0
var continuation_panel: PanelContainer
var continuation_label: Label
var continuation_accept: Button
var continuation_finish: Button
var recovery_blocked: bool=false
var settlement_ok: bool = true
var menu: VBoxContainer
var character_picker: OptionButton
var pet_pickers: Array[OptionButton] = []
var assist_picker: CheckButton
var wallet_label: Label
var lobby_status: Label
var lobby_nav: HBoxContainer
var volume_sliders: Array[HSlider]=[]
var volume_save: Timer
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
# Opt-in local diagnostic; never modifies combat timing or sends telemetry.
var perf_enabled: bool=false
var perf_since: int=0
var perf_step_max: int=0
var perf_draw_max: int=0
var perf_step_sum: int=0
var perf_draw_sum: int=0
var perf_steps: int=0
var perf_draws: int=0

@onready var state_label: Label = $HUD/StateLabel
@onready var pause_button: Button = $HUD/PauseButton
@onready var action_button: Button = $HUD/ActionButton
@onready var hint: Label = $HUD/Hint

func _ready() -> void:
	perf_enabled=OS.get_cmdline_user_args().has("--perf")
	perf_since=Time.get_ticks_msec()
	action_button.pressed.connect(_on_action)
	pause_button.pressed.connect(_toggle_pause)
	if OS.is_debug_build() and OS.has_feature("pc") and OS.get_cmdline_user_args().has("--lab"):
		lab=Lab.new()
		profile.path="user://above_all_lab_%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
	profile.load_profile()
	var had_checkpoint: bool=not profile.data["pending_continuation"].is_empty()
	recovery_blocked=not profile.recover_pending_defeat()
	session_started_ms=Time.get_ticks_msec()
	policy_store.restore(int(Time.get_unix_time_from_system()))
	aime_metrics.set_consent(bool(profile.data["aime_metrics"]))
	if had_checkpoint:
		hud_notice="Previous defeat rewards recovered; unfinished flight ended." if not recovery_blocked else "Pending flight recovery failed. Journal preserved."
	audio.sfx_enabled = bool(profile.data["sfx"])
	audio.music_enabled = bool(profile.data["music"])
	add_child(audio)
	audio.volumes(int(profile.data["master_volume"]),int(profile.data["music_volume"]),int(profile.data["sfx_volume"]))
	best_score = int(profile.data["best"])
	mobile_theme=VisualTheme.create()
	_build_menu()
	_generate_stars(DEFAULT_SEED)
	combat.capture_visuals=bool(profile.data["visual_effects"])
	if profile.recovered_backup or not profile.last_error.is_empty():
		hud_notice="Loaded the previous flight journal." if profile.recovered_backup else profile.last_error
	_sync_hud()
	if lab!=null:
		lab.theme=mobile_theme
		$HUD.add_child(lab)
		lab.setup(self)
		welcome_dialog.hide()
	else:
		online_panel.resume_if_remembered()
	_refresh_lobby_status()
	if lab==null and not bool(profile.data["entry_seen"]) and online_panel.client.token.is_empty() and DisplayServer.get_name()!="headless":
		welcome_dialog.popup_centered(Vector2i(410,260))

func _generate_stars(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	stars.clear()
	for i in range(STAR_COUNT):
		stars.append(Vector2(rng.randf_range(0.0, WORLD_SIZE.x), rng.randf_range(0.0, WORLD_SIZE.y)))

func start_run(seed_value: int = DEFAULT_SEED, boss_trial: int=-1, training: bool=false) -> void:
	if recovery_blocked or not settlement_ok or run.phase==RunState.Phase.DEFEAT_PENDING or not profile.data["pending_continuation"].is_empty():
		hud_notice="Finish or recover the previous flight first."
		return
	online_run=false
	tutorial=Tutorial.new() if training else null
	trial_slot=boss_trial
	run.start(seed_value)
	run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	run_instances=profile.data["equipped_instances"].duplicate()
	var selected:=policy_store.snapshot(str(profile.data["aime_install_id"]),bool(profile.data["aime_experiments"]),int(Time.get_unix_time_from_system())) if test_policy.is_empty() else test_policy.duplicate(true)
	revive.begin(run_id,selected)
	aime_metrics.record("policy_assigned")
	revive.provider.preload_reward()
	settlement_ok = true
	var id := str(profile.data.get("character","fairy"))
	combat.configure(id, profile.data["equipped"], profile.equipped_combat_stages(), profile.practice_damage(id), bool(profile.data["assist"]), Intelligence.relief(profile.data["history"],bool(profile.data["assist"])),trial_slot)
	if training:
		combat.configure("fairy",["spark","wisp"],{},0,false)
	combat.reset(seed_value)
	if tutorial!=null:
		tutorial.begin(combat,PLAYER_START)
		tutorial_tip.text=tutorial.instruction()
	_reset_flight_fx()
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
	if not perf_enabled:
		_advance_flight(delta)
		return
	var start:=Time.get_ticks_usec()
	_advance_flight(delta)
	var cost:=Time.get_ticks_usec()-start
	perf_step_max=maxi(perf_step_max,cost)
	perf_step_sum+=cost
	perf_steps+=1

func _advance_flight(delta: float) -> void:
	if run.phase==RunState.Phase.DEFEATED and defeat_age<54:
		defeat_age+=1
		if defeat_age==54:
			_sync_hud()
		queue_redraw()
	if run.phase != RunState.Phase.RUNNING:
		return
	run.advance()
	var previous_player:=player_position
	player_position = player_position.move_toward(target_position, combat.steering_speed() * delta)
	var old_pickup:=combat.pickup_serial
	var was_rushing:=combat.rushing()
	var was_blast:=combat.active("blast")
	var old_coins := combat.coins
	var old_score := combat.score
	var old_damage:=combat.boss_damage
	var old_boss := combat.boss_count
	var old_alert := combat.boss_alert
	var old_entry := combat.boss_entry
	var old_wins := combat.bosses_defeated
	var old_phase := int(combat.boss.get("phase",0))
	var old_formations:=combat.formations_cleared
	var old_grace:=combat.active("grace")
	var old_warnings:=combat.warnings.size()
	var previous_boss_pos: Vector2= combat.boss.get("pos",Vector2(240,185))
	if online_run or (lab==null and tutorial==null and trial_slot<0 and revive.revived==0 and bool(profile.data["record_replay"])):
		recorder.append_frame(player_position,pending_skill)
	if pending_skill:
		var charge_before:=combat.charge
		combat.activate_skill()
		if combat.charge<charge_before:
			skill_at=combat.ticks
			effects.emit(player_position,Color("#f3bcff"),90,"skill")
	pending_skill=false
	if lab!=null and lab.immune:
		combat.effects["grace"]=maxi(2,int(combat.effects.get("grace",0)))
	combat.step(player_position)
	dash_pose=move_toward(dash_pose,1.0 if combat.rushing() else 0.0,0.13)
	feedback.advance(player_position,player_position-previous_player,combat.rushing(),bool(profile.data.get("motion",true)))
	if combat.coins>old_coins:
		feedback.reward(combat.coins-old_coins)
	if not combat.boss.is_empty():
		feedback.observe_boss(str(combat.boss_count),float(combat.boss["hp"])/maxf(1.0,float(combat.boss["max_hp"])))
		if combat.boss_damage>old_damage:
			feedback.damage(combat.boss_damage-old_damage,combat.boss["pos"])
	else:
		feedback.observe_boss("",0.0)
	flight_scroll+=3.2 if combat.rushing() else (0.45 if combat.active("slow") else 1.0)
	boost_banner_ticks=maxi(0,boost_banner_ticks-1)
	effects.advance()
	if bool(profile.data["visual_effects"]):
		for event in combat.defeated_enemies:
			effects.enemy_defeat(event)
	combat.defeated_enemies.clear()
	if combat.boss_recovery==Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS:
		effects.emit(previous_boss_pos if combat.fallen_boss.is_empty() else combat.fallen_boss["pos"],Color("#ffe89b"),160,"boss_rewards")
	formation_banner=maxi(0,formation_banner-1)
	if combat.formations_cleared>old_formations and not combat.rushing():
		formation_banner=65
	if not old_grace and combat.active("grace"):
		hit_at=combat.ticks
		effects.emit(player_position,Color("#9defff"),90,"shield_break")
	if combat.pickup_serial>old_pickup and combat.last_pickup!="coin":
		boost_banner=str(Catalog.BOOST_LABELS.get(combat.last_pickup,combat.last_pickup)).to_upper()
		boost_banner_ticks=66
		effects.emit(combat.last_pickup_pos,FlightFX.tint(combat.last_pickup),78,"pickup_"+combat.last_pickup)
	if not was_rushing and combat.rushing():
		boost_banner="SPEED RUSH" if combat.active("speed_rush") else "RUSH"
		boost_banner_ticks=78
		effects.emit(player_position,FlightFX.tint("rush"),110,"rush_start")
	elif not was_blast and combat.active("blast"):
		boost_banner="ARCANE BLAST"
		boost_banner_ticks=78
	if combat.bosses_defeated>old_wins:
		effects.emit(previous_boss_pos,Color("#ffdc89"),210,"boss_defeat")
	elif old_entry>0 and combat.boss_entry==0:
		effects.emit(Vector2(240,Combat.BOSS_ARENA_Y),Color("#e5b8ff"),155,"boss_arrival")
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
		audio.cue("boost_"+combat.last_pickup,"boost")
	elif combat.warnings.size()>old_warnings:
		audio.cue("meteor")
	elif combat.coins>old_coins:
		audio.cue("coin")
	elif combat.score>old_score:
		audio.cue("hit")
	audio.set_scene("boss" if not combat.boss.is_empty() else ("rush" if combat.rushing() else "flight"))
	if tutorial!=null:
		if combat.defeated:
			_finish_tutorial(false)
			return
		if tutorial.advance(combat,player_position):
			_finish_tutorial(true)
			return
		var instruction:=tutorial.instruction()
		if tutorial_tip.text!=instruction:
			tutorial_tip.text=instruction
	elif combat.defeated:
		_on_combat_defeat()

	if run.phase in [RunState.Phase.DEFEATED,RunState.Phase.DEFEAT_PENDING]:
		_sync_hud()
	elif combat.ticks%3==0:
		_sync_flight_hud()
	queue_redraw()

func steer_by(relative: Vector2) -> void:
	if run.phase == RunState.Phase.RUNNING:
		target_position = (target_position + relative).clamp(MIN_POSITION, MAX_POSITION)

func _unhandled_input(event: InputEvent) -> void:
	if lab!=null and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F10:
		if run.phase!=RunState.Phase.RUNNING:
			start_run()
		lab.open()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if run.phase == RunState.Phase.RUNNING:
			pending_skill=true
		return
	if event.is_action_pressed("ui_cancel"):
		if run.phase==RunState.Phase.DEFEAT_PENDING:
			_finish_continuation("declined")
		else:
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
	if recovery_blocked:
		recovery_blocked=not profile.recover_pending_defeat()
		if recovery_blocked:
			hud_notice="Pending flight recovery failed; journal preserved."
			_sync_hud()
			return
		hud_notice="Previous defeat rewards recovered."
		_refresh_wallet()
	if run.phase == RunState.Phase.PAUSED:
		_toggle_pause()
	elif run.phase in [RunState.Phase.READY,RunState.Phase.DEFEATED]:
		if run.phase == RunState.Phase.DEFEATED and not settlement_ok:
			_settle_run()
			if not settlement_ok:
				_sync_hud()
				return
		if not _save_loadout():
			menu_message.text = "Invalid loadout or save failed."
			_open_crew()
			return
		if not bool(profile.data["seen_training"]):
			_offer_tutorial()
			return
		_start_free_flight()

func _sync_hud() -> void:
	match run.phase:
		RunState.Phase.READY:
			state_label.text = "THE SKY IS YOURS"
			action_button.text = "Play"
		RunState.Phase.RUNNING:
			state_label.text = (("Raid" if online_mode=="raid" else "Ranked") if online_run else ("Trial" if trial_slot>=0 else ("Assist" if combat.assisted else "Free flight")))+" | %d pts • %d coins • W%d" % [combat.score,combat.coins,combat.wave]
		RunState.Phase.PAUSED:
			state_label.text = "Paused"
			action_button.text = "Resume"
		RunState.Phase.DEFEAT_PENDING:
			state_label.text="Flight ended"
		RunState.Phase.DEFEATED:
			state_label.text = "Score %d   Coins %d   Best %d" % [combat.score, combat.coins, best_score]
			action_button.text = "FLY" if trial_slot>=0 else "FLY AGAIN"
	pause_button.disabled = run.phase != RunState.Phase.RUNNING and run.phase != RunState.Phase.PAUSED
	pause_button.text = "▶" if run.phase == RunState.Phase.PAUSED else "Ⅱ"
	pause_button.tooltip_text = "Resume flight" if run.phase == RunState.Phase.PAUSED else "Pause flight"
	var showing_results:=run.phase==RunState.Phase.DEFEATED and defeat_age>=54
	action_button.visible = run.phase in [RunState.Phase.READY,RunState.Phase.PAUSED] or showing_results
	hint.visible = action_button.visible
	hint.text = ("Online run • submit replay in Online" if online_run else "Run ended • local rewards saved") if settlement_ok else "Save failed • Retry to save again"
	if trial_slot>=0 and run.phase==RunState.Phase.DEFEATED and settlement_ok:
		hint.text="Local trial record saved"
	if run.phase != RunState.Phase.DEFEATED:
		hint.text = "Drag to steer • auto-fire" if hud_notice.is_empty() else hud_notice
	if is_instance_valid(menu):
		leave_flight.visible=run.phase==RunState.Phase.PAUSED
		menu.visible = (run.phase == RunState.Phase.READY or showing_results) and settlement_ok and not recovery_blocked
		lobby_nav.visible=menu.visible
		if home_panel.visible!=menu.visible:
			home_panel.visible=menu.visible
			if hangar_fade!=null and hangar_fade.is_valid():
				hangar_fade.kill()
			home_panel.modulate.a=1.0
			if home_panel.visible and bool(profile.data["motion"]):
				home_panel.modulate.a=0.0
				hangar_fade=create_tween()
				hangar_fade.tween_property(home_panel,"modulate:a",1.0,0.23)
		results_label.visible=run.phase==RunState.Phase.DEFEATED
		crew_preview.visible=not results_label.visible
		for portrait in companion_portraits:
			portrait.visible=crew_preview.visible
		if results_label.visible:
			var heading:="CONTINUED FLIGHT" if not online_run and revive.revived>0 else ("PERSONAL BEST" if new_record and settlement_ok else ("RAID REPORT" if online_run and online_mode=="raid" else "FLIGHT REPORT"))
			var reason:=str(PAST_TENSE.get(combat.defeat_cause,"Flight ended"))
			if combat.raid_boss>=0:
				var opponent:=str(Catalog.BOSSES[combat.raid_boss]["name"])
				results_label.text="%s  ·  %s\n%s\n%d boss damage" % ["BOSS TRIAL" if trial_slot>=0 else "RAID REPORT",opponent,reason,combat.boss_damage]
			else:
				results_label.text="%s\n%s\n%d points  ·  %d coins\nWave %d  ·  %d bosses  ·  %d cleared rows" % [heading,reason,combat.score,combat.coins,combat.wave,combat.bosses_defeated,combat.formations_cleared]
		pause_button.visible=false
		$HUD/Title.visible=menu.visible
		if not menu.visible:
			state_label.position=Vector2(20,23)
		else:
			state_label.position=Vector2(20,60)
		hud_back.visible=false
		skill_button.visible = run.phase == RunState.Phase.RUNNING and combat.charge>=10 and combat.character_id in ["ascendant","echo","glacier","rebound"]
		skill_button.disabled = combat.charge < 10
		skill_button.text = "%d/10" % combat.charge if combat.charge < 10 else "Skill"
		var in_flight:=run.phase in [RunState.Phase.RUNNING,RunState.Phase.PAUSED,RunState.Phase.DEFEAT_PENDING]
		state_label.visible=not in_flight
		flight_hud.visible=in_flight
		tutorial_tip.visible=tutorial!=null and run.phase==RunState.Phase.RUNNING
		tutorial_skip.visible=tutorial_tip.visible
		var remaining_seconds:=maxi(0,ceili(float(Combat.RAID_TICKS-combat.ticks)/60.0)) if combat.raid_boss>=0 else -1
		var previous_best:=int(profile.data[_local_best_key()])
		flight_hud.sync(combat,previous_best,remaining_seconds)
		boost_label.visible=false

		if is_instance_valid(continuation_panel):
			continuation_panel.visible=run.phase==RunState.Phase.DEFEAT_PENDING
		if menu.visible:
			_refresh_wallet()

# Only the visible in-flight controls need periodic updates.
func _sync_flight_hud() -> void:
	var skill_ready:=combat.charge>=10
	var skill_visible:=skill_ready and combat.character_id in ["ascendant","echo","glacier","rebound"]
	if skill_button.visible!=skill_visible:
		skill_button.visible=skill_visible
	if skill_button.disabled==skill_ready:
		skill_button.disabled=not skill_ready
	if skill_visible and skill_button.text!="Skill":
		skill_button.text="Skill"
	var remaining:=maxi(0,ceili(float(Combat.RAID_TICKS-combat.ticks)/60.0)) if combat.raid_boss>=0 else -1
	flight_hud.sync(combat,int(profile.data[_local_best_key()]),remaining)

func _draw() -> void:
	if not perf_enabled:
		_paint_frame()
		return
	var start:=Time.get_ticks_usec()
	_paint_frame()
	var cost:=Time.get_ticks_usec()-start
	perf_draw_max=maxi(perf_draw_max,cost)
	perf_draw_sum+=cost
	perf_draws+=1

func _paint_frame() -> void:
	var cleared:=combat.bosses_defeated
	var changing:=combat.boss_recovery>0
	var location_change:=changing and cleared>0 and cleared%3==0
	var stage:=Combat.Tuning.environment(cleared-1 if location_change else cleared)
	var blend:=1.0-float(combat.boss_recovery)/Combat.BOSS_RECOVERY_TICKS if location_change else 0.0
	if lab!=null and lab.zone>=0:
		stage=lab.zone
		blend=0.0
	var motion:=bool(profile.data.get("motion",true))
	Skies.paint(self,sprite_bank,stars,flight_scroll if motion else flight_scroll*0.24,stage,blend)
	if run.phase==RunState.Phase.READY or (run.phase==RunState.Phase.DEFEATED and defeat_age>=54):
		_draw_home_sky()
		return
	if combat.rushing() and motion:
		for i in range(18):
			var x:=float((i*97+17)%480)
			var y:=fposmod(float(i*131)+flight_scroll*9.0,960.0)-60.0
			draw_line(Vector2(x,y),Vector2(x,y+64.0+float(i%3)*22.0),Color(1.0,0.82,0.47,0.16),2,true)
	_draw_combat()
	if lab!=null:
		lab.paint(self)
	if combat.rushing() and motion:
		feedback.paint_trail(self,FlightFX.tint("speed_rush" if combat.active("speed_rush") else "rush"))
	for effect_id in ["magnet","slow","shield","grace","blast","rush","speed_rush","echo"]:
		if combat.active(effect_id) and not (combat.rushing() and effect_id=="blast"):
			if not sprite_bank.paint(self,"fx_"+effect_id,"active",combat.ticks,player_position,Vector2(154,154)):
				FlightFX.aura(self,player_position,effect_id,run.ticks)
	if bool(profile.data["visual_effects"]):
		effects.paint(self,sprite_bank)
	var spec := Catalog.character(combat.character_id)
	var flap := sin(float(run.ticks)*0.15)*3.0 if motion else 0.0
	var tick:=combat.ticks
	var cadence:=Combat.FIRE_INTERVAL
	var attack_age:=posmod(tick-1,cadence)
	var flight_state:="flight"
	var elapsed:=tick
	var scale_factor:=1.0
	var opacity:=1.0
	if run.phase==RunState.Phase.DEFEATED:
		flight_state="victory" if combat.defeat_cause=="victory" else "death"
		elapsed=defeat_age
		scale_factor=1.0+sin(clampf(float(defeat_age)/54,0,1)*PI)*0.26
		opacity=1.0-clampf(float(defeat_age)/54,0,1)
		flap+=float(defeat_age)*0.8
	elif combat.boss_recovery>0:
		flight_state="victory"
		elapsed=Combat.BOSS_RECOVERY_TICKS-combat.boss_recovery
	elif combat.ticks-hit_at<20:
		flight_state="hit"
		elapsed=combat.ticks-hit_at
	elif combat.rushing():
		flight_state="rush"
	elif combat.ticks-skill_at<36:
		flight_state="skill"
		elapsed=combat.ticks-skill_at
	elif combat.active("blast"):
		flight_state="blast"
	elif attack_age<4:
		flight_state="attack"
		elapsed=attack_age
	draw_circle(player_position,35.0,Color(0.2,0.6,1.0,0.12*opacity))
	var guardian_id:="guardian_"+str(spec["id"])
	var art_position:=player_position+Vector2(0,flap)
	var art_size:=Combat.GUARDIAN_SIZE*scale_factor
	var art_modulate:=Color(1,1,1,opacity)
	var authored_rush:=flight_state=="rush" and sprite_bank.paint_exact(self,guardian_id,"rush",elapsed,art_position,art_size,art_modulate)
	if not authored_rush:
		_draw_object(guardian_id,flight_state,str(spec["id"]),Color(spec["color"]),art_position,art_size,elapsed,art_modulate,feedback.bank_angle if motion and run.phase==RunState.Phase.RUNNING else 0.0)
		if dash_pose>0.0 and run.phase in [RunState.Phase.RUNNING,RunState.Phase.PAUSED]:
			FlightFX.dash_weapon(self,art_position,str(spec["id"]),Color(spec["color"]),dash_pose if motion else float(combat.rushing()))
	for slot in range(combat.pet_ids.size()):
		var id:=str(combat.pet_ids[slot])
		if id.is_empty():
			continue
		var role:=str(Catalog.pet(id).get("role",""))
		var shot_age:=posmod(tick-slot*3,Combat.Tuning.companion_interval(role))
		var companion_state:=("attack" if shot_age<5 else "flight") if flight_state in ["flight","attack"] else flight_state
		var companion_tick:=shot_age if companion_state=="attack" else elapsed
		var pos:=Combat.companion_position(player_position,slot)+Vector2(0,flap+(sin(float(tick+slot*12)*0.16)*5.0 if motion else 0.0))
		var stage_id:="companion_"+id
		var evolution:=int(combat.pet_stages.get(id,1))
		if evolution>1 and sprite_bank.paint(self,stage_id+"_s"+str(evolution),companion_state,companion_tick,pos,Combat.COMPANION_SIZE*scale_factor,Color(1,1,1,opacity)):
			continue
		_draw_object(stage_id,companion_state,"pet",Color("#eac981") if slot==0 else Color("#94ddff"),pos,Combat.COMPANION_SIZE*scale_factor,companion_tick,Color(1,1,1,opacity))
	feedback.paint(self,player_position,motion)
	if formation_banner>0 and boost_banner_ticks==0:
		_center_text("BONUS",200,16,Color(1,0.85,0.57,minf(1.0,formation_banner/16.0)))
	if boost_banner_ticks>0 and combat.boss_alert==0 and combat.boss_entry==0 and combat.boss_recovery==0:
		_center_text(boost_banner,clampf(player_position.y-110.0,100.0,735.0),18,Color(1.0,0.89,0.65,minf(1.0,float(boost_banner_ticks)/18.0)))
	if not combat.blade.is_empty():
		var pos: Vector2 = combat.blade["pos"]
		if not sprite_bank.paint(self,"projectile_blade","flight",int(combat.blade["age"]),pos,Vector2(44,44),Color.WHITE,float(combat.blade["age"])*0.2):
			draw_arc(pos,15,0,TAU*0.84,20,Color("#ffc5ae"),4,true)

func _draw_combat() -> void:
	for shot in combat.shots:
		var p: Vector2 = shot["pos"]
		var element:=str(shot.get("element",""))
		var velocity: Vector2=shot["vel"]
		if not sprite_bank.paint(self,"projectile_"+("normal" if element.is_empty() else element),"flight",run.ticks,p,Vector2(18,30),Color.WHITE,velocity.angle()+PI*0.5):
			var tail:=p-velocity.normalized()*19
			var colors:={"fire":"#ffa585","light":"#ffe49f","nature":"#b6ed92","water":"#8aeaff","shadow":"#d8a8f6","prismatic":"#f2ccff"}
			var tint:=Color(colors.get(element,"#86f3ff"))
			draw_line(p,tail,Color(tint,0.23),9,true)
			draw_line(p,p.lerp(tail,0.73),tint,4,true)
	for enemy in combat.enemies:
		var p: Vector2 = enemy["pos"]
		var radius: float = enemy["radius"]
		var color := Color("#e88c75") if bool(enemy["reward"]) else Color("#bb8ce8")
		if p.y<-64.0 or p.y>914.0:
			continue
		if int(enemy["flash"]) > 0:
			color = Color.WHITE
		var enemy_id:="enemy_"+str(enemy["kind"])
		var hit_ticks:=int(enemy["flash"])
		var winding:=int(enemy.get("windup",0))
		var state:="hit" if hit_ticks>0 else ("windup" if winding>0 and winding<38 else "flight")
		var elapsed:=4-hit_ticks if hit_ticks>0 else (winding if state=="windup" else run.ticks-int(enemy.get("born",0)))
		if state=="windup":
			draw_arc(p,radius+8,0,TAU*float(winding)/38,32,Color("#ffdd90"),3,true)
		_draw_object(enemy_id,state,enemy_id,color,p,Vector2.ONE*radius*2.35,elapsed)
		if enemy.get("kind","normal") != "normal":
			var colors := {"ice":"#8fe3ff","toxic":"#94df77","shadow":"#9066d7","fire":"#f47d4e","bomb":"#ff5656","chest":"#ddaa44","armored":"#a6b2c2"}
			draw_arc(p,radius+3,0,TAU,24,Color(colors.get(enemy["kind"],"#ffffff")),3,true)
		if bool(enemy["reward"]):
			draw_circle(p + Vector2(0, 8), 4.0, Color("#ffe174"))
		if int(enemy["hp"])<int(enemy["max_hp"]):
			var ratio:=float(enemy["hp"])/float(enemy["max_hp"])
			draw_rect(Rect2(p+Vector2(-16,-radius-7),Vector2(32,3)),Color("#394660"))
			draw_rect(Rect2(p+Vector2(-16,-radius-7),Vector2(32*ratio,3)),Color("#f2a6a0"))
	for warning in combat.warnings:
		var x: float=warning["x"]
		var left:=int(warning["remaining"])
		var locked:=left<=Combat.METEOR_LOCK_TICKS
		var tint:=Color("#ff8b69") if locked else Color("#ffc18a")
		draw_rect(Rect2(x-29,105,58,749),Color(tint,0.17 if locked else 0.06))
		draw_line(Vector2(x,154),Vector2(x,824),Color(tint,0.38 if locked else 0.16),2,true)
		if not sprite_bank.paint(self,"fx_meteor_warning","locked" if locked else "tracking",Combat.WARNING_TICKS-left,Vector2(x,133),Vector2(49,49)):
			draw_arc(Vector2(x,133),15,-PI*0.5,-PI*0.5+TAU*(1.0-float(left)/Combat.WARNING_TICKS),24,tint,3,true)
	for meteor in combat.meteors:
		var p: Vector2=meteor["pos"]
		var radius: float=meteor["radius"]
		if not sprite_bank.paint(self,"fx_meteor_trail","flight",run.ticks,p-Vector2(0,32),Vector2(42,85)):
			draw_line(p-Vector2(0,83),p,Color(1.0,0.36,0.16,0.45),16,true)
			draw_line(p-Vector2(0,54),p,Color("#ffbf75"),6,true)
		if not sprite_bank.paint(self,"meteor","flight",run.ticks,p,Vector2.ONE*(radius+5.0)*2.0):
			draw_circle(p,radius+5.0,Color("#e76d3c"))
			draw_circle(p,radius,Color("#733b43"))
			draw_circle(p+Vector2(-7,5),7,Color("#4b2b38"))
	for drop in combat.drops:
		var p: Vector2=drop["pos"]
		var kind:=str(drop.get("kind","coin"))
		var size:=Vector2.ONE*(22 if kind=="coin" else 44)
		if not sprite_bank.paint(self,"pickup_"+kind,"idle",run.ticks-int(drop.get("born",0)),p,size):
			if kind=="coin":
				var coin:=sprite_bank.texture("coin",Color("#f6c85f"),0)
				var coin_size:=Vector2(12.0+absf(sin(float(run.ticks)*0.10))*10.0,22.0)
				if coin!=null:
					draw_texture_rect(coin,Rect2(p-coin_size*0.5,coin_size),false)
				else:
					FlightFX.pickup(self,p,kind,run.ticks)
			else:
				FlightFX.pickup(self,p,kind,run.ticks)
	for zone in combat.zones:
		var pos: Vector2=zone["pos"]
		var r:=float(zone["radius"])
		var left:=int(zone["delay"])
		var kind:=str(zone.get("kind","hazard"))
		var color:=Color("#96e6fd") if kind=="ice_spire" else (Color("#d691fb") if kind=="vortex" else Color("#ff8b91"))
		if not sprite_bank.paint(self,"fx_"+kind,"tell" if left>0 else "active",int(zone.get("total_delay",0))-left if left>0 else run.ticks,pos,Vector2.ONE*r*2):
			draw_circle(pos,r,Color(color,0.09 if left>0 else 0.36))
			draw_arc(pos,r,-PI*0.5,-PI*0.5+TAU*(1.0-float(left)/maxf(1.0,float(zone.get("total_delay",left)))),36,color,3,true)
	for bullet in combat.hostile:
		var p: Vector2=bullet["pos"]
		var r:=float(bullet["radius"])
		var velocity: Vector2=bullet["vel"]
		var kind:=str(bullet.get("kind","hostile"))
		var size:=Vector2.ONE*r*2.5
		var elapsed:=600-int(bullet["life"])
		if sprite_bank.paint(self,"projectile_"+kind,"flight",elapsed,p,size,Color.WHITE,velocity.angle()-PI*0.5):
			continue
		if kind!="hostile" and sprite_bank.paint(self,"projectile_hostile","flight",elapsed,p,size,Color.WHITE,velocity.angle()-PI*0.5):
			continue
		var colors:={"frost":"#a9ecff","ice_seed":"#a9ecff","solar":"#f7cf83","arc":"#e8abff","missile":"#ff9e77","spark":"#f3d58e"}
		var tint:=Color(colors.get(kind,"#ff887f"))
		draw_line(p-velocity.normalized()*r*2.5,p,Color(tint,0.4),r,true)
		draw_circle(p,r,tint)
		draw_circle(p,r*0.48,Color("#fff3d8"))
	if combat.boss_recovery>0 and combat.boss_recovery<=Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS and not combat.fallen_boss.is_empty():
		var recovery_age:=Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS-combat.boss_recovery
		var chest_state:="open" if recovery_age>=12 else "idle"
		var chest_pos: Vector2=combat.fallen_boss["pos"]
		sprite_bank.paint(self,"boss_chest",chest_state,recovery_age,chest_pos,Vector2(86,86),Color(1,1,1,clampf(combat.boss_recovery/18.0,0.0,1.0)))
	if not combat.boss.is_empty():
		var b: Dictionary = combat.boss
		var p: Vector2 = b["pos"]
		var colors: Dictionary={"spread":"#d7a66c","arc":"#cb8aed","split":"#79c9a8","summon":"#9f8be9","ice":"#83d8f3","freeze":"#b3c8ff","mechanical":"#d69c77","labyrinth":"#edbf71"}
		var tint:=Color(colors.get(str(b["pattern"]),"#e9a6b4"))
		if int(b.get("flash",0))>0:
			tint=Color.WHITE
		elif bool(b["warning"]):
			tint=tint.lerp(Color("#ff765f"),0.65)
		var pattern:=str(b["pattern"])
		var entering:=combat.boss_entry>0
		var attack_age:=int(b.get("attack_age",0))
		var state:="idle" if int(b["phase"])==1 else "phase2"
		var elapsed:=combat.boss_ticks
		if entering:
			state="enter"
			elapsed=Combat.BOSS_ENTRY_TICKS-combat.boss_entry
		elif combat.boss_phase_shift>0:
			state="phase_transition"
			elapsed=Combat.BOSS_PHASE_TICKS-combat.boss_phase_shift
		elif attack_age>0:
			state="attack"
			elapsed=20-attack_age
		elif bool(b["warning"]):
			state="tell"
		elif int(b["flash"])>0:
			state="hit"
			elapsed=5-int(b["flash"])
		var punch:=sin(clampf(float(elapsed),0,20)/20*PI)*0.06 if state in ["attack","phase_transition"] else 0.0
		if not bool(b.get("split_active",false)):
			draw_circle(p,Combat.BOSS_SIZE*0.52,Color(tint,0.11))
			draw_arc(p,float(b["radius"])+18.0,0,TAU,48,Color(tint,0.60),2,true)
			_draw_object("boss_"+pattern,state,"boss_"+pattern,tint,p,Vector2.ONE*Combat.BOSS_SIZE*(1.0+punch),elapsed)
		if entering:
			_boss_banner(str(b["name"]),"Approaching",580.0,tint)
		else:
			var ratio:=clampf(float(b["hp"])/float(b["max_hp"]),0,1)
			# Health follows the boss silhouette, leaving the upper playfield unobstructed.
			var bar_pos:=Vector2(clampf(p.x-120.0,12.0,228.0),p.y+Combat.BOSS_SIZE*0.48)
			draw_rect(Rect2(bar_pos-Vector2(3,3),Vector2(246,15)),Color("#30243f"))
			draw_rect(Rect2(bar_pos,Vector2(240,9)),Color("#503c68"))
			draw_rect(Rect2(bar_pos,Vector2(240*maxf(ratio,feedback.boss_display_hp),9)),Color("#c595c5"))
			draw_rect(Rect2(bar_pos,Vector2(240*ratio,9)),Color("#a77bea"))
			draw_line(bar_pos+Vector2(120,0),bar_pos+Vector2(120,9),Color("#e5d3f4"),1,true)
			if state=="phase_transition":
				_center_text("SECOND PHASE",p.y+Combat.BOSS_SIZE*0.48+32,17,Color("#ffdfad"))
				draw_arc(p,142+elapsed*2,0,TAU,54,Color(tint,1.0-float(elapsed)/Combat.BOSS_PHASE_TICKS),3,true)
			elif bool(b["warning"]):
				draw_arc(p,Combat.BOSS_SIZE*0.53,-PI,0,48,Color("#ffab83"),3,true)
				if pattern=="labyrinth":
					for lane in range(6):
						if lane!=int(b["lane"]):
							draw_rect(Rect2(19+lane*80,403,42,451),Color(1.0,0.52,0.32,0.15))
				elif pattern in ["spread","split","mechanical","summon"]:
					draw_dashed_line(p+Vector2(0,76),b["target"],Color(1,0.66,0.43,0.72),2.0,10.0)
	elif combat.boss_alert>0:
		_boss_banner("BOSS APPROACHING",combat.upcoming_boss_name(),280.0,Color("#f0bd7a"))
	elif combat.boss_recovery>0:
		var elapsed:=Combat.BOSS_RECOVERY_TICKS-combat.boss_recovery
		var fallen:=combat.fallen_boss
		if elapsed<Combat.BOSS_DEATH_TICKS and not fallen.is_empty():
			var t:=float(elapsed)/Combat.BOSS_DEATH_TICKS
			var p: Vector2=fallen["pos"]
			var id:="boss_"+str(fallen["pattern"])
			var motion:=bool(profile.data.get("motion",true))
			var shake:=Vector2(sin(elapsed*2.0)*8*(1-t),-t*22) if motion else Vector2.ZERO
			var tint:=FlightFX.boss_victory_tint(str(fallen["pattern"]))
			_draw_object(id,"death",id,tint,p+shake,Vector2.ONE*Combat.BOSS_SIZE*(1.0+t*0.17),elapsed,Color(1,1,1,1-t))
			FlightFX.boss_destruction(self,p,str(fallen["pattern"]),elapsed,Combat.BOSS_DEATH_TICKS,motion)
		else:
			_boss_banner("BOSS DEFEATED",combat.last_boss_name,250.0,Color("#f8d375"))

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
	if lab!=null:
		return
	if trial_slot>=0:
		settlement_ok=profile.record_trial(trial_slot,combat.boss_damage,combat.bosses_defeated>0)
		return
	settlement_ok = profile.settle(run_id,combat.score,combat.coins,combat.energy,combat.assisted,combat.character_id,combat.pet_ids,combat.wave,combat.ticks,recorder.export_run(combat) if revive.revived==0 and bool(profile.data["record_replay"]) else {},_flight_stats())
	if settlement_ok:
		aime_metrics.record("settlement_completed")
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
	_build_continuation_panel()
	$HUD.move_child(hud_back,0)
	hud_back.visible=false
	pause_button.position=Vector2(14,12)
	pause_button.size=Vector2(48,48)
	pause_button.flat=true
	pause_button.add_theme_font_size_override("font_size",26)
	pause_button.add_theme_color_override("font_color",Color("#fff3d4"))
	pause_button.add_theme_color_override("font_outline_color",Color("#241b12"))
	pause_button.add_theme_constant_override("outline_size",4)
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
	player_button=Button.new()
	player_button.custom_minimum_size.y=48
	player_button.add_theme_constant_override("icon_max_width",32)
	player_button.pressed.connect(_open_player_profile)
	var header:=HBoxContainer.new()
	menu.add_child(header)
	player_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(player_button)
	var settings_button:=Button.new()
	settings_button.text="Settings"
	settings_button.pressed.connect(_open_settings)
	header.add_child(settings_button)
	lobby_status=Label.new()
	lobby_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lobby_status.add_theme_font_size_override("font_size",14)
	lobby_status.add_theme_color_override("font_color",VisualTheme.MUTED)
	menu.add_child(lobby_status)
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
	crew_preview=SpriteView.new()
	crew_preview.bank=sprite_bank
	crew_preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
	crew_preview.custom_minimum_size=Vector2(218,218)
	var portraits:=HBoxContainer.new()
	portraits.add_theme_constant_override("separation",0)
	preview_row.add_child(portraits)
	for i in range(2):
		var companion:=SpriteView.new()
		companion.bank=sprite_bank
		companion.custom_minimum_size=Vector2(70,95)
		companion.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		companion_portraits.append(companion)
		portraits.add_child(companion)
	portraits.add_child(crew_preview)
	portraits.move_child(crew_preview,1)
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
	var crew_button:=Button.new()
	crew_button.text="Edit crew"
	crew_button.custom_minimum_size.y=44
	VisualTheme.quiet(crew_button)
	crew_button.pressed.connect(_open_crew)
	menu.add_child(crew_button)
	lobby_nav=HBoxContainer.new()
	lobby_nav.theme=mobile_theme
	lobby_nav.position=Vector2(20,775)
	lobby_nav.size=Vector2(440,56)
	$HUD.add_child(lobby_nav)
	for item in [["Store",_open_store],["Characters",_open_characters],["Home",_show_home],["Quests",_open_quests],["Ranks",_show_records]]:
		var button:=Button.new()
		button.text=item[0]
		button.custom_minimum_size.y=50
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",14)
		VisualTheme.quiet(button)
		button.pressed.connect(item[1])
		lobby_nav.add_child(button)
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
	menu_message=Label.new()
	menu_message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	menu_message.text="Crew on expeditions return after you collect their rewards."
	crew.add_child(menu_message)
	var train:=Button.new()
	train.text="Upgrade firepower"
	train.pressed.connect(_train_character)
	crew.add_child(train)
	crew_dialog.confirmed.connect(_commit_crew)
	settings_dialog=AcceptDialog.new()
	settings_dialog.title="Settings"
	settings_dialog.theme=mobile_theme
	$HUD.add_child(settings_dialog)
	var settings_scroll:=ScrollContainer.new()
	settings_scroll.custom_minimum_size=Vector2(374,525)
	settings_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	settings_dialog.add_child(settings_scroll)
	var settings:=VBoxContainer.new()
	settings.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	settings_scroll.add_child(settings)
	_setting_heading(settings,"Audio")
	for entry in [["Master volume","master_volume"],["Music volume","music_volume"],["Sound effects volume","sfx_volume"]]:
		var label:=Label.new()
		label.text=entry[0]
		settings.add_child(label)
		var slider:=HSlider.new()
		slider.max_value=100
		slider.step=1
		slider.value=int(profile.data[entry[1]])
		slider.custom_minimum_size.y=32
		slider.value_changed.connect(_volume_changed)
		settings.add_child(slider)
		volume_sliders.append(slider)
	volume_save=Timer.new()
	volume_save.one_shot=true
	volume_save.wait_time=0.25
	volume_save.timeout.connect(_save_volumes)
	settings_dialog.add_child(volume_save)
	sfx_toggle=CheckButton.new()
	sfx_toggle.text="Sound effects"
	sfx_toggle.button_pressed=bool(profile.data["sfx"])
	settings.add_child(sfx_toggle)
	music_toggle=CheckButton.new()
	music_toggle.text="Music"
	music_toggle.button_pressed=bool(profile.data["music"])
	settings.add_child(music_toggle)
	_setting_heading(settings,"Privacy & accessibility")
	record_toggle=CheckButton.new()
	record_toggle.text="Save last practice replay"
	record_toggle.button_pressed=bool(profile.data["record_replay"])
	settings.add_child(record_toggle)
	record_toggle.toggled.connect(_replay_consent)
	var motion:=CheckButton.new()
	motion.text="Reduce motion"
	motion.button_pressed=not bool(profile.data["motion"])
	motion.toggled.connect(func(enabled: bool) -> void:
		if not profile.set_preference("motion",not enabled):
			motion.set_pressed_no_signal(not bool(profile.data["motion"]))
	)
	settings.add_child(motion)
	var visuals:=CheckButton.new()
	visuals.text="Extra combat effects"
	visuals.button_pressed=bool(profile.data["visual_effects"])
	visuals.toggled.connect(func(enabled: bool) -> void:
		if profile.set_preference("visual_effects",enabled):
			combat.capture_visuals=enabled
			if not enabled:
				effects.reset()
		else:
			visuals.set_pressed_no_signal(bool(profile.data["visual_effects"]))
	)
	settings.add_child(visuals)
	_setting_heading(settings,"Account & help")
	var account_settings:=Button.new()
	account_settings.text="Manage online account"
	account_settings.pressed.connect(func() -> void:
		settings_dialog.hide()
		_open_online()
	)
	settings.add_child(account_settings)
	var guide:=Button.new()
	guide.text="Replay flight training"
	guide.pressed.connect(_show_training)
	settings.add_child(guide)
	var app_version:=Label.new()
	app_version.text="Version "+str(ProjectSettings.get_setting("application/config/version"))
	app_version.add_theme_color_override("font_color",VisualTheme.MUTED)
	settings.add_child(app_version)
	sfx_toggle.toggled.connect(_audio_change)
	music_toggle.toggled.connect(_audio_change)
	online_panel=OnlinePanel.new()
	online_panel.theme=mobile_theme
	$HUD.add_child(online_panel)
	online_panel.setup(profile)
	online_panel.account_authenticated.connect(_finish_entry)
	online_panel.session_changed.connect(_refresh_lobby_status)
	online_panel.client.completed.connect(func(_action: String,_status: int,_body: Dictionary) -> void: _refresh_lobby_status())
	online_panel.challenge_ready.connect(_start_online)
	online_panel.policy_envelope.connect(_receive_policy)
	if policy_store.configured():
		online_panel.enable_policy_refresh()
	status_dialog=AcceptDialog.new()
	status_dialog.title="Flight records"
	status_dialog.theme=mobile_theme
	$HUD.add_child(status_dialog)
	shop_dialog=AcceptDialog.new()
	shop_dialog.title="Collection"
	shop_dialog.theme=mobile_theme
	$HUD.add_child(shop_dialog)
	var collection:=VBoxContainer.new()
	shop_dialog.add_child(collection)
	collection_tabs=OptionButton.new()
	collection_tabs.add_item("Characters")
	collection_tabs.add_item("Companions")
	collection_tabs.add_item("Inventory")
	collection_tabs.item_selected.connect(_switch_collection)
	collection.add_child(collection_tabs)
	collection_scroll=ScrollContainer.new()
	collection_scroll.custom_minimum_size=Vector2(408,500)
	collection_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	collection.add_child(collection_scroll)
	shop_items=VBoxContainer.new()
	shop_items.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	collection_scroll.add_child(shop_items)
	purchase_dialog=ConfirmationDialog.new()
	purchase_dialog.title="Confirm purchase"
	purchase_dialog.theme=mobile_theme
	purchase_dialog.confirmed.connect(_purchase_confirmed)
	shop_dialog.add_child(purchase_dialog)
	fruit_purchase=ConfirmationDialog.new()
	fruit_purchase.title="Open a Mystic Fruit?"
	fruit_purchase.dialog_text="Spend 30 earned coins to find a companion."
	fruit_purchase.confirmed.connect(_hatch_companion)
	shop_dialog.add_child(fruit_purchase)
	quest_dialog=AcceptDialog.new()
	quest_dialog.title="Quests"
	quest_dialog.theme=mobile_theme
	$HUD.add_child(quest_dialog)
	var quest_scroll:=ScrollContainer.new()
	quest_scroll.custom_minimum_size=Vector2(400,526)
	quest_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	quest_dialog.add_child(quest_scroll)
	quest_items=VBoxContainer.new()
	quest_items.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	quest_scroll.add_child(quest_items)
	trial_dialog=AcceptDialog.new()
	trial_dialog.title="Boss trials"
	trial_dialog.theme=mobile_theme
	$HUD.add_child(trial_dialog)
	var trial_scroll:=ScrollContainer.new()
	trial_scroll.custom_minimum_size=Vector2(392,465)
	trial_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	trial_dialog.add_child(trial_scroll)
	trial_items=VBoxContainer.new()
	trial_items.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	trial_scroll.add_child(trial_items)
	reveal_dialog=AcceptDialog.new()
	reveal_dialog.theme=mobile_theme
	$HUD.add_child(reveal_dialog)
	var reveal:=VBoxContainer.new()
	reveal_dialog.add_child(reveal)
	reveal_art=SpriteView.new()
	reveal_art.bank=sprite_bank
	reveal_art.custom_minimum_size=Vector2(316,220)
	reveal.add_child(reveal_art)
	reveal_label=Label.new()
	reveal_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	reveal.add_child(reveal_label)
	training_dialog=ConfirmationDialog.new()
	training_dialog.title="Flight training"
	training_dialog.theme=mobile_theme
	training_dialog.ok_button_text="Start training"
	training_dialog.cancel_button_text="Back"
	training_dialog.confirmed.connect(_show_training)
	training_dialog.add_button("Skip",true,"skip")
	training_dialog.custom_action.connect(_skip_tutorial_offer)
	$HUD.add_child(training_dialog)
	tutorial_tip=Label.new()
	tutorial_tip.theme=mobile_theme
	tutorial_tip.position=Vector2(22,103)
	tutorial_tip.size=Vector2(436,52)
	tutorial_tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tutorial_tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tutorial_tip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tutorial_tip.add_theme_constant_override("outline_size",6)
	$HUD.add_child(tutorial_tip)
	tutorial_skip=Button.new()
	tutorial_skip.theme=mobile_theme
	tutorial_skip.text="Exit training"
	tutorial_skip.position=Vector2(23,787)
	tutorial_skip.size=Vector2(136,45)
	tutorial_skip.pressed.connect(_leave_flight)
	$HUD.add_child(tutorial_skip)
	_build_entry_and_profile()
	leave_dialog=ConfirmationDialog.new()
	leave_dialog.title="Leave this flight?"
	leave_dialog.theme=mobile_theme
	leave_dialog.confirmed.connect(_leave_flight)
	$HUD.add_child(leave_dialog)
	leave_flight=Button.new()
	leave_flight.theme=mobile_theme
	leave_flight.text="Leave flight"
	leave_flight.position=Vector2(24,768)
	leave_flight.size=Vector2(432,48)
	leave_flight.pressed.connect(_ask_leave)
	$HUD.add_child(leave_flight)
	boost_label=Label.new()
	boost_label.position=Vector2(20,72)
	boost_label.size=Vector2(440,28)
	boost_label.add_theme_font_size_override("font_size",12)
	boost_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(boost_label)
	flight_hud=FlightHUD.new()
	flight_hud.position=Vector2(12,9)
	flight_hud.size=Vector2(456,89)
	flight_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	flight_hud.visible=false
	$HUD.add_child(flight_hud)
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

func _build_entry_and_profile() -> void:
	welcome_dialog=AcceptDialog.new()
	welcome_dialog.title="Welcome to Above All"
	welcome_dialog.theme=mobile_theme
	welcome_dialog.dialog_text="Play offline as a guest, or sign in for online ranks and raids. Guest progress stays on this device."
	welcome_dialog.ok_button_text="Continue as Guest"
	welcome_dialog.add_button("Sign in / Create account",true,"account")
	welcome_dialog.confirmed.connect(_finish_entry)
	welcome_dialog.custom_action.connect(_welcome_action)
	$HUD.add_child(welcome_dialog)
	player_dialog=AcceptDialog.new()
	player_dialog.title="Player profile"
	player_dialog.theme=mobile_theme
	player_dialog.ok_button_text="Save name"
	$HUD.add_child(player_dialog)
	var content:=VBoxContainer.new()
	content.custom_minimum_size=Vector2(370,410)
	player_dialog.add_child(content)
	avatar_preview=TextureRect.new()
	avatar_preview.custom_minimum_size=Vector2(100,100)
	avatar_preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	avatar_preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(avatar_preview)
	var emblems:=HBoxContainer.new()
	content.add_child(emblems)
	for id in ["fairy","mech","crossbreed","steampunk"]:
		var emblem:=Button.new()
		emblem.custom_minimum_size=Vector2(57,49)
		emblem.icon=_emblem_texture(id)
		emblem.add_theme_constant_override("icon_max_width",38)
		emblem.tooltip_text=str(Catalog.character(id)["name"])
		emblem.pressed.connect(_set_emblem.bind(id))
		emblems.add_child(emblem)
	player_name=LineEdit.new()
	player_name.placeholder_text="Display name"
	player_name.max_length=24
	content.add_child(player_name)
	var photo:=Button.new()
	photo.text="Choose profile picture"
	photo.pressed.connect(_choose_avatar)
	content.add_child(photo)
	var remove:=Button.new()
	remove.text="Remove profile picture"
	remove.pressed.connect(_remove_avatar)
	content.add_child(remove)
	var account:=Button.new()
	account.text="Manage online account"
	account.pressed.connect(_profile_account)
	content.add_child(account)
	profile_status=Label.new()
	profile_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	content.add_child(profile_status)
	player_dialog.confirmed.connect(_save_player_name)
	avatar_picker=FileDialog.new()
	avatar_picker.title="Choose PNG or JPEG"
	avatar_picker.access=FileDialog.ACCESS_FILESYSTEM
	avatar_picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	avatar_picker.filters=PackedStringArray(["*.png ; PNG images","*.jpg,*.jpeg ; JPEG images"])
	avatar_picker.use_native_dialog=true
	avatar_picker.file_selected.connect(_load_avatar)
	player_dialog.add_child(avatar_picker)
	_refresh_identity()

func _welcome_action(action: StringName) -> void:
	if action=="account":
		welcome_dialog.hide()
		_open_online()

func _finish_entry() -> void:
	if not bool(profile.data["entry_seen"]) and not profile.set_preference("entry_seen",true):
		hud_notice="Could not save welcome preference. Local journal preserved."
	_sync_hud()

func _open_player_profile() -> void:
	player_name.text=str(profile.data["local_name"])
	profile_status.text="%d flights  ·  Best %d  ·  %d boss clears
%d milestones claimed  ·  %s
Profile saved on this device" % [
		int(profile.data["runs"]),int(profile.data["best"]),int(profile.data["totals"].get("bosses",0)),profile.data["milestones"].size(),
		"Guest" if online_panel.client.username.is_empty() else "Account "+online_panel.client.username
	]
	player_dialog.popup_centered(Vector2i(420,535))

func _profile_account() -> void:
	player_dialog.hide()
	_open_online()

func _save_player_name() -> void:
	if profile.set_local_name(player_name.text):
		_refresh_identity()
	else:
		_notice("Name could not be saved. Use 1–24 characters.")

func _refresh_identity() -> void:
	player_button.text=str(profile.data["local_name"])+"  ·  Profile"
	var texture: Texture2D=null
	var stored:=str(profile.data["local_avatar"])
	if not stored.is_empty() and stored.length()<=180000:
		var image:=Image.new()
		if image.load_png_from_buffer(Marshalls.base64_to_raw(stored))==OK and image.get_size()==Vector2i(128,128):
			texture=ImageTexture.create_from_image(image)
	if texture==null:
		texture=_emblem_texture(str(profile.data["local_emblem"]))
	player_button.icon=texture
	avatar_preview.texture=texture

func _emblem_texture(id: String) -> Texture2D:
	var guardian:=Catalog.character(id)
	return sprite_bank.object_texture("guardian_"+str(guardian["id"]),"idle",Color(guardian["color"]),0,str(guardian["id"]))

func _set_emblem(id: String) -> void:
	if profile.set_local_emblem(id) and profile.set_local_avatar(""):
		_refresh_identity()
		profile_status.text="Default profile picture saved."
	else:
		profile_status.text="Could not save the profile picture."

func _choose_avatar() -> void:
	avatar_picker.popup_centered(Vector2i(410,600))

func _load_avatar(path: String) -> void:
	var source:=FileAccess.open(path,FileAccess.READ)
	if source==null or source.get_length()>8*1024*1024:
		profile_status.text="Choose a readable PNG or JPEG smaller than 8 MB."
		return
	var bytes:=source.get_buffer(source.get_length())
	source.close()
	var image:=Image.new()
	var err:=image.load_png_from_buffer(bytes) if path.get_extension().to_lower()=="png" else image.load_jpg_from_buffer(bytes)
	if err!=OK or image.is_empty() or image.get_width()>4096 or image.get_height()>4096:
		profile_status.text="Unsupported image or dimensions larger than 4096 pixels."
		return
	var side:=mini(image.get_width(),image.get_height())
	var square:=image.get_region(Rect2i(floori((image.get_width()-side)*0.5),floori((image.get_height()-side)*0.5),side,side))
	square.resize(128,128,Image.INTERPOLATE_LANCZOS)
	if profile.set_local_avatar(Marshalls.raw_to_base64(square.save_png_to_buffer())):
		_refresh_identity()
		profile_status.text="Profile picture saved on this device."
	else:
		profile_status.text="Picture could not be saved."

func _remove_avatar() -> void:
	if profile.set_local_avatar(""):
		_refresh_identity()
		profile_status.text="Profile picture removed."
	else:
		profile_status.text="Picture could not be removed."

func _ask_leave() -> void:
	leave_dialog.dialog_text="An unfinished online attempt can be abandoned from Online." if online_run else "Return to the hangar without this flight’s earnings?"
	leave_dialog.popup_centered(Vector2i(396,189))

func _leave_flight() -> void:
	if tutorial==null and not profile.discard_continuation(run_id):
		_notice("Could not close the flight journal. Retry leaving.")
		return
	revive.finish("declined")
	tutorial=null
	run.reset()
	online_run=false
	trial_slot=-1
	combat.reset(DEFAULT_SEED)
	flight_scroll=0
	_clear_input()
	audio.set_scene("home")
	_sync_hud()
	queue_redraw()

func _open_crew() -> void:
	crew_dialog.popup_centered(Vector2i(426,570))

func _commit_crew() -> void:
	if not _save_loadout():
		menu_message.text="Choose an available character and different companions, or leave a slot empty."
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
	settings_dialog.popup_centered(Vector2i(426,630))

func _setting_heading(parent: VBoxContainer,caption: String) -> void:
	var label:=Label.new()
	label.text=caption
	label.add_theme_color_override("font_color",VisualTheme.GOLD)
	parent.add_child(label)

func _volume_changed(_value: float) -> void:
	audio.volumes(int(volume_sliders[0].value),int(volume_sliders[1].value),int(volume_sliders[2].value))
	volume_save.start()

func _save_volumes() -> void:
	if not profile.set_volumes(int(volume_sliders[0].value),int(volume_sliders[1].value),int(volume_sliders[2].value)):
		for i in range(3):
			volume_sliders[i].set_value_no_signal(int(profile.data[["master_volume","music_volume","sfx_volume"][i]]))
		audio.volumes(int(volume_sliders[0].value),int(volume_sliders[1].value),int(volume_sliders[2].value))
		_notice("Audio volume could not be saved.")

func _show_home() -> void:
	if run.phase==RunState.Phase.DEFEATED:
		_leave_flight()
	home_scroll.scroll_vertical=0

func _refresh_lobby_status() -> void:
	if lab!=null:
		lobby_status.text="Flight Lab · Press F10"
		return
	var mode:="Guest · Offline play" if online_panel.client.username.is_empty() else "Signed in as "+online_panel.client.username
	var ready:=0
	for spec in Profile.MILESTONES:
		if not profile.data["milestones"].has(spec["id"]) and profile.milestone_value(spec["metric"])>=int(spec["goal"]):
			ready+=1
	if not profile.data["quest"].is_empty() and float(profile.data["quest"].get("due",INF))<=int(Time.get_unix_time_from_system()):
		ready+=1
	lobby_status.text=mode if ready==0 else "%s  ·  %d rewards ready" % [mode,ready]

func _preview_changed(_index: int) -> void:
	if not is_instance_valid(crew_preview):
		return
	var item:=Catalog.character(_selected_id(character_picker))
	crew_preview.show_clip("guardian_"+str(item["id"]),"idle",str(item["id"]),Color(item["color"]))
	crew_name.text=str(item["name"])
	var companions: PackedStringArray=[]
	for i in range(pet_pickers.size()):
		var uid:=_selected_id(pet_pickers[i])
		var unit: Dictionary=profile.data["crew_instances"].get(uid,{})
		var id:=str(unit.get("family",""))
		var pet:=Catalog.pet(id)
		var portrait:=companion_portraits[i]
		if pet.is_empty():
			portrait.show_clip("","","",Color.TRANSPARENT)
		else:
			companions.append(str(pet["name"]))
			portrait.show_clip("companion_"+id,"idle","pet",_rarity_tint(str(pet["rarity"])))
	crew_details.text=str(item["role"])+("  ·  "+" & ".join(companions) if not companions.is_empty() else "")
	mode_label.text="Assist flight" if assist_picker.button_pressed else "Free flight"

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
		var previous := _selected_id(picker) if picker.item_count > 0 else str(profile.data["equipped_instances"][i])
		picker.clear()
		picker.add_item("Slot %d • Empty" % (i+1))
		picker.set_item_metadata(0,"")
		picker.select(0)
		for uid in profile.data["crew_instances"]:
			var unit: Dictionary=profile.data["crew_instances"][uid]
			if profile._instance_dispatched(str(uid)):
				continue
			var pet:=Catalog.pet(str(unit["family"]))
			if pet.is_empty():
				continue
			picker.add_item("%s • Lv %d • %s • #%s" % [pet["name"],profile.companion_level(unit),Profile.TRAITS[int(unit["trait"])],str(uid).trim_prefix("crew_")])
			var index:=picker.item_count-1
			picker.set_item_metadata(index,uid)
			if previous==str(uid):
				picker.select(index)
	_preview_changed(0)

func _save_loadout() -> bool:
	var pets: Array = [_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])]
	return profile.select_loadout(_selected_id(character_picker),pets,assist_picker.button_pressed)

func _refresh_wallet() -> void:
	if not is_instance_valid(wallet_label):
		return
	_refresh_lobby_status()
	wallet_label.text = "%d coins   ·   %d fruit   ·   %d energy   ·   Best %d" % [int(profile.data["coins"]),int(profile.data["eggs"]),int(profile.data["energy"]),int(profile.data["best"])]

func _train_character() -> void:
	var id:=_selected_id(character_picker)
	var level:=int(profile.data["upgrades"].get(id,0))
	var cost:=profile.damage_upgrade_cost(id)
	if profile.upgrade_damage(id):
		menu_message.text="Firepower upgrade %d/49 saved." % (level+1)
	elif cost>0:
		menu_message.text="Next tier requires %d character XP and %d coins." % [(level+1)*100,cost]
	else:
		menu_message.text="Firepower is fully upgraded."
	_refresh_wallet()

func _offer_tutorial() -> void:
	training_dialog.dialog_text="Practice steering, pickups, Meteor Rush and a boss encounter. Training does not award coins or records."
	training_dialog.popup_centered(Vector2i(418,246))

func _skip_tutorial_offer(action: StringName) -> void:
	if action=="skip":
		if profile.set_preference("seen_training",true):
			training_dialog.hide()
			_start_free_flight()
		else:
			training_dialog.dialog_text="Could not save your choice. Try again."

func _start_free_flight() -> void:
	start_run(next_seed)
	next_seed+=1

func _show_training() -> void:
	settings_dialog.hide()
	start_run(DEFAULT_SEED,-1,true)

func _finish_tutorial(completed: bool) -> void:
	_leave_flight()
	if completed and profile.set_preference("seen_training",true):
		_notice("Training complete. Open Characters to choose a Guardian or upgrade firepower. Equip companions from Crew.")
	elif completed:
		_notice("Training complete. The journal could not save completion.")
	else:
		_notice("Training ended. Select Play to try again, or replay training from Settings.")

func _process(_delta: float) -> void:
	if perf_enabled and Time.get_ticks_msec()-perf_since>=5000:
		_report_perf()
	if run.phase==RunState.Phase.DEFEAT_PENDING:
		_poll_continuation()
	if is_instance_valid(quest_dialog) and quest_dialog.visible and is_instance_valid(quest_timer) and is_instance_valid(quest_claim):
		var now:=int(Time.get_unix_time_from_system())
		if now!=quest_refresh_at:
			quest_refresh_at=now
			_update_quest_timer(now)

func _report_perf() -> void:
	print("PERF fps=%d physics_ms_avg=%.2f physics_ms_max=%.2f draw_cpu_ms_avg=%.2f draw_cpu_ms_max=%.2f physics_steps=%d draws=%d phase=%d ticks=%d enemies=%d shots=%d hostile=%d drops=%d textures=%d" % [
		Engine.get_frames_per_second(),float(perf_step_sum)/maxi(1,perf_steps)/1000.0,float(perf_step_max)/1000.0,
		float(perf_draw_sum)/maxi(1,perf_draws)/1000.0,float(perf_draw_max)/1000.0,perf_steps,perf_draws,
		run.phase,combat.ticks,combat.enemies.size(),combat.shots.size(),combat.hostile.size(),combat.drops.size(),sprite_bank.cache.size()])
	perf_since=Time.get_ticks_msec()
	perf_step_sum=0
	perf_draw_sum=0
	perf_step_max=0
	perf_draw_max=0
	perf_steps=0
	perf_draws=0

func _update_quest_timer(now: int) -> void:
	var remaining:=maxi(0,int(profile.data["quest"].get("due",now))-now)
	quest_timer.text="Returns in %d:%02d" % [remaining/60,remaining%60] if remaining>0 else "Ready to claim"
	quest_claim.disabled=remaining>0

func _open_quests() -> void:
	quest_timer=null
	quest_claim=null
	for child in quest_items.get_children():
		quest_items.remove_child(child)
		child.queue_free()
	var active_quest: Dictionary=profile.data["quest"]
	var title:=Label.new()
	title.text="Expedition"
	quest_items.add_child(title)
	if active_quest.is_empty():
		var member:=str(Catalog.character(_selected_id(character_picker))["name"])
		var summary:=Label.new()
		summary.text="Dispatch "+member+" and the selected companions."
		summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		quest_items.add_child(summary)
		for route in Profile.EXPEDITIONS:
			var spec: Dictionary=Profile.EXPEDITIONS[route]
			var button:=Button.new()
			var reward:="%d coins" % int(spec["coins"])
			if int(spec["eggs"])>0:
				reward+="  ·  %d fruit" % int(spec["eggs"])
			if int(spec["energy"])>0:
				reward+="  ·  %d energy" % int(spec["energy"])
			button.text="%s  ·  %d min\n%s" % [spec["name"],int(spec["duration"])/60,reward]
			button.custom_minimum_size.y=54
			button.pressed.connect(_take_quest.bind(str(route)))
			quest_items.add_child(button)
	else:
		var spec: Dictionary=Profile.EXPEDITIONS.get(str(active_quest.get("route","patrol")),Profile.EXPEDITIONS["patrol"])
		title.text="%s  ·  %s" % [spec["name"],Catalog.character(str(active_quest["character"]))["name"]]
		quest_timer=Label.new()
		quest_items.add_child(quest_timer)
		quest_claim=Button.new()
		quest_claim.text="Collect expedition rewards"
		quest_claim.pressed.connect(_take_quest.bind(""))
		quest_items.add_child(quest_claim)
		_update_quest_timer(int(Time.get_unix_time_from_system()))
	var milestones:=Label.new()
	milestones.text="Milestones"
	quest_items.add_child(milestones)
	for goal in Profile.MILESTONES:
		var button:=Button.new()
		var amount:=profile.milestone_value(str(goal["metric"]))
		var claimed: bool=profile.data["milestones"].has(goal["id"])
		var status:="Claimed" if claimed else ("%d / %d" % [mini(amount,int(goal["goal"])),int(goal["goal"])])
		button.text="%s  ·  %s" % [goal["title"],status]
		button.custom_minimum_size.y=43
		button.disabled=claimed or amount<int(goal["goal"])
		button.pressed.connect(_claim_milestone.bind(str(goal["id"])))
		quest_items.add_child(button)
	var trials:=Button.new()
	trials.text="Boss trials"
	trials.custom_minimum_size.y=44
	trials.pressed.connect(_open_trials)
	quest_items.add_child(trials)
	if not quest_dialog.visible:
		quest_dialog.popup_centered(Vector2i(432,622))

func _open_trials() -> void:
	for child in trial_items.get_children():
		trial_items.remove_child(child)
		child.queue_free()
	for slot in range(Catalog.BOSSES.size()):
		var boss: Dictionary=Catalog.BOSSES[slot]
		var record: Dictionary=profile.data["trials"].get(boss["pattern"],{})
		var button:=Button.new()
		var detail:="Cleared" if bool(record.get("cleared",false)) else ("Best damage %d" % int(record["damage"]) if record.has("damage") else "Unplayed")
		button.text="%s  ·  %s\n%s weakness" % [boss["name"],detail,str(boss["weakness"]).capitalize()]
		button.icon=sprite_bank.object_texture("boss_"+str(boss["pattern"]),"idle",Color("#dbb483"),0,"boss_"+str(boss["pattern"]))
		button.add_theme_constant_override("icon_max_width",43)
		button.custom_minimum_size.y=60
		button.pressed.connect(_start_trial.bind(slot))
		trial_items.add_child(button)
	trial_dialog.popup_centered(Vector2i(424,560))

func _start_trial(slot: int) -> void:
	if not _save_loadout():
		trial_dialog.hide()
		quest_dialog.hide()
		menu_message.text="Choose an available crew."
		_open_crew()
		return
	trial_dialog.hide()
	quest_dialog.hide()
	start_run(next_seed,slot)
	next_seed+=1

func _take_quest(route: String) -> void:
	var now:=int(Time.get_unix_time_from_system())
	if profile.quest_action(now,_selected_id(character_picker),[_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])],route):
		_rebuild_pickers()
		_refresh_wallet()
		_open_quests()
	else:
		_notice("Check the selected crew and journal before dispatching.")

func _claim_milestone(id: String) -> void:
	if profile.claim_milestone(id):
		audio.cue("victory")
		_refresh_wallet()
		_open_quests()

func _notice(message: String) -> void:
	status_dialog.title="Flight journal"
	status_dialog.dialog_text=message
	status_dialog.popup_centered(Vector2i(390,180))

func _draw_object(id: String,state: String,fallback: String,tint: Color,p: Vector2,dimensions: Vector2,elapsed: int=0,modulate: Color=Color.WHITE,rotation: float=0.0) -> void:
	if sprite_bank.paint(self,id,state,elapsed,p,dimensions,modulate,rotation):
		return
	var texture_value:=sprite_bank.texture(fallback,tint,elapsed/7)
	if texture_value!=null:
		draw_set_transform(p,rotation)
		draw_texture_rect(texture_value,Rect2(-dimensions*0.5,dimensions),false,modulate)
		draw_set_transform(Vector2.ZERO)

func _audio_change(_enabled: bool) -> void:
	if profile.set_audio(sfx_toggle.button_pressed,music_toggle.button_pressed):
		audio.settings(sfx_toggle.button_pressed,music_toggle.button_pressed)
	else:
		sfx_toggle.set_pressed_no_signal(bool(profile.data["sfx"]))
		music_toggle.set_pressed_no_signal(bool(profile.data["music"]))
		_notice("Audio settings could not be saved.")

func _open_characters() -> void:
	collection_tabs.select(0)
	_switch_collection(0)

func _open_store() -> void:
	_switch_collection(3)

func _switch_collection(index: int) -> void:
	collection_mode=index
	collection_scroll.scroll_vertical=0
	_open_collection()

func _open_collection() -> void:
	shop_dialog.title="Store" if collection_mode==3 else "Characters & companions"
	collection_tabs.visible=collection_mode!=3
	for child in shop_items.get_children():
		shop_items.remove_child(child)
		child.queue_free()
	match collection_mode:
		0,3:
			if collection_mode==3:
				var balance:=Label.new()
				balance.text="Earned coins: %d" % int(profile.data["coins"])
				shop_items.add_child(balance)
				var incubator:=Button.new()
				incubator.text="Mystic Fruits & inventory"
				incubator.pressed.connect(func() -> void:
					collection_tabs.select(2)
					_switch_collection(2)
				)
				shop_items.add_child(incubator)
			for item in Catalog.CHARACTERS:
				var b:=Button.new()
				var id:=str(item["id"])
				var owned: bool=profile.data["owned"].has(id)
				if collection_mode==3 and owned:
					b.free()
					continue
				var detail:="Firepower Lv %d" % (1+profile.practice_damage(id)) if owned else "%d best score + %d coins" % [Catalog.score_gate(item),int(item["price"])]
				b.text="%s  ·  %s\n%s" % [item["name"],item["role"],detail]
				b.icon=sprite_bank.object_texture("guardian_"+id,"idle",Color(item["color"]),0,id)
				b.add_theme_constant_override("icon_max_width",54)
				b.custom_minimum_size.y=62
				b.alignment=HORIZONTAL_ALIGNMENT_LEFT
				b.disabled=not owned and (not profile.guardian_gate_met(item) or int(profile.data["coins"])<int(item["price"]))
				b.pressed.connect(_pick_character.bind(id) if owned else _confirm_character_purchase.bind(id))
				shop_items.add_child(b)
		1:
			for pet in Catalog.PETS:
				var id:=str(pet["id"])
				var counts: Array=profile.data["stacks"].get(id,[0,0,0])
				var owned:=int(profile.data["pets"].get(id,0))>0
				var record:=HBoxContainer.new()
				shop_items.add_child(record)
				var portrait:=TextureRect.new()
				portrait.custom_minimum_size=Vector2(48,48)
				portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				var tint:=_rarity_tint(str(pet["rarity"]))
				portrait.texture=sprite_bank.object_texture("companion_"+id,"idle",tint if owned else Color("#536278"),0,"pet")
				record.add_child(portrait)
				var label:=Label.new()
				label.text="%s  ·  %s\n%s" % [pet["name"],pet["rarity"],"%s  ·  Best %d XP\nStages %d / %d / %d" % [str(pet["role"]).capitalize(),int(profile.data["pet_xp"].get(id,0)),counts[0],counts[1],counts[2]] if owned else "Undiscovered"]
				label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				record.add_child(label)
				if owned:
					var evolve:=Button.new()
					evolve.text="Evolve"
					evolve.disabled=profile.evolution_pair(id).size()!=2
					evolve.pressed.connect(_evolve_companion.bind(id))
					record.add_child(evolve)
		2:
			var balances:=Label.new()
			var fruit_count:=int(profile.data["eggs"])
			balances.text="%d coins  ·  %d energy  ·  %d Mystic Fruit" % [int(profile.data["coins"]),int(profile.data["energy"]),fruit_count]
			balances.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			shop_items.add_child(balances)
			var rarities:=HBoxContainer.new()
			shop_items.add_child(rarities)
			for rarity in ["common","rare","epic","legendary"]:
				var sample:=VBoxContainer.new()
				sample.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				rarities.add_child(sample)
				var fruit:=TextureRect.new()
				fruit.texture=sprite_bank.approved_drop("fruit_"+rarity)
				fruit.custom_minimum_size=Vector2(72,80)
				fruit.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				fruit.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				sample.add_child(fruit)
				var label:=Label.new()
				label.text=rarity.capitalize()
				label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
				label.add_theme_font_size_override("font_size",13)
				sample.add_child(label)
			var hatch:=Button.new()
			hatch.text="Open Mystic Fruit" if fruit_count>0 else "Open for 30 earned coins"
			hatch.custom_minimum_size.y=54
			hatch.disabled=fruit_count==0 and int(profile.data["coins"])<30
			hatch.pressed.connect(_request_fruit)
			shop_items.add_child(hatch)
			var details:=Label.new()
			details.text="Earn fruit from flights, expeditions and milestones. Opening one reveals a companion.

Companion odds: 40% Common, 45% Rare, 15% Epic."
			details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			shop_items.add_child(details)
	if not shop_dialog.visible:
		shop_dialog.popup_centered(Vector2i(440,640))

func _pick_character(id: String) -> void:
	for i in range(character_picker.item_count):
		if character_picker.get_item_metadata(i)==id:
			character_picker.select(i)
			shop_dialog.hide()
			_preview_changed(i)
			_open_crew()
			return
	_notice("This character is away on an expedition.")

func _rarity_tint(rarity: String) -> Color:
	return Color("#b2c8fa") if rarity=="Rare" else (Color("#e7b2f4") if rarity=="Epic" else Color("#d7dfd0"))

func _request_fruit() -> void:
	if int(profile.data["eggs"])>0:
		_hatch_companion()
	else:
		fruit_purchase.popup_centered(Vector2i(384,167))

func _hatch_companion() -> void:
	if profile.hatch():
		_show_reveal(profile.last_hatch,"hatch",1)
	else:
		_notice("Could not open the Mystic Fruit.")

func _evolve_companion(id: String) -> void:
	if profile.evolve(id):
		_show_reveal(id,"evolve",profile.last_evolved_stage)
	else:
		_notice("Needs two matching stages and enough companion XP.")

func _show_reveal(id: String,state: String,stage: int) -> void:
	var pet:=Catalog.pet(id)
	_rebuild_pickers()
	_refresh_wallet()
	_open_collection()
	reveal_dialog.title="Companion found" if state=="hatch" else "Evolved"
	reveal_label.text="%s  ·  %s  ·  Stage %d" % [pet["name"],pet["rarity"],stage]
	var sprite_id:="companion_"+id
	if stage>1 and sprite_bank.optional_texture(sprite_id+"_s"+str(stage),state,0)!=null:
		sprite_id+="_s"+str(stage)
	reveal_art.show_clip(sprite_id,state,"pet",_rarity_tint(str(pet["rarity"])))
	reveal_dialog.popup_centered(Vector2i(388,350))
	audio.cue(state)

func _confirm_character_purchase(id: String) -> void:
	var item:=Catalog.character(id)
	purchase_id=id
	purchase_dialog.dialog_text="Unlock %s for %d earned coins?" % [item["name"],int(item["price"])]
	purchase_dialog.popup_centered(Vector2i(360,170))

func _purchase_confirmed() -> void:
	var id:=purchase_id
	purchase_id=""
	if not id.is_empty():
		_buy_character(id)

func _buy_character(id: String) -> void:
	if profile.unlock_premium(id):
		menu_message.text = "Character unlocked."
	else:
		menu_message.text = "Purchase unavailable."
		_notice("Purchase unavailable. Check your score requirement and coin balance.")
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
	status_dialog.title="Flight records"
	var pending:=0
	for receipt in profile.pending_events():
		if str(receipt.get("status","pending"))=="pending":
			pending+=1
	var detail := "Free flight best  %d\nAssist best  %d\nRuns  %d  ·  Pending uploads  %d" % [int(profile.data["best"]),int(profile.data["assist_best"]),int(profile.data["runs"]),pending]
	for assisted in [false,true]:
		var shown:=0
		for record in profile.data["records"]:
			if bool(record["assist"])!=assisted or bool(record.get("revived",false)) or str(record.get("ruleset","legacy"))!=Replay.RULESET or shown>=3:
				continue
			if shown==0:
				detail+="\n\n"+"Assist records" if assisted else "\n\nFree flight records"
			shown+=1
			detail+="\n%d.  %d pts  ·  Wave %d  ·  %s" % [shown,record["score"],record["wave"],Catalog.character(str(record["character"]))["name"]]
	detail+="\n\nContinued flight best: %d · Continued Assist: %d" % [int(profile.data["revived_best"]),int(profile.data["revived_assist_best"])]
	if int(profile.data["prior_collection_best"])>0 or int(profile.data["prior_collection_assist_best"])>0:
		detail+="\nPrior collection best: %d · Assist: %d" % [int(profile.data["prior_collection_best"]),int(profile.data["prior_collection_assist_best"])]
	detail+="\n\nLegacy best: %d · Legacy Assist: %d (prior scoring)" % [int(profile.data["legacy_best"]),int(profile.data["legacy_assist_best"])]
	detail += "\n\nLocal replay capture: "+("ON" if bool(profile.data["record_replay"]) else "OFF")
	detail += "\nPractice summaries upload only by explicit Online action. Turning capture off deletes the last saved practice replay. Online Challenge requires replay submission."
	if not profile.data["last_replay"].is_empty():
		var ruleset:=str(profile.data["last_replay"].get("config",{}).get("ruleset",""))
		detail+="\nSaved replay  "+ruleset
	status_dialog.dialog_text=detail
	status_dialog.popup_centered(Vector2i(424,450))

func _open_online() -> void:
	if lab!=null:
		_notice("Online play is unavailable in Flight Lab.")
		return
	online_panel.resume_if_remembered()
	online_panel.popup_centered(Vector2i(438,740))

func _start_online(spec: Dictionary) -> void:
	if lab!=null:
		return
	if recovery_blocked or not settlement_ok or not profile.data["pending_continuation"].is_empty() or run.phase in [RunState.Phase.RUNNING,RunState.Phase.PAUSED,RunState.Phase.DEFEAT_PENDING]:
		return
	if spec.get("ruleset","")!=Replay.RULESET or str(spec.get("character",""))!="fairy" or spec.get("pets",[])!=["spark","wisp"] or int(spec.get("damage",-1))!=0 or bool(spec.get("assist",true)):
		menu_message.text="Unsupported online ruleset."
		return
	var seed_value:=int(spec.get("seed",0))
	run.start(seed_value)
	trial_slot=-1
	online_run=true
	revive.begin("",Policy.safe())
	online_mode=str(spec.get("mode","challenge"))
	settlement_ok=true
	combat.configure("fairy",["spark","wisp"],{},0,false,0.0,int(spec.get("raid_boss",-1)),bool(spec.get("ranked",false)))
	combat.reset(seed_value)
	_reset_flight_fx()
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

func _reset_flight_fx() -> void:
	effects.reset()
	feedback.reset()
	if is_instance_valid(flight_hud):
		flight_hud.reset()
	formation_banner=0
	dash_pose=0.0
	skill_at=-120
	hit_at=-120
	defeat_age=0
	new_record=false

# Mock injection is headless debug only; no release setting enables it.
func install_test_continuation(provider: RefCounted,snapshot: Dictionary) -> bool:
	if not OS.is_debug_build() or DisplayServer.get_name()!="headless" or run.phase!=RunState.Phase.READY:
		return false
	revive.provider=provider
	test_policy=snapshot.duplicate(true)
	return true

func _test_continuation_allowed() -> bool:
	return OS.is_debug_build() and DisplayServer.get_name()=="headless" and not test_policy.is_empty()

func _flight_stats() -> Dictionary:
	return {"bosses":combat.bosses_defeated,"formations":combat.formations_cleared,"cause":combat.defeat_cause,"kills":combat.enemy_kills,"instances":run_instances.duplicate(),"revives":revive.revived}

func _local_best_key() -> String:
	if revive.revived>0 and not online_run:
		return "revived_assist_best" if combat.assisted else "revived_best"
	return "assist_best" if combat.assisted else "best"

func _on_combat_defeat() -> void:
	_clear_input()
	var allowed_mode:=lab==null and not online_run and trial_slot<0 and not combat.ranked and not combat.defeat_cause in ["time","victory"]
	var now:=Time.get_ticks_msec()
	if revive.offer(now,int(profile.data["runs"]),now-session_started_ms,allowed_mode,_test_continuation_allowed()):
		var checkpoint: Dictionary={"id":run_id,"ruleset":Replay.RULESET,"score":combat.score,"coins":combat.coins,"energy":combat.energy,"assist":combat.assisted,"character":combat.character_id,"pets":combat.pet_ids.duplicate(),"wave":combat.wave,"ticks":combat.ticks,"stats":_flight_stats()}
		if profile.checkpoint_defeat(checkpoint) and run.suspend_defeat():
			aime_metrics.record("offer_shown")
			audio.set_scene("home")
			continuation_label.text="Test continuation available. No real advertisement."
			continuation_accept.disabled=false
			continuation_panel.visible=true
			return
		revive.finish("error")
	_finalize_defeat()

func _finalize_defeat() -> void:
	defeat_age=0
	audio.cue("victory" if combat.defeat_cause=="victory" else "defeat")
	audio.set_scene("home")
	run.defeat()
	if online_run:
		online_panel.finish_challenge(recorder.export_run(combat))
	else:
		if trial_slot<0:
			new_record=combat.score>int(profile.data[_local_best_key()])
		_settle_run()
	best_score=int(profile.data["best"])
	_clear_input()
	_sync_hud()
	queue_redraw()

func _build_continuation_panel() -> void:
	continuation_panel=PanelContainer.new()
	continuation_panel.theme=mobile_theme
	continuation_panel.position=Vector2(24,310)
	continuation_panel.size=Vector2(432,180)
	continuation_panel.visible=false
	var body:=VBoxContainer.new()
	continuation_panel.add_child(body)
	continuation_label=Label.new()
	continuation_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	continuation_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(continuation_label)
	continuation_accept=Button.new()
	continuation_accept.text="Continue (test only)"
	continuation_accept.custom_minimum_size.y=46
	continuation_accept.pressed.connect(_accept_continuation)
	body.add_child(continuation_accept)
	continuation_finish=Button.new()
	continuation_finish.text="Finish flight"
	continuation_finish.custom_minimum_size.y=46
	continuation_finish.pressed.connect(_finish_continuation.bind("declined"))
	body.add_child(continuation_finish)
	$HUD.add_child(continuation_panel)

func _accept_continuation() -> void:
	if run.phase!=RunState.Phase.DEFEAT_PENDING or revive.state!=ReviveDirector.State.OFFER:
		return
	if revive.accept(Time.get_ticks_msec(),_test_continuation_allowed()):
		aime_metrics.record("accepted")
		aime_metrics.record("show_started")
		continuation_accept.disabled=true
		continuation_label.text="Waiting for test reward."
	else:
		_finish_continuation(revive.reason)

func _poll_continuation() -> void:
	revive.poll(Time.get_ticks_msec())
	if revive.state==ReviveDirector.State.FINISHED:
		_finish_continuation(revive.reason)
	elif revive.state==ReviveDirector.State.REWARDED:
		if not profile.checkpoint_reward(run_id,revive.attempt,revive.revived+1):
			_finish_continuation("error")
			return
		if not revive.consume_reward() or not combat.resume_after_reward() or not run.resume_defeat():
			_finish_continuation("error")
			return
		aime_metrics.record("reward_received")
		aime_metrics.record("revive_applied")
		recorder.frames.clear()
		recorder.overflow=true
		player_position=PLAYER_START
		target_position=PLAYER_START
		_clear_input()
		pending_skill=false
		effects.reset()
		feedback.reset()
		defeat_age=0
		audio.set_scene("flight")
		_sync_hud()
		queue_redraw()

func _finish_continuation(reason: String) -> void:
	if run.phase!=RunState.Phase.DEFEAT_PENDING:
		return
	revive.finish(reason)
	aime_metrics.record(reason)
	_finalize_defeat()

func _receive_policy(envelope: Dictionary) -> void:
	# Explicit online refresh only. No bundled key in this candidate.
	var ok:=policy_store.install(envelope,int(Time.get_unix_time_from_system()))
	online_panel.status.text="Policy cached for next flight." if ok else "Policy rejected; safe local configuration retained."
