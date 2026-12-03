extends SceneTree

const Project = preload("res://scripts/dev/studio_project.gd")
const Bank = preload("res://scripts/presentation/sprite_bank.gd")
const Canvas = preload("res://scripts/dev/studio_canvas.gd")
const Combat = preload("res://scripts/combat/combat_world.gd")
const Profile = preload("res://scripts/progression/profile.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
const Model = preload("res://scripts/dev/economy_model.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: "+description)

func _run() -> void:
	var project := Project.new()
	project.root = "user://studio_fixture_"+Crypto.new().generate_random_bytes(6).hex_encode()
	DirAccess.make_dir_recursive_absolute(project.root)
	_check_content(project)
	_check_flight()
	_check_progress(profile_in(project.root))
	var result := Model.run(7,1,3,0,42)
	check(int(result["flights"])==3 and int(result["coins_balance"])>=0,"economy model uses the selected cadence")
	_delete_tree(project.root)
	if failures == 0:
		print("PASS: Content Studio, objective periods, backup recovery and formation regressions")
	quit(0 if failures == 0 else 1)

func profile_in(folder: String) -> Profile:
	var profile := Profile.new()
	profile.path = folder.path_join("journal.json")
	profile.load_profile()
	return profile

func _check_content(project: Project) -> void:
	var image := Image.create_empty(24,12,false,Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0,0,12,12),Color(1,0,0,0.72))
	image.fill_rect(Rect2i(12,0,12,12),Color(0,1,0,0.65))
	var png := project.root.path_join("guardian_fairy.png")
	var webp := project.root.path_join("guardian_fairy.webp")
	check(image.save_png(png)==OK and image.save_webp(webp,true)==OK,"transparent source fixtures")
	check(project.read_image(png)!=null and project.read_image(webp)!=null,"PNG and WebP import")
	check(project.clip_path("../guardian_fairy","flight").is_empty(),"reject invalid stable paths")
	var clip := {"columns":2,"rows":1,"sequence":[1,0,1],"durations":[4,6,8],
		"ping_pong":true,"loop":true,"markers":{"1":"impact"},"mirror":true,"rotation":12}
	check(not project.save_clip("guardian_fairy","flight",image,clip.merged({"columns":5},true)),"invalid sprite grid rejected")
	check(project.save_clip("guardian_fairy","flight",image,clip),"validated sheet persisted")
	check(project.export_clip("guardian_fairy","flight",ProjectSettings.globalize_path(project.root.path_join("export"))),"clip exports as registry PNG and config")
	var lab := Bank.new()
	lab.preview_root = project.root.path_join("sprites")
	var frame := lab.exact_texture("guardian_fairy","flight",0) as AtlasTexture
	check(frame!=null and float(frame.region.position.x)==12.0,"saved timeline selects source cells in edited order")
	check(Bank.new().exact_texture("guardian_fairy","flight")==null,"ordinary bank cannot see lab assets")
	image.fill(Color.BLUE)
	check(project.save_clip("guardian_fairy","flight",image,clip),"replace draft image safely")
	lab.invalidate()
	check(lab.exact_texture("guardian_fairy","flight")!=null,"replacement reopens")
	check(Bank.frame_at([4,10,18],20,true,true)==1 and Bank.frame_at([4,10,18],25,true,true)==0,"ping-pong handles nonuniform durations")
	var file := project.root.path_join("tuning.json")
	check(project.save_preset(file,{"bird_radius":12,"shot_radius":5,"boss_interval":1.2}),"bounded tuning saves")
	check(project.read_preset(file)["values"]["shot_radius"]==5,"fresh tuning reload")
	check(not project.save_preset(file,{"bird_radius":90}) and project.read_preset(file)["values"]["bird_radius"]==12,
		"invalid configuration cannot replace good draft")

func _check_flight() -> void:
	var world := Combat.new()
	world.lab_active = true
	world.lab_tuning = {"bird_radius":10,"guardian_radius":20,"boss_radius":110,"capy_duration":125,"shot_radius":4}
	world.configure("fairy",["bird","capybara"],{},0,false,0.0,2)
	world.reset(77)
	check(is_equal_approx(world.player_radius(),18) and Combat.GUARDIAN_SIZE==Vector2(112,118),"bird radius and visual dimensions independent")
	world.rehearse_phase(2)
	check(int(world.boss["phase"])==2 and world.enemies.size()==2,"direct Fracture phase 2 uses the existing split logic")
	world._take_hit("fixture")
	check(int(world.effects["capy_shield"])==125,"controlled hit uses supported capybara shield timing")
	var preview := Canvas.new()
	preview.moving = true
	preview.tuning = {"damage":8,"count":3,"interval":7,"homing_range":700,"shot_radius":4}
	preview.projectile_role = "homing"
	for i in range(130):
		preview.step_projectiles()
	check(preview.world.ticks==130 and preview.world.enemy_kills>0,"projectile preview resolves shots against a moving target")
	preview.free()

	var public_world := Combat.new()
	public_world.reset(29)
	public_world.wave=9
	public_world.bosses_defeated=2
	public_world.spawn_row()
	var formation := public_world.enemies.duplicate(true)
	check(formation.size()==5 and formation.all(func(enemy: Dictionary) -> bool:
		return bool(enemy.get("staggered")) and float(enemy["pos"].y)<0),"new waves have an open lane and enter out of view")
	check(formation.any(func(enemy: Dictionary) -> bool: return enemy["kind"]=="shadow"),"mixed formation includes the fast role")
	public_world.reset(29)
	public_world.wave=9
	public_world.bosses_defeated=2
	public_world.spawn_row()
	check(public_world.enemies==formation,"mixed formation is seed deterministic")
	check(Replay.RULESET=="flight-0.9.0","new formation ruleset")

func _check_progress(profile: Profile) -> void:
	var now := 1796169600
	var initial := int(profile.data["coins"])
	check(profile.claim_objective("daily_gift",now) and not profile.claim_objective("daily_gift",now),"daily reward settles once")
	check(not profile.claim_objective("daily_gift",now-86400),"clock rollback cannot repeat daily reward")
	for i in range(3):
		profile.settle("run-%d" % i,12,12,0,false,"fairy",[],3,60,{},{"now":now,"bosses":2})
	profile.settle("run-0",12,12,0,false,"fairy",[],3,60,{},{"now":now,"bosses":2})
	check(profile.claim_objective("daily_flights",now) and profile.claim_objective("weekly_bosses",now),"objectives share existing settled flight counters")
	check(profile.claim_objective("daily_gift",now+86400) and not profile.data["objectives"]["history"].is_empty(),"UTC rollover records history")
	check(not profile.claim_objective("weekly_bosses",now+7*86400),"weekly period resets")
	check(int(profile.data["coins"])>initial,"rewards recorded in the atomic journal")
	var request := profile.prepare_backup("account_a")
	var reopened:=Profile.new()
	reopened.path = profile.path
	reopened.load_profile()
	reopened.data["coins"] += 10
	check(reopened.prepare_backup("account_a")["journal"]==JSON.parse_string(JSON.stringify(request["journal"])),
		"pending snapshot retries unchanged after reopening")
	check(reopened.prepare_backup("account_b").is_empty(),"pending upload cannot cross accounts")
	check(reopened.record_backup("account_a",1) and reopened.data["pending_backup"].is_empty(),"acknowledgement clears the pending request")
	check(reopened.set_reminder_category("raids",false) and not reopened.reminder_enabled("raids"),"notification category defers to saved preference")
	var unpromoted:=Profile.new()
	unpromoted.path = profile.path+".fresh"
	check(unpromoted._write_snapshot(unpromoted.path+".tmp",JSON.stringify(profile.data)),"first-save interrupted journal fixture")
	unpromoted.load_profile()
	check(unpromoted.recovered_backup and int(unpromoted.data["coins"])==int(profile.data["coins"]),"valid interrupted first save recovered")

func _delete_tree(path: String) -> void:
	for file in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file))
	for folder in DirAccess.get_directories_at(path):
		_delete_tree(path.path_join(folder))
	DirAccess.remove_absolute(path)
