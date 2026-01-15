class_name Transition
extends CanvasLayer

@onready var animation_player = $AnimationPlayer
@onready var color_rect = $ColorRect

var next_scene: String = ""

signal transition_completed

func fade_to_scene(scene_path: String) -> void:
	next_scene = scene_path
	animation_player.play("fade_out")
	await animation_player.animation_finished

func _on_fade_out_finished(_anim_name: String) -> void:
	get_tree().change_scene_to_file(next_scene)
	animation_player.play("fade_in")

func _on_fade_in_finished(_anim_name: String) -> void:
	transition_completed.emit()


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'fade_in':
		return
	get_tree().change_scene_to_file(next_scene)
