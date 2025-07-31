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

var person_init : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	person_init = preload("res://Prafabs/player0.tscn")
	var person_name = GameManager.chooseName
	if not person_name:
		person_name = "Naruto"
	init_person(person_name,Vector2(-400,100),true,false,1)
	init_person(person_name,Vector2(400,100),false,true,-1)

func init_person(person_name : String,v2 : Vector2,isPlayer:bool = false,
isBack : bool = false,team : int = 0):
	var person_node = person_init.instantiate() as NXPlayer
	person_node.position = v2
	get_tree().current_scene.add_child(person_node)
	
	var init_person = NXPlayer.InitPerson.new()
	init_person.player_name = person_name
	init_person.isPlayer = isPlayer
	init_person.isBack = isBack
	init_person.team = team
	init_person.tag = 0
	person_node.init_person(init_person)
	
