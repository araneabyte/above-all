extends SceneTree

const RunState = preload("res://scripts/core/run_state.gd")
const MainScene = preload("res://scenes/gameplay/main.tscn")

var failures: int = 0

func _initialize() -> void:
	call_deferred("_run_tests")

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: " + description)

func _run_tests() -> void:
	var state := RunState.new()
	check(state.phase == RunState.Phase.READY, "ready by default")
	state.start(42)
	state.advance()
	check(state.ticks == 1, "running advances")
	state.toggle_pause()
	state.advance()
	check(state.ticks == 1, "paused does not advance")
	state.toggle_pause()
	state.advance()
	check(state.ticks == 2, "resume advances")
	state.defeat()
	state.advance()
	check(state.ticks == 2 and state.phase == RunState.Phase.DEFEATED, "defeat stops ticks")
	state.reset()
	check(state.ticks == 0 and state.phase == RunState.Phase.READY, "reset")

	var game = MainScene.instantiate()
	game.profile.path="user://above_all_foundation_%s.json" % Time.get_ticks_usec()
	root.add_child(game)
	game.start_run(42)
	var original_stars: PackedVector2Array = game.stars.duplicate()
	game.steer_by(Vector2(9999.0, -9999.0))
	check(game.target_position == Vector2(456.0, 106.0), "steering clamps to playfield")
	game.start_run(42)
	check(game.stars == original_stars, "seeded visuals repeat")
	check(game.player_position == Vector2(240.0, 700.0), "run resets player")
	var fixture_path: String=game.profile.path
	game.free()
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(fixture_path+suffix))
	if failures == 0:
		print("PASS: foundation smoke tests")
	quit(0 if failures == 0 else 1)
