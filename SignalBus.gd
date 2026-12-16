extends Node

# At start of combat, create array of all gears in order that the player has
# Do same for opponent
# Subscribe to their signals
#

var player_scene_manager : SceneManager = null
var gears : Array[NSidedCard] = []
var is_resolving : bool = false
var pending_teeth : Array[CardSector] = []


func subscribe_to_gears():
	player_scene_manager = get_tree().root.find_child("PlayerSceneManager")
	for gear in player_scene_manager.gear_chain:
		var current_gear = gear.get_gear()
		if current_gear != null:
			gears.append(current_gear)
	for gear in gears:
		# subscribe to signal
		gear.tooth_activated.connect(handle_tooth_activated)


func pause_gears():
	for gear in gears:
		if gear.rotation_tween:
			gear.rotation_tween.pause()


func resume_gears():
	for gear in gears:
		if gear.rotation_tween:
			gear.rotation_tween.play()


func handle_tooth_activated(tooth : CardSector):
	# Pass this over to ActionManager to be added to the queue
	if is_resolving:
		pending_teeth.push_back(tooth)
		return
	is_resolving = true
	pause_gears()
	ActionManager.push_action(tooth.tooth_action.duplicate())
	ActionManager.process_queue.call_deferred()
	
	await ActionManager.queue_empty
	
	is_resolving = false
	if not pending_teeth.is_empty():
		handle_tooth_activated(pending_teeth.pop_front())
	else:
		resume_gears()
