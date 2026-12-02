extends RefCounted
## Consent-gated local aggregate counts; no upload, IDs, ad values or user profiling.
const ALLOWED=["policy_assigned","eligible","blocked","offer_shown","accepted","declined","load_ready","no_fill","error","show_started","reward_received","closed","revive_applied","settlement_completed","timeout"]
const MAX_COUNT: int=1000000
var consent: bool=false
var counts: Dictionary={}

func set_consent(enabled: bool) -> void:
	consent=enabled
	if not consent:
		counts.clear()

func record(event: String) -> void:
	if consent and ALLOWED.has(event):
		counts[event]=mini(MAX_COUNT,int(counts.get(event,0))+1)

func summary() -> Dictionary:
	return counts.duplicate(true) if consent else {}
