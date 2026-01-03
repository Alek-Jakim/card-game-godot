extends Node2D

@onready var card_scene = preload("res://scenes/card.tscn")
@onready var deck_scene = preload("res://scenes/deck.tscn")

@onready var no_cards_label = $NoCardsLabel
@onready var draw_card_sound = $DrawCardSound
@onready var background_music = $BackgroundMusic
@onready var draw_button = $DrawButton
@onready var game_over_modal = $GameOverModal

enum GameState {Playing, GameOver}
var game_state = GameState.Playing
var is_drawing = false
const INITIAL_DECK_SIZE = 1

signal cards_drawn

var player_deck
var current_player_card

var opponent_deck
var current_opponent_card

var war_pile: Array = []
var is_war := false

func check_game_over() -> bool:
	if player_deck.deck.is_empty() and opponent_deck.deck.is_empty():
		end_game("It's a draw!")
		return true
	if player_deck.deck.is_empty():
		end_game("Opponent Wins!")
		return true

	if opponent_deck.deck.is_empty():
		end_game("Player Wins!")
		return true

	return false

func end_game(result_text: String):
	game_state = GameState.GameOver
	
	await get_tree().create_timer(0.5).timeout

	game_over_modal.show_game_result(result_text)
	draw_button.disabled = true

func start_war():
	for i in 3:
		if check_game_over():
			return

		var player_card = initialize_card(Global.Players.Player, player_deck, Global.DeckColor.Pink, true)
		var enemy_card = initialize_card(Global.Players.Opponent, opponent_deck, Global.DeckColor.Black, true)
		
		# The first 2 cards should be flipped
		if i != 2:
			player_card.set_is_revealed(false)
			enemy_card.set_is_revealed(false)
			
		add_child(player_card)
		add_child(enemy_card)
		draw_card_sound.play()
		war_pile.append_array([player_card, enemy_card])
		await get_tree().create_timer(0.5).timeout

	var last_player_card = war_pile[len(war_pile) - 2]
	var last_opponent_card = war_pile[len(war_pile) - 1]
	
	current_player_card = last_player_card
	current_opponent_card = last_opponent_card

	await determine_draw_winner()

	

func resolve_draw(winner_deck, winner):
	await get_tree().create_timer(1).timeout
	
	winner.pop(1.5, 0.3)
	
	await get_tree().create_timer(1).timeout

	for card in war_pile:
		card.move_to(winner_deck.position, 0.4, true)

	for war_card in war_pile:
		var card = combine_val_and_suit(war_card.value, war_card.suit)
		winner_deck.deck.append(card)


	winner_deck.update_label()

	war_pile.clear()
	is_war = false
	draw_button.disabled = false

	check_game_over()
	

func determine_draw_winner():
	var player_value = Global.CARD_VALUES[current_player_card.value]
	var opponent_value = Global.CARD_VALUES[current_opponent_card.value]

	# Always add shown cards to the pile
	if not is_war:
		war_pile.append(current_player_card)
		war_pile.append(current_opponent_card)

	if player_value > opponent_value:
		await resolve_draw(player_deck, current_player_card)
	elif opponent_value > player_value:
		await resolve_draw(opponent_deck, current_opponent_card)
	else:
		print("WAR!")
		await get_tree().create_timer(1).timeout
		is_war = true
		await start_war()
		
	is_drawing = false
		


func render_deck(pos: Vector2, color: Global.DeckColor):
	
	var deck = generate_deck(INITIAL_DECK_SIZE)
	var card_deck = deck_scene.instantiate()
	card_deck.position = pos
	card_deck.deck = deck
	card_deck.set_deck_color(color)
	
	add_child(card_deck)
	
	return card_deck
	
	
func combine_val_and_suit(val: String, suit: String):
	return val + "." + suit
	
func generate_deck(deck_size = 52):
	var deck = []
	
	for val in Global.VALUES:
		for suit in Global.SUITS:
			var card = combine_val_and_suit(val, suit)
			deck.append(card)
			
	deck.shuffle()
	
	if deck_size < 52:
		deck = deck.slice(0, deck_size)
	
	## This is to test war scenario - TODO: Remove later
	#var test_war_card = Global.VALUES[len(Global.VALUES) - 1] + "." + Global.SUITS[1]
	#deck.push_front(test_war_card)
	
	return deck
	

func set_game_state(state: GameState):
	game_state = state

	
func _process(_delta: float) -> void:
	
	if game_state != GameState.Playing:
		no_cards_label.hide()
		return

	if not current_opponent_card or not current_player_card and game_state == GameState.Playing:
		no_cards_label.show()
	else:
		no_cards_label.hide()
	
			
func initialize_card(who: Global.Players, card_deck, deck_color: Global.DeckColor, is_war_scenario = false):
	
	if card_deck.deck.is_empty():
		check_game_over()
		return null
		
	var card = card_scene.instantiate()
	
	card.set_deck_color(deck_color)
	
	var drawn_card = card_deck.deck.pop_front()
	card_deck.update_label()
	var card_chunk = drawn_card.split(".")
		
	card.initialize_card(card_chunk[0], card_chunk[1])
	
	card.position = card_deck.position
	
	card.z_index = 10
	card_deck.z_index = 5
	
	if not is_war_scenario:
		card.move_to(Global.card_positions[who])
	else:
		if who == Global.Players.Player:
			card.move_to(Global.card_positions[who] + Vector2(len(war_pile) * 3, 0))
		else:
			card.move_to(Global.card_positions[who] - Vector2(len(war_pile) * 3, 0))

	return card
	
func draw_cards():
	if game_state == GameState.GameOver:
		return

	if check_game_over():
		return

	is_drawing = true
		
	if current_player_card:
		current_player_card.queue_free()
	current_player_card = initialize_card(Global.Players.Player, player_deck, Global.DeckColor.Pink)
	if current_player_card == null:
		return
	
	if current_opponent_card:
		current_opponent_card.queue_free()
	current_opponent_card = initialize_card(Global.Players.Opponent, opponent_deck, Global.DeckColor.Black)
	if current_opponent_card == null:
		return
			
	add_child(current_player_card)
	add_child(current_opponent_card)
	
	draw_card_sound.play()
	draw_button.disabled = true
		
	cards_drawn.emit()
		
	
func _ready() -> void:	
	background_music.play()
	
	player_deck = render_deck(Vector2(295, 145), Global.DeckColor.Pink)
	opponent_deck = render_deck(Vector2(25, 35), Global.DeckColor.Black)


func _on_cards_drawn() -> void:
	await determine_draw_winner()


	
func _on_check_game_over() -> void:
	if player_deck.deck.size() == 0:
		game_over_modal.show_game_result("Opponent Wins!")
		game_state = GameState.GameOver
	elif opponent_deck.deck.size() == 0:
		game_over_modal.show_game_result("Player Wins!")
		game_state = GameState.GameOver

	game_over_modal.position = Vector2(160, 90)


func _on_game_over_modal_restart_requested() -> void:
	get_tree().reload_current_scene()
