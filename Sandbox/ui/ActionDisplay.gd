extends RefCounted

const TARGETS := {
	AbstractAction.TargetType.SINGLE: "one target",
	AbstractAction.TargetType.ALL: "everyone",
	AbstractAction.TargetType.ALL_ENEMIES: "all enemies",
	AbstractAction.TargetType.SELF: "the player",
}


static func description(action: AbstractAction) -> String:
	if action is ToothAction:
		var steps := PackedStringArray()
		for child in action.action_array:
			if child != null:
				steps.append(description(child))
		return ", then ".join(steps) if not steps.is_empty() else "No actions"
	if action is DamageAction:
		return "%d damage to %s" % [action.damage_amount, TARGETS[action.targets]]
	if action is BlockAction:
		return "%d block for %s" % [action.block_amount, TARGETS[action.targets]]
	return action.resource_name
