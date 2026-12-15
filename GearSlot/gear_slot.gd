extends Control
class_name GearSlot
@onready var cog_shaft: TextureRect = $cog_shaft
var has_gear:bool = false
var start_position:Vector2

@warning_ignore("unused_signal")
signal from_bag_gear_dropped(gear:NSidedCard)

func _process(_delta: float) -> void:
	if has_gear:
		for c in get_children():
			if c is NSidedCard:
				cog_shaft.rotation = c.rotation
				break

func set_start_position() -> void:
	start_position = self.position

func _ready() -> void:
	set_start_position.call_deferred()
	for c in get_children():
		if c is NSidedCard:
			has_gear = true
			break
