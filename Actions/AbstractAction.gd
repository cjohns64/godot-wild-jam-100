extends Resource
class_name AbstractAction

enum TargetType {SINGLE, ALL, ALL_ENEMIES, SELF, NONE}
@export var targets : TargetType
var source:Combatant = null
var target_array : Array = []


func combat_targets() -> Array[Combatant]:
	# player is default
	var actor = source if source != null else PlayerManager
	var opponent = PlayerManager if actor == EnemyManager else EnemyManager
	match targets:
		TargetType.SINGLE, TargetType.ALL_ENEMIES:
			return [opponent]
		TargetType.SELF:
			return [actor]
		TargetType.ALL:
			return [opponent, actor]
	return []


func execute():
	# Meant to be overridden
	pass

func get_label_text() -> String:
	# Meant to be overridden
	return ""
