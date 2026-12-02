extends RefCounted
## Declarative policy only. No scripts, ad value, score or commercial difficulty input.
const SCHEMA: int=1
const MAX_TTL: int=604800
const DEFAULTS={"provider":"disabled","revive_limit":0,"intro_runs":3,"intro_seconds":600,"cooldown_seconds":120,"session_cap":0,"offer_layout":"compact","preload":"start","telemetry":false,"interstitial":false}
const TRAITS={"provider":["disabled","mock","native"],"revive_limit":[0,1,2],"intro_runs":[0,3],"intro_seconds":[0,600],"cooldown_seconds":[60,120,180],"session_cap":[0,1,2,3],"offer_layout":["compact","results"],"preload":["start","transition"],"telemetry":[false,true],"interstitial":[false]}
var active: Dictionary={}
var disabled: bool=true

static func safe() -> Dictionary:
	var result:=DEFAULTS.duplicate(true)
	result["config_id"]="bundled-disabled"
	result["arm"]="holdout"
	return result

static func _integer(v: Variant,lo: int,hi: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floor(float(v)) and float(v)>=lo and float(v)<=hi

static func _identifier(v: Variant) -> bool:
	if not v is String or v.length()<1 or v.length()>64:
		return false
	for ch in v:
		if not "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-".contains(ch):
			return false
	return true

static func _valid_traits(values: Variant) -> bool:
	if not values is Dictionary:
		return false
	for key in values:
		if not TRAITS.has(key):
			return false
		var permitted:=false
		for allowed in TRAITS[key]:
			var actual: Variant=values[key]
			if allowed is int:
				if _integer(actual,int(allowed),int(allowed)):
					permitted=true
			elif typeof(actual)==typeof(allowed) and actual==allowed:
				permitted=true
		if not permitted:
			return false
	return true

static func validate(doc: Variant,now: int,app_code: int) -> bool:
	if not doc is Dictionary:
		return false
	for key in doc:
		if not key in ["schema_version","config_id","min_app","max_app","issued_at","expires_at","disabled","traits","experiment"]:
			return false
	if not _integer(doc.get("schema_version"),SCHEMA,SCHEMA) or not _identifier(doc.get("config_id")) or not doc.get("disabled") is bool:
		return false
	if not _integer(doc.get("min_app"),1,1000000) or not _integer(doc.get("max_app"),1,1000000):
		return false
	if app_code<int(doc["min_app"]) or app_code>int(doc["max_app"]):
		return false
	if not _integer(doc.get("issued_at"),0,4102444800) or not _integer(doc.get("expires_at"),0,4102444800):
		return false
	var issued:=int(doc["issued_at"])
	var expires:=int(doc["expires_at"])
	if issued>now or expires<=now or expires<=issued or expires-issued>MAX_TTL:
		return false
	if not _valid_traits(doc.get("traits",{})):
		return false
	var experiment: Variant=doc.get("experiment",{})
	if not experiment is Dictionary:
		return false
	if experiment.is_empty():
		return true
	if experiment.size()!=2 or not _identifier(experiment.get("id")) or not experiment.get("arms") is Array:
		return false
	var arms: Array=experiment["arms"]
	if arms.is_empty() or arms.size()>8:
		return false
	var seen: Dictionary={}
	var total:=0
	for arm in arms:
		if not arm is Dictionary or arm.size()!=3 or not _identifier(arm.get("id")) or not _integer(arm.get("weight"),1,10000) or not _valid_traits(arm.get("traits")):
			return false
		if seen.has(arm["id"]):
			return false
		seen[arm["id"]]=true
		total+=int(arm["weight"])
	return total==10000

# Signature covers exact UTF-8 payload bytes, not re-serialized JSON. The caller
# must supply a bundled, trusted RSA public key. Never take a key from a response.
func accept_signed(payload: String,signature_b64: String,trusted_pem: String,now: int,app_code: int) -> bool:
	if payload.is_empty() or payload.to_utf8_buffer().size()>32768 or signature_b64.length()>2048 or trusted_pem.is_empty():
		return false
	var key:=CryptoKey.new()
	if key.load_from_string(trusted_pem,true)!=OK:
		return false
	var digest:=HashingContext.new()
	if digest.start(HashingContext.HASH_SHA256)!=OK:
		return false
	digest.update(payload.to_utf8_buffer())
	if not Crypto.new().verify(HashingContext.HASH_SHA256,digest.finish(),Marshalls.base64_to_raw(signature_b64),key):
		return false
	var parsed: Variant=JSON.parse_string(payload)
	if not validate(parsed,now,app_code):
		return false
	if not active.is_empty():
		if int(parsed["issued_at"])<int(active["issued_at"]):
			return false
		if int(parsed["issued_at"])==int(active["issued_at"]):
			return parsed==active # Identical retry cannot clear an emergency disable.
	active=parsed.duplicate(true)
	disabled=bool(active["disabled"])
	return true

static func resolve(doc: Dictionary,install_id: String,consented: bool,now: int,app_code: int) -> Dictionary:
	if not validate(doc,now,app_code) or bool(doc["disabled"]):
		return safe()
	var result:=safe()
	result["config_id"]=doc["config_id"]
	result.merge(doc.get("traits",{}),true)
	var experiment: Dictionary=doc.get("experiment",{})
	if not experiment.is_empty():
		# Non-consenting users always receive safe holdout, not a hidden variant.
		if not consented or install_id.is_empty():
			return safe()
		var bucket:=int((install_id+":"+str(experiment["id"])).sha256_text().substr(0,8).hex_to_int())%10000
		var cumulative:=0
		for arm in experiment["arms"]:
			cumulative+=int(arm["weight"])
			if bucket<cumulative:
				result.merge(arm["traits"],true)
				result["arm"]=arm["id"]
				break
	if not consented:
		result["telemetry"]=false
	return result

func snapshot(install_id: String,consented: bool,now: int,app_code: int) -> Dictionary:
	if disabled:
		return safe()
	return resolve(active,install_id,consented,now,app_code)

func emergency_disable() -> void:
	disabled=true
