extends HFlowContainer
class_name GearBag
@export var gear_class:NSidedCard.gear_class

const THUMB_COG_LARGE_TEXTURE = preload("res://material/thumb_cog_large_texture.tres")
const THUMB_COG_SMALL_TEXTURE = preload("res://material/thumb_cog_small_texture.tres")
const THUMB_COG_TEXTURE = preload("res://material/thumb_cog_texture.tres")
const N_SIDED_CARD_LARGE = preload("res://NSidedCard/n_sided_card_large.tscn")
const N_SIDED_CARD_NORMAL = preload("res://NSidedCard/n_sided_card_normal.tscn")
const N_SIDED_CARD_SMALL = preload("res://NSidedCard/n_sided_card_small.tscn")


func _ready() -> void:
	for c in self.get_children():
		if c is GearBagItem:
			if gear_class == NSidedCard.gear_class.Large:
				c.stored_item = N_SIDED_CARD_LARGE.instantiate()
			elif gear_class == NSidedCard.gear_class.Medium:
				c.stored_item = N_SIDED_CARD_NORMAL.instantiate()
			else:
				c.stored_item = N_SIDED_CARD_SMALL.instantiate()

# Enable testing for dropping objects on gear_slots
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data is NSidedCard:
		return true
	else:
		return false

# handle drops allowed by _can_drop_data
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is NSidedCard:
		var drag_from_parent:Node = data.get_parent()
		var drag_to_parent:Node
		var bag_item:GearBagItem = GearBagItem.new()
		bag_item.stored_item = data
		# select drag_to_parent
		if data.gear_size == NSidedCard.gear_class.Large:
			drag_to_parent = get_parent().large_gear_bag
			bag_item.texture = THUMB_COG_LARGE_TEXTURE
		elif data.gear_size == NSidedCard.gear_class.Medium:
			drag_to_parent = get_parent().medium_gear_bag
			bag_item.texture = THUMB_COG_TEXTURE
		else:
			drag_to_parent = get_parent().small_gear_bag
			bag_item.texture = THUMB_COG_SMALL_TEXTURE
		
		if drag_from_parent is GearSlot:
			drag_from_parent.remove_child(data)
		elif drag_from_parent == null:
			# item is being put where it came from
			drag_to_parent.remove_gear_item(data)
		
		drag_to_parent.add_child(bag_item)
		drag_to_parent.show()
		SignalBus.on_gear_moved()

func remove_gear_item(gear:NSidedCard) -> void:
	for c in self.get_children():
		if c is GearBagItem:
			if c.stored_item == gear:
				c.queue_free()
				return
