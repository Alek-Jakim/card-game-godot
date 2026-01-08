extends Control

@onready var buy_button = $VBoxContainer/BuyCardButton
@onready var card_texture = $VBoxContainer/TextureRect

var value = "2"
var suit = "H"

var cost
var cost_multiplier = round(randf_range(1.8, 2.5))

var main

signal add_card_to_deck(data)


func _ready() -> void:
	add_to_group("shop_card")
	var atlas =  AtlasTexture.new()
	
	atlas.atlas = load("res://assets/images/cards.png")
	
	var region_x = Global.determine_card_region_x(value)
	var region_y = Global.determine_card_region_y(suit)
	
	atlas.region = Rect2(region_x, region_y, Global.CARD_WIDTH, Global.CARD_HEIGHT)

	card_texture.texture = atlas
	
	main = get_parent()
		
		
func _process(_delta: float) -> void:
	if int(buy_button.text) == 99:
		buy_button.text = str(cost)


func initialize_card(card_value, card_suit):
	value = card_value
	suit = card_suit
	
	cost = int(Global.CARD_VALUES[value] * cost_multiplier)


func _on_buy_card_button_pressed() -> void:
	var main_scene = get_tree().root.get_node("Main")
	
	if not main_scene.has_enough_money(main_scene.get_player_chips(), cost):
		return
		
	main_scene.add_card_to_deck(value, suit, cost)
