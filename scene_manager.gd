extends Control

@export var gear_slots:Array[Control]


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and not is_drag_successful():
		for slot in gear_slots:
			for n in slot.get_children():
				if n is NSidedCard and not n.is_visible():
					print("found hidden card")
					n.show()
