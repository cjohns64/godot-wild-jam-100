extends Node3D

var cell_list:Array[Node3D]
var direction_list:Array[Vector3]
var time_count:float = 0.0
var activate:bool = false
var explode_time:float = 0.5
var cleanup_time:float = 10
var random:RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	var mesh_container:Node3D = self.get_child(0)
	for cell in mesh_container.get_children():
		if cell is Node3D:
			cell_list.append(cell)
			direction_list.append(Vector3(random.randf() - 0.5, random.randf() - 0.5, random.randf() - 0.5))
	activate = true

func _physics_process(delta: float) -> void:
	if activate:
		time_count += delta
		rumble()
	if activate and time_count >  explode_time:
		explode(time_count)
	if activate and time_count > cleanup_time:
		activate = false
		for cell in cell_list:
			cell.queue_free()
		cell_list.clear()

func kill_gear() -> void:
	activate = true

func rumble() -> void:
	for cell in cell_list:
		cell.rotate(Vector3(random.randf() - 0.5, random.randf() - 0.5, random.randf() - 0.5).normalized(), (random.randf() - 0.5)/10.0)

func explode(t:float) -> void:
	var i:int = 0
	for cell in cell_list:
		cell.translate_object_local(direction_list[i] * t * t)
		i += 1
