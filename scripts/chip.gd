extends Control

@onready var hbox: HBoxContainer = $HBoxContainer
@onready var chip_label: Label = hbox.get_node("Label")
@onready var chip_texture: TextureRect = hbox.get_node("TextureRect")

@export var label_first: bool = false


var base_rotation := 0.0
var time := 0.0

var show_pos = Global.UI_POSITIONS.chip_bottom.show_pos
var hide_pos = Global.UI_POSITIONS.chip_bottom.hide_pos

func _ready() -> void:
	update_child_order()
	update_label()

func update_label():
	if label_first:
		chip_label.text = str(get_parent().get_chips_betted())
	else:
		chip_label.text = str(get_parent().get_player_chips())

func update_child_order() -> void:
	if label_first:
		hbox.move_child(chip_label, 0)
		hbox.move_child(chip_texture, 1)
	else:
		hbox.move_child(chip_texture, 0)
		hbox.move_child(chip_label, 1)


func _process(delta: float) -> void:
	wobble_effect(delta)	
	

func wobble_effect(delta: float):
	time += delta

	var rot = sin(time * 3.0) * 0.03
	var scale_pulse = 1.0 + sin(time * 2.5) * 0.015

	rotation = rot
	scale = Vector2.ONE * scale_pulse
