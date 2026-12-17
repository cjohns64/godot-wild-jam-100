extends ColorRect

signal opened
signal closed

@onready var rows: VBoxContainer = $SettingsPanel/VBoxContainer/VBoxContainer
@onready var first_slider: HSlider = $SettingsPanel/VBoxContainer/VBoxContainer/MasterVolume/HSlider
@onready var done: Button = $SettingsPanel/VBoxContainer/ClosePanelArea/ClosePanelButton

var previous_focus: Control


func _ready() -> void:
	_setup_volume(rows.get_node("MasterVolume"), &"Master", SignalBus.global_volume)
	_setup_volume(rows.get_node("MusicVolume"), &"Music", SignalBus.music_volume)
	_setup_volume(rows.get_node("SFXVolume"), &"SoundEffects", SignalBus.sfx_volume)
	first_slider.focus_previous = first_slider.get_path_to(done)
	done.focus_next = done.get_path_to(first_slider)


func _setup_volume(row: HBoxContainer, bus: StringName, level: float) -> void:
	var slider: HSlider = row.get_node("HSlider")
	var label: Label = row.get_node("current_value")
	slider.set_value_no_signal(level * 100.0)
	slider.value_changed.connect(_on_volume_changed.bind(bus, label))
	_on_volume_changed(slider.value, bus, label)


func _on_volume_changed(percent: float, bus: StringName, label: Label) -> void:
	var level := percent / 100.0
	label.text = "%.0f" % percent
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), level)
	match bus:
		&"Master":
			SignalBus.global_volume = level
		&"Music":
			SignalBus.music_volume = level
		&"SoundEffects":
			SignalBus.sfx_volume = level


func open() -> void:
	#previous_focus = get_viewport().gui_get_focus_owner()
	show()
	opened.emit()
	first_slider.grab_focus()


func close() -> void:
	hide()
	closed.emit()
	#if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		#previous_focus.grab_focus()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
