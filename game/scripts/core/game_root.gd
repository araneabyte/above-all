extends Node2D

const RunState = preload("res://scripts/core/run_state.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const STAR_COUNT := 64

var run := RunState.new()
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
	player_position = player_position.move_toward(target_position, 1600.0 * delta)
	queue_redraw()

func steer_by(relative: Vector2) -> void:
	if run.phase == RunState.Phase.RUNNING:
		target_position = (target_position + relative).clamp(MIN_POSITION, MAX_POSITION)

func _unhandled_input(event: InputEvent) -> void:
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
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_dragging = event.pressed
		if not mouse_dragging:
			target_position = player_position
	elif event is InputEventMouseMotion and mouse_dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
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
		start_run()

func _sync_hud() -> void:
	match run.phase:
		RunState.Phase.READY:
			state_label.text = "Foundation • v0.0.1"
			action_button.text = "Start"
		RunState.Phase.RUNNING:
			state_label.text = "Flight test"
		RunState.Phase.PAUSED:
			state_label.text = "Paused"
			action_button.text = "Resume"
		RunState.Phase.DEFEATED:
			state_label.text = "Defeated"
			action_button.text = "Retry"
	pause_button.disabled = run.phase != RunState.Phase.RUNNING and run.phase != RunState.Phase.PAUSED
	pause_button.text = "Resume" if run.phase == RunState.Phase.PAUSED else "Pause"
	action_button.visible = run.phase != RunState.Phase.RUNNING
	hint.visible = action_button.visible

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#101a30"))
	for i in range(stars.size()):
		var p := stars[i]
		var speed := 0.6 + float(i % 3) * 0.5
		p.y = fposmod(p.y + float(run.ticks) * speed, WORLD_SIZE.y)
		draw_circle(p, 1.0 + float(i % 3) * 0.5, Color("#546c90"))
	draw_circle(player_position, 27.0, Color(0.2, 0.6, 1.0, 0.13))
	var hull := PackedVector2Array([player_position + Vector2(0, -22), player_position + Vector2(-18, 17), player_position + Vector2(0, 9), player_position + Vector2(18, 17)])
	draw_colored_polygon(hull, Color("#7bd6ff"))
	draw_line(player_position + Vector2(-30, 6), player_position + Vector2(-10, -5), Color("#a9b6ff"), 4.0, true)
	draw_line(player_position + Vector2(30, 6), player_position + Vector2(10, -5), Color("#a9b6ff"), 4.0, true)
