extends Node

@export_file("*.tscn") var select_scene_path: String 


# esc返回事件
var esc_used := false 
func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if esc_used:
			return
		esc_used = true
		_on_esc_pressed()

func _on_esc_pressed():
	EventSound.event_sound_play(EventSound.event_sound_emus.cancel)
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file(select_scene_path )


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
