extends Node2D

const Lab = preload("res://scripts/core/flight_lab.gd")
const Tutorial = preload("res://scripts/core/flight_tutorial.gd")
const RunState = preload("res://scripts/core/run_state.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Market = preload("res://scripts/data/market_catalog.gd")
const RosterArt = preload("res://scripts/presentation/roster_art.gd")
const MeteorArt = preload("res://scripts/presentation/meteor_glide.gd")
const CommonEnemyArt = preload("res://scripts/presentation/common_enemy_art.gd")
const OriginalBosses = preload("res://scripts/data/original_bosses.gd")
const Elements = preload("res://scripts/data/elements.gd")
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
const FantasyArt = preload("res://scripts/presentation/fantasy_art.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const FlightFX = preload("res://scripts/presentation/flight_fx.gd")
const FlightHUD = preload("res://scripts/presentation/flight_hud.gd")
const Feedback = preload("res://scripts/presentation/flight_feedback.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const Skies = preload("res://scripts/presentation/sky_layers.gd")
const SpriteView = preload("res://scripts/presentation/sprite_view.gd")
const Reminders = preload("res://scripts/presentation/reminders.gd")
const Pose = preload("res://scripts/presentation/flight_pose.gd")
const Biome = preload("res://scripts/presentation/biome_art.gd")
const ProjectileArt = preload("res://scripts/presentation/projectile_art.gd")
const AttackPreview = preload("res://scripts/presentation/attack_preview.gd")
const GuardianCard = preload("res://scripts/presentation/guardian_card.gd")
const IdleField = preload("res://scripts/presentation/idle_field.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const ONLINE_ROUTES := {"events": "events", "ranks": "leaderboard", "raids": "raids"}
const IslandScreen = preload("res://scripts/presentation/island_screen.gd")
const STAR_COUNT := 64
const PAST_TENSE := {"victory":"Boss defeated","time":"Time is up","meteor":"Struck by a meteor","boss":"Hit the boss","vortex":"Caught in a vortex","ice_spire":"Caught by an ice spire","impact":"Caught in a blast","normal":"Hit by a formation"}

var online_panel: OnlinePanel
var online_run: bool=false
var online_mode: String="challenge"
var recorder := Replay.new()
var pending_skill: bool = false
var record_toggle: CheckButton
var status_dialog: AcceptDialog
var redeem_dialog: AcceptDialog
var redeem_entry: LineEdit
var redeem_status: Label
var market_dialog: ConfirmationDialog
var market_offer_id := ""
var market_request_scope := ""
var market_message := ""
var audio := Audio.new()
var sprite_bank:=SpriteBank.new()
var flight_scroll: float=0.0
var boost_banner: String=""
var boost_banner_ticks: int=0
var effects:=Effects.new()
var feedback:=Feedback.new()
var flight_hud: FlightHUD
var mobile_theme: Theme
var trial_slot: int=-1
var formation_banner: int=0
var skill_at: int=-120
var dash_pose: float=0.0
var defeat_age: int=0
var hit_at: int=-120
var field_origin := Vector2.ZERO
var crew_dialog: AcceptDialog
var home_panel: IdleField
var field_bounds := Rect2(Vector2.ZERO, WORLD_SIZE)
var safe_bounds := Rect2(Vector2.ZERO, WORLD_SIZE)
var idle_ticks := 0.0
var idle_guardian := "fairy"
var idle_pets: Array = []
var idle_stages: Dictionary = {}
var idle_drag := false
var entry_pointer := -2
var entry_origin := Vector2.ZERO
var entry_distance := 0.0
var return_button: Button
var recovery_status: Label
var reminder_until := 0
var reminder_text := ""
var reminder_kind := ""
var guide_dialog: AcceptDialog
var results_title: Label
var results_score: Label
var results_label: Label
var results_crew: HBoxContainer
var earned_crew_xp: Dictionary = {}
var leave_flight: Button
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
var trial_items: VBoxContainer
var quest_items: VBoxContainer
var quest_refresh_at: int=-1
var idle_checked_at: int=-1
var quest_timer: Label
var quest_claim: Button
var island_screens: Dictionary[String, IslandScreen] = {}
var screen_stack: Array[String] = []
var screen_offsets: Dictionary[String, int] = {}
var online_feeds: Dictionary = {}
var feed_errors: Dictionary = {}
var pending_feed := ""
var online_action_messages: Dictionary[String, String] = {}
var collection_sections: Array[Button] = []
var collection_offsets := [0, 0]
var collection_filters := [0, 0]
var collection_items: VBoxContainer
var detail_items: VBoxContainer
var fruit_revealed := false
var fruit_skipped := false
var store_category := 0
var showcase_key := ""
var showcase_companion := false
var swipe_held := false
var collection_mode: int=0
var collection_filter := 0
var detail_id := ""
var detail_is_companion := false
var upgrade_ready_at := 0
var attack_dialog: AcceptDialog
var attack_preview: AttackPreview
var detail_swipe_origin := Vector2.ZERO
var evolution_dialog: ConfirmationDialog
var evolution_content: VBoxContainer
var evolution_uid := ""
var discovery_filter: OptionButton
var reveal_dialog: AcceptDialog
var reveal_art: SpriteView
var reveal_label: Label
var tutorial: Tutorial
var lab: Lab
var tutorial_tip: Label
var tutorial_skip: Button
var new_record: bool=false
var sfx_toggle: CheckButton
var music_toggle: CheckButton
var profile := Profile.new()
var run_id: String = ""
var last_coin_checkpoint := 0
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
var results_panel: PanelContainer
var character_picker: OptionButton
var pet_pickers: Array[OptionButton] = []
var assist_picker: CheckButton
var volume_sliders: Array[HSlider]=[]
var volume_save: Timer
var menu_message: Label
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
@onready var action_button: Button = $HUD/ActionButton
@onready var hint: Label = $HUD/Hint

func _ready() -> void:
	perf_enabled=OS.get_cmdline_user_args().has("--perf")
	perf_since=Time.get_ticks_msec()
	next_seed = int(Crypto.new().generate_random_bytes(4).decode_u32(0))
	action_button.pressed.connect(_on_action)
	if OS.is_debug_build() and OS.has_feature("pc") and (OS.get_cmdline_user_args().has("--lab") or OS.get_cmdline_user_args().has("--studio")):
		lab=Lab.new()
		profile.path="user://above_all_lab_%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
	profile.load_profile()
	var had_checkpoint: bool=not profile.data["pending_continuation"].is_empty() or not profile.data["active_flight"].is_empty()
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
	get_tree().quit_on_go_back = false
	_build_menu()
	get_viewport().size_changed.connect(_layout_field)
	_layout_field()
	_generate_stars(DEFAULT_SEED)
	combat.capture_visuals=bool(profile.data["visual_effects"])
	if profile.recovered_backup or not profile.last_error.is_empty():
		hud_notice="Loaded the previous flight journal." if profile.recovered_backup else profile.last_error
	_sync_hud()
	if lab!=null:
		$HUD.add_child(lab)
		lab.setup(self)
		welcome_dialog.hide()
		if OS.get_cmdline_user_args().has("--studio"):
			lab.open.call_deferred()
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
	if run.phase in [RunState.Phase.RUNNING, RunState.Phase.DEFEAT_PENDING]:
		_leave_flight()
	if recovery_blocked or not settlement_ok or run.phase==RunState.Phase.DEFEAT_PENDING or not profile.data["pending_continuation"].is_empty() or not profile.data["active_flight"].is_empty():
		hud_notice="Finish or recover the previous flight first."
		return
	_close_screens()
	online_run=false
	tutorial=Tutorial.new() if training else null
	trial_slot=boss_trial
	run.start(seed_value)
	run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	run_instances=profile.flight_instances()
	var selected:=policy_store.snapshot(str(profile.data["aime_install_id"]),bool(profile.data["aime_experiments"]),int(Time.get_unix_time_from_system())) if test_policy.is_empty() else test_policy.duplicate(true)
	revive.begin(run_id,selected)
	aime_metrics.record("policy_assigned")
	revive.provider.preload_reward()
	settlement_ok = true
	var id := profile.flight_guardian()
	combat.configure(id, profile.flight_families(), profile.equipped_combat_stages(), profile.practice_damage(id), bool(profile.data["assist"]), Intelligence.relief(profile.data["history"],bool(profile.data["assist"])),trial_slot,false,true,true,true,true,not training,not training)
	combat.bonus_eligible = not training and trial_slot < 0 and lab == null and str(profile.data["armed_boost"]).is_empty() and int(profile.data["ricochet_progress"]) >= 3
	combat.reset(seed_value)
	last_coin_checkpoint = 0
	if _tracks_flight() and not _checkpoint_flight():
		run.reset()
		_notice("Could not start the flight journal.")
		_sync_hud()
		return
	if not training and trial_slot < 0 and lab == null:
		combat.arm_practice_boost(profile.consume_armed_boost())
	if tutorial!=null:
		tutorial.begin(combat,PLAYER_START)
		tutorial_tip.text=tutorial.instruction()
	_reset_flight_fx()
	if not idle_drag:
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
	if lab!=null and not lab.allows_tick():
		return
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
		effects.advance()
		_update_hit_shake()
		if defeat_age==54:
			_sync_hud()
		queue_redraw()
	if run.phase == RunState.Phase.DEFEAT_PENDING and not effects.items.is_empty():
		effects.advance()
		queue_redraw()
	if run.phase != RunState.Phase.RUNNING:
		return
	run.advance()
	var previous_player:=player_position
	player_position = combat.move_guardian(player_position, target_position, delta)
	var old_pickup:=combat.pickup_serial
	var was_rushing:=combat.rushing()
	var was_blast:=combat.active("blast")
	var bonus_was_spent: bool = combat.bonus_spent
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
	var old_stun := combat.active("boss_stun")
	var old_warnings:=combat.warnings.size()
	var previous_boss_pos: Vector2= combat.boss.get("pos",Vector2(240,185))
	if online_run or (combat.practice_boost.is_empty() and lab==null and tutorial==null and trial_slot<0 and revive.revived==0 and bool(profile.data["record_replay"])):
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
	if combat.practice_boost == "double_coins":
		combat.coins += combat.coins - old_coins
	elif combat.practice_boost == "double_score":
		combat.score += combat.score - old_score
	if _tracks_flight():
		var consumed: bool = combat.bonus_spent and not bonus_was_spent
		if consumed or combat.ticks % 600 == 0 or (combat.coins != last_coin_checkpoint and combat.ticks % 12 == 0):
			if not _checkpoint_flight() and consumed:
				combat.bonus_spent = false
				combat.effects.erase("ricochet")
				_leave_flight()
				return
	dash_pose=move_toward(dash_pose,1.0 if combat.rushing() else 0.0,0.13)
	feedback.advance(player_position,player_position-previous_player,dash_pose > 0.0,bool(profile.data.get("motion",true)))
	if combat.coins>old_coins:
		feedback.reward(combat.coins-old_coins)
	if not combat.boss.is_empty():
		feedback.observe_boss(str(combat.boss_count),float(combat.boss["hp"])/maxf(1.0,float(combat.boss["max_hp"])))
		if combat.boss_damage>old_damage:
			feedback.damage(combat.boss_damage-old_damage,combat.boss["pos"])
	else:
		feedback.observe_boss("",0.0)
	var scroll_rate := 0.42 if combat.boss_alert > 0 or combat.boss_entry > 0 or not combat.boss.is_empty() or combat.boss_recovery > 0 else 1.0
	if combat.active("slow"):
		scroll_rate *= 0.45
	flight_scroll += lerpf(scroll_rate, float(combat.lab_tuning.get("dash_scroll", 3.2)), dash_pose)
	boost_banner_ticks=maxi(0,boost_banner_ticks-1)
	effects.advance()
	if bool(profile.data["visual_effects"]):
		for event in combat.defeated_enemies:
			effects.enemy_defeat(event)
	for event in combat.power_hits:
		effects.power_hit(event, FlightFX.tint(event["kind"]))
	combat.defeated_enemies.clear()
	if combat.boss_recovery==Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS:
		effects.emit(previous_boss_pos if combat.fallen_boss.is_empty() else combat.fallen_boss["pos"],Color("#ffe89b"),160,"boss_rewards")
	formation_banner=maxi(0,formation_banner-1)
	if combat.formations_cleared>old_formations and not combat.rushing():
		formation_banner=65
	if not old_stun and combat.active("boss_stun"):
		feedback.notice("Stunned", player_position - Vector2(0, 54), Color("#BDECF8"))
	if combat.meteor_impact_tick == combat.ticks:
		effects.emit(combat.meteor_impact_pos, Color("#FF965F"), 61, "meteor_impact")
		audio.cue("hit")
	if combat.life_loss_tick == combat.ticks:
		hit_at = combat.ticks
		audio.cue("hit")
	elif not old_grace and combat.active("grace"):
		hit_at=combat.ticks
		effects.emit(player_position,Color("#9defff"),90,"shield_break")
	if combat.pickup_serial>old_pickup and combat.last_pickup!="coin":
		boost_banner=str(Catalog.BOOST_LABELS.get(combat.last_pickup,combat.last_pickup)).to_upper()
		boost_banner_ticks=66
		effects.emit(combat.last_pickup_pos,FlightFX.tint(combat.last_pickup),78,"pickup_"+combat.last_pickup)
	if not was_rushing and combat.rushing():
		boost_banner="STORM RUSH"
		boost_banner_ticks=78
		effects.emit(player_position,FlightFX.tint("rush"),110,"rush_start")
	elif not was_blast and combat.active("blast"):
		boost_banner="ARCANE LASER"
		boost_banner_ticks=78
	if combat.bosses_defeated>old_wins:
		effects.emit(previous_boss_pos,Color("#ffdc89"),210,"boss_defeat")
	elif old_entry>0 and combat.boss_entry==0:
		effects.emit(Vector2(240,Combat.BOSS_ARENA_Y),Color("#e5b8ff"),155,"boss_arrival")
	elif combat.coins>old_coins:
		effects.emit(player_position,Color("#f8d375"),42,"coin_collect")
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
	elif combat.companion_active.has(combat.ticks):
		audio.cue("companion")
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
		var instruction := tutorial.instruction(combat.rushing())
		if tutorial_tip.text!=instruction:
			tutorial_tip.text=instruction
	elif combat.defeated:
		_on_combat_defeat()

	_update_hit_shake()
	if run.phase in [RunState.Phase.DEFEATED,RunState.Phase.DEFEAT_PENDING]:
		_sync_hud()
	elif combat.ticks%3==0:
		_sync_flight_hud()
	queue_redraw()

func steer_by(relative: Vector2) -> void:
	if run.phase == RunState.Phase.RUNNING:
		target_position = (target_position + relative).clamp(MIN_POSITION, MAX_POSITION)

func _unhandled_input(event: InputEvent) -> void:
	if lab!=null and event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F6: lab.hold = not lab.hold
			KEY_F7: lab.step_game()
			KEY_F10: lab.open()
			_: pass
		if event.keycode in [KEY_F6,KEY_F7,KEY_F10]:
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if run.phase == RunState.Phase.RUNNING:
			pending_skill=true
		return
	if event.is_action_pressed("ui_cancel"):
		_handle_back()
		get_viewport().set_input_as_handled()
		return
	if not screen_stack.is_empty():
		return
	if run.phase == RunState.Phase.READY:
		_idle_input(event)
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

func _idle_input(event: InputEvent) -> void:
	if recovery_blocked or not settlement_ok or not screen_stack.is_empty():
		return
	for child in $HUD.get_children():
		if child is Window and child.visible:
			entry_pointer = -2
			return
	var pointer := -2
	var pressed := false
	var released := false
	var moved := false
	var location := Vector2.ZERO
	if event is InputEventScreenTouch:
		pointer = event.index
		pressed = event.pressed and not event.canceled
		released = not event.pressed or event.canceled
		location = event.position
	elif event is InputEventScreenDrag:
		pointer = event.index
		moved = true
		location = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1:
		pointer = -1
		pressed = event.pressed
		released = not event.pressed
		location = event.position
	elif event is InputEventMouseMotion and event.device != -1:
		pointer = -1
		moved = (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
		location = event.position
	if pointer == -2:
		return
	location -= field_origin
	var allowed := Rect2(139, 206, 202, 596).intersection(safe_bounds)
	if pressed:
		if allowed.has_point(location):
			entry_pointer = pointer
			entry_origin = location
			entry_distance = 0.0
		elif pointer == entry_pointer:
			entry_pointer = -2
	elif pointer == entry_pointer:
		if released:
			entry_pointer = -2
			if entry_distance < 12.0 and location.distance_to(entry_origin) < 12.0 and not (
				event is InputEventScreenTouch and event.canceled
			):
				for slot in range(2):
					var uid := str(profile.data["equipped_instances"][slot])
					if not uid.is_empty() and not profile._instance_dispatched(uid) and location.distance_to(Combat.companion_position(PLAYER_START,slot)) < 33:
						_open_companion_detail(uid)
						break
		elif moved:
			var offset := location - entry_origin
			entry_distance = maxf(entry_distance, offset.length())
			if entry_distance >= 22.0 and allowed.has_point(location):
				idle_drag = true
				_start_from_home()
				idle_drag = false
				if run.phase == RunState.Phase.RUNNING:
					active_touch = pointer
					mouse_dragging = pointer == -1
					steer_by(offset)
		get_viewport().set_input_as_handled()

func _start_from_home() -> void:
	if not bool(profile.data["seen_training"]):
		start_run(DEFAULT_SEED, -1, true)
	else:
		_start_free_flight()

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back(true)
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		_clear_input()
		if run.phase in [RunState.Phase.RUNNING, RunState.Phase.DEFEAT_PENDING] and lab == null:
			_leave_flight()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED] and home_panel != null:
		_layout_field()

func _handle_back(android: bool = false) -> void:
	var popup := _active_popup($HUD)
	if popup != null:
		if popup is AcceptDialog:
			popup.canceled.emit()
		popup.hide()
	elif not screen_stack.is_empty():
		_back_screen()
	elif run.phase != RunState.Phase.READY:
		_leave_flight()
	elif android:
		get_tree().quit()

func _active_popup(parent: Node) -> Window:
	for index in range(parent.get_child_count() - 1, -1, -1):
		var child := parent.get_child(index)
		if child is Window and child.visible:
			var nested := _active_popup(child)
			return nested if nested != null else child
		if child is Control and child.is_visible_in_tree():
			var nested := _active_popup(child)
			if nested != null:
				return nested
	return null

func _clear_input() -> void:
	entry_pointer = -2
	active_touch = -1
	mouse_dragging = false
	target_position = player_position

func _on_action() -> void:
	if recovery_blocked:
		recovery_blocked = not profile.recover_pending_defeat()
		hud_notice = "Could not recover the flight journal." if recovery_blocked else ""
		_sync_hud()
		return
	if run.phase == RunState.Phase.DEFEATED:
		if not settlement_ok:
			_settle_run()
			_draw_results_crew()
			_sync_hud()
			return
		if online_run:
			var destination := "raids" if online_mode == "raid" else "ranks"
			_leave_flight()
			if run.phase == RunState.Phase.READY:
				_open_raids() if destination == "raids" else _open_ranks()
		elif trial_slot >= 0:
			_start_trial(trial_slot)
		else:
			_start_free_flight()

func _sync_hud() -> void:
	var ready := run.phase == RunState.Phase.READY
	var defeated := run.phase == RunState.Phase.DEFEATED and defeat_age >= 54
	var pending := run.phase == RunState.Phase.DEFEAT_PENDING
	var running := run.phase == RunState.Phase.RUNNING
	state_label.hide()
	$HUD/Title.hide()
	var on_home := ready and screen_stack.is_empty()
	home_panel.set_idle(on_home, bool(profile.data["motion"]) and (idle_drag or on_home))
	if ready:
		_refresh_wallet()
	var show_results := defeated and not results_panel.visible
	results_panel.visible = defeated
	if defeated:
		var victory := combat.defeat_cause == "victory"
		var heading := "Personal best" if new_record and settlement_ok else "Flight results"
		var revived: bool = revive.revived > 0 or combat.boost_revived
		if revived:
			heading = "Revived finish"
		var reason := str(PAST_TENSE.get(combat.defeat_cause, "Flight ended"))
		if combat.raid_boss >= 0:
			var boss_name := str(combat.boss_spec(combat.raid_boss)["name"])
			reason = boss_name if victory else boss_name + " · " + reason
		elif victory:
			reason = combat.last_boss_name
		var xp := 0 if online_run or trial_slot >= 0 else maxi(1, combat.score / 10) * (2 if combat.practice_boost == "double_xp" else 1)
		results_title.text = "Boss defeated" if victory else ("Boosted flight" if not revived and not combat.practice_boost.is_empty() else heading)
		results_score.text = "%s points" % combat.score
		results_score.add_theme_color_override("font_color", Color("#936132") if new_record else VisualTheme.INK)
		results_label.text = "%s\n\n%d coins  ·  %d Guardian XP\n%d bosses defeated  ·  Wave %d" % [
			reason, combat.coins, xp, combat.bosses_defeated, combat.wave
		]
		if combat.raid_boss >= 0:
			results_label.text += "\n%d boss damage" % combat.boss_damage
		if not settlement_ok:
			results_label.text += "\n\nRewards still need to be saved."
		if show_results:
			_draw_results_crew()
		if show_results and bool(profile.data["motion"]):
			results_panel.modulate.a = 0.68
			var reveal := results_panel.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			reveal.tween_property(results_panel, "modulate:a", 1.0, 0.22)
	action_button.visible = defeated or (ready and recovery_blocked)
	action_button.text = "Recover journal" if recovery_blocked else (
		"Retry save" if not settlement_ok else ("Online results" if online_run else "Play Again")
	)
	hint.hide()
	_sync_idle_notice()
	return_button.visible = defeated and settlement_ok
	leave_flight.visible = running and tutorial == null
	flight_hud.visible = running or pending
	tutorial_tip.visible = tutorial != null and running
	tutorial_skip.visible = tutorial_tip.visible
	continuation_panel.visible = pending
	_sync_flight_hud()

# Only the visible in-flight controls need periodic updates.
func _sync_flight_hud() -> void:
	var skill_ready := combat.skill_available()
	var skill_visible:=run.phase==RunState.Phase.RUNNING and skill_ready and combat.character_id in ["ascendant","echo","glacier","rebound"]
	if skill_button.visible!=skill_visible:
		skill_button.visible=skill_visible
	if skill_button.disabled==skill_ready:
		skill_button.disabled=not skill_ready
	if skill_visible and skill_button.text!="Skill":
		skill_button.text="Skill"
	var remaining:=maxi(0,ceili(float(Combat.RAID_TICKS-combat.ticks)/60.0)) if combat.raid_boss>=0 else -1
	flight_hud.sync(combat, remaining)

func _update_hit_shake() -> void:
	var age := combat.ticks - combat.life_loss_tick + defeat_age
	var offset := Vector2.ZERO
	if age < 13 and run.phase != RunState.Phase.DEFEAT_PENDING and bool(profile.data["motion"]) and bool(profile.data["visual_effects"]):
		var strength := 2.5 if combat.life_loss_number == 1 else 4.0
		offset = Vector2(cos(age * 1.56), sin(age * 1.76) * 0.64) * strength * (1.0 - age / 13.0)
	# The world node draws the scene. Steering and the HUD use independent coordinates.
	position = field_origin + offset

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
	if not screen_stack.is_empty():
		return
	var cleared:=combat.bosses_defeated
	var changing:=combat.boss_recovery>0
	var location_change:=changing and cleared>0 and cleared%3==0
	var stage:=Combat.Tuning.environment(cleared-1 if location_change else cleared)
	var blend:=1.0-float(combat.boss_recovery)/Combat.BOSS_RECOVERY_TICKS if location_change else 0.0
	if lab!=null and changing:
		blend=clampf(1.0-float(combat.boss_recovery)/float(lab.values.get("zone_blend",Combat.BOSS_RECOVERY_TICKS)),0,1)
	if lab!=null and lab.zone>=0:
		stage=lab.zone
		blend=0.0
	var motion:=bool(profile.data.get("motion",true))
	var ready := run.phase == RunState.Phase.READY
	var visual_fx := bool(profile.data["visual_effects"])
	if ready and lab == null:
		Skies.home(self, sprite_bank, stars, idle_ticks if motion else 0.0, field_bounds, visual_fx)
		var under_crew := PLAYER_START + Vector2(0, 42)
		FantasyArt.oval(self, under_crew, Vector2(107, 19), Color("#63A694", 0.15))
		draw_arc(under_crew, 54, 0.24, PI - 0.24, 36, Color("#FFF7D1", 0.54), 1, true)
		_draw_crew(true)
		return
	if ready and lab.zone < 0:
		stage = 0
	Skies.paint(self,sprite_bank,stars,flight_scroll if motion else 0.0,stage,blend,field_bounds.grow(4.0) if position != field_origin else field_bounds,combat.lab_tuning,motion and visual_fx)
	if motion and visual_fx and not ready and not changing:
		var transition := minf(run.ticks / 26.0, 1.0)
		Biome.cloud_mask(self, field_bounds, transition, Color("#ECF0D4"))
	if combat.boss_alert > 0 or not combat.boss.is_empty() or combat.boss_recovery > 0:
		var affinity := Color("#E9B279")
		if combat.original_roster and not combat.boss.is_empty():
			affinity = Elements.color(combat.boss["spec"]["element"])
		var opacity := 1.0 - combat.boss_alert / float(Combat.BOSS_ALERT_TICKS) if combat.boss_alert > 0 else 1.0
		if changing:
			opacity = combat.boss_recovery / float(Combat.BOSS_RECOVERY_TICKS)
		Biome.arena(self, field_bounds, flight_scroll if motion and visual_fx else 0.0, affinity, opacity * (1.0 if visual_fx else 0.47))
	if ready:
		_draw_crew(true)
		return
	if run.phase==RunState.Phase.DEFEATED and defeat_age>=54:
		var center := results_panel.position + Vector2(results_panel.size.x * 0.5, -16)
		FantasyArt.halo(self, center, 128, Color("#E7B775") if new_record else Color("#8DB9AB"))
		return
	if combat.rushing() and motion and visual_fx:
		for i in range(18):
			var x:=float((i*97+17)%480)
			var y:=fposmod(float(i*131)+flight_scroll*9.0,960.0)-60.0
			draw_line(Vector2(x,y),Vector2(x,y+64.0+float(i%3)*22.0),Color(0.55,0.92,1.0,0.17),2,true)
	_draw_combat()
	if lab!=null:
		lab.paint(self)
	if dash_pose > 0.0 and motion and visual_fx:
		feedback.paint_trail(self, FlightFX.tint("speed_rush" if combat.active("speed_rush") else "rush"), dash_pose)
	for effect_id in ["magnet","slow","shield","grace","blast","rush","speed_rush","echo"]:
		if combat.active(effect_id) and not (combat.rushing() and effect_id=="blast"):
			if not sprite_bank.paint(self,"fx_"+effect_id,"active",combat.ticks if motion else 0,player_position,Vector2(154,154)):
				FlightFX.aura(self,player_position,effect_id,run.ticks if motion else 0)
	if combat.active("barrage"):
		FlightFX.barrage(self, player_position, combat.ticks, motion and visual_fx)
	if visual_fx and motion or not combat.power_hits.is_empty():
		effects.paint(self,sprite_bank)
	_draw_crew(false)
	var heal_age := combat.ticks - combat.heal_tick + defeat_age
	if heal_age < 40:
		FlightFX.healing(self, player_position, heal_age, motion and visual_fx)
	feedback.paint(self,player_position,motion)
	if formation_banner>0 and boost_banner_ticks==0:
		_center_text("BONUS",200,16,Color(1,0.85,0.57,minf(1.0,formation_banner/16.0)))
	if boost_banner_ticks>0 and combat.boss_alert==0 and combat.boss_entry==0 and combat.boss_recovery==0:
		_center_text(boost_banner,clampf(player_position.y-110.0,100.0,735.0),18,Color(1.0,0.89,0.65,minf(1.0,float(boost_banner_ticks)/18.0)))
	if not combat.blade.is_empty():
		var pos: Vector2 = combat.blade["pos"]
		if not sprite_bank.paint(self,"projectile_blade","flight",int(combat.blade["age"]),pos,Vector2(44,44),Color.WHITE,float(combat.blade["age"])*0.2):
			draw_arc(pos,15,0,TAU*0.84,20,Color("#ffc5ae"),4,true)
	# Keep hostile silhouettes above banners, boost auras and impact decoration.
	_draw_hostile()
	var damage_age := combat.ticks - combat.life_loss_tick + defeat_age
	if damage_age < 24:
		FlightFX.hit_vignette(self, field_bounds, damage_age, visual_fx)

func _draw_crew(idle: bool) -> void:
	var spec := Catalog.character(idle_guardian if idle else combat.character_id)
	var motion := bool(profile.data["motion"])
	var pose_tick := floori(idle_ticks) + (0 if idle else run.ticks)
	var character_position := PLAYER_START if idle else player_position
	var drift := Pose.hover(pose_tick, -1, motion)
	var tick:=pose_tick if idle else combat.ticks
	var attack_age := tick - combat.guardian_fired_at
	var flight_state:="flight"
	var elapsed:=tick
	var scale_factor:=1.0
	var opacity:=1.0
	if idle:
		flight_state="flight"
	elif run.phase==RunState.Phase.DEFEATED:
		flight_state="victory" if combat.defeat_cause=="victory" else "death"
		elapsed=defeat_age
		scale_factor=1.0+sin(clampf(float(defeat_age)/54,0,1)*PI)*0.26
		opacity=1.0-clampf(float(defeat_age)/54,0,1)
		if motion:
			drift.y += float(defeat_age) * 0.8
	elif combat.boss_recovery>0 and not combat.continuous_roster:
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
	draw_circle(character_position,35.0,Color(0.2,0.6,1.0,0.12*opacity))
	var guardian_id:="guardian_"+str(spec["id"])
	var art_position := character_position + drift
	if flight_state == "attack":
		art_position += Pose.recoil(attack_age, motion)
	var art_size := Combat.GUARDIAN_SIZE * Vector2(0.865, 0.915) * scale_factor
	if motion and bool(profile.data["visual_effects"]) and not idle and combat.active("grace") and combat.ticks - combat.life_loss_tick < Combat.HIT_GRACE:
		opacity *= 0.82 + 0.18 * cos((combat.ticks - combat.life_loss_tick) * 0.22)
	var art_modulate:=Color(1,1,1,opacity)
	var authored_rush:=flight_state=="rush" and sprite_bank.paint_exact(self,guardian_id,"rush",elapsed if motion else 0,art_position,art_size,art_modulate)
	if not authored_rush:
		_draw_object(guardian_id,flight_state,str(spec["id"]),Color(spec["color"]),art_position,art_size,elapsed if motion else 0,art_modulate,Pose.bank(feedback.bank_angle, -1, pose_tick, motion and run.phase == RunState.Phase.RUNNING))
		if dash_pose>0.0 and run.phase == RunState.Phase.RUNNING:
			FlightFX.dash_weapon(self,art_position,str(spec["id"]),Color(spec["color"]),dash_pose if motion else float(combat.rushing()))
	var pets: Array = idle_pets if idle else combat.pet_ids
	var stages := idle_stages if idle else combat.pet_stages
	for slot in range(pets.size()):
		var id:=str(pets[slot])
		if id.is_empty():
			continue
		var shot_age := 60 if idle else tick - combat.companion_fired_at[slot]
		var companion_state:=("attack" if not idle and shot_age<5 else "flight") if flight_state in ["flight","attack"] else flight_state
		var companion_tick:=shot_age if companion_state=="attack" else elapsed
		var pos := Combat.companion_position(character_position, slot, not idle and combat.continuous_roster)
		pos += Pose.hover(pose_tick, slot, motion) + Pose.recoil(shot_age, motion)
		var lean := Pose.bank(0.0 if idle else feedback.bank_angle, slot, pose_tick, motion)
		var stage_id:="companion_"+id
		var evolution:=int(stages.get("slot:"+str(slot),stages.get(id,1)))
		var animal := Catalog.ANIMALS.has(id)
		var tint := Color(Catalog.ANIMAL_COLORS.get(id, "#eac981" if slot==0 else "#94ddff"))
		var size := Combat.COMPANION_SIZE * scale_factor
		var costume := Color.WHITE
		if not online_run and id == "mouse" and profile.data["companion_skin"] == "skin_mouse_twilight":
			costume = Color("#C49CF0")
		var fallback := id if animal else "pet"
		if animal:
			var special := "flight" if idle else combat.companion_state(slot)
			if id == "capybara" and special == "flight" and companion_state != "attack":
				companion_state = "sleep"
				fallback = "capybara_sleep"
			elif special != "flight":
				companion_state = special
				companion_tick = tick - combat.companion_active[slot]
				var intensity := 1.0 if special == "empowered" else (0.5 if special == "activation" else 0.22)
				tint = tint.lerp(Color("#FFF2BD"), intensity*0.52)
				if motion:
					size *= 1.0 + 0.09*intensity
				draw_arc(pos,33.0+8.0*intensity,-0.3,TAU*0.82,24,Color(tint,0.6*intensity),2,true)
				if special == "activation" and id == "dog":
					draw_arc(pos,30.0 + companion_tick*4.0,PI,TAU,24,Color("#FFDB86"),3,true)
				if id == "mouse":
					draw_circle(pos+Vector2(-10,-16),3.5,Color("#FFF1BC"),true,-1,true)
					draw_circle(pos+Vector2(10,-16),3.5,Color("#FFF1BC"),true,-1,true)
				if id == "bird":
					for side in [-1,1]:
						draw_line(pos+Vector2(side*27,2),pos+Vector2(side*35,19),Color("#C2F3EA"),2,true)
			if not idle and id == "mouse" and combat.mouse_charge[slot]>0:
				draw_rect(Rect2(pos+Vector2(-14,27),Vector2(28,3)),Color("#566878"))
				draw_rect(Rect2(pos+Vector2(-14,27),Vector2(28.0*combat.mouse_charge[slot]/360.0,3)),VisualTheme.VIOLET)
		if evolution>1 and sprite_bank.paint(self,stage_id+"_s"+str(evolution),companion_state,companion_tick if motion else 0,pos,size,Color(costume,opacity),lean):
			continue
		_draw_object(stage_id,companion_state,fallback,tint,pos,size,companion_tick if motion else 0,Color(costume,opacity),lean)
	if not idle and combat.active("capy_shield"):
		draw_arc(player_position,36.0,0,TAU,36,Color("#8CE1D1"),3,true)

func _draw_combat() -> void:
	var motion := bool(profile.data["motion"])
	for shot in combat.shots:
		ProjectileArt.paint(self,sprite_bank,shot,combat.ticks,motion)
	for enemy in combat.enemies:
		var p: Vector2 = enemy["pos"]
		if enemy.has("aim"):
			var aim: Vector2 = enemy["aim"]
			draw_dashed_line(p,p.move_toward(aim,100),Color("#FFAA76"),2,5)
			draw_arc(p,28,0,TAU,24,Color("#FFCA9A"),2,true)
		var radius: float = enemy["radius"]
		var color := Color("#91E7A9") if enemy["kind"] == "bonus" else (Color("#e88c75") if bool(enemy["reward"]) else Color("#bb8ce8"))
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
		if not CommonEnemyArt.paint(self, enemy, p, radius, run.ticks - int(enemy.get("born", 0)), motion):
			_draw_object(enemy_id,state,enemy_id,color,p,Vector2.ONE*radius*2.35,elapsed if motion else 0,Color.WHITE,Pose.bank(0.0, 0, elapsed + roundi(p.x), motion))
		if hit_ticks > 0 and bool(profile.data["visual_effects"]):
			var at := p + Vector2(radius * 0.43, radius * 0.36)
			FantasyArt.glint(self, at, 2.0 + hit_ticks * 1.25, Color("#FFF4C7", 0.92))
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
		MeteorArt.paint(self, p, radius, combat.ticks, bool(profile.data.get("motion", true)) and bool(profile.data.get("visual_effects", true)))
	for drop in combat.drops:
		var p: Vector2=drop["pos"]
		var kind:=str(drop.get("kind","coin"))
		if kind == "bonus_coin":
			kind = "coin"
		var size:=Vector2.ONE*(22 if kind=="coin" else 44)
		if Combat.GEM_DROPS.has(kind):
			var gem := sprite_bank.approved_pose(Combat.GEM_DROPS[kind], int(drop.get("pose", 0)))
			if gem != null:
				draw_texture_rect(gem, Rect2(p - size * 0.5, size), false)
				continue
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
		var color:=Color("#3395BB") if kind=="ice_spire" else (Color("#d691fb") if kind=="vortex" else Color("#ff8b91"))
		if not sprite_bank.paint(self,"fx_"+kind,"tell" if left>0 else "active",int(zone.get("total_delay",0))-left if left>0 else run.ticks,pos,Vector2.ONE*r*2):
			draw_circle(pos,r,Color(color,0.09 if left>0 else 0.36))
			draw_arc(pos,r,-PI*0.5,-PI*0.5+TAU*(1.0-float(left)/maxf(1.0,float(zone.get("total_delay",left)))),36,color,3,true)
	if combat.boss_recovery>0 and combat.boss_recovery<=Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS and not combat.fallen_boss.is_empty():
		var recovery_age:=Combat.BOSS_RECOVERY_TICKS-Combat.BOSS_DEATH_TICKS-combat.boss_recovery
		var chest_state:="open" if recovery_age>=12 else "idle"
		var chest_pos: Vector2=combat.fallen_boss["pos"]
		sprite_bank.paint(self,"boss_chest",chest_state,recovery_age,chest_pos,Vector2(86,86),Color(1,1,1,clampf(combat.boss_recovery/18.0,0.0,1.0)))
	if not combat.boss.is_empty() and combat.original_roster:
		_draw_roster_boss()
	elif not combat.boss.is_empty():
		var b: Dictionary = combat.boss
		var p: Vector2 = b["pos"]
		var colors: Dictionary={"spread":"#d7a66c","arc":"#cb8aed","split":"#79c9a8","summon":"#9f8be9","ice":"#83d8f3","freeze":"#b3c8ff","mechanical":"#d69c77","labyrinth":"#edbf71"}
		var tint:=Color(colors.get(str(b["pattern"]),"#e9a6b4"))
		if int(b.get("flash",0))>0 and bool(profile.data["visual_effects"]):
			tint = tint.lightened(0.18)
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
			_draw_boss_health(bar_pos, ratio, int(b["phase"]))
			if state=="phase_transition":
				_center_text("SECOND PHASE",p.y+Combat.BOSS_SIZE*0.48+32,17,Color("#ffdfad"))
				if bool(profile.data["visual_effects"]) and bool(profile.data["motion"]):
					draw_arc(p, 142 + elapsed * 2, 0, TAU, 54,
						Color(tint, 0.62 * (1.0 - float(elapsed) / Combat.BOSS_PHASE_TICKS)), 3, true)
			elif bool(b["warning"]):
				draw_arc(p,Combat.BOSS_SIZE*0.53,-PI,0,48,Color("#ffab83"),3,true)
				if pattern=="labyrinth":
					for lane in range(6):
						if lane!=int(b["lane"]):
							draw_rect(Rect2(13+lane*80,420,54,434),Color(1.0,0.52,0.32,0.15))
				elif pattern=="freeze":
					var gap := 4 if int(b["attack_side"])<0 else 1
					for lane in range(6):
						if absi(lane-gap)>1:
							draw_rect(Rect2(19+lane*80,445,42,409),Color(0.33,0.55,0.86,0.13))
				elif pattern in ["spread","split","mechanical","summon"]:
					draw_dashed_line(p+Vector2(0,76),b["target"],Color(1,0.66,0.43,0.72),2.0,10.0)
	elif combat.boss_alert>0:
		var upcoming := combat.upcoming_boss_name()
		var tone := Color("#F0BD7A")
		if combat.original_roster:
			var spec := combat.boss_spec(combat._boss_slot())
			tone = Elements.color(spec["element"])
			upcoming += "   ·   Weak to " + Elements.label(str(spec["weakness"]))
		_boss_banner("Boss approaching", upcoming, 280.0, tone)
	elif combat.boss_recovery>0:
		var elapsed:=Combat.BOSS_RECOVERY_TICKS-combat.boss_recovery
		var fallen:=combat.fallen_boss
		if elapsed<Combat.BOSS_DEATH_TICKS and not fallen.is_empty():
			var t:=float(elapsed)/Combat.BOSS_DEATH_TICKS
			var p: Vector2=fallen["pos"]
			var id:="boss_"+str(fallen["pattern"])
			var shake:=Vector2(sin(elapsed*2.0)*8*(1-t),-t*22) if motion else Vector2.ZERO
			var tint:=FlightFX.boss_victory_tint(str(fallen["pattern"]))
			if combat.original_roster:
				RosterArt.boss(self, sprite_bank, fallen["spec"], "death", elapsed, p + Vector2(0,-t*20) if motion else p, motion, 1.0-t)
			else:
				_draw_object(id,"death",id,tint,p+shake,Vector2.ONE*Combat.BOSS_SIZE*(1.0+t*0.17),elapsed,Color(1,1,1,1-t))
			if bool(profile.data["visual_effects"]):
				FlightFX.boss_destruction(self,p,str(fallen["pattern"]),elapsed,Combat.BOSS_DEATH_TICKS,motion)
		else:
			_boss_banner("BOSS DEFEATED",combat.last_boss_name,250.0,Color("#f8d375"))

func _draw_roster_boss() -> void:
	var unit := combat.boss
	var spec: Dictionary = unit["spec"]
	var point: Vector2 = unit["pos"]
	var motion := bool(profile.data["motion"])
	var timeline: Dictionary = unit.get("special", {})
	var phase := int(unit["phase"])
	var state: String = {"track":"tell","lock":"tell","active":"attack","recover":"recovery"}.get(timeline.get("state",""), "idle")
	var age := int(timeline.get("age", combat.boss_ticks))
	var tint := Elements.color(spec["element"])
	if combat.boss_entry > 0:
		state = "enter"
		age = Combat.BOSS_ENTRY_TICKS - combat.boss_entry
	elif combat.boss_phase_shift > 0:
		state = "phase_transition"
		age = Combat.BOSS_PHASE_TICKS - combat.boss_phase_shift
	var visual_fx := bool(profile.data["visual_effects"])
	if state == "idle" and int(unit.get("flash", 0)) > 0 and visual_fx:
		state = "hit"
		age = 5 - int(unit["flash"])
	RosterArt.telegraph(self, sprite_bank, unit, field_bounds, motion, visual_fx)
	RosterArt.boss(self, sprite_bank, spec, state, age, point, motion)
	RosterArt.foreground_attack(self, unit)
	var fired_age := combat.boss_ticks - int(unit.get("normal_fired_at", -30))
	if combat.boss_phase_shift == 0 and fired_age >= 0 and fired_age < 10 and combat.boss_targetable():
		var origin: Vector2 = unit["normal_origin"]
		var fade := 1.0 - fired_age / 10.0
		draw_arc(origin, 13.0 + fired_age * 0.5, 0, TAU, 20, Color(tint.darkened(0.28), fade * 0.65), 2, true)
	if combat.boss_entry > 0:
		_boss_banner(str(unit["name"]), "Weak to " + Elements.label(str(spec["weakness"])), 530.0, tint)
	elif not combat.boss_targetable():
		if timeline.get("state") in ["track","lock","active"]:
			_center_text(str(spec["signature"]), 176.0, 19, VisualTheme.TEXT)
	else:
		var bar := Vector2(clampf(point.x - 91.0, 17.0, 281.0), clampf(point.y + float(unit["radius"]) + 16, 113, 816))
		_draw_boss_health(bar, float(unit["hp"]) / float(unit["max_hp"]), phase, 182.0)
		if state == "phase_transition":
			_center_text("Second phase", bar.y + 38, 18, VisualTheme.TEXT)
		elif state == "tell":
			_center_text(str(spec["signature"]), bar.y + 38, 18, VisualTheme.TEXT)

func _draw_hostile() -> void:
	for bullet in combat.hostile:
		var p: Vector2=bullet["pos"]
		var r:=float(bullet["radius"])
		var velocity: Vector2=bullet["vel"]
		var kind:=str(bullet.get("kind","hostile"))
		var size:=Vector2.ONE*r*2.5
		var elapsed:=600-int(bullet["life"])
		if sprite_bank.paint(self,"projectile_"+kind,"flight",elapsed,p,size,Color.WHITE,velocity.angle()-PI*0.5):
			continue
		if combat.original_roster and RosterArt.projectile(self, kind, p, velocity, r):
			continue
		if kind!="hostile" and sprite_bank.paint(self,"projectile_hostile","flight",elapsed,p,size,Color.WHITE,velocity.angle()-PI*0.5):
			continue
		var colors:={"frost":"#4DAFCB","frost_wall":"#548BDD","ice_seed":"#4DAFCB","solar":"#f7cf83","arc":"#e8abff","missile":"#ff9e77","spark":"#f3d58e"}
		var tint:=Color(colors.get(kind,"#ff887f"))
		draw_line(p-velocity.normalized()*r*2.5,p,Color(tint,0.4),r,true)
		draw_circle(p, r + 1.9, Color("#462446"), true, -1, true)
		draw_circle(p, r, tint, true, -1, true)
		draw_circle(p,r*0.48,Color("#fff3d8"))

func _draw_boss_health(at: Vector2, amount: float, phase: int, width: float = 240.0) -> void:
	var trim := Color("#D5AE82")
	draw_rect(Rect2(at - Vector2(3, 4), Vector2(width + 6, 17)), trim)
	draw_rect(Rect2(at - Vector2(1, 2), Vector2(width + 2, 13)), Color("#392C51"))
	draw_rect(Rect2(at, Vector2(width * maxf(amount, feedback.boss_display_hp), 9)), Color("#DAA1BB"))
	if amount > 0.0:
		FantasyArt.wash(self, Rect2(at, Vector2(width * amount, 9)),
			Color("#FCC0B1") if phase == 2 else Color("#E4C4FF"),
			Color("#CD6974") if phase == 2 else Color("#A675DA"))
	draw_line(at + Vector2(width * 0.5, 0), at + Vector2(width * 0.5, 9), Color("#FAE7DA"), 1, true)
	for offset in [0.0, width]:
		FantasyArt.diamond(self, at + Vector2(offset, 4.5), 8, trim, 0.7)
		FantasyArt.diamond(self, at + Vector2(offset, 4.5), 4, Color("#814C82"), 0.7)

func _center_text(value: String, y: float, font_size: int, color: Color) -> void:
	var font := VisualTheme.display_font()
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var point := Vector2((480 - width) * 0.5, y)
	draw_string_outline(font, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color(VisualTheme.NIGHT, color.a))
	draw_string(font, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _boss_banner(heading: String, sub: String, y: float, color: Color) -> void:
	var tint := color.lerp(VisualTheme.TEXT, 0.58)
	var points := PackedVector2Array([Vector2(47, y - 7), Vector2(74, y - 33), Vector2(406, y - 33),
		Vector2(433, y - 7), Vector2(406, y + 30), Vector2(74, y + 30), Vector2(47, y - 7)])
	draw_colored_polygon(points.slice(0, 6), Color("#29344F", 0.87))
	draw_polyline(points, Color(tint, 0.68), 1.5, true)
	for x in [64, 416]:
		FantasyArt.diamond(self, Vector2(x, y - 3), 7, tint, 0.74)
	_center_text(heading, y - 4, 22, tint)
	_center_text(sub, y + 18, 16, VisualTheme.TEXT)

func _draw_results_crew() -> void:
	_clear_children(results_crew)
	for slot in [-1, 0, 1]:
		var guardian: bool = slot < 0
		var id := combat.character_id if guardian else str(combat.pet_ids[slot]) if slot < combat.pet_ids.size() else ""
		if id.is_empty():
			continue
		var spec := Catalog.character(id) if guardian else Catalog.pet(id)
		var column := VBoxContainer.new()
		column.custom_minimum_size.x = 106
		column.add_theme_constant_override("separation", 2)
		results_crew.add_child(column)
		var picture := TextureRect.new()
		picture.custom_minimum_size = Vector2(72, 65)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture = _character_texture(spec, not guardian, 1 if guardian else combat.companion_stage(slot))
		column.add_child(picture)
		_detail_label(column, str(spec["name"]), 14)
		if not guardian and not online_run and trial_slot < 0:
			_detail_label(column, "+%d XP" % int(earned_crew_xp.get(slot, 0)), 12)

func _settle_run() -> void:
	earned_crew_xp.clear()
	if lab!=null:
		return
	if trial_slot>=0:
		settlement_ok=profile.record_trial(trial_slot,combat.boss_damage,combat.bosses_defeated>0)
		return
	var old_xp: Array[int] = []
	for uid in run_instances:
		old_xp.append(int(profile.data["crew_instances"].get(uid, {}).get("xp", 0)))
	settlement_ok = profile.settle(run_id,combat.score,combat.coins,combat.energy,combat.assisted,combat.character_id,combat.pet_ids,combat.wave,combat.ticks,recorder.export_run(combat) if combat.practice_boost.is_empty() and revive.revived==0 and bool(profile.data["record_replay"]) else {},_flight_stats())
	if settlement_ok:
		for slot in range(run_instances.size()):
			var saved_xp := int(profile.data["crew_instances"].get(run_instances[slot], {}).get("xp", 0))
			earned_crew_xp[slot] = maxi(0, saved_xp - old_xp[slot])
		aime_metrics.record("settlement_completed")
	_refresh_wallet()

func _build_menu() -> void:
	for node in [$HUD/Title,state_label,action_button,hint]:
		node.theme = mobile_theme
	action_button.pressed.connect(func() -> void: action_button.release_focus())
	VisualTheme.primary(action_button)
	_build_continuation_panel()
	home_panel = IdleField.new()
	home_panel.theme = mobile_theme
	$HUD.add_child(home_panel)
	home_panel.bank = sprite_bank
	home_panel.setup([_open_store,_open_events,_open_characters,_open_ranks,_open_quests,_open_raids],
		_open_player_profile,_open_settings)
	player_button = home_panel.profile_button
	recovery_status = Label.new()
	recovery_status.theme = mobile_theme
	recovery_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recovery_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recovery_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	$HUD.add_child(recovery_status)
	results_panel = PanelContainer.new()
	results_panel.theme = mobile_theme
	$HUD.add_child(results_panel)
	var results_box := VisualTheme.frame(Color("#FFF0D0"), Color("#BB9354"), 23)
	results_box.content_margin_top = 22
	results_panel.add_theme_stylebox_override("panel", results_box)
	var results := VBoxContainer.new()
	results.alignment = BoxContainer.ALIGNMENT_CENTER
	results_panel.add_child(results)
	results_title = _detail_label(results, "", 28)
	VisualTheme.heading(results_title)
	results_score = _detail_label(results, "", 46)
	VisualTheme.heading(results_score)
	results_crew = HBoxContainer.new()
	results_crew.alignment = BoxContainer.ALIGNMENT_CENTER
	results.add_child(results_crew)
	results_label = _detail_label(results, "", 17)
	return_button = Button.new()
	return_button.text = "Return Home"
	return_button.theme = mobile_theme
	VisualTheme.quiet(return_button)
	return_button.pressed.connect(_leave_flight)
	$HUD.add_child(return_button)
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
	for caption in ["Guardian"]:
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
	_setting_heading(settings,"Notifications")
	var notifications := CheckButton.new()
	notifications.text = "Game reminders"
	notifications.button_pressed = bool(profile.data["reminders"])
	notifications.toggled.connect(func(enabled: bool) -> void:
		if not profile.set_preference("reminders",enabled):
			notifications.set_pressed_no_signal(bool(profile.data["reminders"]))
		elif not enabled:
			_clear_reminders()
	)
	settings.add_child(notifications)
	for entry in [["expeditions","Expedition completion"],["rewards","Available rewards"],["raids","Raids"],
		["events","Events"],["announcements","Announcements"]]:
		var kind: String = entry[0]
		var toggle := CheckButton.new()
		toggle.text = entry[1]
		toggle.button_pressed = bool(profile.data["reminder_categories"].get(kind,true))
		toggle.toggled.connect(func(enabled: bool) -> void:
			if not profile.set_reminder_category(kind,enabled):
				toggle.set_pressed_no_signal(not enabled)
			elif not enabled:
				_clear_reminder_category(kind)
		)
		settings.add_child(toggle)
	if Reminders.android_available():
		_menu_button(settings,"Android notification permission",Reminders.request_android_permission)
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
	var mode := CheckButton.new()
	mode.text = "Assist flight"
	mode.button_pressed = bool(profile.data["assist"])
	mode.toggled.connect(func(enabled: bool) -> void:
		if profile.set_preference("assist",enabled):
			assist_picker.set_pressed_no_signal(enabled)
		else:
			mode.set_pressed_no_signal(bool(profile.data["assist"]))
	)
	settings.add_child(mode)
	_menu_button(settings,"Tutorial & controls",_open_guide)
	_menu_button(settings,"Redeem Code",_open_redeem)
	_setting_heading(settings,"App information")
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
	online_panel.journal_changed.connect(func() -> void:
		_after_equip()
		_refresh_identity()
	)
	online_panel.account_authenticated.connect(_finish_entry)
	online_panel.session_changed.connect(_account_notice_changed)
	online_panel.activity_received.connect(_notify_online_activity)
	online_panel.client.completed.connect(_online_action_finished)
	online_panel.client.completed.connect(_market_completed)
	_build_market_dialogs()
	online_panel.destination_updated.connect(_update_feed)
	online_panel.challenge_ready.connect(_start_online)
	online_panel.policy_envelope.connect(_receive_policy)
	if policy_store.configured():
		online_panel.enable_policy_refresh()
	status_dialog=AcceptDialog.new()
	status_dialog.title="Flight records"
	status_dialog.theme=mobile_theme
	$HUD.add_child(status_dialog)
	_build_island_screens()
	purchase_dialog=ConfirmationDialog.new()
	purchase_dialog.title="Confirm purchase"
	purchase_dialog.theme=mobile_theme
	purchase_dialog.confirmed.connect(_purchase_confirmed)
	$HUD.add_child(purchase_dialog)
	attack_dialog = AcceptDialog.new()
	attack_dialog.title = "Attack preview"
	attack_dialog.theme = mobile_theme
	$HUD.add_child(attack_dialog)
	attack_preview = AttackPreview.new()
	attack_preview.bank = sprite_bank
	attack_preview.custom_minimum_size = Vector2(350, 360)
	attack_dialog.add_child(attack_preview)
	evolution_dialog = ConfirmationDialog.new()
	evolution_dialog.title = "Companion evolution"
	evolution_dialog.ok_button_text = "Evolve"
	evolution_dialog.theme = mobile_theme
	evolution_dialog.wrap_controls = false
	$HUD.add_child(evolution_dialog)
	evolution_content = VBoxContainer.new()
	evolution_dialog.add_child(evolution_content)
	evolution_dialog.confirmed.connect(_confirm_evolution)
	reveal_dialog=AcceptDialog.new()
	reveal_dialog.theme=mobile_theme
	reveal_dialog.ok_button_text="Continue"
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
	guide_dialog=AcceptDialog.new()
	guide_dialog.title="Learn to fly"
	guide_dialog.theme=mobile_theme
	guide_dialog.wrap_controls = false
	$HUD.add_child(guide_dialog)
	var lessons := VBoxContainer.new()
	guide_dialog.add_child(lessons)
	_detail_label(lessons,"Drag in the middle to take flight. Your Guardian fires automatically.",17)
	_menu_button(lessons,"Replay flight training",func() -> void:
		guide_dialog.hide()
		_show_training()
	)
	_detail_label(lessons,"Tap an island to open it. Tap your left or right companion to inspect it.",16)
	_menu_button(lessons,"Guardians · locate upgrades",func() -> void:
		guide_dialog.hide()
		_open_characters()
		_open_guardian_detail(profile.flight_guardian())
	)
	_menu_button(lessons,"Companions · equipment and evolution",func() -> void:
		guide_dialog.hide()
		_open_characters()
		_switch_collection(1)
	)
	_menu_button(lessons,"Mystic Fruit · see where to find it",func() -> void:
		guide_dialog.hide()
		_open_inventory()
	)
	_menu_button(lessons,"Special ability demo · Mouse",func() -> void:
		guide_dialog.hide()
		_open_companion_detail("mouse")
		_show_attack("","mouse",1,1)
	)
	tutorial_tip=Label.new()
	tutorial_tip.theme=mobile_theme
	tutorial_tip.position=Vector2(22,103)
	tutorial_tip.size=Vector2(436,52)
	tutorial_tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tutorial_tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tutorial_tip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tutorial_tip.add_theme_constant_override("outline_size",6)
	tutorial_tip.add_theme_color_override("font_outline_color",VisualTheme.TEXT)
	$HUD.add_child(tutorial_tip)
	tutorial_skip=Button.new()
	tutorial_skip.theme=mobile_theme
	tutorial_skip.text="Skip training"
	tutorial_skip.position=Vector2(23,787)
	tutorial_skip.size=Vector2(136,45)
	tutorial_skip.pressed.connect(_skip_flight_lesson)
	$HUD.add_child(tutorial_skip)
	_build_entry_and_profile()
	leave_flight=Button.new()
	leave_flight.theme=mobile_theme
	leave_flight.text="End flight"
	leave_flight.position=Vector2(24,768)
	leave_flight.size=Vector2(432,48)
	leave_flight.pressed.connect(_leave_flight)
	$HUD.add_child(leave_flight)
	flight_hud=FlightHUD.new()
	flight_hud.position=Vector2(12,9)
	flight_hud.size=Vector2(456,89)
	flight_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	flight_hud.visible=false
	$HUD.add_child(flight_hud)
	flight_hud.avatar_texture=player_button.icon
	flight_hud.coin_texture=sprite_bank.approved_drop("coin")
	skill_button=Button.new()
	skill_button.theme=mobile_theme
	skill_button.theme_type_variation = &"ArcadeViolet"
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

func _build_entry_and_profile() -> void:
	welcome_dialog=AcceptDialog.new()
	welcome_dialog.title="Welcome to Above All"
	welcome_dialog.theme=mobile_theme
	# These dialogs have explicit popup sizes and wrap text once laid out.
	welcome_dialog.wrap_controls = false
	welcome_dialog.dialog_autowrap = true
	welcome_dialog.dialog_text="Play offline as a guest, or sign in for online ranks and raids. Guest progress stays on this device."
	welcome_dialog.ok_button_text="Continue as Guest"
	welcome_dialog.add_button("Sign in / Sign up",true,"account")
	welcome_dialog.confirmed.connect(_finish_entry)
	welcome_dialog.custom_action.connect(_welcome_action)
	$HUD.add_child(welcome_dialog)
	player_dialog=AcceptDialog.new()
	player_dialog.title="Player profile"
	player_dialog.theme=mobile_theme
	player_dialog.wrap_controls = false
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
	if not online_panel.player_id.is_empty():
		profile_status.text += "
Player ID "+online_panel.player_id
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
	_refresh_wallet()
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
	if flight_hud!=null:
		flight_hud.avatar_texture=texture
		flight_hud.queue_redraw()

func _emblem_texture(id: String) -> Texture2D:
	var guardian:=Catalog.character(id)
	return sprite_bank.object_texture("guardian_"+str(guardian["id"]),"idle",Color(guardian["color"]),0,str(guardian["id"]))

func _set_emblem(id: String) -> void:
	var updated := profile.profile_for_sync()
	updated["emblem"] = id
	updated["avatar_png"] = ""
	if profile.apply_online_profile(updated):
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

func _tracks_flight() -> bool:
	return not online_run and trial_slot < 0 and tutorial == null and lab == null

func _checkpoint_flight() -> bool:
	if not profile.checkpoint_flight(run_id, combat.coins, combat.score, combat.wave, combat.ticks,
			combat.character_id, combat.assisted, combat.bonus_spent, Replay.ruleset_for(combat), combat.bosses_defeated):
		return false
	last_coin_checkpoint = combat.coins
	return true

func _leave_flight() -> void:
	if profile.data["active_flight"].get("id") == run_id:
		if not _checkpoint_flight() or not profile.terminate_flight():
			recovery_blocked = true
			hud_notice = "Could not save the flight. Recover the journal to retry."
	elif tutorial == null and not profile.discard_continuation(run_id):
		recovery_blocked = true
	revive.finish("declined")
	tutorial=null
	run.reset()
	position = field_origin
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
	if _current_screen() != "quests" and not _save_loadout():
		menu_message.text="Choose an available Guardian and distinct companions, or leave a slot empty."
		_open_crew()
		return
	if _current_screen() == "quests":
		_draw_quests()
	_refresh_wallet()
	queue_redraw()
	_preview_changed(0)

func _mode_changed(_enabled: bool) -> void:
	_preview_changed(0)

func _layout_field() -> void:
	var logical_size := get_viewport_rect().size
	field_origin = (logical_size - WORLD_SIZE) * 0.5
	position = field_origin
	$HUD.offset = field_origin
	field_bounds = Rect2(-field_origin, logical_size)
	safe_bounds = field_bounds
	if OS.has_feature("mobile"):
		var reported := Rect2(DisplayServer.get_display_safe_area())
		if reported.has_area():
			var logical := get_viewport().get_screen_transform().affine_inverse() * reported
			var clipped := field_bounds.intersection(Rect2(logical.position - field_origin, logical.size))
			if clipped.has_area():
				safe_bounds = clipped
	_apply_safe_layout()

func _apply_safe_layout() -> void:
	home_panel.layout(safe_bounds)
	for page in island_screens.values():
		page.layout(field_bounds, safe_bounds)
		var hero := page.body.get_node_or_null("GuardianArtwork") as Control
		if hero != null:
			_size_guardian_artwork(hero, page.scroll.size)
	flight_hud.position = Vector2(maxf(safe_bounds.position.x + 12, 12),safe_bounds.position.y + 10)
	flight_hud.size.x = minf(456.0, safe_bounds.end.x - flight_hud.position.x - 12.0)
	flight_hud.queue_redraw()
	var center := safe_bounds.get_center().x
	var bottom := safe_bounds.end.y
	continuation_panel.position = Vector2(center - 216, safe_bounds.get_center().y - 117)
	results_panel.position = Vector2(center - 198, safe_bounds.get_center().y - 222)
	results_panel.size = Vector2(396, 371)
	action_button.position = Vector2(center - 166, bottom - 175)
	action_button.size = Vector2(332, 54)
	return_button.position = Vector2(center - 166, bottom - 110)
	return_button.size = Vector2(332, 49)
	recovery_status.position = Vector2(center - 220, bottom - 48)
	recovery_status.size = Vector2(440, 40)
	leave_flight.position = Vector2(safe_bounds.position.x + 10, bottom - 50)
	leave_flight.size = Vector2(111, 44)
	tutorial_tip.position = Vector2(center - 218, safe_bounds.position.y + 90)
	tutorial_skip.position = Vector2(safe_bounds.position.x + 23, bottom - 65)
	skill_button.position = Vector2(safe_bounds.end.x - 102, bottom - 96)
	queue_redraw()

func _open_settings() -> void:
	settings_dialog.popup_centered(Vector2i(426,630))

func _setting_heading(parent: VBoxContainer,caption: String) -> void:
	var label:=Label.new()
	label.text=caption
	VisualTheme.heading(label)
	label.add_theme_color_override("font_color",VisualTheme.VIOLET)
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

func _sync_idle_notice() -> void:
	var on_home := run.phase == RunState.Phase.READY and screen_stack.is_empty()
	var active := Time.get_ticks_msec()<reminder_until
	recovery_status.text = hud_notice if not hud_notice.is_empty() else (reminder_text if active else "")
	recovery_status.visible = on_home and not recovery_status.text.is_empty()

func _check_local_reminders(now: int) -> void:
	if lab!=null or not bool(profile.data["reminders"]):
		return
	var quest: Dictionary = profile.data["quest"]
	if not quest.is_empty() and now>=int(quest.get("due",0)):
		if _show_reminder("expedition:"+str(quest["due"]),"Expedition complete","Your crew has returned. Collect rewards in Quests.","expeditions"):
			return
	for milestone in Profile.MILESTONES:
		if not profile.data["milestones"].has(milestone["id"]) and profile.milestone_value(milestone["metric"])>=int(milestone["goal"]):
			if _show_reminder("milestone:"+str(milestone["id"]),"Reward ready",str(milestone["title"]),"rewards"):
				return

func _notify_online_activity(kind: String,items: Array) -> void:
	if not bool(profile.data["reminders"]):
		return
	var scope: String = online_panel.client.session_scope()
	if scope.is_empty():
		return
	for item in items:
		var name := str(item.get("title",""))
		var category := "announcements" if kind=="events" and item.get("config",{}).get("kind","")=="announcement" else kind
		if kind=="raids" and int(item.get("hp",0))==0 and int(item.get("your_damage",0))>0 and not bool(item.get("claimed",false)):
			if _show_reminder(scope+":claim:"+str(item["id"]),"Raid reward ready",name,"raids"):
				return
		elif kind=="events" or bool(item.get("open",false)):
			if _show_reminder(scope+":"+kind+":"+str(item["id"])+":"+str(item.get("ends_at","")),
				("Announcement" if item.get("config",{}).get("kind","")=="announcement" else "Event is open") if kind=="events" else "Raid is open",name,category):
				return

func _show_reminder(key: String, subject: String, message: String, kind: String) -> bool:
	if not profile.reminder_enabled(kind) or not profile.acknowledge_notice(key):
		return false
	reminder_text = subject + " · " + message
	reminder_until = Time.get_ticks_msec() + 8000
	reminder_kind = kind
	_sync_idle_notice()
	Reminders.send_android(Reminders.CATEGORIES[kind],subject,message)
	return true

func _clear_reminders() -> void:
	for kind in Reminders.CATEGORIES:
		_clear_reminder_category(kind)

func _clear_reminder_category(kind: String) -> void:
	Reminders.cancel_android(Reminders.CATEGORIES[kind])
	if reminder_kind == kind:
		reminder_kind = ""
		reminder_until = 0
		_sync_idle_notice()

func _account_notice_changed() -> void:
	_refresh_lobby_status()
	online_feeds.clear()
	feed_errors.clear()
	online_action_messages.clear()
	var page := _current_screen()
	if ONLINE_ROUTES.has(page):
		_draw_online_screen(page)
		_queue_feed(page)
	if online_panel.client.token.is_empty():
		for kind in Reminders.REMOTE_CATEGORIES:
			_clear_reminder_category(kind)

func _refresh_lobby_status() -> void:
	var ready := false
	var quest: Dictionary = profile.data["quest"]
	if not quest.is_empty() and float(quest.get("due", INF)) <= Time.get_unix_time_from_system():
		ready = true
	for spec in Profile.MILESTONES:
		if not profile.data["milestones"].has(spec["id"]) and profile.milestone_value(spec["metric"]) >= int(spec["goal"]):
			ready = true
	if not ready:
		var now := int(Time.get_unix_time_from_system())
		ready = Profile.PERIOD_OBJECTIVES.any(func(goal: Dictionary) -> bool:
			return goal["id"]!="daily_gift" and bool(profile.objective_status(goal,now)["ready"]))
	var island := home_panel.islands[4]
	island.has_reward = ready
	island.queue_redraw()

func _preview_changed(_index: int) -> void:
	queue_redraw()

func _selected_id(picker: OptionButton) -> String:
	if picker.selected < 0:
		return ""
	return str(picker.get_item_metadata(picker.selected))

func _rebuild_pickers(keep_selection: bool = true) -> void:
	var previous_character := _selected_id(character_picker)
	if previous_character.is_empty() or not keep_selection:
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
		var previous := _selected_id(picker) if keep_selection and picker.item_count > 0 else str(profile.data["equipped_instances"][i])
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
	if home_panel == null:
		return
	_refresh_lobby_status()
	idle_guardian = profile.flight_guardian()
	idle_pets = profile.flight_families()
	idle_stages = profile.equipped_combat_stages()
	var historical := maxi(int(profile.data["prior_collection_best"]),int(profile.data["legacy_best"]))
	player_button.text = "%s
Best %d" % [profile.data["local_name"],maxi(historical,int(profile.data["best"]))]
	var coins := str(profile.data["coins"])
	home_panel.coin_label.text = coins
	home_panel.coin_label.accessibility_name = coins + " coins"
	home_panel.coin_label.add_theme_font_size_override("font_size", 14 if coins.length() > 8 else 18)
	for page in island_screens.values():
		if page.balance.visible:
			page.balance.text = coins
			page.balance.accessibility_name = coins + " coins"
			page.balance.add_theme_font_size_override("font_size", 13 if coins.length() > 8 else 16)

func _start_free_flight() -> void:
	start_run(next_seed)
	next_seed+=1

func _open_guide() -> void:
	settings_dialog.hide()
	guide_dialog.popup_centered(Vector2i(414,460))

func _show_training() -> void:
	settings_dialog.hide()
	start_run(DEFAULT_SEED,-1,true)

func _skip_flight_lesson() -> void:
	if profile.set_preference("seen_training",true):
		_leave_flight()
	else:
		_notice("Could not save the tutorial setting.")

func _finish_tutorial(completed: bool) -> void:
	_leave_flight()
	if completed and profile.set_preference("seen_training",true):
		_open_guide()
	elif completed:
		_notice("Training complete. The journal could not save completion.")
	else:
		_notice("Training ended. Drag to try again, or replay training from Settings.")

func _process(delta: float) -> void:
	if run.phase == RunState.Phase.READY:
		var animate := screen_stack.is_empty() and bool(profile.data["motion"])
		for island in home_panel.islands:
			island.motion = animate
		if animate:
			idle_ticks += delta * 60.0
			flight_scroll += delta * 10.8
			queue_redraw()
		var seconds := int(Time.get_unix_time_from_system())
		if seconds != idle_checked_at:
			idle_checked_at = seconds
			_refresh_lobby_status()
			_check_local_reminders(seconds)
			if screen_stack.is_empty() and bool(profile.data["reminders"]):
				online_panel.poll_activity(seconds)
			_sync_idle_notice()
	if perf_enabled and Time.get_ticks_msec()-perf_since>=5000:
		_report_perf()
	if run.phase==RunState.Phase.DEFEAT_PENDING:
		_poll_continuation()
	_request_visible_feed()
	if _current_screen() == "quests" and is_instance_valid(quest_timer) and is_instance_valid(quest_claim):
		var now:=int(Time.get_unix_time_from_system())
		if now != quest_refresh_at:
			quest_refresh_at = now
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
	_push_screen("quests")

func _draw_quests() -> void:
	var page := island_screens["quests"]
	var offset := page.scroll.scroll_vertical
	quest_timer = null
	quest_claim = null
	_clear_children(quest_items)
	var active: Dictionary = profile.data["quest"]
	var expedition := page.card(quest_items, Color("#DDEDDD"))
	page.section(expedition, "Expedition")
	if active.is_empty():
		var crew := PackedStringArray([str(Catalog.character(_selected_id(character_picker))["name"])])
		for picker in pet_pickers:
			var unit: Dictionary = profile.data["crew_instances"].get(_selected_id(picker), {})
			if not unit.is_empty():
				crew.append(str(Catalog.pet(unit["family"])["name"]))
		page.label(expedition, "Crew · " + " and ".join(crew))
		_menu_button(expedition, "Choose expedition crew", _open_crew)
		for route in Profile.EXPEDITIONS:
			var spec: Dictionary = Profile.EXPEDITIONS[route]
			var label := "%s · %d min\n%s" % [spec["name"], int(spec["duration"]) / 60, _expedition_rewards(spec)]
			var depart := _menu_button(quest_items, label, _take_quest.bind(str(route)))
			depart.alignment = HORIZONTAL_ALIGNMENT_LEFT
			depart.custom_minimum_size.y = 61
	else:
		var route := str(active.get("route", "patrol"))
		var spec: Dictionary = Profile.EXPEDITIONS.get(route, Profile.EXPEDITIONS["patrol"])
		page.label(expedition, str(spec["name"]), 23)
		page.label(expedition, "Led by %s" % Catalog.character(str(active["character"]))["name"])
		quest_timer = page.label(expedition, "", 19)
		page.label(expedition, _expedition_rewards(spec), 15)
		quest_claim = _menu_button(expedition, "Collect expedition rewards", _take_quest.bind(""))
		VisualTheme.primary(quest_claim)
		_update_quest_timer(int(Time.get_unix_time_from_system()))
	var now := int(Time.get_unix_time_from_system())
	for period in ["daily","weekly"]:
		page.section(quest_items,"Daily objectives" if period=="daily" else "Weekly objectives")
		for goal in Profile.PERIOD_OBJECTIVES:
			if goal["period"] != period:
				continue
			var state := profile.objective_status(goal,now)
			var card := page.card(quest_items)
			page.label(card,str(goal["title"]),17)
			var reward := _expedition_rewards(goal)
			if bool(state["claimed"]):
				page.label(card,"Claimed · "+reward,14)
			elif bool(state["ready"]):
				VisualTheme.primary(_menu_button(card, "Claim " + reward, _claim_period_goal.bind(goal["id"])))
			else:
				_progress_bar(card,mini(int(state["progress"]),int(goal["goal"])),int(goal["goal"]))
				page.label(card,"%d / %d · %s" % [state["progress"],goal["goal"],reward],14)
	var history: Array = profile.data["objectives"].get("history",[])
	if not history.is_empty():
		var lines := PackedStringArray()
		for period in history.duplicate().slice(-8):
			var start := int(period["period"])*86400
			if period["kind"]=="weekly":
				start = (int(period["period"])*7-3)*86400
			lines.append("%s · %s · %d claimed" % [str(period["kind"]).capitalize(),
				Time.get_date_string_from_unix_time(start),period["claimed"].size()])
		_menu_button(quest_items,"Recent objective history",_notice.bind("\n".join(lines)))
	page.section(quest_items, "Milestones")
	for goal in Profile.MILESTONES:
		var card := page.card(quest_items)
		var amount := mini(profile.milestone_value(str(goal["metric"])), int(goal["goal"]))
		var claimed: bool = profile.data["milestones"].has(goal["id"])
		page.label(card, str(goal["title"]), 17)
		_progress_bar(card, amount, int(goal["goal"]))
		var rewards := _expedition_rewards(goal)
		if claimed:
			page.label(card, "Claimed · " + rewards, 14)
		elif amount >= int(goal["goal"]):
			VisualTheme.primary(_menu_button(card, "Claim " + rewards, _claim_milestone.bind(str(goal["id"]))))
		else:
			page.label(card, "%d / %d · %s" % [amount, goal["goal"], rewards], 14)
	page.restore_scroll(offset)

func _expedition_rewards(spec: Dictionary) -> String:
	var reward := PackedStringArray(["%d coins" % int(spec["coins"])])
	if int(spec["eggs"]) > 0:
		reward.append("%d fruit" % int(spec["eggs"]))
	if int(spec.get("energy", 0)) > 0:
		reward.append("%d energy" % int(spec["energy"]))
	return " · ".join(reward)

func _open_trials() -> void:
	_push_screen("trials")

func _draw_trials() -> void:
	_clear_children(trial_items)
	for slot in range(OriginalBosses.ROSTER.size()):
		var boss := OriginalBosses.at(slot)
		var record: Dictionary = profile.data["trials"].get(boss["pattern"], {})
		var detail := "Cleared" if bool(record.get("cleared", false)) else ("Best damage %d" % int(record["damage"]) if record.has("damage") else "Unplayed")
		var button := _menu_button(trial_items, "%s · %s\n%s weakness" % [boss["name"], detail, str(boss["weakness"]).capitalize()], _start_trial.bind(slot))
		button.add_theme_stylebox_override("normal", VisualTheme.frame(Color("#FFF3DD"), Elements.color(boss["element"])))
		var preview := Control.new()
		preview.position = Vector2(10, 6)
		preview.size = Vector2(58, 60)
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.draw.connect(_draw_boss_medallion.bind(preview, boss))
		button.add_child(preview)
		button.text = "              " + button.text.replace("\n", "\n              ")
		button.custom_minimum_size.y = 73
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT

func _draw_boss_medallion(preview: Control, spec: Dictionary) -> void:
	var small := spec.duplicate()
	small["size"] = 21.0
	RosterArt.boss(preview, sprite_bank, small, "idle", 0, preview.size * 0.5, false)

func _start_trial(slot: int) -> void:
	if not _save_loadout():
		menu_message.text = "Choose an available crew."
		_open_crew()
		return
	start_run(next_seed, slot)
	next_seed += 1

func _take_quest(route: String) -> void:
	var now:=int(Time.get_unix_time_from_system())
	if profile.quest_action(now,_selected_id(character_picker),[_selected_id(pet_pickers[0]),_selected_id(pet_pickers[1])],route):
		if route.is_empty():
			_clear_reminder_category("expeditions")
		_rebuild_pickers()
		_refresh_wallet()
		_draw_quests()
	else:
		_notice("Check the selected crew and journal before dispatching.")

func _claim_period_goal(id: String) -> void:
	if profile.claim_objective(id,int(Time.get_unix_time_from_system())):
		_refresh_wallet()
		_draw_quests()
		audio.cue("victory")
	else:
		_draw_quests()

func _claim_milestone(id: String) -> void:
	if profile.claim_milestone(id):
		_clear_reminder_category("rewards")
		audio.cue("victory")
		_refresh_wallet()
		_draw_quests()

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

func _build_island_screens() -> void:
	for entry in [
		["store", "Store", "#FFF0CF", "#87503A", true],
		["characters", "Characters", "#F0E7F7", "#62498A", true],
		["collection", "Collection", "#F0E7F7", "#62498A", true],
		["quests", "Quests", "#E7F1D9", "#365C4E", false],
		["events", "Events", "#F7E5F4", "#7D3D79", false],
		["ranks", "Ranks", "#EDF2EF", "#2D566C", false],
		["raids", "Raids", "#E9E4F3", "#49427A", false],
		["inventory", "Inventory", "#F9EEDC", "#765237", true],
		["fruit", "Mystic Fruit", "#F9EACF", "#87503A", true],
		["detail", "Character", "#F0E7F7", "#62498A", true],
		["trials", "Boss trials", "#E9E4F3", "#49427A", false]
	]:
		var page := IslandScreen.new()
		page.theme = mobile_theme
		page.setup(entry[0], entry[1], Color(entry[2]), Color(entry[3]), entry[4], _back_screen)
		if entry[4]:
			VisualTheme.coin_icon(page.balance, sprite_bank.approved_drop("coin"))
		$HUD.add_child(page)
		island_screens[entry[0]] = page
	var collection := island_screens["collection"].body
	var controls := HBoxContainer.new()
	collection.add_child(controls)
	for caption in ["Guardians", "Companions"]:
		var tab := _menu_button(controls, caption, _switch_collection.bind(collection_sections.size()))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.theme_type_variation = &"ArcadeViolet"
		tab.toggle_mode = true
		collection_sections.append(tab)
	var inventory := _menu_button(controls, "Inventory", _open_inventory)
	VisualTheme.quiet(inventory)
	inventory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	discovery_filter = OptionButton.new()
	discovery_filter.custom_minimum_size.y = 43
	for caption in ["All characters", "Owned", "Locked", "Highest level"]:
		discovery_filter.add_item(caption)
	discovery_filter.item_selected.connect(_filter_collection)
	collection.add_child(discovery_filter)
	collection_items = VBoxContainer.new()
	collection.add_child(collection_items)
	detail_items = island_screens["detail"].body
	quest_items = island_screens["quests"].body
	trial_items = island_screens["trials"].body
	_refresh_screen_icons()

func _refresh_screen_icons() -> void:
	for id in ["store","characters","quests","events","ranks","raids"]:
		var page := island_screens[id]
		page.icon.texture = sprite_bank.exact_texture("icon_"+id,"idle")
		page.icon.visible = page.icon.texture != null

func _current_screen() -> String:
	return "" if screen_stack.is_empty() else screen_stack.back()

func _hide_screen() -> void:
	var id := _current_screen()
	if not id.is_empty():
		var page := island_screens[id]
		screen_offsets[id] = page.scroll.scroll_vertical
		page.hide()

func _push_screen(id: String) -> void:
	if _current_screen() == id:
		return
	_hide_screen()
	var previous := screen_stack.find(id)
	if previous == -1:
		screen_stack.append(id)
	else:
		screen_stack.resize(previous + 1)
	_show_screen()

func _back_screen() -> void:
	if screen_stack.is_empty():
		return
	_hide_screen()
	screen_stack.pop_back()
	_show_screen()

func _close_screens() -> void:
	_hide_screen()
	screen_stack.clear()
	pending_feed = ""

func _show_screen() -> void:
	_clear_input()
	var id := _current_screen()
	pending_feed = ""
	if not id.is_empty():
		var page := island_screens[id]
		page.enter(bool(profile.data["motion"]))
		match id:
			"store": _draw_store()
			"characters": _open_character_detail(showcase_key, showcase_companion)
			"collection": _open_collection()
			"quests": _draw_quests()
			"inventory": _draw_inventory()
			"trials": _draw_trials()
			"events", "ranks", "raids":
				_draw_online_screen(id)
				_queue_feed(id)
		page.restore_scroll(screen_offsets.get(id, 0))
	_sync_hud()
	queue_redraw()

func _open_characters() -> void:
	showcase_key = str(profile.data["character"])
	showcase_companion = false
	_push_screen("characters")

func _showcase_category(pet: bool) -> void:
	var key := profile.flight_guardian()
	if pet:
		key = "mouse"
		for uid in profile.flight_instances():
			if not str(uid).is_empty():
				key = str(uid)
				break
	_open_character_detail(key, pet)

func _open_store() -> void:
	_push_screen("store")
	if not _market_scope().is_empty() and profile.data["market_wallets"].get(_market_scope(),{}).is_empty():
		_refresh_market.call_deferred()

func _open_inventory() -> void:
	_push_screen("inventory")

func _select_store_category(index: int) -> void:
	store_category = index
	island_screens["store"].scroll.scroll_vertical = 0
	_draw_store()

func _draw_store() -> void:
	var page := island_screens["store"]
	var offset := page.scroll.scroll_vertical
	_clear_children(page.body)
	var tabs := GridContainer.new()
	tabs.columns = 3
	page.body.add_child(tabs)
	for index in range(Market.CATEGORIES.size()):
		var tab := _menu_button(tabs, Market.CATEGORIES[index], _select_store_category.bind(index))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.button_pressed = index == store_category
		tab.theme_type_variation = &"ArcadeViolet"
	var inventory := _menu_button(tabs, "Inventory", _open_inventory)
	inventory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	VisualTheme.quiet(inventory)
	if store_category == 0:
		_draw_guardian_cards(page.body)
	elif store_category == 3:
		var feature := page.card(page.body, Color("#FBE7BA"))
		page.picture(feature, sprite_bank.approved_drop("fruit_common"), Vector2(120, 122))
		page.section(feature, "Mystic Fruit")
		page.label(feature, "%d ready to open" % int(profile.data["eggs"]))
		VisualTheme.primary(_menu_button(feature, "Open a fruit", _open_fruit))
		_draw_store_offers(page)
	else:
		_draw_store_offers(page)
	page.restore_scroll(offset)

func _draw_guardian_cards(parent: Control) -> void:
	var grid := GridContainer.new()
	grid.name = "GuardianCards"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	parent.add_child(grid)
	for index in range(Catalog.CHARACTERS.size()):
		var item: Dictionary = Catalog.CHARACTERS[index]
		var id := str(item["id"])
		if not Catalog.guardian_available(id, profile.data["owned"]):
			continue
		var owned: bool = profile.data["owned"].has(id)
		var affinities := Catalog.guardian_elements(id)
		var status := ("Equipped" if id == profile.flight_guardian() else "Owned") if owned else "%d coins" % item["price"]
		var gate := "Best score %d" % Catalog.score_gate(item) if not owned and Catalog.score_gate(item) > 0 else ""
		var card := GuardianCard.new()
		card.setup(_character_texture(item, false, 1, 2), item["name"], Elements.label(affinities[0], affinities[1]),
			status, gate, Elements.color(affinities[0]), Color(item["color"]), index)
		card.pressed.connect(_open_guardian_detail.bind(id))
		grid.add_child(card)

func _draw_store_offers(page: IslandScreen) -> void:
	var goods := page.card(page.body)
	page.label(goods, _market_balance(), 15, page.accent)
	if not market_message.is_empty():
		page.label(goods, market_message)
	_menu_button(goods, "Refresh wallet", _refresh_market)
	var pending: Dictionary = profile.data["market_pending"].get(_market_scope(), {})
	if not pending.is_empty():
		_menu_button(goods, "Retry pending transaction", _retry_market)
	var armed := str(profile.data["armed_boost"])
	if not armed.is_empty():
		page.label(goods, armed.replace("_"," ").capitalize() + " ready for the next free flight.")
	var grid := GridContainer.new()
	grid.name = "MarketOffers"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	page.body.add_child(grid)
	var wallet: Dictionary = profile.data["market_wallets"].get(_market_scope(), {})
	var items: Dictionary = wallet.get("items", {})
	for offer in Market.OFFERS:
		if offer[1] != store_category:
			continue
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(cell)
		var family := str(offer[5]).trim_prefix("companion_")
		var is_companion := str(offer[5]).begins_with("companion_")
		var pet := Catalog.pet(family) if is_companion else {}
		var texture := _character_texture(pet, true, 1) if is_companion else sprite_bank.approved_drop(offer[5])
		var details := "Single flight"
		if offer[1] == 1:
			details = Elements.label(Elements.normalize(pet["element"]))
		elif offer[1] == 2:
			details = "Cosmetic skin"
		elif offer[1] == 3:
			details = "Companion reward"
		var owned_skin: bool = offer[1] == 2 and profile.data["market_skins"].has(offer[0])
		var equipped: bool = owned_skin and profile.data["companion_skin"] == offer[0]
		var cost := "%d %s" % [offer[4], offer[3]]
		var card := GuardianCard.new()
		var gate := "Sign in to purchase" if _market_scope().is_empty() and not owned_skin else ""
		card.setup(texture, offer[2], details, ("Equipped" if equipped else "Owned") if owned_skin else cost,
			gate, page.accent, Color("#C49CEB") if offer[1] == 2 else VisualTheme.GOLD, Market.OFFERS.find(offer))
		if owned_skin:
			card.pressed.connect(_equip_market_skin.bind("" if equipped else offer[0]))
			card.accessibility_description = "Remove skin" if equipped else "Equip skin"
		else:
			card.pressed.connect(_confirm_market_offer.bind(offer[0]))
		cell.add_child(card)
		var amount := int(items.get(offer[0], 0))
		if offer[1] == 4 and amount > 0:
			var arm := _menu_button(cell, "Arm · %d available" % amount, _arm_market_boost.bind(offer[0]))
			arm.disabled = not armed.is_empty()

func _switch_collection(index: int) -> void:
	if _current_screen() != "collection":
		_push_screen("collection")
	if collection_mode == index:
		collection_sections[index].set_pressed_no_signal(true)
		return
	var page := island_screens["collection"]
	collection_offsets[collection_mode] = page.scroll.scroll_vertical
	collection_mode = index
	collection_filter = collection_filters[index]
	_open_collection()
	page.restore_scroll(collection_offsets[index])

func _filter_collection(index: int) -> void:
	collection_filter = index
	collection_filters[collection_mode] = index
	_open_collection()
	island_screens["collection"].scroll.scroll_vertical = 0

func _open_collection() -> void:
	for index in range(collection_sections.size()):
		collection_sections[index].set_pressed_no_signal(index == collection_mode)
	discovery_filter.select(collection_filter)
	_clear_children(collection_items)
	_draw_collection_grid()

func _draw_collection_grid() -> void:
	var count: int = profile.data["pets"].size() if collection_mode==1 else profile.data["owned"].size()
	var total: int = Catalog.PETS.size() if collection_mode==1 else _collection_guardian_total()
	var progress := _detail_label(collection_items, "%d / %d %s discovered" % [count, total,
		"families" if collection_mode == 1 else "Guardians"], 14)
	progress.add_theme_color_override("font_color", VisualTheme.MUTED)
	_progress_bar(collection_items, count, total)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 8)
	collection_items.add_child(grid)
	collection_items.move_child(grid,0)
	var keys := _collection_keys(collection_mode == 1)
	if keys.is_empty():
		_detail_label(collection_items, "No matching characters.", 17)
	for key in keys:
		var pet := collection_mode == 1
		var unit: Dictionary = profile.data["crew_instances"].get(key, {})
		var id := str(unit.get("family", key))
		var spec := Catalog.pet(id) if pet else Catalog.character(id)
		var owned: bool = not unit.is_empty() if pet else profile.data["owned"].has(id)
		var equipped: bool = profile.data["equipped_instances"].has(key) if pet else profile.data["character"] == id
		var stage := int(unit.get("stage", 1))
		var tile := VBoxContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(tile)
		var portrait := Button.new()
		portrait.custom_minimum_size = Vector2(110, 90)
		portrait.icon = _character_texture(spec, pet, stage)
		portrait.expand_icon = true
		portrait.accessibility_name = str(spec["name"])
		var rarity := VisualTheme.rarity(str(spec["rarity"])) if pet else Color(spec["color"])
		var trim := VisualTheme.GOLD if equipped else rarity.darkened(0.12)
		var portrait_color := Color("#FAF4EB").lerp(rarity, 0.20 if owned else 0.08)
		var panel := VisualTheme.frame(portrait_color, trim)
		portrait.add_theme_stylebox_override("normal", panel)
		portrait.add_theme_stylebox_override("hover", VisualTheme.frame(portrait_color.lightened(0.36), trim))
		portrait.add_theme_stylebox_override("pressed", VisualTheme.frame(portrait_color.darkened(0.12), trim))
		if not owned:
			portrait.add_theme_color_override("icon_normal_color", Color("#68788C"))
			portrait.add_theme_color_override("icon_hover_color", Color("#76839A"))
			portrait.add_theme_color_override("icon_pressed_color", Color("#58677E"))
		portrait.pressed.connect(_open_companion_detail.bind(key) if pet else _open_guardian_detail.bind(key))
		tile.add_child(portrait)
		var label := _detail_label(tile, str(spec["name"]), 15)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		VisualTheme.heading(label)
		var level := profile.companion_level(unit) if pet else 1 + profile.practice_damage(id)
		var status := ("Equipped" if equipped else ("Evolve" if pet and owned and profile.evolution_pair(id,key).size() == 2 else "")) if owned else "Locked"
		var meta := "Lv %d" % level if owned else "Locked"
		if pet:
			meta += " · " + str(spec["rarity"])
		if owned and not status.is_empty():
			meta += "
" + status
		var badge := _detail_label(tile, meta, 12)
		if equipped or status == "Evolve":
			badge.theme_type_variation = &"ArcadeWallet"
		else:
			badge.add_theme_color_override("font_color", VisualTheme.MUTED)

func _collection_guardian_total() -> int:
	var count := 0
	for guardian in Catalog.CHARACTERS:
		count += int(Catalog.guardian_available(guardian["id"], profile.data["owned"]))
	return count

func _collection_keys(companion: bool, ignore_filter: bool = false) -> Array[String]:
	var filter: int = 0 if ignore_filter else collection_filters[int(companion)]
	var keys: Array[String] = []
	if companion:
		if filter != 2:
			for uid in profile.data["crew_instances"]:
				keys.append(str(uid))
		if filter in [0,2]:
			for pet in Catalog.PETS:
				if not profile.data["pets"].has(pet["id"]):
					keys.append(str(pet["id"]))
		if filter == 3:
			keys.sort_custom(func(a: String,b: String) -> bool:
				return profile.companion_level(profile.data["crew_instances"][a]) > profile.companion_level(profile.data["crew_instances"][b])
			)
	else:
		for guardian in Catalog.CHARACTERS:
			var id := str(guardian["id"])
			var owned: bool = profile.data["owned"].has(id)
			if not Catalog.guardian_available(id, profile.data["owned"]):
				continue
			if filter in [0,3] or (filter == 1 and owned) or (filter == 2 and not owned):
				keys.append(id)
		if filter == 3:
			keys.sort_custom(func(a: String,b: String) -> bool: return profile.practice_damage(a) > profile.practice_damage(b))
	return keys

func _draw_inventory() -> void:
	var page := island_screens["inventory"]
	_clear_children(page.body)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 9)
	page.body.add_child(grid)
	for entry in [
		["coin", "Coins", "coins", "Earned in flights, expeditions and milestones."],
		["diamond", "Raid energy", "energy", "Local expedition and flight rewards. Online raids use the account's raid energy."],
		["fruit_common", "Mystic Fruit", "eggs", "Earned in flights, expeditions and milestones."]
	]:
		var button := _menu_button(grid, "%s
%d" % [entry[1], profile.data[entry[2]]], _notice.bind(entry[3]))
		button.theme_type_variation = &"ArcadeQuiet"
		button.icon = sprite_bank.approved_drop(entry[0])
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 54)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(112,112)
	var fruit := page.card(page.body, Color("#FBE7BA"))
	page.section(fruit, "Mystic Fruit")
	page.label(fruit, "Earn fruit in flights and expeditions, or get one with Gems.")
	page.label(page.body, _market_balance())
	for resource in profile.data["market_resources"]:
		page.label(page.body, "%s · %d" % [str(resource).replace("_"," ").capitalize(),profile.data["market_resources"][resource]])
	VisualTheme.primary(_menu_button(fruit, "Open a fruit", _open_fruit))

func _open_guardian_detail(id: String) -> void:
	_open_character_detail(id, false)

func _open_companion_detail(key: String) -> void:
	_open_character_detail(key, true)

func _open_character_detail(key: String, pet: bool, upgraded: bool = false) -> void:
	var route := "characters" if _current_screen() == "characters" else "detail"
	var page := island_screens[route]
	detail_items = page.body
	if route == "characters":
		showcase_key = key
		showcase_companion = pet
	var offset := page.scroll.scroll_vertical if _current_screen() == route and key == detail_id else 0
	detail_id = key
	detail_is_companion = pet
	page.title.text = "Companion" if pet else "Guardian"
	_clear_children(detail_items)
	detail_items.add_theme_constant_override("separation", 14 if pet else 8)
	if route == "characters":
		var tabs := HBoxContainer.new()
		detail_items.add_child(tabs)
		for index in range(2):
			var category := _menu_button(tabs, "Guardian" if index == 0 else "Companion", _showcase_category.bind(index == 1))
			category.theme_type_variation = &"ArcadeViolet"
			category.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			category.toggle_mode = true
			category.button_pressed = pet == (index == 1)
		VisualTheme.quiet(_menu_button(tabs, "Collection", _switch_collection.bind(int(pet))))
	var unit: Dictionary = profile.data["crew_instances"].get(key, {})
	var id := str(unit.get("family", key))
	var spec := Catalog.pet(id) if pet else Catalog.character(id)
	var owned: bool = not unit.is_empty() if pet else profile.data["owned"].has(id)
	var stage := int(unit.get("stage", 1))
	var level := profile.companion_level(unit) if pet else 1 + profile.practice_damage(id)
	var nav := HBoxContainer.new()
	detail_items.add_child(nav)
	for arrow in [["‹", -1], ["›", 1]]:
		var browse := _menu_button(nav, arrow[0], _step_detail.bind(arrow[1]))
		browse.custom_minimum_size = Vector2(44, 43)
		browse.accessibility_name = "Previous character" if arrow[1] < 0 else "Next character"
		browse.add_theme_font_size_override("font_size", 24)
		VisualTheme.quiet(browse)
	var heading := _detail_label(nav, str(spec["name"]), 30)
	nav.move_child(heading, 1)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	VisualTheme.heading(heading)
	var rarity := VisualTheme.rarity(str(spec["rarity"])) if pet else Color(spec["color"])
	var equipped: bool = profile.flight_instances().has(key) if pet else profile.flight_guardian() == id
	var ownership := "Equipped" if equipped else ("Owned" if owned else "Locked")
	var detail := _detail_label(detail_items, ("%s · Lv %d · " % [ownership, level] if owned else "Locked · ") +
		("%s · %s" % [spec["rarity"], Elements.label(Elements.normalize(spec["element"]))] if pet else Elements.label(
			Catalog.guardian_elements(id)[0], Catalog.guardian_elements(id)[1])), 16)
	detail.add_theme_color_override("font_color", VisualTheme.INK.lerp(rarity, 0.21))
	var artwork := _preview_sprite(spec, pet, stage, "flight")
	artwork.showcase = rarity
	artwork.custom_minimum_size.y = 248.0 if pet else 300.0
	if pet:
		artwork.guardian_scene = true
		detail_items.add_child(artwork)
		if route == "characters":
			_draw_equipped_crew(page)
	else:
		artwork.name = "GuardianArtwork"
		artwork.guardian_scene = true
		_size_guardian_artwork(artwork, page.scroll.size)
		detail_items.add_child(artwork)
		detail_items.move_child(artwork, nav.get_index())
	artwork.mouse_filter = Control.MOUSE_FILTER_STOP
	artwork.gui_input.connect(_detail_swipe)
	if upgraded and bool(profile.data["motion"]):
		artwork.modulate = Color("#FFE39A")
		create_tween().tween_property(artwork, "modulate", Color.WHITE, 0.46)
	if pet:
		_draw_companion_controls(spec, unit, key, stage)
	else:
		_draw_guardian_controls(spec, owned, upgraded)
	_push_screen(route)
	page.restore_scroll(offset)

func _draw_equipped_crew(page: IslandScreen) -> void:
	var content := page.card(detail_items, Color("#EEE4F4"))
	page.label(content, "Equipped crew", 14, page.accent)
	var row := HBoxContainer.new()
	content.add_child(row)
	var guardian := Catalog.character(profile.flight_guardian())
	var guardian_button := _menu_button(row, str(guardian["name"]), _showcase_category.bind(false))
	guardian_button.icon = _character_texture(guardian, false, 1)
	row.move_child(guardian_button, 0)
	var slots := profile.flight_instances()
	for slot in range(slots.size()):
		var uid := str(slots[slot])
		var instance: Dictionary = profile.data["crew_instances"].get(uid, {})
		var side := "Left" if slot == 0 else "Right"
		var button := _menu_button(row, side, _open_companion_detail.bind(uid))
		button.disabled = instance.is_empty()
		if not instance.is_empty():
			var pet := Catalog.pet(instance["family"])
			button.icon = _character_texture(pet, true, int(instance["stage"]))
			button.accessibility_name = side + " companion, " + str(pet["name"])
	row.move_child(guardian_button, 1)
	for entry in row.get_children():
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.add_theme_constant_override("icon_max_width", 30)

func _size_guardian_artwork(artwork: Control, viewport_size: Vector2) -> void:
	var extra_height := clampf((viewport_size.y - 749.0) * 0.76, 0.0, 126.0)
	artwork.custom_minimum_size.y = minf(viewport_size.x, 300.0 + extra_height)

func _draw_guardian_controls(spec: Dictionary, owned: bool, upgraded: bool) -> void:
	var id := str(spec["id"])
	var shot_damage := Catalog.guardian_shot_damage(id, profile.practice_damage(id))
	var cost := profile.damage_upgrade_cost(id)
	var descriptions := {
		"fairy":"Attracts nearby drops.", "mech":"Deals 1 extra damage per shot.",
		"crossbreed":"Survives one hit after base protection is spent.", "steampunk":"Adds alternating angled shots.",
		"ascendant":"Spend charge to rush through enemies.", "mentor":"Doubles companion XP.",
		"scout":"Completes expeditions faster.", "treasurer":"Doubles coins picked up in flight.",
		"echo":"Spend charge to double companion fire.", "spectrum":"Fires prismatic shots.",
		"glacier":"Piercing frost shots. Spend charge to slow enemies.",
		"rebound":"Spend charge to launch a returning blade.", "festival":"Collect five stars to trigger Rush."
	}
	_detail_label(detail_items, descriptions.get(id, ""), 16)
	_draw_guardian_projectile(id, shot_damage, cost, upgraded)
	if not owned:
		var required := "Best %d and %d coins" % [Catalog.score_gate(spec), int(spec["price"])]
		var unlock := _menu_button(detail_items, "Unlock · " + required, _confirm_character_purchase.bind(id))
		VisualTheme.primary(unlock)
		unlock.disabled = not profile.guardian_gate_met(spec) or int(profile.data["coins"]) < int(spec["price"])
		return
	var actions := HBoxContainer.new()
	detail_items.add_child(actions)
	var upgrade := _menu_button(actions, "Upgrade · %d coins" % cost if cost > 0 else "Max level",
		_upgrade_selected.bind(id))
	upgrade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	VisualTheme.primary(upgrade)
	var xp_needed := (int(profile.data["upgrades"].get(id,0)) + 1) * 100
	var has_xp := int(profile.data["xp"].get(id,0)) >= xp_needed
	var away := profile.is_dispatched(id)
	upgrade.disabled = cost == 0 or int(profile.data["coins"]) < cost or not has_xp or away
	if upgrade.disabled and cost > 0:
		var reason := "Guardian is on expedition." if away else ("Earn more Guardian XP." if not has_xp else "Earn more coins.")
		upgrade.tooltip_text = reason
		_detail_label(detail_items, reason, 13)
	var equipped: bool = profile.data["character"] == id
	var equip := _menu_button(actions, "On expedition" if away else ("Equipped" if equipped else "Equip"),
		_equip_guardian.bind(id))
	equip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip.theme_type_variation = &"ArcadeEquip"
	equip.disabled = equipped or away
	if cost > 0:
		var experience := int(profile.data["xp"].get(id, 0))
		var progression := HBoxContainer.new()
		detail_items.add_child(progression)
		var xp_label := _detail_label(progression, "%d / %d Guardian XP" % [experience, xp_needed], 13)
		xp_label.custom_minimum_size.x = 139
		_progress_bar(progression, experience, xp_needed)
		var meter := progression.get_child(1) as Control
		meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _draw_guardian_projectile(id: String, shot_damage: int, upgrade_cost: int, upgraded: bool) -> void:
	var ribbon := PanelContainer.new()
	var frame := VisualTheme.frame(Color("#352A4B"), VisualTheme.GOLD if upgraded else Color("#A07E75"), 13)
	frame.content_margin_left = 8
	frame.content_margin_right = 14
	frame.content_margin_top = 7
	frame.content_margin_bottom = 7
	ribbon.add_theme_stylebox_override("panel", frame)
	detail_items.add_child(ribbon)
	var row := HBoxContainer.new()
	ribbon.add_child(row)
	var shot := AttackPreview.new()
	shot.name = "ProjectileDemo"
	shot.bank = sprite_bank
	shot.compact = true
	shot.reduced_motion = not bool(profile.data["motion"])
	shot.custom_minimum_size = Vector2(124, 68)
	shot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(shot)
	shot.setup(id, "", profile.practice_damage(id), 1)
	var stats := VBoxContainer.new()
	stats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats.add_theme_constant_override("separation", 3)
	row.add_child(stats)
	var fire_rate := 60.0 / Catalog.guardian_fire_interval(id, true)
	var damage_text := "%d dmg now   ·   %d next level" % [shot_damage, shot_damage + 1] if upgrade_cost > 0 else "%d damage per shot" % shot_damage
	if upgraded:
		var level := profile.practice_damage(id)
		var previous := Catalog.guardian_shot_damage(id, level - 1)
		damage_text = "%d → %d damage" % [previous, shot_damage]
	var timing := "Weapon level %d" % (profile.practice_damage(id) + 1) if upgraded else "%.1f attacks/sec" % fire_rate
	for copy in [damage_text, timing]:
		var label := _detail_label(stats, copy, 16)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.add_theme_color_override("font_color", VisualTheme.TEXT)

func _draw_companion_controls(spec: Dictionary, unit: Dictionary, uid: String, stage: int) -> void:
	var id := str(spec["id"])
	var owned := not unit.is_empty()
	var stars := _detail_label(detail_items, "★".repeat(stage) + "☆".repeat(3 - stage), 21)
	stars.add_theme_color_override("font_color", Color("#8B592E"))
	_detail_label(detail_items, Catalog.companion_description(spec), 16)
	var damage := profile.companion_power(unit) if owned else 1
	var hit := Combat.basic_companion_damage(id, damage)
	var damage_label := "%d damage per basic hit" % hit
	if owned and profile.companion_level(unit) < stage * 10:
		var lower: int = Profile.XP_CAPS[stage - 2] if stage > 1 else 0
		var upper: int = Profile.XP_CAPS[stage - 1]
		var next_unit := unit.duplicate()
		var next_level := profile.companion_level(unit) + 1 - (stage - 1) * 10
		next_unit["xp"] = lower + ceili(next_level * (upper - lower) / 10.0)
		var next_hit := Combat.basic_companion_damage(id, profile.companion_power(next_unit))
		damage_label = "%d → %d damage at next level" % [hit, next_hit]
	_attack_action("", id, damage, stage, damage_label)
	if not owned:
		_menu_button(detail_items, "Find in Mystic Fruit", _open_fruit)
		return
	var xp := ProgressBar.new()
	xp.max_value = Profile.XP_CAPS[stage-1]
	xp.min_value = 0 if stage == 1 else Profile.XP_CAPS[stage-2]
	xp.value = int(unit["xp"])
	xp.show_percentage = false
	xp.custom_minimum_size.y = 9
	detail_items.add_child(xp)
	_detail_label(detail_items, "%d / %d XP" % [int(unit["xp"]), int(xp.max_value)], 13)
	var away := profile._instance_dispatched(uid)
	var row := HBoxContainer.new()
	detail_items.add_child(row)
	for slot in range(2):
		var active: bool = profile.data["equipped_instances"][slot] == uid
		var side := "Left" if slot == 0 else "Right"
		var button := _menu_button(row, ("Unequip " if active else "Equip ") + side, _equip_companion.bind(uid, slot))
		button.theme_type_variation = &"ArcadeEquip"
		button.disabled = away
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var evolve := _menu_button(detail_items, "Max evolution" if stage == 3 else "Evolve", _offer_evolution.bind(uid))
	evolve.theme_type_variation = &"ArcadeViolet"
	evolve.disabled = stage == 3 or profile.evolution_pair(id, uid).size() != 2
	if away:
		_detail_label(detail_items, "On expedition", 14)
	elif evolve.disabled and stage < 3:
		_detail_label(detail_items, "Requires two matching companions with full stage XP.", 13)

func _equip_guardian(id: String) -> void:
	if profile.select_loadout(id, profile.flight_instances(), bool(profile.data["assist"])):
		_after_equip()
		_open_guardian_detail(id)
	else:
		_notice("Could not equip this Guardian.")

func _equip_companion(uid: String, slot: int) -> void:
	var crew := profile.flight_instances()
	var previous := crew.find(uid)
	if previous >= 0:
		crew[previous] = ""
	if previous != slot:
		crew[slot] = uid
	if profile.select_loadout(profile.flight_guardian(), crew, bool(profile.data["assist"])):
		_after_equip()
		_open_companion_detail(uid)
	else:
		_notice("Could not equip this companion.")

func _after_equip() -> void:
	_rebuild_pickers(false)
	_refresh_wallet()
	queue_redraw()

func _upgrade_selected(id: String) -> void:
	if Time.get_ticks_msec() < upgrade_ready_at:
		return
	if profile.upgrade_damage(id):
		upgrade_ready_at = Time.get_ticks_msec() + 380
		_refresh_wallet()
		audio.cue("victory")
		_open_character_detail(id,false,true)
	else:
		_open_guardian_detail(id)
		_notice("Could not upgrade. Check Guardian XP and coins.")

func _offer_evolution(uid: String) -> void:
	var unit: Dictionary = profile.data["crew_instances"].get(uid,{})
	var id := str(unit.get("family",""))
	var pair := profile.evolution_pair(id,uid)
	if pair.size() != 2:
		return
	var spec := Catalog.pet(id)
	var stage := int(unit["stage"])
	evolution_uid = uid
	_clear_children(evolution_content)
	var art := HBoxContainer.new()
	evolution_content.add_child(art)
	for phase in [stage,stage+1]:
		var preview := _preview_sprite(spec,true,phase,"flight")
		preview.custom_minimum_size = Vector2(157,155)
		art.add_child(preview)
	_detail_label(evolution_content, "Stage %d  ›  Stage %d" % [stage,stage+1], 20)
	var power := profile.companion_power(unit)
	var next := profile.evolved_companion(unit,profile.data["crew_instances"][pair[1]])
	_detail_label(evolution_content, "Attack %d  ›  %d" % [Combat.basic_companion_damage(id,power),
		Combat.basic_companion_damage(id,profile.companion_power(next))], 17)
	_detail_label(evolution_content, "Uses matching %s #%s · No coin cost" % [spec["name"],str(pair[1]).trim_prefix("crew_")], 15)
	evolution_dialog.popup_centered(Vector2i(370,315))

func _confirm_evolution() -> void:
	var uid := evolution_uid
	evolution_uid = ""
	var unit: Dictionary = profile.data["crew_instances"].get(uid,{})
	var id := str(unit.get("family",""))
	if not uid.is_empty() and profile.evolve(id,uid):
		_show_reveal(id,"evolve",profile.last_evolved_stage)
		_open_companion_detail(uid)
	else:
		_notice("Evolution requires two matching companions with full stage XP.")

func _step_detail(amount: int) -> void:
	var keys := _collection_keys(detail_is_companion, _current_screen() == "characters")
	if keys.is_empty():
		return
	var index := keys.find(detail_id)
	_open_character_detail(keys[posmod(index+amount,keys.size())],detail_is_companion)

func _detail_swipe(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.canceled:
		swipe_held = false
		return
	var pointer: bool = event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1)
	if not pointer:
		return
	if event.pressed:
		swipe_held = true
		detail_swipe_origin = event.position
	elif swipe_held:
		swipe_held = false
		var movement: Vector2 = event.position - detail_swipe_origin
		if absf(movement.x) >= 42 and absf(movement.x) > absf(movement.y) * 1.5:
			_step_detail(-1 if movement.x > 0 else 1)

func _character_texture(spec: Dictionary, pet: bool, stage: int, raster_scale: int = 1) -> Texture2D:
	var tint := _rarity_tint(str(spec["rarity"])) if pet else Color(spec["color"])
	var id := ("companion_" if pet else "guardian_") + str(spec["id"])
	var collection := sprite_bank.exact_texture(id+"_s"+str(stage),"collection") if pet and stage > 1 else null
	if collection == null:
		collection = sprite_bank.exact_texture(id,"collection")
	if collection != null:
		return collection
	if pet and stage > 1 and sprite_bank.optional_texture(id+"_s"+str(stage),"flight",0) != null:
		id += "_s" + str(stage)
	var family := str(spec["id"])
	var fallback := family if not pet or Catalog.ANIMALS.has(family) else "pet"
	if family == "capybara":
		fallback = "capybara_sleep"
	return sprite_bank.object_texture(id,"flight",Color(Catalog.ANIMAL_COLORS.get(family,tint)),0,fallback,raster_scale)

func _preview_sprite(spec: Dictionary, pet: bool, stage: int, state: String) -> SpriteView:
	var art := SpriteView.new()
	art.bank = sprite_bank
	art.reduced_motion = not bool(profile.data["motion"])
	art.effects = bool(profile.data["visual_effects"])
	art.custom_minimum_size = Vector2(192, 212)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var id := ("companion_" if pet else "guardian_") + str(spec["id"])
	if pet and stage > 1 and sprite_bank.optional_texture(id+"_s"+str(stage),state,0) != null:
		id += "_s" + str(stage)
	var family := str(spec["id"])
	var tint := Color(Catalog.ANIMAL_COLORS.get(family,_rarity_tint(str(spec["rarity"])))) if pet else Color(spec["color"])
	var fallback := family if not pet or Catalog.ANIMALS.has(family) else "pet"
	if family == "capybara" and state == "flight":
		state = "sleep"
		fallback = "capybara_sleep"
	art.show_clip(id,state,fallback,tint.darkened(0.12 * (stage - 1)))
	return art

func _attack_action(guardian: String, pet: String, damage: int, stage: int, caption: String) -> void:
	var row := HBoxContainer.new()
	detail_items.add_child(row)
	var open := _menu_button(row,"",_show_attack.bind(guardian,pet,damage,stage))
	open.accessibility_name = "Preview attack"
	open.tooltip_text = "Preview attack"
	open.theme_type_variation = &"ArcadeViolet"
	open.custom_minimum_size = Vector2(52,42)
	var icon := AttackPreview.new()
	icon.bank = sprite_bank
	icon.icon_only = true
	icon.size = Vector2(35,35)
	icon.position = Vector2(8,4)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.setup(guardian,pet,damage,stage)
	open.add_child(icon)
	var label := _detail_label(row,caption,15)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _show_attack(guardian: String, pet: String, damage: int, stage: int) -> void:
	attack_preview.setup(guardian,pet,damage,stage)
	attack_dialog.popup_centered(Vector2i(390,450))

func _menu_button(parent: Control, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 43
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _detail_label(parent: Control, caption: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",font_size)
	parent.add_child(label)
	return label

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _rarity_tint(rarity: String) -> Color:
	return Color("#b2c8fa") if rarity=="Rare" else (Color("#e7b2f4") if rarity=="Epic" else Color("#d7dfd0"))

func _open_fruit() -> void:
	if not screen_stack.has("fruit"):
		fruit_revealed = false
		fruit_skipped = false
		screen_offsets["fruit"] = 0
	_push_screen("fruit")
	_draw_fruit()

func _draw_fruit(announce: bool = false) -> void:
	var page := island_screens["fruit"]
	_clear_children(page.body)
	var card := page.card(page.body, Color("#FBE7BA"))
	if fruit_revealed:
		var pet := Catalog.pet(profile.last_hatch)
		var rarity := VisualTheme.rarity(str(pet["rarity"]))
		var animate := bool(profile.data["motion"]) and not fruit_skipped
		var reveal := VBoxContainer.new()
		var fruit_reveal_art := _preview_sprite(pet, true, 1, "hatch")
		fruit_reveal_art.showcase = rarity
		fruit_reveal_art.fruit_stage = true
		fruit_reveal_art.reduced_motion = not animate
		card.add_child(fruit_reveal_art)
		card.add_child(reveal)
		var name_label := page.section(reveal, "%s joined your crew" % pet["name"])
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_color_override("font_color", rarity.darkened(0.36))
		var owned: int = int(profile.data["pets"].get(pet["id"], 0))
		var description := page.label(reveal, "%s · Stage 1 · %d owned" % [pet["rarity"], owned], 16, rarity.darkened(0.36))
		description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		page.label(reveal, Catalog.companion_description(pet))
		var actions := HBoxContainer.new()
		page.body.add_child(actions)
		var done := _menu_button(actions, "Continue", _back_screen)
		done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		VisualTheme.primary(done)
		if animate:
			reveal.modulate.a = 0.0
			done.hide()
			var skip := _menu_button(actions, "Skip animation", _skip_fruit_reveal)
			skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var opening := reveal.create_tween()
			opening.tween_interval(SpriteView.REVEAL_FRAME / 60.0)
			opening.tween_callback(func() -> void:
				if reveal.is_visible_in_tree() and announce:
					audio.cue("hatch")
				skip.hide()
				done.show()
			)
			opening.tween_property(reveal, "modulate:a", 1.0, 0.18)
		elif announce:
			audio.cue("hatch")
		_menu_button(page.body, "View companions", _switch_collection.bind(1))
		return
	var unopened := SpriteView.new()
	unopened.bank = sprite_bank
	unopened.custom_minimum_size = Vector2(164, 230)
	unopened.reduced_motion = not bool(profile.data["motion"])
	unopened.mouse_filter = Control.MOUSE_FILTER_IGNORE
	unopened.showcase = Color("#BD8B55")
	unopened.fruit_stage = true
	unopened.show_clip("fruit_common", "idle", "egg", VisualTheme.GOLD)
	card.add_child(unopened)
	page.section(card, "Find a companion")
	var odds := PackedStringArray()
	for tier in Catalog.HATCH_ODDS:
		odds.append("%s %d%%" % [tier, Catalog.HATCH_ODDS[tier]])
	page.label(card, "  ·  ".join(odds), 14)
	var owned := int(profile.data["eggs"])
	page.label(card, "%d fruit in inventory" % owned if owned > 0 else "Get one for 18 Gems or earn it in flight.")
	var open_button := _menu_button(card, "Open Mystic Fruit" if owned > 0 else "Get Mystic Fruit", _request_fruit)
	VisualTheme.primary(open_button)

func _skip_fruit_reveal() -> void:
	if _current_screen() == "fruit" and fruit_revealed and not fruit_skipped:
		fruit_skipped = true
		_draw_fruit()

func _request_fruit() -> void:
	if int(profile.data["eggs"]) > 0:
		_hatch_companion()
	else:
		_confirm_market_offer("fruit")

func _hatch_companion() -> void:
	if _current_screen() != "fruit" or fruit_revealed or int(profile.data["eggs"]) < 1:
		return
	if profile.hatch():
		fruit_revealed = true
		_after_equip()
		if bool(profile.data["motion"]):
			audio.cue("fruit_open")
		_draw_fruit(true)
	else:
		_notice("Could not open the Mystic Fruit.")

func _show_reveal(id: String,state: String,stage: int) -> void:
	var pet:=Catalog.pet(id)
	_rebuild_pickers(false)
	_refresh_wallet()
	reveal_dialog.title = "Companion evolved"
	reveal_label.text="%s  ·  %s  ·  Stage %d" % [pet["name"],pet["rarity"],stage]
	var sprite_id:="companion_"+id
	if stage>1 and sprite_bank.optional_texture(sprite_id+"_s"+str(stage),state,0)!=null:
		sprite_id+="_s"+str(stage)
	var fallback := id if Catalog.ANIMALS.has(id) else "pet"
	reveal_art.reduced_motion = not bool(profile.data["motion"])
	reveal_art.showcase = VisualTheme.rarity(str(pet["rarity"]))
	reveal_art.effects = bool(profile.data["visual_effects"])
	reveal_art.show_clip(sprite_id,state,fallback,Color(Catalog.ANIMAL_COLORS.get(id,_rarity_tint(str(pet["rarity"])))))
	reveal_dialog.popup_centered(Vector2i(388,350))
	audio.cue(state)

func _confirm_character_purchase(id: String) -> void:
	var item:=Catalog.character(id)
	purchase_id=id
	purchase_dialog.dialog_text="Unlock 1 × %s for %d earned coins?" % [item["name"],int(item["price"])]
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
	if _current_screen() == "detail":
		_open_guardian_detail(id)
	elif _current_screen() == "store":
		_draw_store()

func _request_skill() -> void:
	if run.phase == RunState.Phase.RUNNING:
		pending_skill=true

func _replay_consent(enabled: bool) -> void:
	if not profile.set_replay_consent(enabled):
		record_toggle.set_pressed_no_signal(bool(profile.data["record_replay"]))
		menu_message.text="Could not save replay preference."

func _open_events() -> void:
	_push_screen("events")

func _open_ranks() -> void:
	_push_screen("ranks")

func _open_raids() -> void:
	_push_screen("raids")

func _queue_feed(id: String) -> void:
	if not online_panel.client.token.is_empty():
		pending_feed = ONLINE_ROUTES[id]

func _request_visible_feed() -> void:
	if pending_feed.is_empty() or online_panel.busy or online_panel.visible:
		return
	var action := pending_feed
	pending_feed = ""
	if not online_panel.client.token.is_empty():
		online_panel.request_destination(action)

func _update_feed(action: String, response: Dictionary, message: String) -> void:
	var id: Variant = ONLINE_ROUTES.find_key(action)
	if id == null or online_panel.client.token.is_empty():
		return
	if message.is_empty():
		online_feeds[id] = response
	feed_errors[id] = message
	if _current_screen() == id:
		_draw_online_screen(str(id))

func _online_action_finished(action: String, _code: int, body: Dictionary) -> void:
	_refresh_lobby_status()
	var id := _current_screen()
	if id in ["raids", "ranks"] and action in ["raid_claim", "issue_raid", "issue_run", "submit_run", "run_status", "abandon_run"]:
		online_action_messages[id] = online_panel.status.text if not bool(body.get("ok", false)) else (
			"Raid reward claimed. Refresh the Store wallet for Raid Tokens." if action == "raid_claim" else online_panel.output.text)
		_draw_online_screen(id)

func _draw_online_screen(id: String) -> void:
	var page := island_screens[id]
	var offset := page.scroll.scroll_vertical
	_clear_children(page.body)
	var feed: Dictionary = online_feeds.get(id, {})
	var error := str(feed_errors.get(id, ""))
	var signed_in := not online_panel.client.token.is_empty()
	match id:
		"events": _draw_events(page, feed, signed_in, error)
		"ranks": _draw_ranks(page, feed, signed_in, error)
		"raids": _draw_raids(page, feed, signed_in, error)
	page.restore_scroll(offset)

func _draw_events(page: IslandScreen, feed: Dictionary, signed_in: bool, error: String) -> void:
	var feature := page.card(page.body, Color("#EEDCF1"))
	page.picture(feature, sprite_bank.approved_drop("gem_purple"), Vector2(120, 155))
	page.section(feature, "Event calendar")
	if not signed_in:
		_sign_in_card(page, feature, "Sign in to see active events and announcements.")
		return
	page.label(feature, "Limited-time events and announcements")
	var items: Array = feed.get("items", [])
	if items.is_empty() and error.is_empty():
		page.label(page.body, "No events are active." if not feed.is_empty() else "Checking the calendar…")
	for item in items:
		if not item is Dictionary:
			continue
		var event := page.card(page.body)
		var config: Variant = item.get("config", {})
		var kind := "Announcement" if config is Dictionary and config.get("kind", "") == "announcement" else "Event"
		var start := str(item.get("starts_at", ""))
		var end := str(item.get("ends_at", ""))
		var now := Time.get_unix_time_from_system()
		var start_time := _feed_time(start)
		var end_time := _feed_time(end)
		var state := "Ended" if end_time > 0 and end_time <= now else ("Upcoming" if start_time > now else "Active")
		page.label(event, "%s · %s" % [kind, state], 13, page.accent)
		page.section(event, str(item.get("title", "Event")))
		if start_time > 0:
			page.label(event, "Starts " + _closing_time(start))
		if end_time > 0:
			page.label(event, ("Ended " if state == "Ended" else "Ends ") + _closing_time(end))
	_add_refresh(page, "events", error)

func _draw_ranks(page: IslandScreen, feed: Dictionary, signed_in: bool, error: String) -> void:
	page.section(page.body, "Local bests")
	var scores := HBoxContainer.new()
	page.body.add_child(scores)
	for entry in [["Free flight", "best"], ["Assist", "assist_best"]]:
		var score := page.card(scores, Color("#D9E9F4"))
		page.label(score, entry[0], 15, page.accent)
		VisualTheme.heading(page.label(score, "%d" % int(profile.data[entry[1]]), 34))
	var archived := maxi(int(profile.data["prior_collection_best"]), int(profile.data["legacy_best"]))
	var archived_assist := maxi(int(profile.data["prior_collection_assist_best"]), int(profile.data["legacy_assist_best"]))
	if archived > 0 or archived_assist > 0:
		page.label(page.body, "Archived bests · %d free flight · %d Assist" % [archived, archived_assist], 14)
	page.section(page.body, "Verified leaderboard")
	if not signed_in:
		_sign_in_card(page, page.card(page.body), "Sign in to enter ranked flights and compare verified scores.")
		_draw_personal_records(page)
		return
	var rank: Variant = feed.get("your_rank")
	if not feed.is_empty():
		page.label(page.body, "Your rank #%d · %d points" % [int(rank), int(feed.get("your_score", 0))] if rank != null
			else "Complete a ranked flight to earn a place.")
	elif error.is_empty():
		page.label(page.body, "Checking verified scores…")
	var start := _menu_button(page.body, "Start ranked flight", online_panel._issue)
	VisualTheme.primary(start)
	_draw_replay_actions(page)
	var items: Array = feed.get("items", [])
	for index in range(items.size()):
		if not items[index] is Dictionary:
			continue
		var item: Dictionary = items[index]
		var rank_row := HBoxContainer.new()
		var holder := page.card(page.body, Color("#F2F8FB"))
		holder.add_child(rank_row)
		var position_label := page.label(rank_row, "#%d" % int(item.get("position", index + 1)), 17, page.accent)
		position_label.custom_minimum_size.x = 48
		var guardian := Catalog.character(str(item.get("emblem", "fairy")))
		page.picture(rank_row, _character_texture(guardian, false, 1), Vector2(40, 42))
		var name_label := page.label(rank_row, str(item.get("display_name", item.get("username", ""))), 16)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var points := page.label(rank_row, "%d pts" % int(item.get("score", 0)), 17)
		points.autowrap_mode = TextServer.AUTOWRAP_OFF
		points.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		points.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_add_refresh(page, "ranks", error)
	_draw_personal_records(page)

func _draw_personal_records(page: IslandScreen) -> void:
	page.section(page.body, "Personal flight log")
	var log := page.card(page.body)
	page.label(log, "%d completed flights" % profile.data["runs"], 15)
	if int(profile.data["revived_best"]) > 0 or int(profile.data["revived_assist_best"]) > 0:
		page.label(log, "Continued bests · %d free flight · %d Assist" % [
			profile.data["revived_best"], profile.data["revived_assist_best"]], 14)
	if int(profile.data["boosted_best"]) > 0:
		page.label(log, "Boosted practice best · %d pts" % profile.data["boosted_best"], 14)
	for record in profile.data["records"].slice(0, 5):
		var mode := " · Assist" if bool(record["assist"]) else ""
		var outcome := str(record.get("outcome", "revived" if record.get("revived", false) else "completed"))
		mode += " · " + outcome.capitalize()
		if outcome == "terminated":
			mode += " · %d coins saved" % int(record["coins"])
		if record.has("bosses"):
			mode += " · %d bosses" % int(record["bosses"])
		if not str(record.get("boost", "")).is_empty():
			mode += " · Boosted"
		page.label(log, "%d pts · Wave %d · %s%s" % [record["score"], record["wave"],
			Catalog.character(str(record["character"]))["name"], mode], 14)

func _draw_raids(page: IslandScreen, feed: Dictionary, signed_in: bool, error: String) -> void:
	var feature := page.card(page.body, Color("#DADEF0"))
	var lead := HBoxContainer.new()
	feature.add_child(lead)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead.add_child(copy)
	page.section(copy, "Boss raids")
	page.label(copy, "Fight together in timed attempts.")
	page.picture(lead, _boss_texture(0), Vector2(140, 132))
	if not signed_in:
		_sign_in_card(page, feature, "Sign in to join active raids and claim rewards.")
	else:
		var energy := int(feed.get("energy", 0))
		if feed.has("energy"):
			page.label(feature, "%d raid energy" % energy, 20)
			page.label(feature, "Regenerates every 20 min up to 7", 14)
		elif error.is_empty():
			page.label(feature, "Checking raid energy…", 20)
		var items: Array = feed.get("items", [])
		if items.is_empty() and not feed.is_empty():
			page.label(page.body, "No active raids.")
		for item in items:
			if item is Dictionary:
				_draw_raid_entry(page, item, energy)
		_draw_replay_actions(page)
		_add_refresh(page, "raids", error)
	var trials := page.card(page.body)
	page.section(trials, "Boss trials")
	page.label(trials, "Practice solo against all 15 original bosses.")
	_menu_button(trials, "Choose a boss", _open_trials)

func _draw_raid_entry(page: IslandScreen, item: Dictionary, energy: int) -> void:
	var raid := page.card(page.body)
	var id := str(item.get("id", ""))
	var hp := int(item.get("hp", 0))
	var maximum := maxi(1, int(item.get("max_hp", 1)))
	var damage := int(item.get("your_damage", 0))
	var slot := clampi(int(item.get("boss_slot", 0)), 0, Catalog.BOSSES.size() - 1)
	var row := HBoxContainer.new()
	raid.add_child(row)
	page.picture(row, _boss_texture(slot), Vector2(93, 82))
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title_box)
	page.section(title_box, str(item.get("title", "Raid")))
	page.label(title_box, str(Catalog.BOSSES[slot]["name"]), 14)
	_progress_bar(raid, hp, maximum, &"ArcadeHealth")
	page.label(raid, "%d / %d HP · Your damage %d" % [hp, maximum, damage], 15)
	if hp > 0:
		var end := str(item.get("ends_at", ""))
		if _feed_time(end) > 0:
			page.label(raid, "Closes " + _closing_time(end), 14)
		if not bool(item.get("open", false)):
			page.label(raid, "Entry closed", 14)
	if bool(item.get("open", false)):
		var join := _menu_button(raid, "Join raid · 1 energy" if energy > 0 else "No raid energy", online_panel._issue_raid.bind(id))
		VisualTheme.primary(join)
		join.disabled = energy <= 0
	elif hp == 0 and damage > 0:
		var claimed := bool(item.get("claimed", false))
		var claim := _menu_button(raid, "Reward claimed" if claimed else "Claim %d coins" % int(item.get("reward_coins", 0)),
			online_panel._call.bind("raid_claim", {"raid_id": id}))
		claim.disabled = claimed

func _draw_replay_actions(page: IslandScreen) -> void:
	var message := str(online_action_messages.get(_current_screen(), ""))
	if not message.is_empty():
		page.label(page.body, message, 14, page.accent)
	if not online_panel.pending_record.is_empty():
		_menu_button(page.body, "Submit finished replay", online_panel._submit)
	elif not online_panel.pending_attempt.is_empty():
		_menu_button(page.body, "Check submitted flight", online_panel._attempt_status)

func _sign_in_card(page: IslandScreen, card: VBoxContainer, message: String) -> void:
	page.label(card, message)
	_menu_button(card, "Sign in", _open_online)

func _add_refresh(page: IslandScreen, id: String, error: String) -> void:
	if not error.is_empty():
		page.label(page.body, error, 14, page.accent)
	_menu_button(page.body, "Refresh", _queue_feed.bind(id))

func _boss_texture(slot: int) -> Texture2D:
	var pattern := "boss_" + str(Catalog.BOSSES[slot]["pattern"])
	return sprite_bank.object_texture(pattern, "idle", Color("#DBB483"), 0, pattern)

func _feed_time(value: String) -> int:
	return Time.get_unix_time_from_datetime_string(value.replace(" ", "T").left(19)) if value.length() >= 19 else 0

func _closing_time(value: String) -> String:
	return value.replace("T", " ").left(16) + " UTC"

func _progress_bar(parent: Control, value: int, maximum: int, style: StringName = &"ProgressBar") -> void:
	var bar := ProgressBar.new()
	bar.theme_type_variation = style
	bar.show_percentage = false
	bar.max_value = maximum
	bar.value = value
	bar.custom_minimum_size.y = 10
	parent.add_child(bar)

func _build_market_dialogs() -> void:
	redeem_dialog = AcceptDialog.new()
	redeem_dialog.title = "Redeem Code"
	redeem_dialog.theme = mobile_theme
	redeem_dialog.wrap_controls = false
	redeem_dialog.dialog_hide_on_ok = false
	redeem_dialog.ok_button_text = "Redeem"
	redeem_dialog.confirmed.connect(_redeem_code)
	$HUD.add_child(redeem_dialog)
	var box := VBoxContainer.new()
	redeem_dialog.add_child(box)
	redeem_entry = LineEdit.new()
	redeem_entry.placeholder_text = "Enter your code"
	redeem_entry.max_length = 64
	redeem_entry.custom_minimum_size.y = 45
	redeem_entry.text_submitted.connect(func(_submitted: String) -> void: _redeem_code())
	box.add_child(redeem_entry)
	redeem_status = Label.new()
	redeem_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(redeem_status)
	market_dialog = ConfirmationDialog.new()
	market_dialog.title = "Confirm reward exchange"
	market_dialog.theme = mobile_theme
	market_dialog.wrap_controls = false
	market_dialog.dialog_autowrap = true
	market_dialog.confirmed.connect(func() -> void:
		var offer := market_offer_id
		market_offer_id = ""
		if not offer.is_empty():
			_request_market("market_buy", offer)
	)
	$HUD.add_child(market_dialog)

func _market_scope() -> String:
	if not is_instance_valid(online_panel) or online_panel.client.token.is_empty():
		return ""
	return online_panel.client.session_scope()

func _market_balance() -> String:
	var scope := _market_scope()
	if scope.is_empty():
		return "Sign in to access Gems and Raid Tokens."
	var wallet: Dictionary = profile.data["market_wallets"].get(scope, {})
	if wallet.is_empty():
		return "Wallet balance available after refresh."
	return "%d Gems  ·  %d Raid Tokens" % [wallet["gems"], wallet["raid_tokens"]]

func _open_redeem() -> void:
	settings_dialog.hide()
	redeem_entry.clear()
	redeem_status.text = _market_balance()
	redeem_dialog.popup_centered(Vector2i(405,202))

func _redeem_code() -> void:
	var code := redeem_entry.text.strip_edges()
	if code.is_empty():
		redeem_status.text = "Enter a redemption code."
		return
	_send_market("redeem_code", {"code":code})

func _confirm_market_offer(id: String) -> void:
	var offer := Market.offer(id)
	if offer.is_empty():
		return
	if _market_scope().is_empty():
		_notice("Sign in from Settings to exchange Gems or Raid Tokens.")
		return
	market_offer_id = id
	var wallet: Dictionary = profile.data["market_wallets"].get(_market_scope(), {})
	var currency := "gems" if offer[3] == "Gems" else "raid_tokens"
	market_dialog.dialog_text = "Buy 1 × %s for %d %s?" % [offer[2], offer[4], offer[3]]
	if wallet.has(currency):
		market_dialog.dialog_text += "\nAvailable balance: %d %s." % [wallet[currency], offer[3]]
		if int(wallet[currency]) < int(offer[4]):
			market_dialog.dialog_text += "\nThe wallet may need more " + str(offer[3]) + "."
	market_dialog.get_ok_button().text = "Buy"
	market_dialog.popup_centered(Vector2i(390,205))

func _arm_market_boost(offer: String) -> void:
	if str(profile.data["armed_boost"]).is_empty():
		_request_market("market_arm", offer)

func _equip_market_skin(id: String) -> void:
	if profile.equip_market_skin(id):
		_draw_store()
		queue_redraw()

func _request_market(action: String, offer: String) -> void:
	if not online_panel.client.pending.is_empty():
		_market_feedback("Finish the current online request first.")
		return
	var request := profile.market_request(_market_scope(),action,offer)
	if request.is_empty():
		_market_feedback("Sign in or check the flight journal before continuing.")
		return
	if request["action"] != action or request["offer"] != offer:
		_market_feedback("Retry the pending wallet transaction first.")
		return
	_send_market(action, request)

func _retry_market() -> void:
	var request: Dictionary = profile.data["market_pending"].get(_market_scope(),{})
	if not request.is_empty():
		_send_market(request["action"], request)

func _refresh_market() -> void:
	var scope := _market_scope()
	_send_market("market", {"after":int(profile.data["market_after"].get(scope,0))})

func _send_market(action: String, payload: Dictionary) -> void:
	var scope := _market_scope()
	if scope.is_empty():
		_market_feedback("Sign in from Settings to continue.")
		return
	var result := online_panel.client.call_api(action,payload)
	if result != OK:
		_market_feedback("Wallet service unavailable. Try again." if result != ERR_BUSY else "Finish the current online request first.")
		return
	market_request_scope = scope
	if action != "market":
		_market_feedback("Contacting the wallet…")

func _market_feedback(message: String) -> void:
	market_message = message
	redeem_status.text = message
	if _current_screen() == "store":
		_draw_store()

func _market_completed(action: String, code: int, body: Dictionary) -> void:
	if not action in ["market","market_buy","market_arm","redeem_code"]:
		return
	var scope := market_request_scope
	market_request_scope = ""
	if scope.is_empty() or scope != _market_scope():
		if code == 401:
			_market_feedback("Your session ended. Sign in to continue.")
		return
	var success := bool(body.get("ok",false))
	var reason := str(body.get("code",""))
	var terminal := success or (code == 409 and reason in ["invalid_offer","invalid_request","insufficient_balance",
		"request_conflict","already_owned","not_owned"])
	if not profile.apply_market(scope,body,action=="market",terminal and action in ["market_buy","market_arm"]):
		_market_feedback("Wallet updated online. Retry to save the reward on this device.")
		return
	_after_equip()
	if success:
		if action == "redeem_code":
			redeem_entry.clear()
		_market_feedback(str({"redeem_code":"Reward redeemed.", "market_buy":"Added to your collection.",
			"market_arm":"Boost ready for the next free flight."}.get(action,"Wallet refreshed.")) + " " + _market_balance())
		if _current_screen() == "fruit":
			_draw_fruit()
		if action == "market" and body.get("receipts",[]).size() >= 50:
			_refresh_market.call_deferred()
	else:
		var messages := {"invalid_code":"That code is invalid.", "expired_code":"That code has expired.",
			"revoked_code":"That code was revoked.", "already_used":"That code was already used.",
			"try_later":"Too many attempts. Try again in a few minutes.", "insufficient_balance":"Insufficient balance.",
			"already_owned":"You already own this skin.", "not_owned":"This boost is no longer available."}
		_market_feedback(str(messages.get(reason,"Wallet unavailable. Try again.")))

func _open_online() -> void:
	if lab!=null:
		_notice("Online play is unavailable in Flight Lab.")
		return
	online_panel.resume_if_remembered()
	online_panel.popup_centered(Vector2i(438,740))

func _start_online(spec: Dictionary) -> void:
	if lab!=null:
		return
	if recovery_blocked or not settlement_ok or not profile.data["pending_continuation"].is_empty() or run.phase in [RunState.Phase.RUNNING,RunState.Phase.DEFEAT_PENDING]:
		return
	if spec.get("ruleset","")!=Replay.RULESET or str(spec.get("character",""))!="fairy" or spec.get("pets",[])!=["spark","wisp"] or int(spec.get("damage",-1))!=0 or bool(spec.get("assist",true)):
		menu_message.text="Unsupported online ruleset."
		return
	var seed_value:=int(spec.get("seed",0))
	_close_screens()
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
	position = field_origin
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
	return {"practice_boost":combat.practice_boost,"recovered_ruleset":Replay.ruleset_for(combat),"bosses":combat.bosses_defeated,"formations":combat.formations_cleared,"cause":combat.defeat_cause,"kills":combat.enemy_kills,"instances":run_instances.duplicate(),"revives":maxi(revive.revived, int(combat.boost_revived)),"now":int(Time.get_unix_time_from_system())}

func _local_best_key() -> String:
	if not combat.practice_boost.is_empty():
		return "boosted_best"
	if revive.revived>0 and not online_run:
		return "revived_assist_best" if combat.assisted else "revived_best"
	return "assist_best" if combat.assisted else "best"

func _on_combat_defeat() -> void:
	if not combat.defeated:
		return
	_clear_input()
	var allowed_mode:=lab==null and not online_run and trial_slot<0 and not combat.ranked and not combat.defeat_cause in ["time","victory"]
	var now:=Time.get_ticks_msec()
	if revive.offer(now,int(profile.data["runs"]),now-session_started_ms,allowed_mode,_test_continuation_allowed()):
		var checkpoint: Dictionary={"id":run_id,"ruleset":Replay.ruleset_for(combat),"score":combat.score,"coins":combat.coins,"energy":combat.energy,"assist":combat.assisted,"character":combat.character_id,"pets":combat.pet_ids.duplicate(),"wave":combat.wave,"ticks":combat.ticks,"stats":_flight_stats()}
		if (not _tracks_flight() or _checkpoint_flight()) and profile.checkpoint_defeat(checkpoint) and run.suspend_defeat():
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
	VisualTheme.primary(continuation_accept)
	continuation_accept.custom_minimum_size.y=46
	continuation_accept.pressed.connect(_accept_continuation)
	body.add_child(continuation_accept)
	continuation_finish=Button.new()
	continuation_finish.text="Finish flight"
	VisualTheme.quiet(continuation_finish)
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
		position = field_origin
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
