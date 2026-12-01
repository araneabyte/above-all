extends Node
# Opt-in transport. No URL or credential is bundled. Opaque session stays in RAM.
signal completed(action: String, status: int, body: Dictionary)
var endpoint: String = ""
var publishable_key: String = ""
var token: String = ""
var username: String = ""
var request: HTTPRequest
var pending: String = ""

func _ready() -> void:
	request=HTTPRequest.new()
	request.timeout=15.0
	request.body_size_limit=262144
	add_child(request)
	request.request_completed.connect(_on_completed)

func configure(project_url: String, key: String) -> bool:
	# Hosted Supabase only; no plaintext HTTP or custom arbitrary destination.
	var regex:=RegEx.new()
	regex.compile("^https://[a-z0-9]+\\.supabase\\.co/?$")
	if not pending.is_empty() or not token.is_empty():
		return false
	if regex.search(project_url)==null or key.is_empty() or key.begins_with("sb_secret_"):
		return false
	# Accept only modern publishable keys, never a legacy JWT which may be a service role.
	if not key.begins_with("sb_publishable_"):
		return false
	endpoint=project_url.trim_suffix("/")+"/functions/v1/above-all-api"
	publishable_key=key
	return true

static func valid_credentials(username: String,pin: String) -> bool:
	var u:=RegEx.new()
	var p:=RegEx.new()
	u.compile("^[A-Za-z0-9]{3,6}$")
	p.compile("^[0-9]{7}$")
	return u.search(username)!=null and p.search(pin)!=null

func call_api(action: String,payload: Dictionary = {}) -> Error:
	if endpoint.is_empty() or not is_instance_valid(request):
		return ERR_UNCONFIGURED
	if not pending.is_empty():
		return ERR_BUSY
	if action in ["register","login","recover"] and not valid_credentials(str(payload.get("username","")),str(payload.get("pin",""))):
		return ERR_INVALID_PARAMETER
	if not action in ["register","login","recover"] and token.is_empty():
		return ERR_UNAUTHORIZED
	var headers:=PackedStringArray(["Content-Type: application/json","apikey: "+publishable_key])
	if not token.is_empty() and not action in ["register","login","recover"]:
		headers.append("Authorization: Bearer "+token)
	pending=action
	var err:=request.request(endpoint,headers,HTTPClient.METHOD_POST,JSON.stringify({"action":action,"payload":payload}))
	if err!=OK:
		pending=""
	return err

func _on_completed(result: int,status: int,_headers: PackedStringArray,bytes: PackedByteArray) -> void:
	var action:=pending
	pending=""
	if result!=HTTPRequest.RESULT_SUCCESS:
		completed.emit(action,0,{"ok":false,"code":"network"})
		return
	var parsed: Variant=JSON.parse_string(bytes.get_string_from_utf8())
	if not parsed is Dictionary:
		completed.emit(action,status,{"ok":false,"code":"invalid_response"})
		return
	if status==200 and parsed.get("ok",false) and action in ["register","login","recover"]:
		token=str(parsed.get("token",""))
		username=str(parsed.get("username",""))
		parsed.erase("token")
	elif status==401 and not action in ["register","login","recover"]:
		token=""
		username=""
	elif status==200 and action=="logout":
		token=""
		username=""
	completed.emit(action,status,parsed)

func session_scope() -> String:
	return endpoint+"#"+username if not token.is_empty() and not username.is_empty() else ""
