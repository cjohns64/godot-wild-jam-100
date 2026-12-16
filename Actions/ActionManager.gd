extends Node

var action_queue : Array[AbstractAction] = []
var is_active : bool = false
var current_action : AbstractAction = null

signal queue_empty
signal action_added(action : AbstractAction)
signal new_action_started(action : AbstractAction)
signal current_action_finished(action : AbstractAction)


func push_action(action : AbstractAction):
	action_queue.push_back(action)
	action_added.emit(action)

func push_action_top(action : AbstractAction):
	action_queue.push_front(action)
	action_added.emit(action)

func execute_action() -> void:
	current_action = action_queue.pop_front()
	new_action_started.emit(current_action)
	await current_action.execute()
	current_action_finished.emit(current_action)
	current_action = null


func process_queue() -> void:
	if is_active:
		return
	
	is_active = true
	while not action_queue.is_empty():
		await execute_action()
	
	is_active = false
	queue_empty.emit()
