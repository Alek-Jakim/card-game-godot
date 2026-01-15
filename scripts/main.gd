extends Node2D

# Preloaded Scenes
@onready var card_scene: PackedScene = preload("res://scenes/card.tscn")
@onready var deck_scene: PackedScene = preload("res://scenes/deck.tscn")


# Sounds
@onready var draw_card_sound: AudioStreamPlayer = $Sounds/DrawCardSound
@onready var background_music: AudioStreamPlayer = $Sounds/BackgroundMusic
@onready var money_sound: AudioStreamPlayer = $Sounds/MoneySound
@onready var card_in_deck_sound: AudioStreamPlayer = $Sounds/CardInDeckSound
@onready var whoosh_sound: AudioStreamPlayer = $Sounds/WhooshSound
@onready var pop_sound: AudioStreamPlayer = $Sounds/PopSound

# Elements
@onready var draw_button: TextureButton = $DrawButton
@onready var bet_button: TextureButton = $BetButton
@onready var game_over_modal: Control = $GameOverModal
@onready var chip_bottom_left: Chip = $ChipBottomLeft
@onready var chip_middle: Chip = $ChipMiddle
@onready var shop_icon: Sprite2D = $ShopIcon
@onready var shop: Shop = $Shop

# Effects
@onready var background_color_cycler = $Effects/BackgroundColorCycler
@onready var transition = $Transition

@onready var economy: GameEconomy = $GameEconomy

signal cards_drawn

var is_shop_open: bool = false: set = set_is_shop_open
var index := 0

var player_deck
var current_player_card: Card


enum DrawWinner {Player, Opponent, None}
var draw_winner = DrawWinner.None
var draw_streak = 0
var is_drawing = false


var opponent_deck
var current_opponent_card: Card

var war_pile: Array = []
var is_war := false
var war_streak = 0


func _ready() -> void:
	
	transition.color_rect.modulate.a = 1.0  # Start black/opaque
	transition.animation_player.play("fade_in")
	
	# Signal Connections
	economy.chips_changed.connect(_on_chips_changed)
	economy.bet_changed.connect(_on_bet_changed)
	economy.payout.connect(_on_payout)
	
	background_color_cycler.start()
	
	# Positions
	shop.position = (get_viewport_rect().size / 2) - shop.size / 2
	game_over_modal.position = (get_viewport_rect().size / 2) - game_over_modal.size / 2
	chip_middle.position = (get_viewport_rect().size / 2) - chip_middle.size / 2

	background_music.play()
	
	var pink_deck = Global.DeckColor.Pink
	var black_deck = Global.DeckColor.Black
	
	player_deck = render_deck(Global.deck_positions[pink_deck], pink_deck)
	opponent_deck = render_deck(Global.deck_positions[black_deck], black_deck)
	

func _on_chips_changed(value: int):
	chip_bottom_left.set_value(value)
	bet_button.disabled = not economy.can_afford(economy.default_bet)
	money_sound.play()


func _on_bet_changed(value: int):
	if value == 0 or is_shop_open:
		chip_middle.hide()
	else:
		chip_middle.show()
	chip_middle.set_value(value)


func _on_payout(_amount: int):
	money_sound.play()
			
func set_is_shop_open(value):
	is_shop_open = value
	if is_shop_open:
		chip_middle.hide()
	else:
		chip_middle.show()
	
func set_is_drawing(value):
	is_drawing = value
	if is_drawing:
		shop_icon.hide()
	else:
		shop_icon.show()
		


func can_draw() -> bool:
	return Global.game_state == Global.GameState.Playing and not is_drawing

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
	Global.set_game_state(Global.GameState.GameOver)
	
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
			
		place_cards([player_card, enemy_card])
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
	
	winner.pop_effect.start(1.5, 0.3)
	await get_tree().create_timer(1).timeout

	for card in war_pile:
		card.move_to(winner_deck.position, 0.4, true)

	for war_card in war_pile:
		var card = Global.combine_val_and_suit(war_card.value, war_card.suit)
		winner_deck.deck.append(card)

	card_in_deck_sound.play()

	winner_deck.update_label()

	war_pile.clear()
	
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
		draw_winner = DrawWinner.Player
		draw_streak += 1
		economy.add_chips(1)
		
		economy.resolve_draw_streak(draw_streak)

	elif opponent_value > player_value:
		await resolve_draw(opponent_deck, current_opponent_card)
		draw_winner = DrawWinner.Opponent
		draw_streak = 0
	else:
		await get_tree().create_timer(1).timeout
		is_war = true
		war_streak += 1
		await start_war()
		
	economy.resolve_bet(
		draw_winner == DrawWinner.Player,
		is_war,
		war_streak
	)
	
	is_drawing = false
	is_war = false
	war_streak = 0
		


func render_deck(pos: Vector2, color: Global.DeckColor):
	
	var deck = Global.generate_deck(Global.INITIAL_DECK_SIZE)
	var card_deck = deck_scene.instantiate()
	card_deck.position = pos
	card_deck.deck = deck
	card_deck.set_deck_color(color)
	
	add_child(card_deck)
	
	return card_deck
	

func add_card_to_deck(value, suit, cost):
	var card = Global.combine_val_and_suit(value, suit)
	player_deck.deck.push_front(card)
	economy.remove_chips(cost)
	player_deck.update_label()
	
			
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
	if not can_draw():
		return
	if Global.is_game_over():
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
			
	place_cards([current_player_card, current_opponent_card])
	
	draw_card_sound.play()
	draw_button.disabled = true
		
	cards_drawn.emit()
		

# Simple places (renders) the player/opponent cards
func place_cards(cards: Array[Card]):
	for card in cards:
		add_child(card)

func hide_ui_elements():
	for ui_element in get_tree().get_nodes_in_group("UI"):
		Global.move_ui_element(ui_element, ui_element.hide_pos)
		await get_tree().create_timer(0.2).timeout
		whoosh_sound.play()

	await get_tree().create_timer(0.5).timeout
	shop.show()
	is_shop_open = true
	background_color_cycler.set_shop_mode(is_shop_open)

func show_ui_elements():
	for ui_element in get_tree().get_nodes_in_group("UI"):
		Global.move_ui_element(ui_element, ui_element.show_pos)
		await get_tree().create_timer(0.15).timeout
		pop_sound.play()

	await get_tree().create_timer(0.5).timeout
	shop.hide()
	is_shop_open = false
	background_color_cycler.set_shop_mode(is_shop_open)


# Signal Events
func _on_cards_drawn() -> void:
	await determine_draw_winner()

func _on_game_over_modal_restart_requested() -> void:
	get_tree().reload_current_scene()


func _on_bet_button_pressed() -> void:
	if is_drawing:
		return

	economy.place_bet()

func _on_draw_button_pressed() -> void:
	draw_cards()


# Button hover effects
func _on_draw_button_mouse_entered() -> void:
	draw_button.hover = true
	draw_button.mat.set_shader_parameter("glow_strength", 0.1)


func _on_draw_button_mouse_exited() -> void:
	draw_button.hover = false
	draw_button.mat.set_shader_parameter("glow_strength", 0.0)

func _on_bet_button_mouse_entered() -> void:
	bet_button.hover = true
	bet_button.mat.set_shader_parameter("glow_strength", 0.1)


func _on_bet_button_mouse_exited() -> void:
	bet_button.hover = false
	bet_button.mat.set_shader_parameter("glow_strength", 0.0)
