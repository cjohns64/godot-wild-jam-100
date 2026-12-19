extends Control
class_name CardSector
@export var sprite: TextureRect

@export var tooth_action : AbstractAction
@export var label: Label
var gear:NSidedCard

func _enter_tree() -> void:
	# Had to look this one up, apparently _enter_tree() triggers before the rest of the ready functions
	# rather than how _ready() works bottom-up, really specific situation I hadn't run into before
	update_label()

func set_activating(active: bool) -> void:
	$Button/ActivationGlow.visible = active
	$Button.self_modulate = Color.WHITE if active else Color.BLACK

func update_label() -> void:
	label.text = tooth_action.get_label_text()
	if tooth_action is DamageAction and tooth_action.targets == AbstractAction.TargetType.SINGLE:
		var recipient := "Player" if tooth_action.source == EnemyManager else "Enemy"
		sprite.tooltip_text = "On Activate: %s Damage to %s" % [label.text, recipient]
	elif tooth_action is BlockAction:
		sprite.tooltip_text = "On Activate: Increase Block by %s" % label.text
