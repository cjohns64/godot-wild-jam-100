extends PanelContainer


func _ready() -> void:
	%ClearLog.pressed.connect(%Output.clear)


func write(event: String, message: String) -> void:
	%Output.add_text("%s  [%s]  %s\n" % [Time.get_time_string_from_system(), event, message])
