class_name Chip
extends Control

@onready var hbox: HBoxContainer = $HBoxContainer
@onready var chip_label: Label = hbox.get_node("Label")
@onready var chip_texture: TextureRect = hbox.get_node("TextureRect")

@export var label_first: bool = false

var show_pos = Global.UI_POSITIONS.chip_bottom.show_pos
var hide_pos = Global.UI_POSITIONS.chip_bottom.hide_pos

func _ready() -> void:
	
	if label_first:
		chip_label.text = str(0)
	else:
		chip_label.text = str(Global.PLAYER_STARTING_CHIPS)
	
	update_child_order()

func set_value(value: int):
	chip_label.text = str(value)

func update_child_order() -> void:
	if label_first:
		hbox.move_child(chip_label, 0)
		hbox.move_child(chip_texture, 1)
	else:
		hbox.move_child(chip_texture, 0)
		hbox.move_child(chip_label, 1)
