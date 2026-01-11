extends Node



@export var element_scale: Vector2 = Vector2.ONE
@export var wobble_strength: float = 2.5
@export var rotation_strength: float = 3.0

var base_rotation := 0.0
var time := 0.0

var target



func _ready() -> void:
	target = get_parent()
	
	
func _process(delta: float) -> void:
	start(delta)

func start(delta: float):
	time += delta

	var rot = sin(time * rotation_strength) * 0.03
	var scale_pulse = 1.0 + sin(time * wobble_strength) * 0.015

	target.rotation = rot
	target.scale = element_scale * scale_pulse
