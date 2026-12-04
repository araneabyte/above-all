extends RefCounted

const STEPS := [
	"Drag left or right to steer",
	"Line up beneath the target. Your crew fires automatically.",
	"Move into the coin",
	"Catch the gem",
	"Pick up the shield",
	"Move clear of the marked meteor lane",
	"Collect the Meteor Rush token",
	"Dodge the boss volley, then fly beneath the boss to land hits"
]

var stage := 0
var lane := 240.0
var start_position := Vector2.ZERO

func begin(world: RefCounted, player: Vector2) -> void:
	stage=0
	start_position=player
	# Only the lesson spawns enemies. All hits and pickups use normal combat.
	world.next_row_tick=2147483647
	world.last_row_tick=world.next_row_tick
	world.next_meteor_tick=2147483647

func instruction(rushing: bool = false) -> String:
	if stage == 7 and rushing:
		return "Steer through the enemies while Rush is active"
	return STEPS[stage] if stage<STEPS.size() else ""

func advance(world: RefCounted, player: Vector2) -> bool:
	match stage:
		0:
			if absf(player.x-start_position.x)>=70:
				world.spawn_enemy(Vector2(240,390),3,0)
				_next(world)
		1:
			if world.enemy_kills>0:
				_next(world)
		2,3,4,6:
			var kind: String={2:"coin",3:"gem",4:"shield",6:"rush"}[stage]
			if world.last_pickup==kind and world.pickup_serial>=_expected_pickups():
				_next(world)
				if stage==5:
					lane=clampf(player.x,35,445)
					world.warn_meteor(lane)
				elif stage==7:
					world.effects.erase("shield")
					for x in [96, 240, 384]:
						world.spawn_enemy(Vector2(x, maxf(32.0, player.y - 160.0)), 3, 112.0)
			elif world.drops.is_empty():
				world.spawn_drop(Vector2(240,clampf(player.y-150,300,640)),1,kind)
		5:
			if world.warnings.is_empty() and world.meteors.is_empty():
				if absf(player.x-lane)>65:
					_next(world)
				else:
					lane=clampf(player.x,35,445)
					world.warn_meteor(lane)
		7:
			if not world.rushing() and world.boss_count==0 and world.boss_alert==0:
				world._begin_boss_alert()
			if world.boss_ticks>=105 and world.boss_damage>0:
				_next(world)
	return stage==STEPS.size()

func _expected_pickups() -> int:
	return stage-1 if stage<5 else 4

func _next(world: RefCounted) -> void:
	stage+=1
