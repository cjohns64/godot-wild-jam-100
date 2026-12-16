extends Node

signal block_changed(amount: int)

@export var debug : bool = false
@export var player_health = 100
var block: int = 0:
	set(value):
		block = maxi(0, value)
		block_changed.emit(block)

func damage_me(damage_amount : float):
	if debug:
		print("	Player health before damage:", player_health)
	var damage_floor = floori(damage_amount)
	player_health -= damage_floor
	if debug:
		print("	Player health after damage:", player_health)
	if player_health <= 0:
		kill_me()


func kill_me():
	print("Player has died")
