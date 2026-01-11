extends Node



var target

func _ready() -> void:
	target = get_parent()

func start(scale_amount := 1.15, duration := 0.12):
	var tween := create_tween()
	tween.set_parallel(false)

	# Scale up fast
	tween.tween_property(
		target,
		"scale",
		Vector2.ONE * scale_amount,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Return to normal
	tween.tween_property(
		target,
		"scale",
		Vector2.ONE,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
