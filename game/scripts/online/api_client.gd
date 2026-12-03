extends Node
# Opt-in transport. No URL or credential is bundled.
const AUTH_ACTIONS := ["register","login","recover","reactivate"]
const Vault = preload("res://scripts/online/session_vault.gd")
var remember: bool=false
var restored_session: bool=false
signal completed(action: String, status: int, body: Dictionary)
var endpoint: String = ""
var publishable_key: String = ""
var token: String = ""
var username: String = ""
var expires_at: int=0
var request: HTTPRequest
var pending: String = ""

func _ready() -> void:
	request=HTTPRequest.new()
	request.timeout=15.0
	request.max_redirects=0
	request.body_size_limit=262144
	add_child(request)
	request.request_completed.connect(_on_completed)

func restore_session() -> bool:
	if not token.is_empty():
		return true
	var saved:=Vault.restore()
	if saved.is_empty():
		return false
	if int(saved.get("expires",0))<=int(Time.get_unix_time_from_system()):
		Vault.clear()
		return false
	var saved_token:=str(saved.get("token",""))
	var saved_user:=str(saved.get("username",""))
	var pattern:=RegEx.new()
	pattern.compile("^[a-f0-9]{64}$")
	if pattern.search(saved_token)==null or not valid_credentials(saved_user,"0000000"):
		Vault.clear()
		return false
	if not configure(str(saved.get("project","")),str(saved.get("key",""))):
		Vault.clear()
		return false
	token=saved_token
	username=saved_user
	expires_at=int(saved["expires"])
	remember=true
	restored_session=true
	return true

func clear_local_session() -> bool:
	token=""
	username=""
	expires_at=0
	remember=false
	restored_session=false
	return Vault.clear()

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
	if (action in AUTH_ACTIONS or action=="delete_account") and not valid_credentials(str(payload.get("username","")),str(payload.get("pin",""))):
		return ERR_INVALID_PARAMETER
	if not action in AUTH_ACTIONS:
		if expires_at>0 and expires_at<=int(Time.get_unix_time_from_system()):
			clear_local_session()
		if token.is_empty():
			return ERR_UNAUTHORIZED
	var headers:=PackedStringArray(["Content-Type: application/json","apikey: "+publishable_key])
	if not token.is_empty() and not action in AUTH_ACTIONS:
		headers.append("Authorization: Bearer "+token)
	pending=action
	request.body_size_limit = 820000 if action=="backup_get" else 262144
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
	if status==200 and parsed.get("ok",false) and action in AUTH_ACTIONS and not bool(parsed.get("inactive",false)):
		token=str(parsed.get("token",""))
		username=str(parsed.get("username",""))
		parsed.erase("token")
		restored_session=false
		expires_at=int(Time.get_unix_time_from_system())+int(parsed.get("expires_in",0))
		if remember:
			parsed["remembered"]=Vault.save({"project":endpoint.trim_suffix("/functions/v1/above-all-api"),
				"key":publishable_key,"username":username,"token":token,"expires":expires_at})
	elif status==401 and not action in AUTH_ACTIONS and action!="delete_account":
		clear_local_session()
	elif status==200 and action in ["logout","deactivate","delete_account"]:
		clear_local_session()
	completed.emit(action,status,parsed)

func session_scope() -> String:
	return endpoint+"#"+username if not token.is_empty() and not username.is_empty() else ""
