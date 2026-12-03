extends AcceptDialog
const Client = preload("res://scripts/online/api_client.gd")
const Catalog = preload("res://scripts/data/catalog.gd")
const Replay = preload("res://scripts/intelligence/run_replay.gd")
signal challenge_ready(spec: Dictionary)
signal policy_envelope(envelope: Dictionary)
signal account_authenticated
signal session_changed
var client: Client
var profile: RefCounted
var url: LineEdit
var key: LineEdit
var user: LineEdit
var pin: LineEdit
var recovery: LineEdit
var auth_submit: Button
var auth_mode := "login"
var inactive_username := ""
var lifecycle_dialog: ConfirmationDialog
var delete_pin: LineEdit
var delete_word: LineEdit
var lifecycle_action := ""
var remember_session: CheckButton
var restore_checked: bool=false
var local_signout: bool=false
var closing_scope := ""
var other: LineEdit
var raid_items: VBoxContainer
var rank_items: VBoxContainer
var view_scroll: ScrollContainer
var next_activity_at := 0
var activity_route := "events"
var background_request := ""
var cloud_action: ConfirmationDialog
var cloud_backup: Dictionary = {}
var cloud_intent := ""
var player_id := ""
var bank: RefCounted
signal journal_changed
signal activity_received(kind: String, items: Array)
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

func setup(owner_profile: RefCounted, sprites: RefCounted = null) -> void:
	profile=owner_profile
	bank=sprites
	title="Account & online play"
	size=Vector2i(438,740)
	client=Client.new()
	add_child(client)
	client.completed.connect(_completed)
	var scroll:=ScrollContainer.new()
	view_scroll = scroll
	scroll.custom_minimum_size=Vector2(406,650)
	add_child(scroll)
	var content:=VBoxContainer.new()
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",8)
	scroll.add_child(content)
	_label(content,"Account")
	_label(content,"Sign in for raids and ranked flights. Your device keeps its own journal, coins and crew.")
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
	auth_buttons.append(_button(row,"Sign in",_auth_mode.bind("login")))
	auth_buttons.append(_button(row,"Create account",_auth_mode.bind("register")))
	auth_buttons.append(_button(row,"Recover",_auth_mode.bind("recover")))
	auth_submit=_button(content,"Sign in",_submit_auth)
	auth_submit.custom_minimum_size.y=49
	pin.text_submitted.connect(func(_text: String) -> void:
		if auth_mode!="recover":
			_submit_auth()
	)
	status=_label(content,"Not connected")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	online_buttons.append(_button(content,"Refresh server wallet",_call.bind("snapshot",{})))
	online_buttons.append(_button(content,"Save name and avatar to account",_save_identity))
	online_buttons.append(_button(content,"Load account profile",_call.bind("profile_get",{})))
	online_buttons.append(_button(content,"Back up device progress",_backup_progress))
	online_buttons.append(_button(content,"Restore account backup",_call.bind("backup_get",{})))
	cloud_action = ConfirmationDialog.new()
	cloud_action.theme = theme
	cloud_action.confirmed.connect(_confirm_cloud_action)
	add_child(cloud_action)
	policy_button=_button(content,"Refresh signed policy",_call.bind("aime_policy",{}))
	policy_button.hide()
	online_buttons.append(policy_button)
	online_buttons.append(_button(content,"Upload practice records (no coin reward)",_sync))
	online_buttons.append(_button(content,"Start Challenge",_issue))
	online_buttons.append(_button(content,"Submit finished replay",_submit))
	online_buttons.append(_button(content,"Check submitted run",_attempt_status))
	online_buttons.append(_button(content,"Leaderboard",request_board))
	rank_items=VBoxContainer.new()
	content.add_child(rank_items)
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
	online_buttons.append(_button(content,"Deactivate account",_confirm_lifecycle.bind("deactivate")))
	online_buttons.append(_button(content,"Permanently delete account",_confirm_lifecycle.bind("delete_account")))
	_build_lifecycle()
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
		status.text="Restored sign-in for "+client.username
		_refresh()
		_call("snapshot",{})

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
	rank_items.visible=signed_in and not busy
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
	recovery.visible=not signed_in and auth_mode=="recover"
	auth_submit.visible=not signed_in
	auth_submit.disabled=busy or signed_in
	auth_submit.text={"login":"Sign in","register":"Create account","recover":"Reset PIN","reactivate":"Reactivate account"}[auth_mode]
	pin.placeholder_text="New seven-digit PIN" if auth_mode=="recover" else "Seven-digit PIN"
	other.visible=signed_in
	if is_instance_valid(policy_button):
		policy_button.visible=policy_refresh_enabled and signed_in

func _auth_mode(mode: String) -> void:
	auth_mode=mode
	pin.clear()
	recovery.clear()
	status.text="Enter your recovery code and choose a new PIN." if mode=="recover" else ""
	output.text=""
	_refresh()

func _submit_auth() -> void:
	_auth(auth_mode)

func _auth(action: String) -> void:
	if not client.configure(url.text.strip_edges(),key.text.strip_edges()):
		status.text="Online service is not configured. You can still play offline." if not dev_online else "Use a dedicated HTTPS Supabase URL and publishable key."
		return
	var payload: Dictionary={"username":user.text.strip_edges(),"pin":pin.text}
	if not Client.valid_credentials(payload["username"],payload["pin"]):
		status.text="Enter a username of 3–6 letters or numbers and a seven-digit PIN."
		return
	if action=="reactivate" and str(payload["username"]).to_lower()!=inactive_username:
		status.text="Use Sign in if you want to switch accounts."
		return
	if action=="recover":
		payload["recovery"]=recovery.text.strip_edges().to_lower()
		var pattern:=RegEx.new()
		pattern.compile("^[a-f0-9]{64}$")
		if pattern.search(payload["recovery"])==null:
			status.text="Enter the 64-character recovery code you saved."
			return
	client.remember=remember_session.visible and remember_session.button_pressed
	pin.clear()
	recovery.clear()
	_call(action,payload)

func _save_identity() -> void:
	_call("profile_put",profile.profile_for_sync())

func _backup_progress() -> void:
	var scope: String = client.session_scope()
	var bound := str(profile.data["backup_scope"])
	if not bound.is_empty() and bound!=scope:
		status.text = "This device journal is already linked to another account."
		return
	cloud_intent = "save"
	cloud_action.title = "Back up device progress?"
	cloud_action.dialog_text = "Save this device’s practice progress to the signed-in account. Online wallet and ranks use server records."
	cloud_action.popup_centered(Vector2i(396,188))

func _confirm_cloud_action() -> void:
	match cloud_intent:
		"save":
			var scope: String = client.session_scope()
			var revision: int = profile.backup_revision_for(scope)
			if scope.is_empty():
				return
			_call("backup_put",{"expected_revision":revision,"journal":profile.backup_payload()})
		"restore":
			if profile.restore_backup(client.session_scope(),cloud_backup):
				status.text="Cloud progress restored to this device."
				journal_changed.emit()
			else:
				status.text="Could not restore. Check the account and finish any pending flight first."
		"profile":
			if profile.apply_online_profile(cloud_backup):
				status.text="Account name and photo loaded."
				journal_changed.emit()
			else:
				status.text="Could not load the saved profile."
	cloud_backup={}
	cloud_intent=""

func _show_rankings(body: Dictionary) -> void:
	for child in rank_items.get_children():
		rank_items.remove_child(child)
		child.queue_free()
	var items: Array = body.get("items",[])
	if items.is_empty():
		_label(rank_items,"No verified ranked flights yet.")
		return
	var position: Variant = body.get("your_rank")
	_label(rank_items,"Your rank %d · %d points" % [int(position),int(body.get("your_score",0))]
		if position!=null else "Complete a ranked flight to place.")
	for i in range(items.size()):
		var entry: Dictionary = items[i]
		var row := HBoxContainer.new()
		rank_items.add_child(row)
		var icon := TextureRect.new()
		icon.custom_minimum_size=Vector2(32,32)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if bank!=null:
			var guardian := Catalog.character(str(entry.get("emblem","fairy")))
			icon.texture=bank.object_texture("guardian_"+str(guardian["id"]),"flight",Color(guardian["color"]),0,str(guardian["id"]))
		row.add_child(icon)
		_label(row,"%d.  %s · %d" % [int(entry.get("position",i+1)),entry.get("display_name",entry.get("username","")),int(entry.get("score",0))])

func poll_activity(now: int) -> void:
	if visible or busy or client.token.is_empty() or now<next_activity_at:
		return
	if client.call_api(activity_route,{})!=OK:
		next_activity_at = now+120
		return
	background_request = activity_route
	busy = true
	if activity_route=="events":
		activity_route = "raids"
		next_activity_at = now+2
	else:
		activity_route = "events"
		next_activity_at = now+300

func request_board() -> void:
	_call("leaderboard",{})

func request_raids() -> void:
	_call("raids",{})

func request_events() -> void:
	_call("events",{})

func _call(action: String,payload: Dictionary) -> void:
	if busy:
		return
	var err: int=client.call_api(action,payload)
	if err!=OK:
		match err:
			ERR_UNCONFIGURED: status.text="Online play is unavailable. Your device journal is ready."
			ERR_UNAUTHORIZED:
				status.text="Sign in again to continue."
				_forget_session_view()
				_refresh()
				session_changed.emit()
			_: status.text="Could not connect. Try again."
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
	local_signout=busy
	var cleared:=client.clear_local_session()
	remember_session.set_pressed_no_signal(false)
	_forget_session_view()
	output.text="Signed out on this device." if cleared else "The saved session could not be removed from this device."
	_refresh()
	session_changed.emit()

func _build_lifecycle() -> void:
	lifecycle_dialog=ConfirmationDialog.new()
	lifecycle_dialog.confirmed.connect(_send_lifecycle)
	add_child(lifecycle_dialog)
	var inputs:=VBoxContainer.new()
	lifecycle_dialog.add_child(inputs)
	delete_pin=_field(inputs,"Current PIN")
	delete_pin.secret=true
	delete_pin.max_length=7
	delete_word=_field(inputs,"Type DELETE")
	delete_word.max_length=6
	delete_pin.text_changed.connect(_validate_delete)
	delete_word.text_changed.connect(_validate_delete)
	lifecycle_dialog.canceled.connect(delete_pin.clear)

func _validate_delete(_value: String) -> void:
	lifecycle_dialog.get_ok_button().disabled=lifecycle_action=="delete_account" and (delete_word.text!="DELETE" or not Client.valid_credentials(client.username,delete_pin.text))

func _confirm_lifecycle(action: String) -> void:
	lifecycle_action=action
	var deleting:=action=="delete_account"
	lifecycle_dialog.title="Permanently delete account?" if deleting else "Deactivate account?"
	lifecycle_dialog.dialog_text="This removes your online wallet, records and account. Your local journal stays on this device." if deleting else "You will be signed out on all devices. Your username is hidden until you reactivate."
	lifecycle_dialog.ok_button_text="Delete account" if deleting else "Deactivate"
	delete_pin.visible=deleting
	delete_pin.clear()
	delete_word.visible=deleting
	delete_word.clear()
	_validate_delete("")
	lifecycle_dialog.popup_centered(Vector2i(396,292) if deleting else Vector2i(380,210))

func _send_lifecycle() -> void:
	if lifecycle_action=="deactivate":
		_call("deactivate",{})
		return
	var payload: Dictionary={"username":client.username,"pin":delete_pin.text,"confirmation":delete_word.text}
	delete_pin.clear()
	delete_word.clear()
	if payload["confirmation"]=="DELETE" and Client.valid_credentials(payload["username"],payload["pin"]):
		closing_scope=client.session_scope()
		_call("delete_account",payload)

func _forget_session_view() -> void:
	player_id=""
	next_activity_at=0
	activity_route="events"
	background_request=""
	cloud_backup={}
	cloud_intent=""
	cloud_action.hide()
	for child in rank_items.get_children():
		rank_items.remove_child(child)
		child.queue_free()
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
	if action==background_request and not background_request.is_empty():
		background_request=""
		if bool(body.get("ok",false)):
			activity_received.emit(action,body.get("items",[]))
		elif client.token.is_empty():
			_forget_session_view()
			session_changed.emit()
		return
	if not bool(body.get("ok",false)):
		if client.token.is_empty():
			output.text=""
			_forget_session_view()
			session_changed.emit()
		if action=="logout" and local_signout:
			local_signout=false
			status.text="Server could not confirm sign-out."
			return
		var error_code:=str(body.get("code","unavailable"))
		if error_code=="account_inactive":
			inactive_username=user.text.strip_edges().to_lower()
			_auth_mode("reactivate")
			status.text="This account is deactivated. Enter your PIN to reactivate it."
		elif code==429 or error_code=="try_later":
			status.text="Too many attempts. Wait a few minutes and try again."
		elif code==401 and (action in Client.AUTH_ACTIONS or action=="delete_account"):
			status.text="Check your username, PIN or recovery code."
		elif code==401:
			status.text="Your session ended. Sign in again."
		elif error_code=="network":
			status.text="Connection unavailable. Your local flight journal is ready to use."
		elif error_code=="backup_conflict":
			status.text="A newer backup exists. Load that backup before saving again."
		elif error_code=="active_attempt":
			var existing:=str(body.get("attempt_id",""))
			if not existing.is_empty() and pending_record.is_empty():
				active_attempt=existing
				active_scope=client.session_scope()
			status.text="An attempt is already open. Submit it on the original device or abandon it."
		else:
			status.text="The service could not finish that request. Try again."
			if dev_online:
				output.text="%d · %s" % [code,error_code]
		return
	status.text=""
	match action:
		"register","login","recover","reactivate":
			if bool(body.get("inactive",false)):
				inactive_username=str(body.get("username",""))
				_auth_mode("reactivate")
				status.text="PIN reset. Enter your new PIN to reactivate the account."
				output.text="Save your new recovery code privately.
"+str(body.get("recovery",""))
				return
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
		"deactivate","delete_account":
			auth_mode="login"
			inactive_username=""
			remember_session.set_pressed_no_signal(false)
			_forget_session_view()
			if action=="delete_account":
				var cleared: bool=profile.remove_online_account_data(closing_scope)
				status.text="Online account deleted." if cleared else "Online account deleted. Local online receipts could not be cleared."
				closing_scope=""
			else:
				status.text="Account deactivated. Sign in to reactivate."
			output.text="Your local journal is ready to play."
			_refresh()
			session_changed.emit()
		"abandon_run":
			if profile.discard_online_attempt(active_scope):
				pending_record={}
				pending_attempt=""
				active_attempt=""
				output.text="Attempt closed."
			else:
				status.text="Server closed the attempt. Local evidence could not be cleared."
		"leaderboard":
			_show_rankings(body)
			view_scroll.ensure_control_visible.call_deferred(rank_items.get_child(0))
			output.text=""
		"raids":
			var raids: Array = body.get("items",[])
			_show_raids(raids,int(body.get("energy",0)))
			if raid_items.get_child_count()>0:
				view_scroll.ensure_control_visible.call_deferred(raid_items.get_child(0))
			activity_received.emit("raids",raids)
		"profile_get":
			player_id = str(body.get("player_id",""))
			var identity: Dictionary = body.get("profile",{})
			if identity.is_empty():
				status.text = "No profile saved to the account yet. Player ID "+player_id
				return
			cloud_backup = identity
			cloud_intent = "profile"
			cloud_action.title = "Load account profile?"
			cloud_action.dialog_text = "Use the saved account name and photo on this device.
Player ID "+player_id
			cloud_action.popup_centered(Vector2i(396,192))
		"profile_put":
			player_id = str(body.get("player_id",""))
			status.text = "Name and avatar saved. Player ID "+player_id
		"backup_get":
			cloud_backup = body.get("backup",{})
			if cloud_backup.is_empty():
				status.text="No backup saved to this account yet."
				return
			cloud_intent = "restore"
			cloud_action.title = "Restore this journal?"
			cloud_action.dialog_text = "Replace local practice progress with backup %d. A copy of this device’s journal will be kept." % int(cloud_backup.get("revision",0))
			cloud_action.popup_centered(Vector2i(396,192))
		"backup_put":
			var revision := int(body.get("revision",0))
			status.text = "Backup %d saved." % revision if profile.record_backup(client.session_scope(),revision) else "Server saved the backup. Load it again to update this device."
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
			output.text="%d practice summaries reviewed. Your online balance is unchanged." % receipts.size()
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
			var events: Array = body.get("items",[])
			for item in events:
				var ends:=str(item.get("ends_at",""))
				var end_time:=Time.get_unix_time_from_datetime_string(ends.left(19)) - int(Time.get_unix_time_from_system())
				var remainder := "%dh %dm left" % [maxi(0,end_time)/3600,maxi(0,end_time)%3600/60]
				titles.append("%s · %s" % [item.get("title","Event"),remainder])
			output.text="No events open." if titles.is_empty() else "
".join(titles)
			view_scroll.ensure_control_visible.call_deferred(output)
			activity_received.emit("events",events)
		_:
			output.text="Saved."

func enable_policy_refresh() -> void:
	policy_refresh_enabled=true
	_refresh()
