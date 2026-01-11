extends Node

@export var game_colors: Array[Color]
@export var shop_colors: Array[Color]
@export var target: ColorRect

var index := 0
var use_shop_colors := false

func start():
	_cycle()

func set_shop_mode(enabled: bool):
	use_shop_colors = enabled

func _cycle():
	var colors = shop_colors if use_shop_colors else game_colors
	var next = (index + 1) % colors.size()

	var tween = create_tween()
	tween.tween_property(target, "color", colors[next], 1.0)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	tween.finished.connect(func():
		index = next
		_cycle()
	)
