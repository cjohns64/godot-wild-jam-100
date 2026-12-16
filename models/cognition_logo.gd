extends Node3D
@onready var animation_player: AnimationPlayer = $cog_background_01/AnimationPlayer

func _ready() -> void:
	animation_player.autoplay
