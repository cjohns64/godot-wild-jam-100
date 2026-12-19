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
		block = maxi(0, value + bonus_block)
		block_changed.emit(block)

var ignore_next_hit:bool = false
var double_next_hit:bool = false
var half_next_hit:bool = false
var bypass_block:bool = false
var bonus_damage:int = 0
var bonus_block:int = 0

func reset_all() -> void:
	ignore_next_hit = false
	double_next_hit = false
	half_next_hit = false
	bypass_block = false
	bonus_block = 0
	bonus_damage = 0

func reset_health(starting_block: int = 0) -> void:
	block = starting_block
	health = max_health
	health_changed.emit(health)


func damage_me(damage_amount: float) -> void:
	var fdamage:float = damage_amount
	if double_next_hit: 
		fdamage = fdamage * 2
		double_next_hit = false
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.DoubleDamage)
	if half_next_hit: 
		fdamage = fdamage / 2
		half_next_hit = false
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.HalfDamage)
	if ignore_next_hit: 
		fdamage = 0.0
		ignore_next_hit = false
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.IgnoreDamage)
	var damage := floori(fdamage) + bonus_damage
	
	if health <= 0 or damage <= 0:
		return

	var absorbed := mini(block, damage)
	if bypass_block:
		absorbed = 0
		bypass_block = false
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.PierceDamage)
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
	if is_instance_valid(SignalBus.music_manager):
		SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.Explode)
