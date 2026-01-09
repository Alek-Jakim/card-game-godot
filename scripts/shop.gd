extends Control

@onready var card_container = $VBoxContainer/HBoxContainer
@onready var shop_card_scene = preload("res://scenes/shop_card.tscn")
@onready var buy_card_button = $VBoxContainer/BuyCardButton
@onready var reroll_button = $HBoxContainer/RerollButton

const AWARD_DECK_SIZE = 3
var award_deck

const REROLL_COST = 5

func render_award_cards():
	award_deck = Global.generate_deck(AWARD_DECK_SIZE)

	for card: String in award_deck:
		var new_card := shop_card_scene.instantiate()
		var card_chunk := card.split(".")
		
		new_card.custom_minimum_size = Vector2(40, 50)
		
		new_card.initialize_card(card_chunk[0], card_chunk[1])
		
		card_container.add_child(new_card)
	
	await get_tree().create_timer(0.5).timeout


func _ready() -> void:
	render_award_cards()


func _on_close_button_pressed() -> void:
	get_parent().show_ui_elements()
	hide()


func _on_reroll_button_pressed() -> void:
	var main_scene = get_parent()
	
	if not main_scene.has_enough_money(main_scene.get_player_chips(), REROLL_COST):
		return
	
	reroll_button.disabled = true
	
	main_scene.lose_money(REROLL_COST)
	
	for card in card_container.get_children():
		card.queue_free()
		
	award_deck = Global.generate_deck(AWARD_DECK_SIZE)
	await render_award_cards()
	reroll_button.disabled = false

	
	
