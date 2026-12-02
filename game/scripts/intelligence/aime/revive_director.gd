extends RefCounted
## Monotonic clock supplied by caller; attempt IDs isolate late callbacks.
const Provider=preload("res://scripts/intelligence/aime/ad_provider.gd")
enum State { IDLE, OFFER, SHOWING, REWARDED, FINISHED }
const MAX_SHOW_MS: int=120000
const CLOSE_GRACE_MS: int=3000
var provider: RefCounted=Provider.new()
var policy: Dictionary={}
var state: State=State.IDLE
var run_id: String=""
var attempt: String=""
var offered: int=0
var revived: int=0
var session_offers: int=0
var last_offer_ms: int=-1000000000
var deadline: int=0
var reason: String=""
var closed: bool=false
var earned: bool=false

func begin(id: String,snapshot: Dictionary) -> void:
	if not attempt.is_empty():
		provider.cancel(attempt)
	run_id=id
	policy=snapshot.duplicate(true)
	attempt=""
	state=State.IDLE
	offered=0
	revived=0
	reason=""
	closed=false
	earned=false

func offer(now_ms: int,completed_runs: int,session_age_ms: int,eligible_mode: bool,permitted: bool) -> bool:
	if state!=State.IDLE or run_id.is_empty():
		return false
	reason="unavailable"
	# This build supports only explicitly injected mock provider. No live ads.
	if not permitted or not eligible_mode or policy.get("provider")!="mock":
		return false
	if offered>=int(policy.get("revive_limit",0)) or session_offers>=int(policy.get("session_cap",0)):
		reason="cap"
		return false
	if completed_runs<int(policy.get("intro_runs",0)) or session_age_ms<int(policy.get("intro_seconds",0))*1000:
		reason="intro"
		return false
	if now_ms-last_offer_ms<int(policy.get("cooldown_seconds",120))*1000:
		reason="cooldown"
		return false
	if not provider.ready():
		return false
	offered+=1
	session_offers+=1
	last_offer_ms=now_ms
	attempt=run_id+":"+str(offered)
	state=State.OFFER
	reason=""
	return true

func accept(now_ms: int,permitted: bool) -> bool:
	if state!=State.OFFER:
		return false
	if not permitted or not provider.show(attempt):
		finish("unavailable")
		return false
	state=State.SHOWING
	deadline=now_ms+MAX_SHOW_MS
	return true

func poll(now_ms: int) -> void:
	if state!=State.SHOWING:
		return
	if now_ms>deadline:
		finish("timeout")
		return
	for event in provider.drain():
		if not event is Dictionary or event.get("attempt")!=attempt:
			continue
		match str(event.get("kind","")):
			"reward":
				earned=true
			"closed":
				if not closed:
					closed=true
					deadline=mini(deadline,now_ms+CLOSE_GRACE_MS)
			"error","no_fill","skip":
				finish(str(event["kind"]))
				return
		if closed and earned:
			state=State.REWARDED
			provider.cancel(attempt)
			return

func consume_reward() -> bool:
	if state!=State.REWARDED:
		return false
	revived+=1
	state=State.IDLE
	attempt=""
	closed=false
	earned=false
	return true

func finish(why: String="declined") -> void:
	if not attempt.is_empty():
		provider.cancel(attempt)
	state=State.FINISHED
	reason=why
