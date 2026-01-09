extends Sprite2D

@onready var area: Area2D = $Area2D

@onready var shop_texture = preload("res://assets/images/shop_icon.png")
@onready var shop_outline_texture = preload("res://assets/images/shop_icon_outline.png")

var show_pos = Global.UI_POSITIONS.shop_icon.show_pos
var hide_pos = Global.UI_POSITIONS.shop_icon.hide_pos

const DEFAULT_SCALE = Vector2(0.5, 0.5)
var is_hovered = false

var base_rotation := 0.0
var time := 0.0

func _ready() -> void:
	
	scale = DEFAULT_SCALE
	
	texture = shop_texture
	area.input_pickable = true
	area.mouse_entered.connect(_on_area_2d_mouse_entered)
	area.mouse_exited.connect(_on_area_2d_mouse_exited)
	

func _process(delta: float) -> void:
	wobble_effect(delta)	
	
func wobble_effect(delta: float):
	time += delta

	var rot = sin(time * 3.0) * 0.03
	var scale_pulse = 1.0 + sin(time * 2.5) * 0.015

	rotation = rot
	scale = Vector2(0.4, 0.4) * scale_pulse

func _on_area_2d_mouse_entered() -> void:
	texture = shop_outline_texture
	is_hovered = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _on_area_2d_mouse_exited() -> void:
	texture = shop_texture
	modulate = Color.WHITE
	is_hovered = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and is_hovered:
			scale = Vector2(0.45, 0.45)
			await get_parent().hide_ui_elements()
		else:
			scale = DEFAULT_SCALE
