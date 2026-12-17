extends AbstractAction
class_name BlockAction

@export var block_amount : int = 0


func execute() -> void:
	print("Block %d (%s)" % [block_amount, TargetType.find_key(targets)])
	if targets in [TargetType.SELF, TargetType.ALL]:
		PlayerManager.block += block_amount

func get_label_text() -> String:
	return "%d" % [block_amount]
