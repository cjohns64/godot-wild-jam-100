extends Control
class_name NSidedCard
var DEBUG:bool = true

# resource array for each side of the card
@export var card_sector_res:Array[PackedScene]
@export_range(1,100) var num_sides:int = 2
@export var full_cycle_time:float = 2.0
@export var sector_offset_from_center:float = 150.0

#@onready var collision_polygon_2d: CollisionPolygon2D = $StaticBody2D/CollisionPolygon2D
@onready var background: TextureRect = $background


var sector_list:Array[CardSector] = []
var active_sector_index:int = 0
var is_rotating:bool = false

func _ready() -> void:
	setup_card()

func setup_card() -> void:
	# calculate and place each sector in the correct location and rotation
	# build a collision shape at the same time
	var angle_step:float = 360.0 / float(num_sides)
	#var collision_polygon:Array[Vector2] = []
	for i in num_sides:
		var angle:float = deg_to_rad(float(i) * angle_step)
		var sector:CardSector = card_sector_res[i % len(card_sector_res)].instantiate() as CardSector
		#var sector_half_size:Vector2 = sector.sprite.get_rect().size / 2.0
		#var border_offset:Vector2 = Vector2(sector_half_size.x * sin(angle), sector_half_size.y * cos(angle))
		sector.rotate(-angle)
		self.add_child(sector)
		var loc:Vector2 = Vector2(sector_offset_from_center*sin(angle), sector_offset_from_center*cos(angle))
		sector.position = loc
		#if num_sides != 2:
			#collision_polygon.append(loc + border_offset)
		#else: # 2 sides will just make a line normally, so make a rectangle
			#var s:int = -1
			#if i==0: s = 1
			#collision_polygon.append(loc + border_offset + Vector2(s*50, 0))
			#collision_polygon.append(loc + border_offset + Vector2(-s*50, 0))
	#collision_polygon_2d.polygon = PackedVector2Array(collision_polygon)

func rotate_card() -> void:
	if is_rotating: return
	is_rotating = true
	var angle:float = deg_to_rad(360.0 / float(num_sides))
	var tween = get_tree().create_tween()
	active_sector_index = active_sector_index + 1
	tween.tween_property(self, "rotation", angle*active_sector_index, full_cycle_time / num_sides)
	tween.tween_callback(reset_rotation)
	
func reset_rotation() -> void:
	if DEBUG: print(rad_to_deg(self.rotation))
	is_rotating = false
	if active_sector_index % num_sides == 0:
		self.rotation = 0.0
		active_sector_index = 0

# Enable starting dragging from NSidedCards
func _get_drag_data(_at_position: Vector2) -> Variant:
	# create and assgin the drag preview
	var c:Control = Control.new()
	var preview:TextureRect = background.duplicate()
	c.add_child(preview)
	c.set_position(Vector2.ZERO)
	c.rotation = self.rotation
	preview.set_position(preview.size * -0.5)
	set_drag_preview(c)
	# use this object as the data
	return self

func _unhandled_input(event: InputEvent) -> void:
	if DEBUG and event.is_action("Rotate"):
		self.rotate_card()

#func _on_static_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	#if DEBUG:
		#if event.is_action("Select"):
			#self.rotate_card()
