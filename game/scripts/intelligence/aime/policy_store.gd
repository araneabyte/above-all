extends RefCounted
const Policy=preload("res://scripts/intelligence/aime/policy_registry.gd")
# Release blockers: no trusted signing key, live provider or approved offer caps.
const BUNDLED_PUBLIC_KEY=""
const APP_CODE: int=13
const MAX_BYTES: int=40000
var path: String="user://above_all_aime_policy.json"
var registry:=Policy.new()
var trusted_pem: String=BUNDLED_PUBLIC_KEY

func configured() -> bool:
	return not trusted_pem.is_empty()

func restore(now: int) -> bool:
	if not configured() or not FileAccess.file_exists(path):
		return false
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()>MAX_BYTES:
		return false
	var raw:=f.get_as_text()
	f.close()
	var envelope: Variant=JSON.parse_string(raw)
	if not _envelope_valid(envelope):
		return false
	return registry.accept_signed(envelope["payload"],envelope["signature"],trusted_pem,now,APP_CODE)

func _envelope_valid(envelope: Variant) -> bool:
	return envelope is Dictionary and envelope.size()==2 and envelope.get("payload") is String and envelope.get("signature") is String

func install(envelope: Dictionary,now: int) -> bool:
	if not configured() or not _envelope_valid(envelope):
		return false
	var candidate:=Policy.new()
	candidate.active=registry.active.duplicate(true)
	candidate.disabled=registry.disabled
	if not candidate.accept_signed(envelope["payload"],envelope["signature"],trusted_pem,now,APP_CODE):
		return false
	var raw:=JSON.stringify(envelope)
	if raw.to_utf8_buffer().size()>MAX_BYTES:
		return false
	# A valid disable takes effect immediately even if cache storage fails.
	# Non-disable updates activate only after atomic cache replacement.
	if candidate.disabled:
		registry.emergency_disable()
	var temp:=path+".tmp"
	var f:=FileAccess.open(temp,FileAccess.WRITE)
	if f==null:
		return false
	f.store_string(raw)
	f.flush()
	var err:=f.get_error()
	f.close()
	if err!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))!=OK:
		return false
	registry=candidate
	return true

func snapshot(install_id: String,consent: bool,now: int) -> Dictionary:
	return registry.snapshot(install_id,consent,now,APP_CODE)
