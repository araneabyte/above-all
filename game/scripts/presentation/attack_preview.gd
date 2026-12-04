extends Control

const Combat = preload("res://scripts/combat/combat_world.gd")
const Art = preload("res://scripts/presentation/projectile_art.gd")
const Fantasy = preload("res://scripts/presentation/fantasy_art.gd")
const Palette = preload("res://scripts/presentation/mobile_theme.gd")

var world := Combat.new()
var bank: RefCounted
var guardian := ""
var companion := ""
var elapsed := 0
var damage := 0
var stage := 1
var icon_only := false

func setup(id: String, pet: String, power: int, evolution: int) -> void:
	guardian = id
	companion = pet
	damage = power
	stage = evolution
	_restart()

func _restart() -> void:
	world.configure(guardian, [companion] if not companion.is_empty() else [],
		{"power:" + companion: damage, companion: stage}, damage if companion.is_empty() else 0, false, 0.0, -1, false, true)
	world.reset(18)
	elapsed = 0
	if icon_only:
		world.ticks = 1 if companion.is_empty() else 0
		_emit()
	else:
		world.spawn_enemy(Vector2(240,350),100000,0)
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if icon_only or not is_visible_in_tree():
		return
	elapsed += 1
	if elapsed > 650:
		_restart()
	world.ticks = elapsed
	for key in world.effects:
		world.effects[key] = maxi(0,int(world.effects[key])-1)
	world._advance_companions(Vector2(240,700))
	_emit()
	world._resolve_shots()
	queue_redraw()

func _emit() -> void:
	if companion.is_empty():
		world.fire_guardian(Vector2(240,700))
	else:
		world.fire_companions(Vector2(240,700))

func _draw() -> void:
	if icon_only:
		if not world.shots.is_empty():
			var sample := world.shots[0].duplicate()
			sample["pos"] = Vector2(size.x*0.5,6)
			Art.paint(self,bank,sample,0)
		return
	Fantasy.wash(self, Rect2(Vector2.ZERO, size), Color("#C0DDD8"), Color("#EDE5F4"))
	Fantasy.halo(self, Vector2(size.x * 0.5, size.y * 0.28), minf(size.x, size.y) * 0.14,
		Color("#8C73B1", 0.62))
	var scale_factor := minf(size.x / 360.0, size.y / 530.0)
	draw_set_transform(size * 0.5 - Vector2(240, 465) * scale_factor, 0, Vector2.ONE * scale_factor)
	var dummy := bank.object_texture("enemy_normal","flight",Color("#8572BA"),elapsed/7,"enemy") as Texture2D
	if dummy!=null:
		draw_texture_rect(dummy,Rect2(216,326,48,48),false)
	var crew_id := "guardian_" + guardian if companion.is_empty() else "companion_" + companion
	var at := Vector2(240, 687) if companion.is_empty() else Combat.companion_position(Vector2(240, 686), 0)
	var fallback := guardian if companion.is_empty() else (companion if world.Catalog.ANIMALS.has(companion) else "pet")
	var launcher: Texture2D = bank.object_texture(crew_id, "flight", Palette.JADE, 0, fallback)
	if launcher != null:
		draw_texture_rect(launcher, Rect2(at - Vector2(24, 24), Vector2(48, 48)), false)
	for shot in world.shots:
		Art.paint(self, bank, shot, elapsed)
	draw_set_transform(Vector2.ZERO)
