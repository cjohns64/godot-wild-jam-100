extends AbstractAction
class_name GuardAction


func execute():
	for target in combat_targets():
		target.ignore_next_hit = true
