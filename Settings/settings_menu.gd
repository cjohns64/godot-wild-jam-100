extends ColorRect

signal opened
signal closed

@onready var rows: VBoxContainer = $SettingsPanel/VBoxContainer/VBoxContainer
@onready var first_slider: HSlider = $SettingsPanel/VBoxContainer/VBoxContainer/MasterVolume/HSlider
@onready var done: Button = $SettingsPanel/VBoxContainer/ClosePanelArea/ClosePanelButton
@onready var game_speed_slider: HSlider = $SettingsPanel/VBoxContainer/VBoxContainer/GameSpeed/HSlider
@onready var game_speed_val_label: Label = $SettingsPanel/VBoxContainer/VBoxContainer/GameSpeed/current_value
var standard_rate:float = 4.0
var previous_focus: Control


func _ready() -> void:
	_setup_volume(rows.get_node("MasterVolume"), &"Master", SignalBus.global_volume)
	_setup_volume(rows.get_node("MusicVolume"), &"Music", SignalBus.music_volume)
	_setup_volume(rows.get_node("SFXVolume"), &"SoundEffects", SignalBus.sfx_volume)
	game_speed_val_label.text = "%.0f" % [gear_rate_to_percent(SignalBus.gear_rate)]
	game_speed_slider.value = gear_rate_to_percent(SignalBus.gear_rate)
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

func gear_rate_to_percent(gear_rate:float) -> float:
	# 40s - 4s - 0.5s ==> 10% - 100% - 800%
	return (standard_rate / gear_rate) * 100

func percent_to_gear_rate(percent:float) -> float:
	# 10% - 100% - 800% ==> 40s - 4s - 0.5s
	return ((standard_rate * 100) / percent)

func _on_game_speed_slider_value_changed(value: float) -> void:
	
	game_speed_val_label.text = "%.0f" % [value]
	SignalBus.gear_rate = percent_to_gear_rate(value)
	if SignalBus.player_scene_manager:
		SignalBus.player_scene_manager.motor_slot.get_gear().rotation_delay = SignalBus.gear_rate
