extends Node2D

const RunState = preload("res://scripts/core/run_state.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const WORLD_SIZE := Vector2(480.0, 854.0)
const PLAYER_START := Vector2(240.0, 700.0)
const MIN_POSITION := Vector2(24.0, 106.0)
const MAX_POSITION := Vector2(456.0, 822.0)
const DEFAULT_SEED := 20261201
const STAR_COUNT := 64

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
	player_position = player_position.move_toward(target_position, 1600.0 * delta)
	combat.step(player_position)
	if combat.defeated:
		run.defeat()
		best_score = maxi(best_score, combat.score)
		_clear_input()
	_sync_hud()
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
		start_run(next_seed)
		next_seed += 1

func _sync_hud() -> void:
	match run.phase:
		RunState.Phase.READY:
			state_label.text = "Core combat • v0.0.2"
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
	hint.text = "Run ended • tap Retry" if run.phase == RunState.Phase.DEFEATED else "Drag to steer • auto-fire"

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
	draw_colored_polygon(hull, Color("#7bd6ff"))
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
		draw_circle(p, 8, Color("#f6c85f"))
		draw_arc(p, 5, 0, TAU, 16, Color("#fff1a8"), 2, true)
