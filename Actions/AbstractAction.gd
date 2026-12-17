extends Resource
class_name AbstractAction

enum TargetType {SINGLE, ALL, ALL_ENEMIES, SELF, NONE}
@export var targets : TargetType
var source = null
var target_array : Array = []


func execute():
	# Meant to be overridden
	pass

func get_label_text() -> String:
	# Meant to be overridden
	return ""
