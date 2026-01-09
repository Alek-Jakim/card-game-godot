extends Node2D

@onready var sprite_layer_1 = $Layer1
@onready var sprite_layer_2 = $Layer2
@onready var sprite_layer_3 = $Layer3

@onready var deck_label = $Label

var show_pos
var hide_pos

var sprites


var deck_color = Global.DeckColor.Black
var deck

var base_rotation := 0.0
var time := 0.0


func _ready() -> void:
	sprites = [sprite_layer_1, sprite_layer_2, sprite_layer_3]
	
	for sprite in sprites:
		sprite.region_enabled = true
		var region_x = 350
		var region_y = 72 if deck_color == Global.DeckColor.Black else 108
		
		sprite.region_rect = Rect2(region_x, region_y, Global.CARD_WIDTH, Global.CARD_HEIGHT)
		
	deck_label.text = str(len(deck))
	
	show_pos = Global.UI_POSITIONS.black_deck.show_pos if deck_color == Global.DeckColor.Black else  Global.UI_POSITIONS.pink_deck.show_pos
	hide_pos = Global.UI_POSITIONS.black_deck.hide_pos if deck_color == Global.DeckColor.Black else Global.UI_POSITIONS.pink_deck.hide_pos
			
func _process(delta: float) -> void:
	wobble_effect(delta)
	
	
func wobble_effect(delta: float):
	time += delta

	var rot = sin(time * 3.0) * 0.03
	var scale_pulse = 1.0 + sin(time * 2.5) * 0.015

	rotation = rot
	scale = Vector2.ONE * scale_pulse
	

func set_deck_color(color: Global.DeckColor):
	deck_color = color

func update_label():
	deck_label.text = str(len(deck))
	
