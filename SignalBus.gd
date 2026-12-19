extends Node

const ACTIVATION_SECONDS := 0.05

var gears: Array[NSidedCard] = []
var is_resolving := false
var gear_rate:float = 4.0
var pending_teeth: Array[CardSector] = []
var _paused_tweens: Array[Tween] = []
var player_scene_manager:SceneManager
var music_manager:MusicManager
# Session settings are linear levels, matching the sliders' 50% starting values.
var global_volume:float = 0.5
var music_volume:float = 0.5
var sfx_volume:float = 0.5

func subscribe_to_gears(chain: Array[GearSlot]) -> void:
	for gear in gears:
		if is_instance_valid(gear) and gear.tooth_activated.is_connected(handle_tooth_activated):
			gear.tooth_activated.disconnect(handle_tooth_activated)
	gears.clear()
	for slot in chain:
		var gear := slot.get_gear()
		if gear != null and gear not in gears:
			gears.append(gear)
			gear.tooth_activated.connect(handle_tooth_activated)


func pause_gears() -> void:
	for gear in gears:
		if not is_instance_valid(gear):
			continue
		var tween := gear.rotation_tween
		if tween != null and tween.is_valid() and tween.is_running():
			tween.pause()
			_paused_tweens.append(tween)


func resume_gears() -> void:
	for tween in _paused_tweens:
		if tween.is_valid():
			tween.play()
	_paused_tweens.clear()


func hold_motor(tween: Tween) -> void:
	tween.pause()
	_paused_tweens.erase(tween)


func handle_tooth_activated(tooth: CardSector) -> void:
	pending_teeth.append(tooth)
	if is_resolving:
		return

	is_resolving = true
	pause_gears()
	while not pending_teeth.is_empty():
		var next_tooth: CardSector = pending_teeth.pop_front()
		if not is_instance_valid(next_tooth) or next_tooth.tooth_action == null:
			continue
		next_tooth.set_activating(true)
		var flash := get_tree().create_timer(ACTIVATION_SECONDS)
		var action: AbstractAction = next_tooth.tooth_action.duplicate()
		var gear := next_tooth.get_parent() as NSidedCard
		action.source = gear.action_source if gear != null else PlayerManager
		ActionManager.push_action(action)
		ActionManager.process_queue.call_deferred()
		await ActionManager.queue_empty
		if flash.time_left > 0.0:
			await flash.timeout
		if is_instance_valid(next_tooth):
			next_tooth.set_activating(false)
	is_resolving = false
	resume_gears()

func on_gear_moved() -> void:
	if is_instance_valid(music_manager):
		music_manager.play_gear_effect(music_manager.GearSFX.Move)
	player_scene_manager.recalculate_gear_chain()

func on_gear_stat_change() -> void:
	player_scene_manager.update_all_bonus_on_labels() # also updates enemey labels
