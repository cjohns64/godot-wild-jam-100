extends AbstractAction
class_name DamageAction

@export var damage_amount : int = 0
var bypass_block:bool = false

func execute() -> void:
	print("Damage %d (%s)" % [damage_amount, TargetType.find_key(targets)])
	for target in combat_targets():
		target.damage_me(damage_amount, bypass_block)

func get_label_text() -> String:
	return "%d" % [damage_amount]
