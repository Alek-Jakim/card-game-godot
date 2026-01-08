extends Sprite2D

@onready var area: Area2D = $Area2D

@onready var shop_texture = preload("res://assets/images/shop.png")
@onready var shop_outline_texture = preload("res://assets/images/shop_outline.png")

const DEFAULT_SCALE = Vector2(0.5, 0.5)
var is_hovered = false

func _ready() -> void:
	
	scale = DEFAULT_SCALE
	
	texture = shop_texture
	area.input_pickable = true
	area.mouse_entered.connect(_on_area_2d_mouse_entered)
	area.mouse_exited.connect(_on_area_2d_mouse_exited)
	
func _on_area_2d_mouse_entered() -> void:
	texture = shop_outline_texture
	modulate = Color(1.2, 1.2, 1.2)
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
			
			var shop = get_parent().shop
			if shop.hidden:
				shop.show()
		else:
			scale = DEFAULT_SCALE
