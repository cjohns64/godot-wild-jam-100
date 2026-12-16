extends AbstractAction
class_name HalveDamageAction

func execute():
	for action in ActionManager.action_queue:
		if action is DamageAction:
			action.damage_amount /= 2
			return
