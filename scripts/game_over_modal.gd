extends Control

@onready var label = $ColorRect/VBoxContainer/Label
@onready var restart_button = $ColorRect/VBoxContainer/Button

signal restart_requested


func show_game_result(text: String):
	visible = true
	label.text = text


func _on_button_pressed() -> void:
	restart_requested.emit()
