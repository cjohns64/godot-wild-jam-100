extends AbstractAction
class_name ToothAction

@export var action_array : Array[AbstractAction] = []


func execute() -> void:
	# Push from last to first so the queue preserves the Inspector order.
	for index in range(action_array.size() - 1, -1, -1):
		var child := action_array[index]
		if child != null:
			var action: AbstractAction = child.duplicate()
			action.source = source
			ActionManager.push_action_top(action)
