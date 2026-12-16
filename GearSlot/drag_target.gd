extends ColorRect

@onready var gear_slot: GearSlot = $".."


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
		if drag_from_parent is GearSlot:
			drag_from_parent.remove_child(data)
		elif drag_from_parent == null:
			gear_slot.from_bag_gear_dropped.emit(data)
		gear_slot.add_child(data)
		data.show()
		gear_slot.has_gear = true
		SignalBus.on_gear_moved()
