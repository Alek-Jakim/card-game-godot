extends Control

@onready var card: TextureButton = $MarginContainer/Container/CardTexture
@onready var card_cost_label = $MarginContainer/Container/HBoxContainer/CostLabel

var is_hovered = false

var value
var suit

var cost
var cost_multiplier = round(randf_range(1.8, 2.5))

var main


var base_rotation := 0.0
var time := 0.0

func _ready() -> void:
	add_to_group("shop_card")
	
	assign_card_texture()
	
	card_cost_label.text = str(cost)
	
	main = get_parent()
	
	
func _process(delta: float) -> void:
	wobble_effect(delta)
		
func assign_card_texture(outline: bool = false):
	var atlas =  AtlasTexture.new()
	
	atlas.atlas = load("res://assets/images/cards.png") if not outline else load("res://assets/images/cards_outline.png")
	
	var region_x = Global.determine_card_region_x(value)
	var region_y = Global.determine_card_region_y(suit)
	
	atlas.region = Rect2(region_x, region_y, Global.CARD_WIDTH, Global.CARD_HEIGHT)

	card.texture_normal = atlas

func initialize_card(card_value, card_suit):
	value = card_value
	suit = card_suit
	
	cost = int(Global.CARD_VALUES[value] * cost_multiplier)


func _on_card_texture_mouse_entered() -> void:
	is_hovered = true
	assign_card_texture(true)
	card.scale = Vector2(1.05, 1.05)


func _on_card_texture_mouse_exited() -> void:
	is_hovered = false
	assign_card_texture()
	card.scale = Vector2(1.0, 1.0)


func _on_card_texture_pressed() -> void:
	var main_scene = get_tree().root.get_node("Main")
	
	if not main_scene.has_enough_money(main_scene.get_player_chips(), cost):
		return
		
	main_scene.add_card_to_deck(value, suit, cost)
	
	queue_free()


func wobble_effect(delta: float):
	time += delta

	var rot = sin(time * 3.0) * 0.03
	var scale_pulse = 1.0 + sin(time * 1.5) * 0.01

	rotation = rot
	scale = Vector2.ONE * scale_pulse
