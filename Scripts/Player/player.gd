extends CharacterBody2D

@export var spriteBody : Sprite2D
@export var audioBody : AudioStreamPlayer
@onready var poly_stream = AudioStreamPolyphonic.new()


var anim_data: AnimationData
var enum_names 

var current_type : AnimationData.ActionType 
var current_action : AnimationData.Action
var anim_index : int
var anim_length : int
var anim_wait : int

var move_speed : float = 300


func _ready():
	audioBody.stream = poly_stream
	audioBody.play()
	
	anim_data = AnimationData.new()
	anim_data.load_from_xml("res://Assert/Element/Naruto/Naruto.xml")   # 你的 XML 文件名
	enum_names = AnimationData.ActionType.keys()
	
	change_action(AnimationData.ActionType.Idle)
	
func _physics_process(delta: float) -> void:
	velocity = Input.get_vector("left","right","up","down") * move_speed
	#根据速度切换动画
	if velocity == Vector2.ZERO:
		change_action(AnimationData.ActionType.Idle)
	else:
		if velocity.x > 0:
			spriteBody.flip_h = false
		elif velocity.x < 0:
			spriteBody.flip_h = true
		change_action(AnimationData.ActionType.Walk)
	move_and_slide()


func change_action( actionTp : AnimationData.ActionType):
	if actionTp == current_type:
		return
	var actionTpStr : String = enum_names[actionTp]
	current_action = anim_data.actions[actionTpStr]
	anim_index = 0
	anim_wait = 0
	anim_length = current_action.frames.size()
	current_type = actionTp

			
func _anim_process() -> void:
	if current_type == AnimationData.ActionType.None:
		return 
	if anim_wait > 0:
		anim_wait -= 1
		return
	var frame = current_action.frames[anim_index]
	if frame.frame_name == 'frameName':
		if frame.sprite:
			spriteBody.texture = frame.sprite
	elif frame.frame_name == 'eventName':
		if frame.type == 'setSound' or frame.type == 'setDSound':
			if frame.audio_clip:
				var playback = audioBody.get_stream_playback() as AudioStreamPlaybackPolyphonic
				playback.play_stream(frame.audio_clip)
		
	anim_index += 1
	if anim_index > anim_length - 1:
		anim_index = 0
		

	
	
