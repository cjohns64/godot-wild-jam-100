extends Control
class_name CardSector
@export var sprite: TextureRect

@export var tooth_action : AbstractAction

func _on_button_pressed() -> void:
	var n_sided_card:NSidedCard = get_parent()
	var i:int = n_sided_card.get_tooth_index(self)
	if i != -1:
		n_sided_card.kill_tooth(i)
