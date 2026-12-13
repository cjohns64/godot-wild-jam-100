extends Control
class_name GearSlot
@onready var cog_shaft: Sprite2D = $cog_shaft

func _process(_delta: float) -> void:
	if self.get_child_count() > 2: # 3rd child should be an NSidedCard
		var child_node:Node = self.get_child(2)
		if child_node is NSidedCard:
			cog_shaft.rotation = child_node.rotation
