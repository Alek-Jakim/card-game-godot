extends TextureButton



var show_pos = Global.UI_POSITIONS.draw_button.show_pos
var hide_pos = Global.UI_POSITIONS.draw_button.hide_pos



const DEFAULT_SCALE = Vector2(0.175, 0.175)
const HOVER_SCALE = Vector2(0.185, 0.185)

const DEFAULT_BTN_TEXT = "Draw"

var hover = false

@export var button_text: String
@onready var label = $Label

var base_rotation := 0.0
var time := 0.0

func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			scale = Vector2(0.185, 0.185)
		else:
			scale = DEFAULT_SCALE


func _ready() -> void:
	scale = DEFAULT_SCALE
		
	if button_text:
		label.text = button_text
	else:
		label.text = DEFAULT_BTN_TEXT
		
	if name == "DrawButton":
		show_pos = Global.UI_POSITIONS.draw_button.show_pos
		hide_pos = Global.UI_POSITIONS.draw_button.hide_pos
	else:
		show_pos = Global.UI_POSITIONS.bet_button.show_pos
		hide_pos = Global.UI_POSITIONS.bet_button.hide_pos

	
		
func _process(delta: float) -> void:
		
	if hover:
		scale = HOVER_SCALE
	else:
		scale = DEFAULT_SCALE
			
	wobble_effect(delta)

func wobble_effect(delta: float):
	time += delta

	var rot = sin(time * 3.0) * 0.03
	var scale_pulse = 1.0 + sin(time * 0.1) * 0.01

	rotation = rot
	scale = scale * scale_pulse
