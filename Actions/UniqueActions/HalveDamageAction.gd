extends AbstractAction
class_name HalveDamageAction

func execute():
	for target in combat_targets():
		target.half_next_hit = true
