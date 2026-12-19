extends Control
class_name NSidedCard
var DEBUG:bool = false
enum gear_class {Large, Medium, Small}
# resource array for each side of the card
@export var card_sector_res:Array[PackedScene]
@export_range(1,100) var num_sides:int = 2
var rotation_delay:float = 0.5
@export var sector_offset_from_center:float = 150.0
@export var gear_size:gear_class
@export var type_name:String

@export var background_image: TextureRect
@export var _bag_icon: PackedScene
@export var explosion_animated_texture: TextureRect

signal tooth_activated(tooth : CardSector)

var sector_list:Dictionary[int, CardSector] = {}
var active_sector_index:int = 0
var dead_teeth:Dictionary[int, CardSector] = {}
var is_rotating:bool = false
var angle_step:float = 360.0
var last_rotaton_theta:float = 0.0
var rotation_tween : Tween = null
var action_source: Combatant = PlayerManager:
	set(value):
		action_source = value
		for sector in sector_list.values():
			sector.tooth_action.source = value
			sector.update_label()

func get_bag_icon() -> Control:
	var icon:Control = _bag_icon.instantiate()
	var effect_icon:TextureRect = icon.find_child("effect_icon") as TextureRect
	var base_effect_icon:TextureRect = self.find_child("overlay") as TextureRect
	var icon_label:Label = icon.find_child("Label") as Label
	icon_label.text = self.type_name
	effect_icon.texture = base_effect_icon.texture
	effect_icon.self_modulate = base_effect_icon.self_modulate
	return icon

func _ready() -> void:
	self.rotation_delay = SignalBus.gear_rate
	setup_card(num_sides)

func clear_sectors() -> void:
	for sk in sector_list.keys():
		sector_list[sk].queue_free()
	sector_list.clear()
	dead_teeth.clear()

func update_sector_labels() -> void:
	for sk in sector_list.keys():
		sector_list[sk].update_label()

func setup_card(num_sectors:int) -> void:
	clear_sectors()
	num_sides = num_sectors # in _ready() num_sides is num_sectors, but this allows num_sides to change if setup_card is called later
	# calculate and place each sector in the correct location and rotation
	angle_step = 360.0 / float(num_sectors)
	for i in num_sectors:
		var angle:float = deg_to_rad(float(i) * angle_step)
		var sector:CardSector = card_sector_res[i % len(card_sector_res)].instantiate() as CardSector
		sector_list[i] = sector
		sector.rotation = sector.rotation - angle
		sector.gear = self
		# PackedScenes can share an action resource across both combatants, so we gotta duplicate
		# to ensure it's its own action 
		sector.tooth_action = sector.tooth_action.duplicate()
		sector.tooth_action.source = action_source
		self.add_child(sector)
		var loc:Vector2 = Vector2(sector_offset_from_center*sin(angle), sector_offset_from_center*cos(angle))
		sector.position = loc

func activate_tooth(index : int) -> void:
	active_sector_index = posmod(index, num_sides)
	var tooth : CardSector = get_active_tooth()
	if tooth == null:
		return
	if tooth.tooth_action == null:
		return
	tooth_activated.emit(tooth)

func kill_tooth(index:int) -> bool:
	if index >=0 and index < num_sides:
		dead_teeth[index] = sector_list[index]
		dead_teeth[index].hide()
		return true
	return false

func get_tooth_index(tooth:CardSector) -> int:
	for sk in sector_list.keys():
		if tooth == sector_list[sk]:
			return sk
	return -1

func get_active_tooth() -> CardSector:
	if active_sector_index in dead_teeth:
		return null
	else:
		return sector_list[active_sector_index]

func rotate_card_clockwise() -> void:
	rotate_card(true)

func rotate_card_counter_clockwise() -> void:
	rotate_card(false)

func rotate_card(clockwise: bool, followers: Array[NSidedCard] = [], parallel_chain: Array[NSidedCard] = []) -> void:
	var step := TAU / num_sides
	_rotate_by(step if clockwise else -step, followers, parallel_chain)


func chain_rotation(last_gear: NSidedCard) -> void:
	_rotate_by(_chained_angle(last_gear), [])


func _chained_angle(previous: NSidedCard) -> float:
	# Equal arc lengths, opposite directions.
	if sector_offset_from_center <= 0.0:
		push_warning("Cannot rotate a linked gear with a nonpositive radius.")
		return 0.0
	return -previous.last_rotaton_theta * previous.sector_offset_from_center / sector_offset_from_center


func _rotate_by(theta: float, followers: Array[NSidedCard], parallel_chain: Array[NSidedCard] = []) -> void:
	var gears: Array[NSidedCard] = [self]
	gears.append_array(followers)
	gears.append_array(parallel_chain)
	for gear in gears:
		if gear.is_rotating:
			return

	# All gears share one timeline. Callbacks at the same fraction run in chain order.
	var crossings: Dictionary[float, Array] = {1.0: []}
	var timeline := create_tween()
	var previous: NSidedCard = null
	for gear in gears:
		gear.is_rotating = true
		gear.rotation_tween = timeline
		# A second motor starts a fresh ratio chain on the same timeline.
		if gear == self:
			gear.last_rotaton_theta = theta
		elif not parallel_chain.is_empty() and gear == parallel_chain[0]:
			gear.last_rotaton_theta = signf(theta) * TAU / gear.num_sides
		else:
			gear.last_rotaton_theta = gear._chained_angle(previous)
		gear._collect_crossings(crossings)
		previous = gear

	var fractions := crossings.keys()
	fractions.sort()
	# Leave time for the end callbacks on the last frame of an exact-length turn.
	var turn_duration := maxf(0.0, rotation_delay - 0.000001)
	var start := 0.0
	for fraction in fractions:
		var duration: float = (fraction - start) * turn_duration
		for gear in gears:
			if gear != self:
				timeline.parallel()
			var target: float = gear.rotation + gear.last_rotaton_theta * fraction
			timeline.tween_property(gear, "rotation", target, duration)
		for activate in crossings[fraction]:
			timeline.tween_callback(activate)
		start = fraction
	for gear in gears:
		timeline.tween_callback(gear.reset_rotation)


func _collect_crossings(crossings: Dictionary[float, Array]) -> void:
	var step := TAU / num_sides
	# Snap away small rotation errors. Exclude the start and include an exact landing.
	var start := rotation / step
	var end := start + last_rotaton_theta / step
	if absf(start - roundf(start)) < 0.00001:
		start = roundf(start)
	if absf(end - roundf(end)) < 0.00001:
		end = roundf(end)
	var direction := 1 if end > start else -1
	var index := floori(start) + 1 if direction > 0 else ceili(start) - 1
	while (end - index) * direction >= 0:
		# Opposite-facing gears can reach the same crossing a few float bits apart.
		var fraction := snappedf((index - start) / (end - start), 0.000001)
		if not crossings.has(fraction):
			crossings[fraction] = []
		crossings[fraction].append(activate_tooth.bind(index))
		index += direction


func get_visual_card() -> Control:
	var c:Control = Control.new()
	for n in self.get_children():
		if n is CardSector or n is TextureRect:
			c.add_child(n.duplicate())
	return c

func reset_rotation() -> void:
	rotation = fposmod(rotation, TAU)
	if is_equal_approx(rotation, TAU) or is_zero_approx(rotation):
		rotation = 0.0
	is_rotating = false
	rotation_tween = null
	if DEBUG:
		print(rad_to_deg(rotation))

func kill_gear() -> void:
	if not explosion_animated_texture: return
	background_image.hide()
	var overlay:Control = find_child("overlay", false)
	if overlay: overlay.hide()
	for sk in sector_list.keys():
		sector_list[sk].hide()
	explosion_animated_texture.show()
	var anim_tex: AnimatedTexture = explosion_animated_texture.texture
	anim_tex.current_frame = 0
	await get_tree().create_timer(3).timeout
	get_parent().has_gear = false
	self.queue_free()
