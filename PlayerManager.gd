extends Combatant

var player_health: int:
	get:
		return health
	set(value):
		health = value

var player_max_health: int:
	get:
		return max_health
	set(value):
		max_health = value


func kill_me() -> void:
	print("Player is like super dead")
	super.kill_me()
	if is_instance_valid(SignalBus.music_manager):
		SignalBus.music_manager.play_loss()
