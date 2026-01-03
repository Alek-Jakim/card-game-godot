extends Node2D
class_name Card

var value
var suit

@onready var sprite = $Sprite2D
@onready var card_in_deck_sound = $CardInDeckSound

var hover_offset := 6.0
var hover_speed := 1.6
var base_position := Vector2.ZERO
var is_in_position = false

var deck_color
var is_revealed = true

func _ready() -> void:
	
	sprite.region_enabled = true
	var region_x = Global.determine_card_region_x(value) if is_revealed else 350
	var region_y = Global.determine_card_region_y(suit) if is_revealed else (72 if deck_color == Global.DeckColor.Black else 108)
	sprite.region_rect = Rect2(region_x, region_y, Global.CARD_WIDTH, Global.CARD_HEIGHT)
	

func initialize_card(card_value, card_suit):
	value = card_value
	suit = card_suit
	
func set_deck_color(color: Global.DeckColor):
	deck_color = color
	
func set_is_revealed(revealed: bool):
	is_revealed = revealed

func move_to(target_position: Vector2, duration := 0.4, destroy = false):
	var tween := create_tween()
	tween.tween_property(self, "position", target_position, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
	
	if destroy:
		card_in_deck_sound.play()

		await get_tree().create_timer(0.4).timeout

		queue_free()
		
func pop(scale_amount := 1.15, duration := 0.12):
	var tween := create_tween()
	tween.set_parallel(false)

	# Scale up fast
	tween.tween_property(
		self,
		"scale",
		Vector2.ONE * scale_amount,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Return to normal
	tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	
# TODO: Find use case for shake
func shake(amount := 6.0, duration := 0.15):
	var original_pos := position
	var tween := create_tween()

	tween.tween_property(
		self,
		"position",
		original_pos + Vector2(randf_range(-amount, amount), 0),
		duration * 0.25
	)
	tween.tween_property(self, "position", original_pos, duration * 0.75)


#TODO: Implement hover
func start_hover():
	var tween := create_tween()
	tween.set_loops()

	tween.tween_property(
		self,
		"position",
		base_position + Vector2(0, -hover_offset),
		hover_speed
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		self,
		"position",
		base_position,
		hover_speed
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
