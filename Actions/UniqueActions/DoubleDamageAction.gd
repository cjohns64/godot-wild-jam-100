extends AbstractAction
class_name DoubleDamageAction

func execute():
	for target in combat_targets():
		target.double_next_hit = true
