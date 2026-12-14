extends HBoxContainer

signal add_requested(action: AbstractAction, at_front: bool)

const Display = preload("res://Sandbox/ui/ActionDisplay.gd")

@export var action: AbstractAction


func _ready() -> void:
	%Title.text = action.resource_name
	%Description.text = Display.description(action)
	%Front.pressed.connect(_request_add.bind(true))
	%Back.pressed.connect(_request_add.bind(false))


func _request_add(at_front: bool) -> void:
	add_requested.emit(action.duplicate(), at_front)


func set_locked(locked: bool) -> void:
	%Front.disabled = locked
	%Back.disabled = locked
