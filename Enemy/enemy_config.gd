extends PanelContainer
class_name EnemyConfig

@export_category("Battle")
@export_range(0, 100, 1, "or_greater") var enemy_starting_block := 0
@export_range(0, 100, 1, "or_greater") var enemy_starting_health := 100
@export var opponent_slots: Array[GearSlot]
@export var enemy_health_label: Label
@export var enemy_block_label: Label
