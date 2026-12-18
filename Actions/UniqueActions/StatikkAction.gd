extends AbstractAction
class_name StatikkAction

func execute():
	for action in ActionManager.action_queue:
		if action is DamageAction:
			action.targets = action.TargetType.ALL_ENEMIES
			return
