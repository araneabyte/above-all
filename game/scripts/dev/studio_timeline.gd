extends ItemList

signal moved(from: int, to: int)

func _get_drag_data(at: Vector2) -> Variant:
	var index := get_item_at_position(at,true)
	if index < 0:
		return null
	var preview := Label.new()
	preview.text = get_item_text(index)
	set_drag_preview(preview)
	return {"timeline":self,"index":index}

func _can_drop_data(at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("timeline") == self and get_item_at_position(at,true) >= 0

func _drop_data(at: Vector2, data: Variant) -> void:
	if _can_drop_data(at,data):
		moved.emit(data["index"],get_item_at_position(at,true))
