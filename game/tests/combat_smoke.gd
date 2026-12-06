extends SceneTree

const Combat = preload("res://scripts/combat/combat_world.gd")
const CommonEnemyArt = preload("res://scripts/presentation/common_enemy_art.gd")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run_tests")

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: " + description)

func _run_tests() -> void:
	var variants := {}
	for i in range(11):
		variants[CommonEnemyArt.variant({"kind":"normal","id":i,"row":0})] = true
	check(variants.size() == 11, "all eleven common enemy art variants reachable")
	check(CommonEnemyArt.ATLAS.get_width() == 176 and CommonEnemyArt.ATLAS.get_height() == 132, "common enemy atlas dimensions")
	check(not CommonEnemyArt.supports("bomb") and not CommonEnemyArt.supports("chest"), "special enemy artwork unchanged")
	var c := Combat.new()
	var player := Vector2(240, 700)
	c.reset(42)
	c.step(player)
	check(c.shots.size() == 1, "auto-fire on first tick")
	c.reset(42)
	c.spawn_enemy(Vector2(240, 666), 1, 0.0, true)
	c.step(player)
	check(c.enemies.is_empty(), "shot defeats enemy")
	check(c.score == 0 and c.enemy_kills==1 and c.drops.size()==2, "kill counts XP and marked loot, not score")
	c.drops[0]["pos"]=player
	c.step(player)
	check(c.coins==1 and c.score==1 and c.drops.size()==1,"coin pickup scores once")
	c.step(player)
	check(c.coins==1,"no duplicated pickup")
	c.reset(42)
	c.spawn_enemy(player, 10, 0.0)
	c.step(player)
	check(c.defeated, "enemy contact defeats")
	var stopped_at := c.ticks
	c.step(player)
	check(c.ticks == stopped_at, "defeat stops simulation")
	c.reset(42)
	c.meteors.append({"pos": player, "radius": 23.0})
	c.step(player)
	check(c.defeated, "meteor contact defeats")
	check(c.meteors.is_empty() and c.meteor_impact_tick == c.ticks, "meteor contact consumes meteor and emits one impact")
	c.reset(42)
	c.meteors.append({"pos": Vector2(40, Combat.HEIGHT+46), "radius":23.0})
	c._move_entities(player)
	check(c.meteors.is_empty() and c.meteor_impact_tick == -1, "missed meteor exits silently")
	c.reset(42)
	c.warn_meteor(40.0)
	for i in range(Combat.WARNING_TICKS - 1):
		c.step(player)
	check(c.meteors.is_empty(), "meteor warning precedes spawn")
	c.step(player)
	check(c.meteors.size() == 1 and c.warnings.is_empty(), "warning spawns one meteor")
	c.reset(42)
	c.spawn_row()
	var formation: Array[Dictionary] = c.enemies.duplicate(true)
	c.reset(42)
	c.spawn_row()
	check(c.enemies == formation and c.enemies.size() == 5, "seed reproduces row with one open lane")
	c.reset(42)
	check(c.score == 0 and c.coins == 0 and c.enemies.is_empty() and not c.defeated, "retry clears state")
	c.reset(42)
	c.bosses_defeated=1
	c.spawn_row()
	check(c.enemies.size()==5 and is_equal_approx(float(c.enemies[0]["pos"].x),48.0),"later distributed five-target row")
	check(Combat.Tuning.row_interval(8)<Combat.Tuning.row_interval(0),"stage speeds row clock")
	check(Combat.Tuning.enemy_tier(40,6)>Combat.Tuning.enemy_tier(1,0),"stage durability increases")
	check(Combat.Tuning.boss_hp(20)>Combat.Tuning.boss_hp(5),"boss HP progresses")
	check(Combat.Tuning.environment(2)==0 and Combat.Tuning.environment(3)==1,"three-boss locations")
	check(Combat.Tuning.companion_interval("homing")==6,"ten-Hz standard companions")
	c.reset(42)
	c.warn_meteor(410.0,false)
	c.warn_meteor(410.0,true)
	for i in range(Combat.WARNING_TICKS-Combat.METEOR_LOCK_TICKS):
		c._move_entities(Vector2(410,700))
	check(absf(float(c.warnings[0]["x"])-float(c.warnings[1]["x"]))>=90.0,"double warnings separate at lock")
	var locked_x:=float(c.warnings[1]["x"])
	c._move_entities(Vector2(24,700))
	check(is_equal_approx(float(c.warnings[1]["x"]),locked_x),"locked meteor no longer follows")
	c.reset(42)
	c.spawn_row()
	for i in range(c.enemies.size()-1,-1,-1):
		c.enemies[i]["pos"].y=80.0
		c._kill_enemy(i,true)
	check(c.score==2 and c.coins==2 and c.formations_cleared==1,"direct row bonus")
	c.reset(42)
	c.spawn_enemy(Vector2(240,300),50,0.0)
	var poisoned: Dictionary=c.enemies[0]
	poisoned["poison"]=120
	poisoned["poison_rate"]=5
	for i in range(120):
		c._poison_tick(poisoned)
	check(int(poisoned["hp"])==45,"poison exact cumulative damage")
	# Projectiles must not acquire/kill enemies above the visible arena.
	c.reset(42)
	c.spawn_enemy(Vector2(140,-10),5,0.0)
	c.fire(Vector2(240,100),1,"homing")
	c._resolve_shots()
	check(is_equal_approx(float(c.shots[0]["vel"].x),0.0),"homing ignores offscreen enemy")
	c.shots.clear()
	c.fire(Vector2(140,3),10)
	c._resolve_shots()
	check(int(c.enemies[0]["hp"])==5,"normal projectile cannot kill offscreen enemy")
	c.shots.clear()
	c.enemies[0]["pos"]=Vector2(140,30)
	c.fire(Vector2(240,100),1,"homing")
	c._resolve_shots()
	check(float(c.shots[0]["vel"].x)<0.0,"homing acquires visible enemy")
	c.shots.clear()
	c.fire(Vector2(140,43),10)
	c._resolve_shots()
	check(c.enemies.is_empty(),"visible enemy receives projectile damage")
	# Every damaging path must preserve enemies until the whole sprite enters.
	for role in ["","homing","pierce","power","poison","dog"]:
		c.reset(42)
		c.spawn_enemy(Vector2(140,10),5,0)
		c.fire(Vector2(140,23),99,role)
		c._resolve_shots()
		check(c.enemies.size()==1 and int(c.enemies[0]["hp"])==5 and c.drops.is_empty(),"entrance protects from "+role)
	c.reset(42)
	c.spawn_enemy(Vector2(240,-30),1,0,true)
	c.spawn_enemy(Vector2(240,10),1,0,true)
	c.spawn_enemy(Vector2(240,80),1,0,true)
	c._clear_field()
	check(c.enemies.size()==2 and c.enemy_kills==1,"Rush clears only entered enemies")
	c._blast_sweep(player,3)
	check(c.enemies.size()==2 and c.enemy_kills==1,"Blast protects entering enemies")
	c._kill_enemy(0,true)
	check(c.enemies.size()==2 and c.enemy_kills==1,"direct kill cannot bypass entrance gate")
	c.enemies[0]["pos"]=Vector2(240,80)
	c._blast_sweep(player,3)
	check(c.enemies.size()==1 and c.enemy_kills==2,"Blast damages after entrance")
	c.reset(42)
	c.spawn_enemy(Vector2(240,-30),1,0,true)
	c.spawn_enemy(Vector2(240,10),1,0,true)
	c.spawn_enemy(Vector2(240,80),1,0,false,"bomb")
	for enemy in c.enemies:
		enemy["row"]=1
	c._kill_enemy(2)
	check(c.enemies.size()==2 and c.enemy_kills==1 and c.drops.size()==1,"bomb chain cannot kill entering row")
	c._dog_splash(Vector2(240,25),99,-1)
	check(c.enemies.size()==2 and c.enemy_kills==1,"dog splash protects entering row")
	var entering: Dictionary=c.enemies[0]
	entering["poison"]=120
	entering["poison_rate"]=120
	check(not c._poison_tick(entering) and int(entering["hp"])==1,"poison cannot damage offscreen enemy")
	if failures == 0:
		print("PASS: combat smoke tests")
	quit(0 if failures == 0 else 1)
