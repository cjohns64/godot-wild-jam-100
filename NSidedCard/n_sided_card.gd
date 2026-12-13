extends Control
class_name NSidedCard
var DEBUG:bool = true

# resource array for each side of the card
@export var card_sector_res:Array[PackedScene]
@export_range(1,100) var num_sides:int = 2
@export var full_cycle_time:float = 2.0
@export var sector_offset_from_center:float = 150.0

#@onready var collision_polygon_2d: CollisionPolygon2D = $StaticBody2D/CollisionPolygon2D
@export var background_image: Sprite2D

var sector_list:Array[CardSector] = []
var active_sector_index:int = 0
var is_rotating:bool = false

func _ready() -> void:
	setup_card()

func setup_card() -> void:
	# calculate and place each sector in the correct location and rotation
	var angle_step:float = 360.0 / float(num_sides)
	for i in num_sides:
		var angle:float = deg_to_rad(float(i) * angle_step)
		var sector:CardSector = card_sector_res[i % len(card_sector_res)].instantiate() as CardSector
		sector.rotate(-angle)
		self.add_child(sector)
		var loc:Vector2 = Vector2(sector_offset_from_center*sin(angle), sector_offset_from_center*cos(angle))
		sector.position = loc

func rotate_card() -> void:
	if is_rotating: return
	is_rotating = true
	var angle:float = deg_to_rad(360.0 / float(num_sides))
	var tween = get_tree().create_tween()
	active_sector_index = active_sector_index + 1
	tween.tween_property(self, "rotation", angle*active_sector_index, full_cycle_time / num_sides)
	tween.tween_callback(reset_rotation)

func get_visual_card() -> Control:
	var c:Control = Control.new()
	for n in self.get_children():
		if n is CardSector or n is Sprite2D:
			c.add_child(n.duplicate())
	return c

func reset_rotation() -> void:
	if DEBUG: print(rad_to_deg(self.rotation))
	is_rotating = false
	if active_sector_index % num_sides == 0:
		self.rotation = 0.0
		active_sector_index = 0

func _unhandled_input(event: InputEvent) -> void:
	if DEBUG and event.is_action("Rotate"):
		self.rotate_card()

#func _on_static_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	#if DEBUG:
		#if event.is_action("Select"):
			#self.rotate_card()
