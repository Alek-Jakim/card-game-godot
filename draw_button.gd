extends Button

var parent
var counter = 0

func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			scale = Vector2(0.9, 0.9)
		else:
			scale = Vector2(1, 1)


func _ready() -> void:
	parent = get_parent()

func _on_pressed() -> void:
	parent.draw_cards()
	counter += 1
	print(counter)
