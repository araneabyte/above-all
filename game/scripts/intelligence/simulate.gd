extends SceneTree

const Benchmark = preload("res://scripts/intelligence/benchmark_bot.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var mode:=args[0] if args.size()>0 else "flight"
	var seeds: Array=[42,77,109]
	var ticks:=3600
	if args.size()>1:
		if not args[1].is_valid_int():
			_usage()
			return
		ticks=int(args[1])
	if args.size()>2:
		seeds=[]
		for item in args.slice(2):
			if not item.is_valid_int():
				_usage()
				return
			seeds.append(int(item))
	if ticks<1 or ticks>Replay.MAX_TICKS or seeds.size()>64:
		_usage()
		return
	if mode=="flight":
		var metrics:=Benchmark.compare(seeds,ticks)
		print(JSON.stringify(metrics,"  "))
		quit(0 if bool(metrics["verified"]) else 1)
		return
	if mode!="assist" and mode!="raids":
		_usage()
		return
	var reports: Array=[]
	var verified:=true
	for seed_value in seeds:
		var slots: Array=range(Catalog.BOSSES.size()) if mode=="raids" else [-1]
		for slot in slots:
			var sample:=Benchmark.sample(int(seed_value),ticks,mode=="assist",int(slot))
			var result: Dictionary=sample["record"]["result"]
			var proof:=Replay.verify(sample["record"])
			verified=bool(proof["ok"]) and verified
			reports.append({"seed":seed_value,"boss":Catalog.BOSSES[slot]["name"] if slot>=0 else "",
				"score":result["score"],"ticks":result["ticks"],"wave":result["wave"],"peak":sample["peak_entities"],
				"formations":sample["formations"],"damage":sample["boss_damage"],"defeat_cause":sample["cause"],"consistent":proof["ok"]})
	print(JSON.stringify({"ruleset":Replay.RULESET,"runs":reports},"  "))
	quit(0 if verified else 1)

func _usage() -> void:
	printerr("Usage: godot --headless --path game --script res://scripts/intelligence/simulate.gd -- [flight|assist|raids] [ticks] [seed ...]")
	quit(2)
