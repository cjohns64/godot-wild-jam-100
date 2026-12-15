extends Control
var DEBUG:bool = true

@export var motor_slot:GearSlot
@export var gear_slots:Array[GearSlot]

const BASIC_BELT = preload("res://Belt/basic_belt.tscn")
var gear_chain:Array[GearSlot] = []


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and not is_drag_successful():
		for slot in gear_slots:
			for n in slot.get_children():
				if n is NSidedCard and not n.is_visible():
					#print("found hidden card")
					n.show()

func _ready() -> void:
	connect_gear(motor_slot)
	connect_gear(gear_slots[1])
	connect_gear(gear_slots[3])

func connect_gear(gear:GearSlot) -> void:
	if len(gear_chain) > 0:
		var belt := BASIC_BELT.instantiate()
		belt.connect_gears(gear_chain[-1], gear)
		self.add_child(belt)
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
