extends TextureRect

@onready var card_sector: CardSector = $"../.."

func _get_drag_data(at_position: Vector2) -> Variant:
	var drag_target:Node = card_sector.gear.find_child("drag_target")
	return drag_target._get_drag_data(at_position)
