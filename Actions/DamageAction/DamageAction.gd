extends AbstractAction
class_name DamageAction

enum TargetType {SINGLE, ALL, ALL_ENEMIES, SELF}

# Damage action contains a target (or multiple targets)
# Damage action contains an amount of damage
# Damage action with recorded targets get put onto ActionManager's queue
