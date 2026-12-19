extends Control
const GAME_SCENE = preload("res://Level1.tscn")
@onready var panel: Panel = $Panel
@onready var credits_panel: Panel = $CreditsPanel

func _ready() -> void:
	panel.show()
	credits_panel.hide()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(GAME_SCENE)

func _on_credits_button_pressed() -> void:
	panel.hide()
	credits_panel.show()

func _on_quit_button_pressed() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()

func _on_close_credits_panel_button_pressed() -> void:
	credits_panel.hide()
	panel.show()
