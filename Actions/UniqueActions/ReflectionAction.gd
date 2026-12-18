extends AbstractAction
class_name ReflectionAction


func execute():
	for action in ActionManager.action_queue:
		if action is DamageAction:
			# retarget effect to opposite target
			if action.targets == action.TargetType.SINGLE or action.targets == action.TargetType.ALL_ENEMIES:
				action.targets = action.TargetType.SELF
			elif action.targets == action.TargetType.SELF:
				action.targets = action.TargetType.SINGLE
			return
