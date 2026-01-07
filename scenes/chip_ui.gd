extends Control

@onready var chip_label = $HBoxContainer/Label


func _ready() -> void:
	update_label()

func update_label():
	chip_label.text = str(get_parent().player_chips)
	
