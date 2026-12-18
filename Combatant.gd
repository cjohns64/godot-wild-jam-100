extends Node
class_name Combatant

signal health_changed(health: int)
signal block_changed(amount: int)
signal died

@export var debug := false
@export var max_health := 100
var health := 100
var block := 0:
	set(value):
		block = maxi(0, value)
		block_changed.emit(block)


func reset_health(starting_block: int = 0) -> void:
	block = starting_block
	health = max_health
	health_changed.emit(health)


func damage_me(damage_amount: float, bypass_block:bool=false) -> void:
	var damage := floori(damage_amount)
	if health <= 0 or damage <= 0:
		return

	var absorbed := mini(block, damage)
	if bypass_block:
		absorbed = 0
	else:
		if absorbed > 0:
			block -= absorbed
		if absorbed == damage:
			return

	var previous := health
	health = maxi(0, health - (damage - absorbed))
	if debug:
		print(name, " HP ", previous, " -> ", health, " (blocked ", absorbed, ")")
	health_changed.emit(health)
	if health == 0:
		kill_me()
	elif previous * 2 >= max_health and health * 2 < max_health:
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_midgame_loop()


func kill_me() -> void:
	died.emit()
