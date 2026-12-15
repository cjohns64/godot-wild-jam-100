extends ColorRect

@onready var n_sided_card: NSidedCard = $".."

# Enable starting dragging from NSidedCards
func _get_drag_data(_at_position: Vector2) -> Variant:
	# create and assgin the drag preview
	var c:Control = n_sided_card.get_visual_card()
	c.set_position(Vector2.ZERO)
	c.rotation = n_sided_card.rotation
	set_drag_preview(c)
	n_sided_card.hide()
	n_sided_card.get_parent().has_gear = false
	# use this object as the data
	return n_sided_card
