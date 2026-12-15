extends NSidedCard

func _clear_all_teeth() -> void:
	for key in self.sector_list.keys():
		self.kill_tooth(key)

func _ready() -> void:
	super._ready()
	_clear_all_teeth()
