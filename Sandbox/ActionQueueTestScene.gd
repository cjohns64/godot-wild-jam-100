extends Control

const Display = preload("res://Sandbox/ui/ActionDisplay.gd")

@onready var pending: ItemList = %Pending
@onready var log_panel := %DebugLog
@onready var rows := [%Area, %Block, %Tooth, %Global]


func _ready() -> void:
	for row in rows:
		row.add_requested.connect(_add)
	%Remove.pressed.connect(_remove_selected)
	%ClearQueue.pressed.connect(_clear_queue)
	%Run.pressed.connect(_run)
	ActionManager.action_added.connect(_on_added)
	ActionManager.new_action_started.connect(_on_started)
	ActionManager.current_action_finished.connect(_on_finished)
	_refresh()
	log_panel.write("READY", "Add actions to the front or back, then run the queue.")


func _exit_tree() -> void:
	# The manager is an Autoload. Don't leave it locked if we exit during the delay.
	if not %Interval.is_stopped():
		ActionManager.is_active = false


func _add(action: AbstractAction, at_front: bool) -> void:
	if at_front:
		ActionManager.push_action_top(action)
	else:
		ActionManager.push_action(action)
	log_panel.write("FRONT" if at_front else "BACK", Display.description(action))


func _remove_selected() -> void:
	var selection := pending.get_selected_items()
	if selection.is_empty():
		return
	var index := selection[0]
	var action := ActionManager.action_queue[index]
	ActionManager.action_queue.remove_at(index)
	log_panel.write("REMOVED", Display.description(action))
	_refresh(index)


func _clear_queue() -> void:
	ActionManager.action_queue.clear()
	log_panel.write("CLEARED", "Removed all pending actions.")
	_refresh()


func _run() -> void:
	if ActionManager.is_active or ActionManager.action_queue.is_empty():
		return
	ActionManager.is_active = true
	for row in rows:
		row.set_locked(true)
	%Run.text = "Running…"
	while not ActionManager.action_queue.is_empty():
		await ActionManager.execute_action()
		# A tooth may have inserted more work during execution.
		var delay: float = %Delay.value
		if delay > 0.0 and not ActionManager.action_queue.is_empty():
			%Interval.start(delay)
			await %Interval.timeout
	ActionManager.is_active = false
	for row in rows:
		row.set_locked(false)
	%Run.text = "Run queue"
	_refresh()
	log_panel.write("DONE", "Queue finished.")
	ActionManager.queue_empty.emit()


func _on_added(action: AbstractAction) -> void:
	_refresh(ActionManager.action_queue.find(action))


func _on_started(action: AbstractAction) -> void:
	%Status.text = "Running   /   " + action.resource_name
	_refresh()


func _on_finished(action: AbstractAction) -> void:
	if action is ToothAction:
		log_panel.write("TOOTH", "Queued " + Display.description(action))
	elif action is DamageAction:
		log_panel.write("DAMAGE", Display.description(action))
	elif action is BlockAction:
		log_panel.write("BLOCK", Display.description(action))


func _refresh(selected := 0) -> void:
	var queue := ActionManager.action_queue
	pending.clear()
	for i in queue.size():
		var action := queue[i]
		pending.add_item("%d. %s" % [i + 1, Display.description(action)])
	if not queue.is_empty():
		pending.select(clampi(selected, 0, queue.size() - 1))
		pending.ensure_current_is_visible()
	%Count.text = "(%d)" % queue.size()
	%Empty.visible = queue.is_empty() and not ActionManager.is_active
	var locked := queue.is_empty() or ActionManager.is_active
	%Remove.disabled = locked
	%ClearQueue.disabled = locked
	%Run.disabled = locked
	if not ActionManager.is_active:
		%Status.text = "Idle" if queue.is_empty() else "Ready"
