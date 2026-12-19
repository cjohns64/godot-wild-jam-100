extends AbstractAction
class_name DamageAction

@export var damage_amount : int = 0
var bypass_block:bool = false

func get_amount() -> int:
	if targets == TargetType.SELF:
		return damage_amount
	return damage_amount + get_actor().bonus_damage


func execute() -> void:
	var amount := get_amount()
	print("Damage %d (%s)" % [amount, TargetType.find_key(targets)])
	for target in combat_targets():
		target.damage_me(amount)

func get_label_text() -> String:
	return str(get_amount())
