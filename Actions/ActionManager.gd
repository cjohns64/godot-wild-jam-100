extends Node
class_name ActionManager

var action_queue : Array[AbstractAction] = []
var is_active : bool = false

signal queue_empty
signal action_added(action : AbstractAction)
signal new_action_started(action : AbstractAction)
signal current_action_finished(action : AbstractAction)


func push_action(action : AbstractAction):
	action_queue.append(action)
	action_added.emit(action)
