extends TextureRect
class_name GearBagItem

var stored_item:NSidedCard

# preload invetory with GeaBag Items and place desired stored_item as child
func _ready() -> void:
	self.size = Vector2(75, 75)
	for c in self.get_children():
		if c is NSidedCard:
			if not stored_item: stored_item = c
			remove_child(c)
			break
	self.add_child(stored_item.get_bag_icon())

func _get_drag_data(_at_position: Vector2) -> Variant:
	# create and assgin the drag preview
	var c:Control = stored_item.get_visual_card()
	c.set_position(Vector2.ZERO)
	c.rotation = stored_item.rotation
	set_drag_preview(c)
	self.hide()
	# use this object as the data
	return stored_item
