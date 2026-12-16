extends AbstractAction
class_name BlockAction

@export var block_amount : int = 0

func execute():
	match targets:
		TargetType.SINGLE:
			pass
		TargetType.ALL:
			pass
		TargetType.ALL_ENEMIES:
			pass
		TargetType.SELF:
			pass
		TargetType.NONE:
			pass
