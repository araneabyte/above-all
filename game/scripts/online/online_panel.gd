extends AcceptDialog
const Client = preload("res://scripts/online/api_client.gd")
signal challenge_ready(spec: Dictionary)
var client: Client
var profile: RefCounted
var url: LineEdit
var key: LineEdit
var user: LineEdit
var pin: LineEdit
var recovery: LineEdit
var other: LineEdit
var raid_id: LineEdit
var output: RichTextLabel
var status: Label
var auth_buttons: Array[Button]=[]
var online_buttons: Array[Button]=[]
var sent: Array=[]
var sent_scope: String=""
var challenge: Dictionary={}
var pending_record: Dictionary={}
var pending_attempt: String=""
var active_attempt: String=""
var active_scope: String=""
var busy: bool=false

func setup(owner_profile: RefCounted) -> void:
	profile=owner_profile
	title="Above All / Online"
	size=Vector2i(438,740)
	client=Client.new()
	add_child(client)
	client.completed.connect(_completed)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(406,650)
	add_child(scroll)
	var content:=VBoxContainer.new()
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",8)
	scroll.add_child(content)
	_label(content,"ONLINE ACCOUNT / OPTIONAL")
	_label(content,"Dedicated staging project only. Practice and online balances are separate. Session ends when the app closes. Starting an online run stores its finished replay locally for submission.")
	url=_field(content,"https://project.supabase.co")
	key=_field(content,"sb_publishable_…")
	key.secret=true
	user=_field(content,"Username (3–6 characters)")
	user.max_length=6
	pin=_field(content,"Seven-digit PIN / new PIN")
	pin.secret=true
	pin.max_length=7
	recovery=_field(content,"Recovery code (recovery only)")
	recovery.secret=true
	recovery.max_length=64
	var row:=HBoxContainer.new()
	content.add_child(row)
	for action in ["register","login","recover"]:
		auth_buttons.append(_button(row,action.capitalize(),_auth.bind(action)))
	status=_label(content,"Not connected")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	online_buttons.append(_button(content,"Refresh server wallet",_call.bind("snapshot",{})))
	online_buttons.append(_button(content,"Upload practice summaries (no online coins)",_sync))
	online_buttons.append(_button(content,"Start online starter Challenge",_issue))
	online_buttons.append(_button(content,"Submit finished Challenge replay",_submit))
	online_buttons.append(_button(content,"Check last submitted Challenge",_attempt_status))
	online_buttons.append(_button(content,"Leaderboard",_call.bind("leaderboard",{})))
	other=_field(content,"Friend username")
	other.max_length=6
	var friends_row:=HBoxContainer.new()
	content.add_child(friends_row)
	for action in ["friend_request","friend_accept","friends"]:
		online_buttons.append(_button(friends_row,{"friend_request":"Request","friend_accept":"Accept","friends":"Friends"}[action],_friend.bind(action)))
	online_buttons.append(_button(content,"Active raids",_call.bind("raids",{})))
	raid_id=_field(content,"Raid ID (join or claim)")
	online_buttons.append(_button(content,"Join raid / verified damage run",_issue_raid))
	online_buttons.append(_button(content,"Discard saved online attempt",_discard_attempt))
	online_buttons.append(_button(content,"Claim eligible raid reward",_claim))
	online_buttons.append(_button(content,"Events",_call.bind("events",{})))
	online_buttons.append(_button(content,"Sign out",_call.bind("logout",{})))
	output=RichTextLabel.new()
	output.bbcode_enabled=false
	output.custom_minimum_size=Vector2(392,180)
	output.fit_content=true
	content.add_child(output)
	_refresh()

func _label(parent: Node, value: String) -> Label:
	var label:=Label.new()
	label.text=value
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _field(parent: Node, placeholder: String) -> LineEdit:
	var field:=LineEdit.new()
	field.placeholder_text=placeholder
	parent.add_child(field)
	return field

func _button(parent: Node, caption: String, callback: Callable) -> Button:
	var button:=Button.new()
	button.text=caption
	button.custom_minimum_size.y=36
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _refresh() -> void:
	var signed_in: bool=not client.token.is_empty()
	for button in auth_buttons:
		button.disabled=busy or signed_in
	for button in online_buttons:
		button.disabled=busy or not signed_in
	url.editable=not signed_in and not busy
	key.editable=url.editable
	user.editable=url.editable
	pin.editable=url.editable
	recovery.editable=url.editable

func _auth(action: String) -> void:
	if not client.configure(url.text.strip_edges(),key.text.strip_edges()):
		status.text="Use a dedicated HTTPS Supabase URL and publishable key."
		return
	var payload: Dictionary={"username":user.text.strip_edges(),"pin":pin.text}
	if action=="recover":
		payload["recovery"]=recovery.text.strip_edges()
	pin.clear()
	recovery.clear()
	_call(action,payload)

func _call(action: String,payload: Dictionary) -> void:
	if busy:
		return
	var err: int=client.call_api(action,payload)
	if err!=OK:
		status.text="Request not sent: "+error_string(err)
		return
	busy=true
	status.text="Request: "+action
	_refresh()

func _sync() -> void:
	sent_scope=client.session_scope()
	sent=profile.prepare_sync(sent_scope)
	if sent.is_empty():
		status.text="No pending practice summaries for this account, or save failed."
		return
	_call("sync",{"events":sent})

func _friend(action: String) -> void:
	_call(action,{"username":other.text.strip_edges()})

func _claim() -> void:
	_call("raid_claim",{"raid_id":raid_id.text.strip_edges()})

func _issue() -> void:
	if not pending_record.is_empty():
		status.text="Submit or finish checking the previous replay first."
		return
	_call("issue_run",{})

func _issue_raid() -> void:
	if not pending_record.is_empty():
		status.text="Submit or discard the previous replay first."
		return
	_call("issue_raid",{"raid_id":raid_id.text.strip_edges()})

func _discard_attempt() -> void:
	if profile.discard_online_attempt(client.session_scope()):
		pending_record={}
		pending_attempt=""
		active_attempt=""
		status.text="Local replay discarded; server attempt may remain until expiry."
	else:
		status.text="Could not discard local evidence."

func _submit() -> void:
	if pending_record.is_empty() or active_scope!=client.session_scope():
		status.text="No finished replay for this account."
		return
	_call("submit_run",{"attempt_id":active_attempt,"record":pending_record})

func _attempt_status() -> void:
	if pending_attempt.is_empty() or active_scope!=client.session_scope():
		status.text="No submitted attempt in this session."
		return
	_call("run_status",{"attempt_id":pending_attempt})

func finish_challenge(record: Dictionary) -> void:
	pending_record=record.duplicate(true)
	if record.is_empty():
		status.text="Run exceeded replay limit; no submission possible."
	else:
		if profile.save_online_attempt(active_scope,active_attempt,pending_record):
			status.text="Replay saved. Open Online and submit explicitly."
		else:
			status.text="Replay save failed; submit before closing the app."

func _completed(action: String,code: int,body: Dictionary) -> void:
	busy=false
	_refresh()
	if not bool(body.get("ok",false)):
		if client.token.is_empty():
			output.text=""
			pending_record={}
			pending_attempt=""
			active_attempt=""
			active_scope=""
		status.text="Request failed (%d): %s" % [code,str(body.get("code","unavailable"))]
		return
	status.text="Success: "+action
	match action:
		"register","login","recover":
			active_scope=client.session_scope()
			var saved: Dictionary=profile.online_attempt(active_scope)
			active_attempt=str(saved.get("id",""))
			pending_record=saved.get("record",{}).duplicate(true)
			pending_attempt=active_attempt if saved.get("status","") in ["submitted","verified","rejected"] else ""
			output.text="Signed in as "+str(client.username)
			if body.has("recovery"):
				output.text+="\nSave this new recovery code privately (shown now):\n"+str(body["recovery"])
		"logout":
			output.text="Signed out. Local practice data remains on device."
			pending_record={}
			active_attempt=""
			pending_attempt=""
			active_scope=""
		"sync":
			var receipts: Array=body.get("receipts",[])
			status.text="Practice receipts saved." if profile.store_sync_receipts(sent_scope,sent,receipts) else "Receipt save failed; retry is safe."
			sent=[]
			output.text=JSON.stringify(receipts,"  ")
		"issue_run","issue_raid":
			challenge=body.get("spec",{})
			active_attempt=str(body.get("attempt_id",""))
			active_scope=client.session_scope()
			challenge["attempt_id"]=active_attempt
			challenge["mode"]=str(body.get("mode","challenge"))
			hide()
			challenge_ready.emit(challenge)
		"submit_run":
			pending_attempt=active_attempt
			if profile.update_online_attempt(active_scope,active_attempt,"submitted"):
				pending_record={}
				output.text="Replay queued. No reward credited yet."
			else:
				output.text="Server accepted replay; local receipt save failed. Retry safely."
		"run_status":
			var current:=str(body.get("status",""))
			if current in ["verified","rejected"]:
				if not profile.update_online_attempt(active_scope,pending_attempt,current):
					status.text="Final state received; local save failed."
			output.text=JSON.stringify(body,"  ")
		_:
			output.text=JSON.stringify(body,"  ")
