extends Node

signal health_changed(health: int)
signal died

@export var debug : bool = false
@export var max_health: int = 100
var health: int = 0
var block = 0


func reset_health() -> void:
	health = max_health
	health_changed.emit(health)


func damage_me(damage_amount: float) -> void:
	var damage := floori(damage_amount)
	if health <= 0 or damage <= 0:
		return
	if debug:
		print("	Enemy health before damage:", health)
	health = maxi(0, health - damage)
	
	@warning_ignore("integer_division")
	if health < max_health / 2:
		SignalBus.music_manager.play_midgame_loop()
		
	health_changed.emit(health)
	if debug:
		print("	Enemy health after damage:", health)
	if health == 0:
		kill_me()


func kill_me():
	print("Enemy has died")
	died.emit()
	SignalBus.music_manager.play_win()
