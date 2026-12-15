extends Control
var DEBUG:bool = true

@export_category("Node Dependencies")
@export var motor_slot:GearSlot
@export var gear_slots:Array[GearSlot]
@export var large_gear_bag:GearBag
@export var medium_gear_bag:GearBag
@export var small_gear_bag:GearBag

const BASIC_BELT = preload("res://Belt/basic_belt.tscn")
var gear_chain:Array[GearSlot] = []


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
	connect_gear.call_deferred(motor_slot)
	connect_gear.call_deferred(gear_slots[1])
	connect_gear.call_deferred(gear_slots[3])

func connect_gear(gear:GearSlot) -> void:
	if len(gear_chain) > 0:
		var belt := BASIC_BELT.instantiate()
		gear.get_parent().add_child(belt)
		belt.connect_gears(gear_chain[-1], gear)
	gear_chain.append(gear)

func motor_rotation(clockwise:bool) -> void:
	for gear in gear_chain:
		for c in gear.get_children():
			if c is NSidedCard:
				if clockwise:
					c.rotate_card_clockwise()
				else:
					c.rotate_card_counter_clockwise()

func _unhandled_input(event: InputEvent) -> void:
	if DEBUG:
		if event.is_action("RotateCCW"):
			motor_rotation(false)
		elif event.is_action("RotateCW"):
			motor_rotation(true)
