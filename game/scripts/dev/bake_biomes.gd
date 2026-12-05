extends SceneTree

const Biome = preload("res://scripts/presentation/biome_art.gd")
const Skies = preload("res://scripts/presentation/sky_layers.gd")
const CELL := Vector2i(Biome.CELL)

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var view := SubViewport.new()
	view.size = CELL * Vector2i(5, 2)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		for zone in range(Skies.THEMES.size()):
			var theme: Array = Skies.THEMES[zone]
			for depth in range(2):
				canvas.draw_set_transform(Vector2(CELL * Vector2i(zone, depth) + Vector2i(Biome.PIVOT)))
				var shade := Color(Color(theme[3]).darkened(0.45 if depth == 1 else 0.22), 0.24 + depth * 0.22)
				Biome._draw_terrain(canvas, theme[0], 134.4 - depth * 33.6, shade, Color(Color(theme[4]), 0.15 + depth * 0.13))
	)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	image.save_png("res://assets/sprites/biome_terrain.png")
	quit()
