extends Node2D

@onready var card_scene = preload("res://scenes/card.tscn")
@onready var deck_scene = preload("res://scenes/deck.tscn")

@onready var no_cards_label = $NoCardsLabel
@onready var draw_card_sound = $DrawCardSound
@onready var background_music = $BackgroundMusic
@onready var draw_button = $DrawButton



signal cards_drawn


var player_deck
var current_player_card

var opponent_deck
var current_opponent_card


var war_pile: Array = []
var is_war := false

func resolve_draw(winner_deck, winner):
	await get_tree().create_timer(1).timeout
	
	winner.pop(1.5, 0.3)
	
	await get_tree().create_timer(1).timeout

	for card in war_pile:
		card.move_to(winner_deck.position, 0.4, true)

	winner_deck.deck.append_array(war_pile)
	winner_deck.update_label()

	war_pile.clear()
	is_war = false

	draw_button.disabled = false

func determine_draw_winner():
	var player_value = Global.CARD_VALUES[current_player_card.value]
	var opponent_value = Global.CARD_VALUES[current_opponent_card.value]

	# Always add shown cards to the pile
	war_pile.append(current_player_card)
	war_pile.append(current_opponent_card)

	if player_value > opponent_value:
		await resolve_draw(player_deck, current_player_card)
	elif opponent_value > player_value:
		await resolve_draw(opponent_deck, current_opponent_card)
	else:
		print("WAR!")
		#await start_war()
		
		
	#cards_to_add.append(winner)
	#cards_to_add.append(loser)
	#
	#for card in cards_to_add:
		#card.z_index = 5
		#winner_deck.z_index = 10
#
	#await get_tree().create_timer(1).timeout
	#
	#winner.pop(1.5, 0.3)
	#
	#await get_tree().create_timer(1).timeout
#
	#winner.move_to(winner_deck.position, 0.4, true)
	#loser.move_to(winner_deck.position, 0.4, true)
#
	#winner_deck.deck.append_array(cards_to_add)
	#winner_deck.update_label()
			#
	#draw_button.disabled = false

func render_deck(pos: Vector2, color: Global.DeckColor):
	
	var deck = generate_deck()
	var card_deck = deck_scene.instantiate()
	card_deck.position = pos
	card_deck.deck = deck
	card_deck.set_deck_color(color)
	
	add_child(card_deck)
	
	return card_deck
	
func generate_deck():
	var deck = []
	
	for val in Global.VALUES:
		for suit in Global.SUITS:
			var card = val + "." + suit
			deck.append(card)
			
	deck.shuffle()
	
	# This is to test war scenario - TODO: Remove later
	var test_war_card = Global.VALUES[len(Global.VALUES) - 1] + "." + Global.SUITS[1]
	deck.push_front(test_war_card)
	
	return deck
	
	
func _process(_delta: float) -> void:
	if not current_opponent_card or not current_player_card:
		no_cards_label.show()
	else:
		no_cards_label.hide()

		
		
func initialize_card(who: Global.Players, card_deck):
	var card = card_scene.instantiate()
	
	var drawn_card = card_deck.deck.pop_front()
	card_deck.update_label()
	var card_chunk = drawn_card.split(".")
		
	card.initialize_card(card_chunk[0], card_chunk[1])
	
	card.position = card_deck.position
	
	card.z_index = 10
	card_deck.z_index = 5
	card.move_to(Global.card_positions[who])
	
	return card
	
func draw_cards():
	if current_player_card:
		current_player_card.queue_free()
	current_player_card = initialize_card(Global.Players.Player, player_deck)
	
	if current_opponent_card:
		current_opponent_card.queue_free()
	current_opponent_card = initialize_card(Global.Players.Opponent, opponent_deck)
	
	add_child(current_player_card)
	add_child(current_opponent_card)
	
	draw_card_sound.play()
	draw_button.disabled = true
		
	cards_drawn.emit()
	
	
	
func _ready() -> void:	
	background_music.play()
	
	player_deck = generate_deck()
	opponent_deck = generate_deck()
	
	player_deck = render_deck(Vector2(295, 145), Global.DeckColor.Pink)
	opponent_deck = render_deck(Vector2(25, 35), Global.DeckColor.Black)


func _on_cards_drawn() -> void:
	await determine_draw_winner()
