extends RefCounted
## Bearer tokens belong to Android Keystore-backed ciphertext, separate from the flight journal.
const LOCATION := "user://above_all_session.v1"
const ALIAS := "above_all_online_session_v1"
const IV_BYTES := 12
const MAX_BYTES := 4096

static func available() -> bool:
	return OS.get_name()=="Android" and Engine.has_singleton("JavaClassWrapper")

static func _key(java: Object, can_create: bool) -> Variant:
	var key_store: Variant=java.wrap("java.security.KeyStore").getInstance("AndroidKeyStore")
	if key_store==null or java.get_exception()!=null:
		return null
	key_store.load(null)
	if java.get_exception()!=null:
		return null
	var has_key: bool=key_store.containsAlias(ALIAS)
	if java.get_exception()!=null:
		return null
	if has_key:
		var key: Variant=key_store.getKey(ALIAS,null)
		return key if java.get_exception()==null else null
	if not can_create:
		return null
	var builder: Variant=java.wrap("android.security.keystore.KeyGenParameterSpec$Builder").Builder(ALIAS,3)
	if builder==null or java.get_exception()!=null:
		return null
	# PURPOSE_ENCRYPT | PURPOSE_DECRYPT. Android Keystore generates the random GCM IV.
	builder.setBlockModes(PackedStringArray(["GCM"]))
	if java.get_exception()!=null:
		return null
	builder.setEncryptionPaddings(PackedStringArray(["NoPadding"]))
	if java.get_exception()!=null:
		return null
	var parameters: Variant=builder.build()
	if parameters==null or java.get_exception()!=null:
		return null
	var generator: Variant=java.wrap("javax.crypto.KeyGenerator").getInstance("AES","AndroidKeyStore")
	if generator==null or java.get_exception()!=null:
		return null
	generator.init(parameters)
	if java.get_exception()!=null:
		return null
	var generated: Variant=generator.generateKey()
	return generated if java.get_exception()==null else null

static func save(session: Dictionary) -> bool:
	if not available():
		return false
	var java:=Engine.get_singleton("JavaClassWrapper")
	var key: Variant=_key(java,true)
	if key==null:
		return false
	var cipher: Variant=java.wrap("javax.crypto.Cipher").getInstance("AES/GCM/NoPadding")
	if cipher==null or java.get_exception()!=null:
		return false
	cipher.init(1,key)
	if java.get_exception()!=null:
		return false
	var nonce: Variant=cipher.getIV()
	if java.get_exception()!=null or not nonce is PackedByteArray or nonce.size()!=IV_BYTES:
		return false
	var sealed: Variant=cipher.doFinal(JSON.stringify(session).to_utf8_buffer())
	if java.get_exception()!=null or not sealed is PackedByteArray or sealed.size()>MAX_BYTES-IV_BYTES:
		return false
	var temp:=LOCATION+".tmp"
	var f:=FileAccess.open(temp,FileAccess.WRITE)
	if f==null:
		return false
	f.store_buffer(nonce)
	f.store_buffer(sealed)
	f.flush()
	var success:=f.get_error()==OK
	f.close()
	return success and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(LOCATION))==OK

static func restore() -> Dictionary:
	if not available() or not FileAccess.file_exists(LOCATION):
		return {}
	var f:=FileAccess.open(LOCATION,FileAccess.READ)
	if f==null or f.get_length()<=IV_BYTES or f.get_length()>MAX_BYTES:
		return {}
	var nonce:=f.get_buffer(IV_BYTES)
	var encrypted:=f.get_buffer(f.get_length()-IV_BYTES)
	f.close()
	var java:=Engine.get_singleton("JavaClassWrapper")
	var key: Variant=_key(java,false)
	if key==null:
		return {}
	var parameters: Variant=java.wrap("javax.crypto.spec.GCMParameterSpec").GCMParameterSpec(128,nonce)
	if parameters==null or java.get_exception()!=null:
		return {}
	var cipher: Variant=java.wrap("javax.crypto.Cipher").getInstance("AES/GCM/NoPadding")
	if cipher==null or java.get_exception()!=null:
		return {}
	cipher.init(2,key,parameters)
	if java.get_exception()!=null:
		return {}
	var plain: Variant=cipher.doFinal(encrypted)
	if java.get_exception()!=null or not plain is PackedByteArray:
		return {}
	var parsed: Variant=JSON.parse_string(plain.get_string_from_utf8())
	return parsed if parsed is Dictionary else {}

static func clear() -> bool:
	if not available():
		return true
	for path in [LOCATION,LOCATION+".tmp"]:
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(ProjectSettings.globalize_path(path))!=OK:
			return false
	return true
