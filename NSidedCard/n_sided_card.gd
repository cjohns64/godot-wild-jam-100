extends Control
class_name NSidedCard
var DEBUG:bool = false
enum gear_class {Large, Medium, Small}
# resource array for each side of the card
@export var card_sector_res:Array[PackedScene]
@export_range(1,100) var num_sides:int = 2
@export var rotation_delay:float = 0.5
@export var sector_offset_from_center:float = 150.0
@export var gear_size:gear_class

@export var background_image: TextureRect

var sector_list:Dictionary[int, CardSector] = {}
var active_sector_index:int = 0
var dead_teeth:Dictionary[int, CardSector] = {}
var is_rotating:bool = false

func _ready() -> void:
	setup_card(num_sides)

func clear_sectors() -> void:
	for sk in sector_list.keys():
		sector_list[sk].queue_free()
	sector_list.clear()
	dead_teeth.clear()

func setup_card(num_sectors:int) -> void:
	clear_sectors()
	num_sides = num_sectors # in _ready() num_sides is num_sectors, but this allows num_sides to change if setup_card is called later
	# calculate and place each sector in the correct location and rotation
	var angle_step:float = 360.0 / float(num_sectors)
	for i in num_sectors:
		var angle:float = deg_to_rad(float(i) * angle_step)
		var sector:CardSector = card_sector_res[i % len(card_sector_res)].instantiate() as CardSector
		sector_list[i] = sector
		sector.rotation = sector.rotation - angle
		self.add_child(sector)
		var loc:Vector2 = Vector2(sector_offset_from_center*sin(angle), sector_offset_from_center*cos(angle))
		sector.position = loc

func kill_tooth(index:int) -> bool:
	if index >=0 and index < num_sides:
		dead_teeth[index] = sector_list[index]
		dead_teeth[index].hide()
		return true
	return false

func get_tooth_index(tooth:CardSector) -> int:
	for sk in sector_list.keys():
		if tooth == sector_list[sk]:
			return sk
	return -1

func get_active_tooth() -> CardSector:
	if active_sector_index in dead_teeth:
		return null
	else:
		return sector_list[active_sector_index]

func rotate_card_clockwise() -> void:
	rotate_card(true)

func rotate_card_counter_clockwise() -> void:
	rotate_card(false)

func rotate_card(clockwise:bool) -> void:
	if is_rotating: return
	is_rotating = true
	var angle:float = deg_to_rad(360.0 / float(num_sides))
	var tween = get_tree().create_tween()
	if clockwise:
		active_sector_index = active_sector_index + 1
	else:
		active_sector_index = active_sector_index - 1
	tween.tween_property(self, "rotation", angle*active_sector_index, rotation_delay)
	tween.tween_callback(reset_rotation)

func get_visual_card() -> Control:
	var c:Control = Control.new()
	for n in self.get_children():
		if n is CardSector or n is TextureRect:
			c.add_child(n.duplicate())
	return c

func reset_rotation() -> void:
	if DEBUG: print(rad_to_deg(self.rotation))
	is_rotating = false
	if active_sector_index % num_sides == 0:
		self.rotation = 0.0
		active_sector_index = 0
	elif active_sector_index < 0:
		active_sector_index = active_sector_index + num_sides
		self.rotation = deg_to_rad(360.0 / float(num_sides)) * active_sector_index
