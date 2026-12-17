extends Control
const GAME_SCENE = preload("res://game_scene.tscn")
@onready var panel: Panel = $Panel
@onready var settings_panel: Panel = $SettingsPanel
@onready var credits_panel: Panel = $CreditsPanel
@onready var master_vol_slider: HSlider = $SettingsPanel/VBoxContainer/VBoxContainer/MasterVolume/HSlider
@onready var master_vol_current_value: Label = $SettingsPanel/VBoxContainer/VBoxContainer/MasterVolume/current_value

func _ready() -> void:
	panel.show()
	settings_panel.hide()
	credits_panel.hide()
	master_vol_current_value.text = "%.0f" % [master_vol_slider.value]
	SignalBus.global_volume = master_vol_slider.value / 100.0

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(GAME_SCENE)

func _on_settings_button_pressed() -> void:
	panel.hide()
	settings_panel.show()

func _on_credits_button_pressed() -> void:
	panel.hide()
	credits_panel.show()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_close_settings_panel_button_pressed() -> void:
	settings_panel.hide()
	panel.show()

func _on_close_credits_panel_button_pressed() -> void:
	credits_panel.hide()
	panel.show()


func _on_master_volume_slider_changed(value:float) -> void:
	master_vol_current_value.text = "%.0f" % [value]
	SignalBus.global_volume = value / 100.0
