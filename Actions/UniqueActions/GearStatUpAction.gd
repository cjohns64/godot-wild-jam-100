extends AbstractAction
class_name GearStatUpAction

enum FilterStat {Damage, Block, Repair}
@export var target_stat:FilterStat
@export var amount:int = 1


func execute():
	# on trigger, increase all filter stats by amount
	for target in combat_targets():
		if target_stat == FilterStat.Damage:
			target.bonus_damage += amount
			SignalBus.on_gear_stat_change()
		elif target_stat == FilterStat.Block:
			target.bonus_block += amount
			SignalBus.on_gear_stat_change()
