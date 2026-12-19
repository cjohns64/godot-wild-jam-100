extends Resource
class_name AbstractAction

enum TargetType {SINGLE, ALL, ALL_ENEMIES, SELF, NONE}
@export var targets : TargetType
var source:Combatant = null
var target_array : Array = []


func get_actor() -> Combatant:
	return source if source != null else PlayerManager


func combat_targets() -> Array[Combatant]:
	var actor := get_actor()
	var opponent
	if actor == EnemyManager:
		opponent = PlayerManager
	else:
		opponent = EnemyManager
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
