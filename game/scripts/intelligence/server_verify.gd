extends SceneTree
# Trusted worker entrypoint; reconstructs config from server-issued attempt.
const Replay = preload("res://scripts/intelligence/run_replay.gd")
var args: PackedStringArray
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	args=OS.get_cmdline_user_args()
	if args.size()!=1:
		_emit({"ok":false,"reason":"args"})
		return
	var text:=FileAccess.get_file_as_string(args[0])
	if text.length()>1000000:
		_emit({"ok":false,"reason":"size"})
		return
	var payload: Variant=JSON.parse_string(text)
	if not payload is Dictionary or not payload.get("record") is Dictionary or not payload.get("spec") is Dictionary:
		_emit({"ok":false,"reason":"format"})
		return
	_emit(verify_attempt(payload["spec"],payload["record"]))

static func verify_attempt(spec: Dictionary,record: Dictionary) -> Dictionary:
	if spec.get("ruleset")!=Replay.RULESET or spec.get("character")!="fairy" or spec.get("pets")!=["spark","wisp"] or int(spec.get("damage",-1))!=0 or bool(spec.get("assist",true)):
		return {"ok":false,"reason":"server_spec"}
	if spec.has("raid_boss") and (not (spec["raid_boss"] is int or spec["raid_boss"] is float) or float(spec["raid_boss"])!=int(spec["raid_boss"]) or int(spec["raid_boss"])<0 or int(spec["raid_boss"])>=8):
		return {"ok":false,"reason":"raid_spec"}
	if not record.get("config") is Dictionary or record["config"]!=spec:
		return {"ok":false,"reason":"loadout_mismatch"}
	if not record.get("result") is Dictionary or not bool(record["result"].get("defeated",false)):
		return {"ok":false,"reason":"unfinished"}
	var trusted:=record.duplicate(true)
	trusted["config"]=spec.duplicate(true)
	return Replay.verify(trusted)

func _emit(result: Dictionary) -> void:
	print("AA_VERIFY "+JSON.stringify(result))
	quit(0)
