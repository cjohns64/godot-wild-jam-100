extends HFlowContainer
class_name GearBag
@export var gear_class:NSidedCard.gear_class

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
		var drag_to_parent:Node = get_parent().get_drag_parent(data)
		if drag_from_parent is GearSlot:
			drag_from_parent.remove_child(data)
		elif drag_from_parent == null:
			# item is being put where it came from
			drag_to_parent.remove_gear_item(data)
		drag_to_parent.add_child(get_parent().create_bag_item(data))
		drag_to_parent.show()
		SignalBus.on_gear_moved()

func remove_gear_item(gear:NSidedCard) -> void:
	for c in self.get_children():
		if c is GearBagItem:
			if c.stored_item == gear:
				c.queue_free()
				return
