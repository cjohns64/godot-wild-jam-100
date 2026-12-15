extends HBoxContainer

@export var tex_size: float = 64

func connect_gears(slot1:GearSlot, slot2:GearSlot) -> void:
	var seperation:Vector2 = slot2.position - slot1.position
	var length:float = seperation.length() + tex_size # add bits on end
	position = slot1.position
	size.x = length
	size.y = tex_size
	rotation = seperation.angle()
	offset_transform_position = Vector2(-tex_size/2, -tex_size/2)
