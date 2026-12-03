extends RefCounted

const PERMISSION := "android.permission.POST_NOTIFICATIONS"
const CHANNEL := "flight_reminders"
const CATEGORIES := {"expeditions":4101,"rewards":4103,"raids":4102,"events":4104,"announcements":4105}
const REMOTE_CATEGORIES := ["raids","events","announcements"]

static func android_available() -> bool:
	return OS.get_name()=="Android" and Engine.has_singleton("AndroidRuntime") and Engine.has_singleton("JavaClassWrapper")

static func request_android_permission() -> void:
	if not android_available():
		return
	var java := Engine.get_singleton("JavaClassWrapper")
	var version: Variant = java.wrap("android.os.Build$VERSION")
	if int(version.SDK_INT)>=33 and not OS.get_granted_permissions().has(PERMISSION):
		OS.request_permission(PERMISSION)
		return
	var activity: Variant = Engine.get_singleton("AndroidRuntime").getActivity()
	if activity==null:
		return
	var settings: Variant = java.wrap("android.content.Intent").Intent("android.settings.APP_NOTIFICATION_SETTINGS")
	settings.putExtra("android.provider.extra.APP_PACKAGE",activity.getPackageName())
	activity.startActivity(settings)

static func send_android(id: int, subject: String, message: String) -> void:
	if not android_available():
		return
	var java := Engine.get_singleton("JavaClassWrapper")
	var version: Variant = java.wrap("android.os.Build$VERSION")
	var sdk := int(version.SDK_INT)
	if sdk>=33 and not OS.get_granted_permissions().has(PERMISSION):
		return
	var activity: Variant = Engine.get_singleton("AndroidRuntime").getActivity()
	if activity==null:
		return
	var manager: Variant = activity.getSystemService("notification")
	if manager==null or not manager.areNotificationsEnabled():
		return
	var builder_class: Variant = java.wrap("android.app.Notification$Builder")
	var builder: Variant
	if sdk>=26:
		var channel_class: Variant = java.wrap("android.app.NotificationChannel")
		var channel: Variant = channel_class.NotificationChannel(CHANNEL,"Above All reminders",3)
		manager.createNotificationChannel(channel)
		builder = builder_class.Builder(activity,CHANNEL)
	else:
		builder = builder_class.Builder(activity)
	if builder==null or java.get_exception()!=null:
		return
	var icons: Variant = java.wrap("android.R$drawable")
	builder.setSmallIcon(icons.ic_dialog_info)
	builder.setContentTitle(subject)
	builder.setContentText(message)
	builder.setAutoCancel(true)
	builder.setVisibility(-1)
	var launch: Variant = activity.getPackageManager().getLaunchIntentForPackage(activity.getPackageName())
	if launch!=null:
		var pending: Variant = java.wrap("android.app.PendingIntent").getActivity(activity,0,launch,201326592)
		builder.setContentIntent(pending)
	var notification: Variant = builder.build()
	if notification!=null and java.get_exception()==null:
		manager.notify(id,notification)

static func cancel_android(id: int) -> void:
	if not android_available():
		return
	var activity: Variant = Engine.get_singleton("AndroidRuntime").getActivity()
	if activity!=null:
		var manager: Variant = activity.getSystemService("notification")
		if manager!=null:
			manager.cancel(id)
