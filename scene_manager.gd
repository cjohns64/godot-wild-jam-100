extends Control
class_name SceneManager
var DEBUG:bool = true

@export_category("Node Dependencies")
@export var motor_slot:GearSlot
@export var gear_slots:Array[GearSlot]
@export var large_gear_bag:GearBag
@export var medium_gear_bag:GearBag
@export var small_gear_bag:GearBag

const BASIC_BELT = preload("res://Belt/basic_belt.tscn")
var gear_chain:Array[GearSlot] = []
var belt_list:Array[Node] = []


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
	for s in gear_slots:
		s.from_bag_gear_dropped.connect(on_gear_drop_from_bag)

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
		for c in slot.get_children():
			if c is NSidedCard:
				active_gear_slots.append(slot)
				break
	gear_chain = active_gear_slots

func motor_rotation(clockwise:bool) -> void:
	# clear all belts
	for belt in belt_list:
		belt.queue_free()
	belt_list.clear()
	# reset slot postions
	for slot in gear_slots:
		slot.position = slot.start_position
	generate_gear_chain()
	SignalBus.subscribe_to_gears()
	var last_gear:NSidedCard = null
	for gear in gear_chain:
		var found_gear_on_shaft:bool = false
		for c in gear.get_children():
			if c is NSidedCard:
				if last_gear == null: # motor
					if clockwise:
						c.rotate_card_clockwise()
					else:
						c.rotate_card_counter_clockwise()
				else:
					snap_to_gear_spacing(last_gear, c)
					c.chain_rotation(last_gear)
					belt_connect(last_gear.get_parent(),  gear)
				last_gear = c
				found_gear_on_shaft = true
		if not found_gear_on_shaft:
			return # broken chain

func _unhandled_input(event: InputEvent) -> void:
	if DEBUG:
		if event.is_action("RotateCCW"):
			motor_rotation(false)
		elif event.is_action("RotateCW"):
			motor_rotation(true)
