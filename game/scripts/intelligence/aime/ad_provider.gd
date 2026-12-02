extends RefCounted
## Disabled provider. Native SDKs must implement the same interface.
func ready() -> bool:
	return false

func preload_reward() -> void:
	pass

func show(_attempt_id: String) -> bool:
	return false

func drain() -> Array:
	return []

func cancel(_attempt_id: String) -> void:
	pass
