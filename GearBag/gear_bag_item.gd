extends TextureRect
class_name GearBagItem

@export var stored_item:NSidedCard
@export var texture_override:Texture2D

func _ready() -> void:
	if texture_override:
		self.texture = texture_override

func _get_drag_data(_at_position: Vector2) -> Variant:
	# create and assgin the drag preview
	var c:Control = stored_item.get_visual_card()
	c.set_position(Vector2.ZERO)
	c.rotation = stored_item.rotation
	set_drag_preview(c)
	self.hide()
	# use this object as the data
	return stored_item
