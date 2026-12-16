extends AbstractAction
class_name DamageAction

@export var damage_amount : int = 0

# Damage action contains a target (or multiple targets)
# Damage action contains an amount of damage
# Damage action with recorded targets get put onto ActionManager's queue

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
