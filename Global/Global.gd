extends Node



enum GameState {Playing, GameOver}
var game_state = GameState.Playing

#const PINK_COLOR = Color.from_rgba8(255, 99, 149)
const POP_PINK: Color = Color(1.0, 0.388, 0.584, 1.0)

func set_game_state(state: GameState):
	game_state = state
	
func is_game_over() -> bool:
	return game_state == GameState.GameOver

const CARD_WIDTH = 25
const CARD_HEIGHT = 36

const VALUES = ['2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K', 'A']
const SUITS = ['S', 'H', 'C', 'D']
const INITIAL_DECK_SIZE = 10
const PLAYER_STARTING_CHIPS = 20
const CARD_VALUES = {
	"2": 2,
	"3": 3,
	"4": 4,
	"5": 5,
	"6": 6,
	"7": 7,
	"8": 8,
	"9": 9,
	"10": 10,
	"J": 11,
	"Q": 12,
	"K": 13,
	"A": 14
}


func combine_val_and_suit(val: String, suit: String):
	return val + "." + suit

func generate_deck(deck_size = 52):
	var deck = []
	
	for val in VALUES:
		for suit in SUITS:
			var card = combine_val_and_suit(val, suit)
			deck.append(card)
			
	deck.shuffle()
	
	if deck_size < 52:
		deck = deck.slice(0, deck_size)
	
	## This is to test war scenario - TODO: Remove later
	#var test_war_card = VALUES[len(VALUES) - 1] + "." + SUITS[1]
#
	#deck.push_front(test_war_card)
	
	return deck

enum Players {Player, Opponent}
enum DeckColor {Black, Pink}

var card_positions = {
	Players.Player: Vector2(160, 120),
	Players.Opponent: Vector2(160, 50)
}

var deck_positions = {
	DeckColor.Pink: Vector2(295, 145),
	DeckColor.Black: Vector2(25, 35)
}




# For Atlas Textures
func determine_card_region_x(card_value: String):
	var region_x: int
	if not card_value:
		return
	match card_value:
		"A":   region_x = 0
		"2":   region_x = 25
		"3":   region_x = 50
		"4":   region_x = 75
		"5":   region_x = 100
		"6":   region_x = 125
		"7":   region_x = 150
		"8":   region_x = 175
		"9":   region_x = 200
		"10":  region_x = 225
		"J":   region_x = 250
		"Q":   region_x = 275
		"K":   region_x = 300
	
	return region_x

# For Atlas Textures
func determine_card_region_y(card_suit: String):
	var region_y: int
	if not card_suit:
		return
	match card_suit:
		"C":
			region_y = 0
		"D":
			region_y = 36
		"S":
			region_y = 72
		"H":
			region_y = 108
	
	return region_y
