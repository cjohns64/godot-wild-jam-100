extends Control
class_name CardSector
@export var sprite: TextureRect

@export var tooth_action : AbstractAction
@export var label: Label
var gear:NSidedCard

func _ready() -> void:
	update_label()

func set_activating(active: bool) -> void:
	$Button/ActivationGlow.visible = active
	$Button.self_modulate = Color.WHITE if active else Color.BLACK

func update_label() -> void:
	label.text = tooth_action.get_label_text()
