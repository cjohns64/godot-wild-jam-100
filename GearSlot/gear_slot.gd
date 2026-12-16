extends Control
class_name GearSlot
@onready var cog_shaft: TextureRect = $cog_shaft
var has_gear:bool = false
var start_position:Vector2

@warning_ignore("unused_signal")
signal from_bag_gear_dropped(gear:NSidedCard)

func _process(_delta: float) -> void:
	if has_gear:
		var current_gear = get_gear()
		cog_shaft.rotation = current_gear.rotation

func set_start_position() -> void:
	start_position = self.position

func _ready() -> void:
	set_start_position.call_deferred()
	var current_gear = get_gear()
	if current_gear != null:
		has_gear = true


func get_gear() -> NSidedCard:
	for c in get_children():
		if c is NSidedCard:
			return c
	return null
