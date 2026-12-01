extends SceneTree
const Client = preload("res://scripts/online/api_client.gd")
const Receipts = preload("res://scripts/online/sync_receipts.gd")
const Bot = preload("res://scripts/intelligence/player_bot.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
var failures: int=0
func _initialize() -> void:
	call_deferred("_test")
func check(ok:bool,label:String) -> void:
	if not ok:
		failures+=1
		push_error("FAIL: "+label)
func _test() -> void:
	check(Client.valid_credentials("Ab12","0012345"),"leading zero PIN valid")
	check(not Client.valid_credentials("ab","1234567"),"short username rejected")
	check(not Client.valid_credentials("abcd","123456"),"short PIN rejected")
	check(not Client.valid_credentials("abc_","1234567"),"non-alphanumeric rejected")
	var c:=Client.new()
	root.add_child(c)
	check(not c.configure("http://example.supabase.co","sb_publishable_dummy"),"plaintext endpoint refused")
	check(not c.configure("https://example.supabase.co","sb_secret_dummy"),"secret key refused")
	check(c.configure("https://example.supabase.co","sb_publishable_dummy"),"publishable config accepted")
	check(c.call_api("snapshot")==ERR_UNAUTHORIZED,"no unauthenticated network request")
	c.free()
	var box: Dictionary={"a":{"id":"a","status":"pending"},"b":{"id":"b","status":"pending"}}
	var result:=Receipts.apply(box,[{"id":"a","status":"practice_only"},{"id":"b","status":"conflict"},{"id":"unknown","status":"practice_only"}])
	check(box["a"]["status"]=="pending" and result["a"]["status"]=="practice_only","receipt copy")
	check(result["b"]["status"]=="conflict" and not result.has("unknown"),"conflict retained")
	check(Receipts.batch(result).is_empty(),"acknowledged and conflict not resubmitted")
	var total_score:=0
	var max_entities:=0
	for seed_value in [11,23,42,77,109,301]:
		var sample:=Bot.run(seed_value,false,1200)
		check(bool(Replay.verify(sample["record"])["ok"]),"multi-seed replay "+str(seed_value))
		total_score+=int(sample["record"]["result"]["score"])
		max_entities=maxi(max_entities,int(sample["peak_entities"]))
	print("BATCH BOT SAMPLE: runs=6 total_score=",total_score," max_entities=",max_entities)
	if failures==0:
		print("PASS: online contract and multi-seed simulation tests")
	quit(0 if failures==0 else 1)
