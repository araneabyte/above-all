extends "res://scripts/intelligence/aime/ad_provider.gd"
## Explicit test injection only. No network and no real ad impression.
var available: bool=true
var active_attempt: String=""
var events: Array=[]
var show_count: int=0

func ready() -> bool:
	return available and active_attempt.is_empty()

func show(attempt_id: String) -> bool:
	if not ready() or attempt_id.is_empty():
		return false
	active_attempt=attempt_id
	show_count+=1
	return true

func emit_test(kind: String,attempt_id: String="") -> void:
	events.append({"kind":kind,"attempt":active_attempt if attempt_id.is_empty() else attempt_id})

func drain() -> Array:
	var result:=events.duplicate(true)
	events.clear()
	return result

func cancel(attempt_id: String) -> void:
	if active_attempt==attempt_id:
		active_attempt=""
