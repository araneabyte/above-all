extends SceneTree
const ThemeKit = preload("res://scripts/presentation/mobile_theme.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const Feedback = preload("res://scripts/presentation/flight_feedback.gd")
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
	check(bank.object_texture("guardian_fairy","rush",Color.WHITE,2,"fairy")!=null,"missing clip falls back")
	check(bank.optional_texture("../invalid","idle",0)==null,"invalid object ID rejected")
	check(bank.object_texture("boss_spread","enter",Color.WHITE,1,"boss")!=null,"boss clip fallback")
	var gem:=bank.approved_drop("gem_green",0)
	var gem_mid:=bank.approved_drop("gem_green",8)
	var gem_last:=bank.approved_drop("gem_green",16)
	check(gem!=null and gem_mid!=null and gem_last!=null and gem!=gem_mid and gem_mid!=gem_last,"three original gem poses")
	check(bank.approved_drop("gem_green",24)==gem_mid and bank.approved_drop("gem_green",32)==gem,"gem rocks 1 2 3 2")
	check(bank.approved_drop("treasure_chest")!=bank.approved_drop("treasure_chest",0,"open"),"treasure chest has distinct opening state")
	check(bank.approved_drop("boss_chest")!=bank.approved_drop("boss_chest",0,"open"),"boss chest has distinct opening state")
	check(bank.approved_drop("fruit_legendary")!=null,"legendary fruit visual available")
	var fx:=Effects.new()
	for i in range(40):
		fx.emit(Vector2.ZERO,Color.WHITE)
	check(fx.items.size()==Effects.LIMIT,"bounded effects")
	for i in range(24):
		fx.advance()
	check(fx.items.is_empty(),"effect cleanup")
	var feedback:=Feedback.new()
	for i in range(40):
		feedback.advance(Vector2(240,700),Vector2(12,0),true,true)
		feedback.notice("test",Vector2(240,500),Color.WHITE)
	check(feedback.trail.size()==Feedback.TRAIL_LIMIT and feedback.popups.size()==Feedback.POPUP_LIMIT,"bounded flight feedback")
	feedback.observe_boss("1",1.0)
	feedback.observe_boss("1",0.5)
	check(is_equal_approx(feedback.boss_display_hp,1.0),"boss delayed health trail")
	feedback.advance(Vector2.ZERO,Vector2.ZERO,false,false)
	check(feedback.trail.is_empty() and feedback.boss_display_hp<1.0,"reduced-motion and health feedback")
	feedback.reset()
	check(feedback.popups.is_empty() and feedback.boss_id.is_empty(),"feedback resets")
	var scene: PackedScene=load("res://scenes/gameplay/main.tscn")
	var game=scene.instantiate()
	game.profile.path="user://above_all_visual_%s.json" % str(Time.get_ticks_usec())
	root.add_child(game)
	check(game.home_panel.visible and is_instance_valid(game.crew_preview),"home mounted")
	check(game.crew_preview.art_id.begins_with("guardian_"),"crew preview")
	check(game.character_picker.get_parent()!=game.menu,"loadout separated from home")
	check(game.action_button.text=="Play","clear primary flight action")
	game._open_crew()
	check(game.crew_dialog.visible,"crew screen available")
	game.crew_dialog.hide()
	game._open_collection()
	check(game.shop_items.get_child_count()==13,"character index")
	game._switch_collection(1)
	check(game.shop_items.get_child_count()==25,"companion index")
	game.shop_dialog.hide()
	game._open_trials()
	check(game.trial_items.get_child_count()==8,"all offline trial opponents available")
	game.trial_dialog.hide()
	game.start_run(42,2)
	check(not game.online_run and game.combat.upcoming_boss_name()=="Fracture","trial opens offline")
	check(game.profile.data["outbox"].is_empty(),"trial does not enqueue competitive data")
	game.start_run(42)
	check(not game.home_panel.visible and not game.pause_button.visible and game.flight_hud.visible,"flight HUD visibility without pause button")
	check(game.flight_hud.best==int(game.profile.data["assist_best"] if game.combat.assisted else game.profile.data["best"]),"local high score reference")
	game.combat.apply_boost("rush")
	game._sync_hud()
	check(game.flight_hud.remaining_seconds==-1 and not game.hud_back.visible and not game.boost_label.visible and not game.state_label.visible,"ordinary flight stays minimal during boosts")
	game.combat.effects["rush"]=0
	game._sync_hud()
	check(game.flight_hud.coins==game.combat.coins,"coin counter follows actual collection")
	check(not game.skill_button.visible,"no skill control on ordinary starter flight")
	game._toggle_pause()
	check(game.action_button.visible and not game.home_panel.visible,"pause controls")
	game._leave_flight()
	game._show_training()
	check(game.tutorial!=null and game.tutorial_tip.visible,"training uses playable flight scene")
	var training_steps: Array[int]=[]
	for i in range(2500):
		if game.tutorial==null:
			break
		var stage: int=game.tutorial.stage
		if not training_steps.has(stage):
			training_steps.append(stage)
		var x:=240.0
		if stage==0:
			x=120.0
		elif stage==5 or (stage==7 and game.combat.boss_ticks<80):
			x=95.0
		game.target_position=Vector2(x,700)
		game._advance_flight(1.0/60.0)
	check(training_steps==[0,1,2,3,4,5,6,7] and bool(game.profile.data["seen_training"]),"training completes through live controls and combat: "+str(training_steps))
	check(int(game.profile.data["coins"])==0 and int(game.profile.data["runs"])==0 and game.profile.data["outbox"].is_empty(),"training cannot grant currency, records or online summaries")
	check(game.profile.set_volumes(41,30,0),"audio preferences save")
	var restored:=Profile.new()
	restored.path=game.profile.path
	restored.load_profile()
	check(int(restored.data["master_volume"])==41 and int(restored.data["sfx_volume"])==0 and bool(restored.data["seen_training"]),"audio and onboarding survive restart")
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.profile.path+suffix))
	game.free()
	var report:=Benchmark.compare([42,77,109],1200)
	check(bool(report["verified"]),"candidate bot replays verify")
	print("BOT COMPARISON: ",report)
	if failures==0:
		print("PASS: mobile presentation and benchmark tests")
	quit(0 if failures==0 else 1)
