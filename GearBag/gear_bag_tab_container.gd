extends TabContainer

@export var large_gear_bag:GearBag
@export var medium_gear_bag:GearBag
@export var small_gear_bag:GearBag

func create_bag_item(data:NSidedCard) -> GearBagItem:
	var bag_item:GearBagItem = GearBagItem.new()
	bag_item.stored_item = data
	return bag_item

func get_drag_parent(data:NSidedCard) -> Node:
	# select drag_to_parent
	var drag_to_parent:Node
	if data.gear_size == NSidedCard.gear_class.Large:
		drag_to_parent = large_gear_bag
	elif data.gear_size == NSidedCard.gear_class.Medium:
		drag_to_parent = medium_gear_bag
	else:
		drag_to_parent = small_gear_bag
	return drag_to_parent
