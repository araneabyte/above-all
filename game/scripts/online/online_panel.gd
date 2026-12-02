extends AcceptDialog
const Client = preload("res://scripts/online/api_client.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
signal challenge_ready(spec: Dictionary)
signal policy_envelope(envelope: Dictionary)
signal account_authenticated
var client: Client
var profile: RefCounted
var url: LineEdit
var key: LineEdit
var user: LineEdit
var pin: LineEdit
var recovery: LineEdit
var remember_session: CheckButton
var restore_checked: bool=false
var local_signout: bool=false
var other: LineEdit
var raid_items: VBoxContainer
var policy_button: Button
var policy_refresh_enabled: bool=false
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
var dev_online: bool=false

func setup(owner_profile: RefCounted) -> void:
	profile=owner_profile
	title="Account & online play"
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
	_label(content,"Account")
	_label(content,"Sign in for shared raids and ranked flights. Your local flight journal has its own wallet.")
	url=_field(content,"https://project.supabase.co")
	key=_field(content,"sb_publishable_…")
	key.secret=true
	dev_online=OS.get_cmdline_user_args().has("--dev-online")
	url.text=str(ProjectSettings.get_setting("above_all/online/project_url",""))
	key.text=str(ProjectSettings.get_setting("above_all/online/publishable_key",""))
	user=_field(content,"Username (3–6 characters)")
	user.max_length=6
	pin=_field(content,"Seven-digit PIN / new PIN")
	pin.secret=true
	pin.max_length=7
	recovery=_field(content,"Recovery code (recovery only)")
	recovery.secret=true
	recovery.max_length=64
	remember_session=CheckButton.new()
	remember_session.text="Remember on this device"
	remember_session.visible=Client.Vault.available()
	content.add_child(remember_session)
	var row:=HBoxContainer.new()
	content.add_child(row)
	for action in ["register","login","recover"]:
		auth_buttons.append(_button(row,action.capitalize(),_auth.bind(action)))
	status=_label(content,"Not connected")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	online_buttons.append(_button(content,"Refresh server wallet",_call.bind("snapshot",{})))
	policy_button=_button(content,"Refresh signed policy",_call.bind("aime_policy",{}))
	policy_button.hide()
	online_buttons.append(policy_button)
	online_buttons.append(_button(content,"Upload practice records (no coin reward)",_sync))
	online_buttons.append(_button(content,"Start Challenge",_issue))
	online_buttons.append(_button(content,"Submit finished replay",_submit))
	online_buttons.append(_button(content,"Check submitted run",_attempt_status))
	online_buttons.append(_button(content,"Leaderboard",_call.bind("leaderboard",{})))
	other=_field(content,"Friend username")
	other.max_length=6
	var friends_row:=HBoxContainer.new()
	content.add_child(friends_row)
	for action in ["friend_request","friend_accept","friends"]:
		online_buttons.append(_button(friends_row,{"friend_request":"Request","friend_accept":"Accept","friends":"Friends"}[action],_friend.bind(action)))
	online_buttons.append(_button(content,"Active raids",_call.bind("raids",{})))
	raid_items=VBoxContainer.new()
	content.add_child(raid_items)
	online_buttons.append(_button(content,"Abandon unsubmitted attempt",_discard_attempt))
	online_buttons.append(_button(content,"Events",_call.bind("events",{})))
	online_buttons.append(_button(content,"Sign out",_sign_out))
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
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

func resume_if_remembered() -> void:
	if restore_checked:
		return
	restore_checked=true
	if client.restore_session():
		_restore_attempt()
		status.text="Signed in as "+client.username
		_refresh()

func _restore_attempt() -> void:
	active_scope=client.session_scope()
	var saved: Dictionary=profile.online_attempt(active_scope)
	active_attempt=str(saved.get("id",""))
	pending_record=saved.get("record",{}).duplicate(true)
	pending_attempt=active_attempt if saved.get("status","") in ["submitted","verified","rejected"] else ""

func _refresh() -> void:
	var signed_in: bool=not client.token.is_empty()
	for button in auth_buttons:
		button.disabled=busy or signed_in
		button.visible=not signed_in
	for button in online_buttons:
		button.disabled=busy or not signed_in
		button.visible=signed_in
	raid_items.visible=signed_in and not busy
	url.editable=not signed_in and not busy
	key.editable=url.editable
	user.editable=url.editable
	pin.editable=url.editable
	recovery.editable=url.editable
	remember_session.disabled=not url.editable
	remember_session.visible=Client.Vault.available() and not signed_in
	url.visible=dev_online and not signed_in
	key.visible=url.visible
	user.visible=not signed_in
	pin.visible=not signed_in
	recovery.visible=not signed_in
	other.visible=signed_in
	if is_instance_valid(policy_button):
		policy_button.visible=policy_refresh_enabled and signed_in

func _auth(action: String) -> void:
	if not client.configure(url.text.strip_edges(),key.text.strip_edges()):
		status.text="Online service is not configured. You can still play offline." if not dev_online else "Use a dedicated HTTPS Supabase URL and publishable key."
		return
	var payload: Dictionary={"username":user.text.strip_edges(),"pin":pin.text}
	if action=="recover":
		payload["recovery"]=recovery.text.strip_edges()
	client.remember=remember_session.visible and remember_session.button_pressed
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
	status.text="Connecting…"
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

func _issue() -> void:
	if not pending_record.is_empty():
		status.text="Submit or abandon the previous replay first."
		return
	_call("issue_run",{})

func _issue_raid(id: String) -> void:
	if not pending_record.is_empty():
		status.text="Submit or abandon the previous replay first."
		return
	_call("issue_raid",{"raid_id":id})

func _discard_attempt() -> void:
	if active_attempt.is_empty() or active_scope!=client.session_scope():
		status.text="There is no unsubmitted attempt on this device."
		return
	_call("abandon_run",{"attempt_id":active_attempt})

func _sign_out() -> void:
	_call("logout",{})
	local_signout=true
	var cleared:=client.clear_local_session()
	remember_session.set_pressed_no_signal(false)
	_forget_session_view()
	output.text="Signed out on this device." if cleared else "Signed out. The encrypted session could not be removed."
	_refresh()

func _forget_session_view() -> void:
	pending_record={}
	pending_attempt=""
	active_attempt=""
	active_scope=""
	_clear_raids()

func _clear_raids() -> void:
	for child in raid_items.get_children():
		raid_items.remove_child(child)
		child.queue_free()

func _show_raids(items: Array,energy: int=0) -> void:
	_clear_raids()
	for item in items:
		if not item is Dictionary:
			continue
		var id:=str(item.get("id",""))
		var hp:=int(item.get("hp",0))
		var max_hp:=maxi(1,int(item.get("max_hp",1)))
		var damage:=int(item.get("your_damage",0))
		var slot:=clampi(int(item.get("boss_slot",0)),0,Catalog.BOSSES.size()-1)
		_label(raid_items,"%s  ·  %s" % [item.get("title","Raid"),Catalog.BOSSES[slot]["name"]])
		var health:=ProgressBar.new()
		health.max_value=max_hp
		health.value=hp
		health.show_percentage=false
		health.custom_minimum_size.y=16
		raid_items.add_child(health)
		var ends:=str(item.get("ends_at","")).replace("T"," ").left(16)
		_label(raid_items,"%d / %d HP  ·  Your damage %d\n%s" % [hp,max_hp,damage,("Closes "+ends+" UTC") if hp>0 else "Boss defeated"])
		if bool(item.get("open",false)):
			var join_button:=_button(raid_items,"Join raid · 1 energy" if energy>0 else "No raid energy",_issue_raid.bind(id))
			join_button.disabled=energy<=0
		elif hp==0 and damage>0:
			var claimed:=bool(item.get("claimed",false))
			var action:=_button(raid_items,"Reward claimed" if claimed else "Claim %d coins" % int(item.get("reward_coins",0)),_call.bind("raid_claim",{"raid_id":id}))
			action.disabled=claimed
	output.text="Raid energy: %d · regenerates every 20 min up to 7\n%s" % [energy,"No raids available." if items.is_empty() else "60-second attempts"]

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
			_forget_session_view()
		if action=="logout" and local_signout:
			local_signout=false
			status.text="Server could not confirm sign-out."
			return
		var error_code:=str(body.get("code","unavailable"))
		if error_code=="network":
			status.text="Connection unavailable. Your local flight journal is ready to use."
		elif error_code=="active_attempt":
			var existing:=str(body.get("attempt_id",""))
			if not existing.is_empty() and pending_record.is_empty():
				active_attempt=existing
				active_scope=client.session_scope()
			status.text="An attempt is already open. Submit it on the original device or abandon it."
		else:
			status.text="Request failed (%d) · %s" % [code,error_code]
		return
	status.text=""
	match action:
		"register","login","recover":
			_restore_attempt()
			if client.remember and not bool(body.get("remembered",false)):
				status.text="Could not remember this session on this device."
			account_authenticated.emit()
			output.text="Signed in as "+str(client.username)
			if body.has("recovery"):
				output.text+="\nSave this new recovery code privately (shown now):\n"+str(body["recovery"])
		"logout":
			local_signout=false
			_forget_session_view()
		"abandon_run":
			if profile.discard_online_attempt(active_scope):
				pending_record={}
				pending_attempt=""
				active_attempt=""
				output.text="Attempt closed."
			else:
				status.text="Server closed the attempt. Local evidence could not be cleared."
		"leaderboard":
			var lines:=PackedStringArray()
			var position:=0
			for item in body.get("items",[]):
				position+=1
				lines.append("%d.  %s  ·  %d" % [position,item.get("username",""),int(item.get("score",0))])
			output.text="No verified flights yet." if lines.is_empty() else "Ranked flights\n"+"\n".join(lines)
		"raids":
			_show_raids(body.get("items",[]),int(body.get("energy",0)))
		"raid_claim":
			output.text="Reward already claimed." if bool(body.get("already_claimed",false)) else "Raid reward added to your online wallet."
			_call("raids",{})
		"aime_policy":
			policy_envelope.emit(body.get("envelope",{}))
		"snapshot":
			output.text="%s’s online wallet\n%d coins  ·  %d energy" % [client.username,int(body.get("coins",0)),int(body.get("energy",0))]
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
			if challenge.get("ruleset")!=Replay.RULESET:
				status.text="This server uses a different flight version."
				return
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
			output.text="Verified score  %d" % int(body.get("score",0)) if current=="verified" else ("Replay rejected." if current=="rejected" else "Awaiting replay verification.")
		"friends":
			var lines:=PackedStringArray()
			for item in body.get("items",[]):
				var summary:="Friend" if item.get("status")=="accepted" else ("Incoming request" if bool(item.get("incoming",false)) else "Request sent")
				lines.append("%s  ·  %s" % [item.get("username",""),summary])
			output.text="No friends or requests." if lines.is_empty() else "\n".join(lines)
		"events":
			var titles:=PackedStringArray()
			for item in body.get("items",[]):
				titles.append(str(item.get("title","")))
			output.text="No events open." if titles.is_empty() else "\n".join(titles)
		_:
			output.text="Saved."

func enable_policy_refresh() -> void:
	policy_refresh_enabled=true
	_refresh()
