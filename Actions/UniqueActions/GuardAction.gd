extends AbstractAction
class_name GuardAction


func execute():
	for action in ActionManager.action_queue:
		if action is DamageAction:
			action.damage_amount = 0
			return
