extends Control

@onready var hbox: HBoxContainer = $HBoxContainer
@onready var chip_label: Label = hbox.get_node("Label")
@onready var chip_texture: TextureRect = hbox.get_node("TextureRect")

@export var label_first: bool = false

func _ready() -> void:
	update_child_order()
	update_label()

func update_label():
	if label_first:
		chip_label.text = str(get_parent().get_chips_betted())
	else:
		chip_label.text = str(get_parent().get_player_chips())

func update_child_order() -> void:
	print("HBox children before: ", hbox.get_children())
	if label_first:
		hbox.move_child(chip_label, 0)
		hbox.move_child(chip_texture, 1)
	else:
		hbox.move_child(chip_texture, 0)
		hbox.move_child(chip_label, 1)
	print("HBox children after: ", hbox.get_children())
