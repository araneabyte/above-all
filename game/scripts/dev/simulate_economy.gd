extends SceneTree

const Model = preload("res://scripts/dev/economy_model.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		if args.size()!=4 or Array(args).any(func(arg: String) -> bool: return not arg.is_valid_int()):
			printerr("Pass days, flights per play day, play days per week, and tier (0–2).")
			quit(2)
			return
		print(JSON.stringify(Model.run(int(args[0]),int(args[1]),int(args[2]),int(args[3]),42)))
	else:
		for tier in range(3):
			for days in [7,30,90]:
				print(JSON.stringify(Model.run(days,[1,3,6][tier],[3,5,7][tier],tier,42).merged({"tier":tier})))
	quit()
