extends SceneTree
const ThemeKit = preload("res://scripts/presentation/mobile_theme.gd")
const SpriteBank = preload("res://scripts/presentation/sprite_bank.gd")
const Effects = preload("res://scripts/presentation/combat_fx.gd")
const Feedback = preload("res://scripts/presentation/flight_feedback.gd")
const Benchmark = preload("res://scripts/intelligence/benchmark_bot.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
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
	var display: Font=ThemeKit.display_font()
	check(display!=null and display.get_string_size("Above All").x>0,"display font loads or safely falls back")
	check(display==ThemeKit.display_font() and t.get_font("font","ArcadeHeading")==display,"display font cached and shared")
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
	check(game.home_panel.visible and game.home_panel.islands.size()==6 and not game.action_button.visible,"six shortcuts with no Play button")
	_test_idle_layout(game)
	_test_idle_input(game)
	_test_island_routes(game)
	game._open_crew()
	check(game.crew_dialog.visible,"crew screen available")
	game.crew_dialog.hide()
	game._open_characters()
	check(game._current_screen()=="characters" and game.detail_id==game.profile.flight_guardian(),"Characters opens on the equipped Guardian")
	var hero: Control = game.detail_items.get_node_or_null("GuardianArtwork")
	var demo = game.detail_items.find_child("ProjectileDemo", true, false)
	check(hero != null and hero.get_parent() == game.detail_items and demo != null and demo.compact,
		"Guardian artwork sits directly in the showcase with a compact attack preview")
	check(demo.world.shots.size() > 0 and demo.world.shots[0]["guardian"] == game.detail_id,
		"Compact Guardian preview draws the live combat projectile")
	game._step_detail(1)
	check(game.detail_id!="fairy","Showcase arrows browse Guardians directly")
	game._switch_collection(0)
	check(game._current_screen()=="collection" and game.collection_items.get_child(0).get_child_count()==10,"Optional release collection grid")
	game._switch_collection(1)
	check(game.collection_items.get_child(0).get_child_count()==30,"owned and locked companion portrait grid")
	game._open_companion_detail("mouse")
	check(game.detail_id=="mouse" and game._current_screen()=="detail","locked animal can be inspected")
	game._show_attack("","mouse",1,1)
	check(game.attack_dialog.visible and game.attack_preview.world.pet_ids==["mouse"],"projectile preview uses combat loadout")
	game.attack_dialog.hide()
	game._back_screen()
	game._back_screen()
	game._open_raids()
	game._open_trials()
	check(game.trial_items.get_child_count()==15,"all offline trial opponents available")
	game._start_trial(2)
	check(not game.online_run and game.combat.upcoming_boss_name()=="Jellyfish","trial opens offline")
	check(game.profile.data["outbox"].is_empty(),"trial does not enqueue competitive data")
	game.start_run(42)
	check(not game.home_panel.visible and not game.has_node("HUD/PauseButton") and game.flight_hud.visible,"flight HUD visibility without pause button")
	game.combat.score = 36
	game._sync_flight_hud()
	check(game.flight_hud.points == 36, "HUD shows live score")
	game.combat.apply_boost("rush")
	game._sync_hud()
	check(game.flight_hud.remaining_seconds==-1 and not game.state_label.visible,"ordinary flight stays minimal during boosts")
	game.combat.effects["rush"]=0
	game._sync_hud()
	check(game.flight_hud.coins==game.combat.coins,"coin counter follows actual collection")
	check(not game.skill_button.visible,"no skill control on ordinary starter flight")
	var player: Vector2 = game.player_position
	game.combat.spawn_enemy(player, 10, 0)
	game._advance_flight(1.0 / 60.0)
	check(game.combat.base_lives == 2 and game.position != game.field_origin and game.player_position == player
		and game.get_node("HUD").offset == game.field_origin, "shake offsets drawing only")
	game.active_touch = 0
	var shake_drag := InputEventScreenDrag.new()
	shake_drag.index = 0
	shake_drag.relative = Vector2(17, -8)
	game._unhandled_input(shake_drag)
	check(game.target_position == player + Vector2(17, -8), "touch movement through shake remains identical")
	game.profile.data["motion"] = false
	game._update_hit_shake()
	check(game.position == game.field_origin, "reduced motion suppresses shake")
	game.profile.data["motion"] = true
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(game.home_panel.visible and game.run.phase == game.RunState.Phase.READY,"backgrounding ends the flight")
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
	check(game.guide_dialog.visible,"completed lesson opens equipment and ability guide")
	game.guide_dialog.hide()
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


func _test_idle_layout(game) -> void:
	var original: Rect2 = game.safe_bounds
	for dimensions in [Vector2(480,854),Vector2(480,960),Vector2(480,1040),Vector2(480,1067),Vector2(480,1174),Vector2(641,854)]:
		var pad := Vector2(8,32)
		game.safe_bounds = Rect2((game.WORLD_SIZE-dimensions)*0.5+pad,dimensions-pad*2)
		game._apply_safe_layout()
		var previous := Rect2()
		for island in game.home_panel.islands:
			var box := Rect2(island.position,island.size)
			check(game.safe_bounds.encloses(box),"island hitbox within safe insets "+str(dimensions))
			check(not box.has_point(game.PLAYER_START),"islands outside crew")
			check(not box.intersects(previous),"adjacent island bounds do not overlap")
			previous = box
		check(game.safe_bounds.encloses(Rect2(game.player_button.position,game.player_button.size)),"profile fits safe area")
	game.safe_bounds = original
	game._apply_safe_layout()

func _test_idle_input(game) -> void:
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 1
	touch.position = game.PLAYER_START+game.position
	game._unhandled_input(touch)
	touch.pressed = false
	game._unhandled_input(touch)
	check(game.run.phase==game.RunState.Phase.READY,"ordinary tap does not fly")
	touch.pressed = true
	touch.position = Combat.companion_position(game.PLAYER_START,0)+game.position
	game._unhandled_input(touch)
	touch.pressed = false
	game._unhandled_input(touch)
	check(game._current_screen()=="detail" and game.detail_id==game.profile.data["equipped_instances"][0],"tap companion opens its detail")
	game._back_screen()
	touch.pressed = true
	touch.position = Vector2(81,240)+game.position
	game._unhandled_input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = game.PLAYER_START+game.position
	game._unhandled_input(drag)
	check(game.run.phase==game.RunState.Phase.READY,"drag starting in island lane does not fly")
	touch.position = game.PLAYER_START+game.position
	game._unhandled_input(touch)
	drag.position = game.PLAYER_START+Vector2(9,0)+game.position
	game._unhandled_input(drag)
	check(game.run.phase==game.RunState.Phase.READY,"small motion does not fly")
	drag.position += Vector2(29,0)
	game._unhandled_input(drag)
	check(game.tutorial!=null and game.player_position==game.PLAYER_START and game.target_position.x>game.PLAYER_START.x,
		"first intentional drag enters training without teleport")
	game._leave_flight()


func _test_island_routes(game) -> void:
	var expected := ["store", "events", "characters", "ranks", "quests", "raids"]
	for index in range(expected.size()):
		game.home_panel.islands[index].pressed.emit()
		var id: String = expected[index]
		check(game._current_screen()==id and not game.home_panel.visible, "%s replaces Home" % id)
		for route in game.island_screens:
			check(game.island_screens[route].visible == (route == id), "only the current destination is visible")
		check(game.island_screens[id].size == game.field_bounds.size, "destination covers the viewport")
		var press := InputEventScreenTouch.new()
		press.pressed = true
		press.position = game.PLAYER_START
		var drag := InputEventScreenDrag.new()
		drag.position = game.PLAYER_START + Vector2(60,0)
		game._unhandled_input(press)
		game._unhandled_input(drag)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		check(game.home_panel.visible and game.screen_stack.is_empty() and game.run.phase==game.RunState.Phase.READY,
			"Android Back returns to idle flight")
	game._open_store()
	var cards := game.island_screens["store"].body.get_node("GuardianCards") as GridContainer
	check(cards.columns == 2 and cards.get_child_count() == 10, "Store Guardians form a two-column card grid")
	var offer := cards.get_child(4) as Button
	check(offer.accessibility_name.contains("250 coins") and offer.accessibility_description.contains("150"), "Locked card exposes price and score gate")
	offer.pressed.emit()
	check(game.screen_stack == ["store", "detail"] and game.detail_id == "ascendant", "A Store card opens its dedicated purchase detail")
	game._back_screen()
	for category in range(1, 5):
		game._select_store_category(category)
		var offers := game.island_screens["store"].body.get_node("MarketOffers") as GridContainer
		check(offers.columns == 2 and offers.get_child_count() > 0, "market category %d uses illustrated two-column cards" % category)
	game._open_inventory()
	game._open_fruit()
	check(game.screen_stack==["store","inventory","fruit"],"fruit opening keeps its route history")
	game.profile.data["eggs"] = 1
	var before: int = game.profile.data["crew_instances"].size()
	game._hatch_companion()
	game._skip_fruit_reveal()
	game._hatch_companion()
	check(game.fruit_skipped and game.profile.data["eggs"] == 0 and game.profile.data["crew_instances"].size() == before + 1,
		"skipping the reveal and repeated taps preserve exactly one reward")
	game.island_screens["fruit"].back_button.pressed.emit()
	check(game._current_screen()=="inventory","header Back returns to the inventory")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game._current_screen()=="store","Android Back returns to the store")
	game._back_screen()
