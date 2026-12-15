extends Control
class_name GearSlot
@onready var cog_shaft: TextureRect = $cog_shaft
var has_gear:bool = false
@warning_ignore("unused_signal")
signal from_bag_gear_dropped(gear:NSidedCard)

func _process(_delta: float) -> void:
	if has_gear:
		for c in get_children():
			if c is NSidedCard:
				cog_shaft.rotation = c.rotation
				break

func _ready() -> void:
	for c in get_children():
		if c is NSidedCard:
			has_gear = true
			break
