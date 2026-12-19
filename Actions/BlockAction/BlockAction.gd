extends AbstractAction
class_name BlockAction

@export var block_amount : int = 0


func get_amount() -> int:
	return block_amount + get_actor().bonus_block


func execute() -> void:
	var amount := get_amount()
	print("Block %d (%s)" % [amount, TargetType.find_key(targets)])
	for target in combat_targets():
		target.block += amount

func get_label_text() -> String:
	return str(get_amount())
