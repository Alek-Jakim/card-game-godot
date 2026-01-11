extends Node
class_name GameEconomy

signal chips_changed(current: int)
signal bet_changed(current: int)
signal payout(amount: int)

@export var starting_chips := Global.PLAYER_STARTING_CHIPS
@export var default_bet := 5


const DEFAULT_BET = 5
var chips_betted = 0
var chips: int
var bet: int = 0

func _ready():
	chips = starting_chips
	emit_signal("chips_changed", chips)
	emit_signal("bet_changed", bet)
	
func can_afford(amount: int) -> bool:
	return chips >= amount


func add_chips(amount: int):
	chips += amount
	emit_signal("chips_changed", chips)
	emit_signal("payout", amount)


func remove_chips(amount: int):
	chips = max(chips - amount, 0)
	emit_signal("chips_changed", chips)
	
	
func place_bet(amount := default_bet) -> bool:
	if not can_afford(amount):
		return false

	remove_chips(amount)
	bet += amount
	emit_signal("bet_changed", bet)
	return true


func clear_bet():
	bet = 0
	emit_signal("bet_changed", bet)


func get_multiplier(is_war: bool, war_streak: int) -> int:
	if not is_war:
		return 2

	match war_streak:
		1: return 3
		2: return 5
		3, 4: return 7
		5, 6, 7: return 10
		_: return 2


func resolve_bet(winner: bool, is_war: bool, war_streak: int):
	if not winner:
		clear_bet()
		return

	var multiplier = get_multiplier(is_war, war_streak)
	var winnings = bet * multiplier
	add_chips(winnings)
	clear_bet()
	
func resolve_draw_streak(streak: int):
	var reward := 0

	match streak:
		3: reward = 5
		4: reward = 10
		5: reward = 15
		6, 7, 8, 9, 10: reward = 25
		11, 12, 13, 14, 15, 16: reward = 50

	if reward > 0:
		add_chips(reward)
