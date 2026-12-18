extends AbstractAction
class_name BlockAction

@export var block_amount : int = 0


func execute() -> void:
	print("Block %d (%s)" % [block_amount, TargetType.find_key(targets)])
	for target in combat_targets():
		target.block += block_amount

func get_label_text() -> String:
	return "%d" % [block_amount]
