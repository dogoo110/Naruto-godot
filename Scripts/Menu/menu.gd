extends Node

@export_file("*.tscn")  var select_scene_path:String 
@export var training_btn : TextureButton
@export var exit_btn : TextureButton
@export var avator : TextureRect

@onready var avator_textures: Array[Texture2D] = [
	preload("res://Assert/Menu/avator1.png"),
	preload("res://Assert/Menu/avator2.png")
]

var avator_index = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	training_btn.pressed.connect(trainning_event)
	exit_btn.pressed.connect(exit_event)


func _on_avator_timeout() -> void:
	EventSound.event_sound_play(EventSound.event_sound_emus.chang_btn)
	avator_index = wrapi(avator_index + 1, 0, avator_textures.size())
	avator.texture = avator_textures[avator_index]

	
	
func exit_event():
	exit_btn.disabled = true
	EventSound.event_sound_play(EventSound.event_sound_emus.exit)
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()
	
	
func trainning_event():
	training_btn.disabled = true
	var length = EventSound.event_sound_play(EventSound.event_sound_emus.arcade)
	if length > 0.3:
		length = length - 0.2
	# 创建 0.5 秒的延迟计时器
	var timer = get_tree().create_timer(length)
	timer.timeout.connect(_switch_to_select)
	
func _switch_to_select():
	# 切换到菜单场景
	get_tree().change_scene_to_file(select_scene_path)
	
