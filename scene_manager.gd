extends Control
class_name SceneManager
var DEBUG:bool = false

enum TargetType {PLAYER, ENEMY}
@export var next_level:PackedScene

@export_category("Node Dependencies")
@export var motor_slot:GearSlot
@export var gear_slots:Array[GearSlot]
@export var enemy_config: EnemyConfig
@export var large_gear_bag:GearBag
@export var medium_gear_bag:GearBag
@export var small_gear_bag:GearBag
@export var player_health_label: Label
@export var player_block_label: Label
@export var end_turn_button: Button
@export var victory_label: Label
@export var defeat_label: Label


const MAIN_MENU = preload("res://main_menu.tscn")
const BASIC_BELT = preload("res://Belt/basic_belt.tscn")
var gear_chain:Array[GearSlot] = []
var belt_list:Array[Node] = []
var motor_running := false
var _battle_over := false
var _turn_gears: Array[NSidedCard] = []
var _opponent_gears: Array[NSidedCard] = []
var _stopped_turn: Tween


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and not is_drag_successful():
		for slot in gear_slots:
			var found_hidden:bool = false
			for n in slot.get_children():
				if n is NSidedCard and not n.is_visible():
					n.show()
					found_hidden = true
			if not found_hidden:
				for n in large_gear_bag.get_children() + medium_gear_bag.get_children() + small_gear_bag.get_children():
					if n is GearBagItem and not n.visible:
						n.show()

func on_gear_drop_from_bag(gear:NSidedCard) -> void:
	if gear.gear_size == NSidedCard.gear_class.Large:
		large_gear_bag.remove_gear_item(gear)
	elif gear.gear_size == NSidedCard.gear_class.Medium:
		medium_gear_bag.remove_gear_item(gear)
	else:
		small_gear_bag.remove_gear_item(gear)

func _ready() -> void:
	for slot in enemy_config.opponent_slots:
		var gear := slot.get_gear()
		gear.action_source = EnemyManager
		_opponent_gears.append(gear)
	if player_health_label != null:
		PlayerManager.health_changed.connect(_update_player_health)
	if player_block_label != null:
		PlayerManager.block_changed.connect(_update_player_block)
	if enemy_config.enemy_block_label != null:
		EnemyManager.block_changed.connect(_update_enemy_block)
	if enemy_config.enemy_health_label != null:
		EnemyManager.health_changed.connect(_update_enemy_health)
	PlayerManager.died.connect(_on_battle_ended_loss)
	EnemyManager.died.connect(_on_battle_ended_win)
	PlayerManager.reset_health()
	EnemyManager.max_health = enemy_config.enemy_starting_health
	EnemyManager.reset_health(enemy_config.enemy_starting_block)
	for s in gear_slots:
		s.from_bag_gear_dropped.connect(on_gear_drop_from_bag)
	SignalBus.player_scene_manager = self
	generate_gear_chain()
	SignalBus.subscribe_to_gears(gear_chain + enemy_config.opponent_slots)
	victory_label.hide()
	defeat_label.hide()


func _update_player_health(health: int) -> void:
	player_health_label.text = "Player HP  %d / %d" % [health, PlayerManager.max_health]


func _update_player_block(amount: int) -> void:
	player_block_label.text = "Player Block  %d" % amount


func _update_enemy_block(amount: int) -> void:
	enemy_config.enemy_block_label.text = "Block  %d" % amount


func _update_enemy_health(health: int) -> void:
	enemy_config.enemy_health_label.text = "Enemy HP  %d / %d" % [health, EnemyManager.max_health]


func _on_battle_ended_win() -> void:
	_on_battle_ended()
	victory_label.show()
	for gear_slot in enemy_config.opponent_slots:
		var gear:NSidedCard = gear_slot.get_gear()
		if gear: gear.kill_gear()

func _on_battle_ended_loss() -> void:
	_on_battle_ended()
	defeat_label.show()
	for gear_slot in gear_slots:
		var gear:NSidedCard = gear_slot.get_gear()
		if gear: gear.kill_gear()

func _on_battle_ended() -> void:
	_battle_over = true
	motor_running = false
	SignalBus.pending_teeth.clear()
	ActionManager.action_queue.clear()
	_cancel_turn()


func connect_gear(gear:GearSlot) -> void:
	if len(gear_chain) > 0:
		belt_connect(gear_chain[-1], gear)
	gear_chain.append(gear)

func belt_connect(slot1:GearSlot, slot2:GearSlot) -> void:
	var belt := BASIC_BELT.instantiate()
	slot2.get_parent().add_child(belt)
	belt.connect_gears(slot1, slot2)
	belt_list.append(belt)

func snap_to_gear_spacing(last_gear:NSidedCard, snap_gear:NSidedCard, gear_margin:float=20.0) -> void:
	var snap_to_last:Vector2 = last_gear.get_parent().position - snap_gear.get_parent().position
	var seperation:float = 1.5 * (last_gear.sector_offset_from_center + snap_gear.sector_offset_from_center) + gear_margin
	var diff:float = snap_to_last.length() - seperation
	var translation:Vector2 = snap_to_last.normalized() * diff
	snap_gear.get_parent().position +=  translation
	
func generate_gear_chain() -> void:
	var active_gear_slots:Array[GearSlot] = [motor_slot]
	for slot in gear_slots:
		var gear:NSidedCard = slot.get_gear()
		if gear: active_gear_slots.append(slot)
	gear_chain = active_gear_slots

func toggle_motor() -> void:
	if _battle_over:
		return
	motor_running = not motor_running
	if motor_running:
		motor_rotation(true)
		return

	var motor := motor_slot.get_gear()
	if motor != null and motor.is_rotating:
		_stopped_turn = motor.rotation_tween
		SignalBus.hold_motor(_stopped_turn)


func _cancel_turn() -> void:
	_stopped_turn = null
	for gear in _turn_gears + _opponent_gears:
		if is_instance_valid(gear) and gear.is_rotating:
			if gear.rotation_tween != null and gear.rotation_tween.is_valid():
				gear.rotation_tween.kill()
			gear.reset_rotation()


func _process(_delta: float) -> void:
	if motor_running and not SignalBus.is_resolving:
		var motor := motor_slot.get_gear()
		if motor != null and (_stopped_turn != null or not motor.is_rotating):
			motor_rotation(true)


func motor_rotation(clockwise: bool) -> void:
	if _battle_over or SignalBus.is_resolving or ActionManager.is_active:
		return
	var motor := motor_slot.get_gear()
	if motor == null or (motor.is_rotating and _stopped_turn == null):
		return
	#if is_instance_valid(SignalBus.music_manager):
		#SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.Grinding)
	var previous_slots := gear_chain
	generate_gear_chain()
	var gears: Array[NSidedCard] = []
	for slot in gear_chain:
		gears.append(slot.get_gear())

	var changed := gears != _turn_gears or gear_chain != previous_slots
	if _stopped_turn != null:
		if clockwise and not changed and _stopped_turn.is_valid():
			_stopped_turn.play()
			_stopped_turn = null
			return
		_cancel_turn()
	if changed:
		_prepare_chain(gears)
	motor.rotate_card(clockwise, gears.slice(1), _opponent_gears)

func recalculate_gear_chain() -> void:
	generate_gear_chain()
	var gears: Array[NSidedCard] = []
	for slot in gear_chain:
		gears.append(slot.get_gear())
	_prepare_chain(gears)

func _prepare_chain(gears: Array[NSidedCard]) -> void:
	_turn_gears = gears
	for belt in belt_list:
		belt.queue_free()
	belt_list.clear()
	for slot in gear_slots:
		slot.position = slot.start_position

	var previous := gears[0]
	for gear in gears.slice(1):
		snap_to_gear_spacing(previous, gear)
		belt_connect(previous.get_parent(), gear.get_parent())
		previous = gear

	SignalBus.subscribe_to_gears(gear_chain + enemy_config.opponent_slots)


func _unhandled_input(event: InputEvent) -> void:
	if DEBUG and event.is_action_pressed("RotateCW"):
		toggle_motor()
	elif DEBUG and not motor_running and event.is_action_pressed("RotateCCW"):
		motor_rotation(false)


func _on_end_turn_button_pressed() -> void:
	SignalBus.music_manager.play_battle_start()
	end_turn_button.disabled = true
	toggle_motor()

func update_all_bonus_on_labels():
	for gear_slot in gear_slots:
		var gear:NSidedCard = gear_slot.get_gear()
		if gear: gear.update_sector_labels()
	for gear_slot in enemy_config.opponent_slots:
		var gear:NSidedCard = gear_slot.get_gear()
		if gear: gear.update_sector_labels()
		

func _reset_all() -> void:
	PlayerManager.reset_all()
	EnemyManager.reset_all()

func _on_exit_button_pressed() -> void:
	_reset_all()
	get_tree().change_scene_to_packed(MAIN_MENU)

func _on_next_scene_button_pressed() -> void:
	_reset_all()
	get_tree().change_scene_to_packed(next_level)
