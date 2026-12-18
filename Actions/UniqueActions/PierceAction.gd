extends AbstractAction
class_name PierceAction

func execute():
	for target in combat_targets():
		target.bypass_block = true
