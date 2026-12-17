extends AbstractAction
class_name DamageAction

@export var damage_amount : int = 0


func execute() -> void:
	print("Damage %d (%s)" % [damage_amount, TargetType.find_key(targets)])
	if targets in [TargetType.SINGLE, TargetType.ALL_ENEMIES, TargetType.ALL]:
		EnemyManager.damage_me(damage_amount)

func get_label_text() -> String:
	return "%d" % [damage_amount]
