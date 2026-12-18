extends Combatant


func kill_me() -> void:
	print("Enemy has died")
	super.kill_me()
	if is_instance_valid(SignalBus.music_manager):
		SignalBus.music_manager.play_win()
