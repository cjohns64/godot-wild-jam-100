extends ColorRect

@onready var gear_slot: Control = $".."


# Enable testing for dropping objects on gear_slots
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data is NSidedCard:
		return true
	else:
		return false

# handle drops allowed by _can_drop_data
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is NSidedCard:
		var drag_from_parent:Node = data.get_parent()
		drag_from_parent.remove_child(data)
		gear_slot.add_child(data)
		data.show()
