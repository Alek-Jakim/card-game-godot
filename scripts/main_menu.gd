extends Control

@onready var start_button: TextureButton = $Panel/VBoxContainer/StartBtnContainer/StartButton
@onready var rules_button: TextureButton = $Panel/VBoxContainer/RulesBtnContainer/RulesButton
@onready var quit_button: TextureButton = $Panel/VBoxContainer/QuitBtnContainer/QuitButton

@onready var transition = $Transition

func _ready() -> void:
	start_button.connect("pressed", _on_start_button_pressed)
	rules_button.connect("pressed", _on_rules_button_pressed)
	quit_button.connect("pressed", _on_quit_button_pressed)


func _on_start_button_pressed():
	transition.fade_to_scene("res://scenes/main.tscn")

func _on_rules_button_pressed():
	# TODO: Add Rules Scene
	pass
	
func _on_quit_button_pressed():
	print('quit')
	get_tree().quit()
