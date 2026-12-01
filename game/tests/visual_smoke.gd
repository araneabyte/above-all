extends SceneTree
const ThemeKit = preload("res://scripts/presentation/mobile_theme.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const Benchmark = preload("res://scripts/intelligence/benchmark_bot.gd")
const Profile = preload("res://scripts/progression/profile.gd")
var failures: int=0
func _initialize() -> void:
	call_deferred("_test")
func check(ok:bool,label:String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	var t:=ThemeKit.create()
	check(t.has_stylebox("normal","Button"),"mobile theme")
	var bank:=SpriteBank.new()
	var first:=bank.texture("fairy",Color.WHITE,0)
	check(first!=null and first==bank.texture("fairy",Color.WHITE,4),"sprite frame and cache reuse")
	check(bank.texture("fairy",Color.WHITE,1)!=null,"second animation frame")
	var fx:=Effects.new()
	for i in range(40):
		fx.emit(Vector2.ZERO,Color.WHITE)
	check(fx.items.size()==Effects.LIMIT,"bounded effects")
	for i in range(24):
		fx.advance()
	check(fx.items.is_empty(),"effect cleanup")
	var scene: PackedScene=load("res://scenes/gameplay/main.tscn")
	var game=scene.instantiate()
	game.profile.path="user://above_all_visual_%s.json" % str(Time.get_ticks_usec())
	root.add_child(game)
	check(game.home_panel.visible and is_instance_valid(game.crew_preview),"home mounted")
	check(game.crew_preview.texture!=null,"crew preview")
	check(game.character_picker.get_parent()!=game.menu,"loadout separated from home")
	check(game.action_button.text=="FLY","clear primary flight action")
	game._open_crew()
	check(game.crew_dialog.visible,"crew screen available")
	game.crew_dialog.hide()
	game._open_collection()
	check(game.shop_items.get_child_count()>20,"collection content")
	game.shop_dialog.hide()
	game.start_run(42)
	check(not game.home_panel.visible and game.pause_button.visible,"flight HUD visibility")
	game._toggle_pause()
	check(game.action_button.visible and not game.home_panel.visible,"pause controls")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.profile.path))
	game.free()
	var report:=Benchmark.compare([42,77,109],1200)
	check(bool(report["verified"]),"candidate bot replays verify")
	print("BOT COMPARISON: ",report)
	if failures==0:
		print("PASS: mobile presentation and benchmark tests")
	quit(0 if failures==0 else 1)
