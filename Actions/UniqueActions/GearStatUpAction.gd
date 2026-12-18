extends AbstractAction
class_name GearStatUpAction

enum filter_stat {Damage, Block, Repair}
@export var target_stat:filter_stat


func execute():
	# on trigger, increase all filter stats by 1
	pass
