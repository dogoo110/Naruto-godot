extends Node

@export var tx : TextureRect
@export var tx_txt : TextureRect

@export var role_node : Node
@export var soundAll : AudioStreamPlayer

@export var start_btn : TextureButton

# 目标场景路径（根据你的实际路径修改）
@export_file("*.tscn") var training_scene_path: String 
@export_file("*.tscn") var menu_scene_path: String 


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
	get_tree().change_scene_to_file(menu_scene_path)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var roles = role_node.get_children()
	GameManager.chooseName = ""
	for role in roles:
		if role is TextureButton:
			if not GameManager.chooseName:
				GameManager.chooseName = roles[0].name
			var role_btn = role as TextureButton
			role_btn.pressed.connect(role_event.bind(role.name))
	start_btn.pressed.connect(start_event)
		
func role_event(hero_name):
	EventSound.event_sound_play(EventSound.event_sound_emus.cancel)
	var sprite_tx = load("res://Assert/Select/"+hero_name+"_half.png")
	var sprite_tx_txt = load("res://Assert/Select/"+hero_name+"_font.png")
	tx.texture = sprite_tx
	tx_txt.texture = sprite_tx_txt
	
	GameManager.chooseName = hero_name

func start_event():
	start_btn.disabled = true
	EventSound.event_sound_play(EventSound.event_sound_emus.confirm2)
	get_tree().create_timer(0.5).timeout.connect(_switch_to_training)	

func _switch_to_training():
	# 切换到菜单场景
	get_tree().change_scene_to_file(training_scene_path)
