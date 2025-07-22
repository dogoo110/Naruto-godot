extends CharacterBody2D
class_name NXPlayer

@export var spriteBody : Sprite2D
@export var audioBody : AudioStreamPlayer
@onready var poly_stream = AudioStreamPolyphonic.new()

@export var isPlayer:bool

var anim_data: AnimationData
var player_base : PlayerBase
var player_event : PlayerEvent


var current_type : AnimationData.ActionType 
var current_action : AnimationData.Action
var anim_index : int
var anim_length : int
var anim_wait : int

var catskillkeys = {AnimationData.ActionType.Idle:1,
AnimationData.ActionType.Walk:1,
AnimationData.ActionType.nAttack:1}


func _ready():
	player_base = PlayerBase.new()
	player_event = PlayerEvent.new()
	anim_data = AnimationData.new()
	
	audioBody.stream = poly_stream
	audioBody.play()
	
	anim_data.load_from_xml("res://Assert/Element/Naruto/Naruto.xml")   # 你的 XML 文件名
	
	player_base.init_by_idle(anim_data.actions['Idle'])
	player_event.init(self)
	#其他事件注册
	player_event.register("setDelay",setDelay)
	
	
	change_action(AnimationData.ActionType.Idle)

func _unhandled_input(event: InputEvent):
	if not isPlayer:
		return
	if player_base.dead:
		return
	if event.is_action_pressed("attack"):      # 按下
		change_action(AnimationData.ActionType.nAttack)
	if event.is_action_released("skill1"):     # 抬起
		change_action(AnimationData.ActionType.skill01)
	if event.is_action_released("skill2"):     # 抬起
		change_action(AnimationData.ActionType.skill02)
	if event.is_action_released("skill3"):     # 抬起
		change_action(AnimationData.ActionType.skill03)
	if event.is_action_released("skill4"):     # 抬起
		change_action(AnimationData.ActionType.skill04)
	if event.is_action_released("skill5"):     # 抬起
		change_action(AnimationData.ActionType.skill05)

	
func  _process(delta: float) -> void:
	if not isPlayer:
		return
	if player_base.dead:
		return
	if current_type == AnimationData.ActionType.Idle or current_type == AnimationData.ActionType.Walk:	 
		velocity = Input.get_vector("left","right","up","down") * player_base.speed	
	
var anim_during_base = 0.034
var anim_during = 0
var last_pro = 0
	
func _physics_process(delta: float) -> void:
	if player_base.dead:
		return 
	if current_type == AnimationData.ActionType.Idle or current_type == AnimationData.ActionType.Walk:
		player_contrl()
	move_and_slide()	
	if last_pro > anim_during:
		_anim_process()
		last_pro = 0
	last_pro += delta
	
func player_contrl():	
	#根据速度切换动画
	if velocity == Vector2.ZERO:
		change_action(AnimationData.ActionType.Idle)
	else:
		if velocity.x > 0:
			spriteBody.flip_h = false
		elif velocity.x < 0:
			spriteBody.flip_h = true
		change_action(AnimationData.ActionType.Walk)
	

func change_action(actionTp : AnimationData.ActionType,strong:bool = false):
	if actionTp == current_type:
		return
	if current_type != AnimationData.ActionType.None:
		if not strong and not catskillkeys.has(current_type):
				return	
	if actionTp == AnimationData	.ActionType.Walk:
		anim_during = anim_during_base *  300 / (player_base.speed + 1)  
		anim_during = max(0.01,anim_during)
	else:
		anim_during = anim_during_base
	
	var actionTpStr : String = anim_data.actionTypeDict[actionTp]
	current_action = anim_data.actions[actionTpStr]
	anim_index = 0
	anim_wait = 0
	anim_length = current_action.frames.size()
	current_type = actionTp
	velocity = Vector2.ZERO
			
func _anim_process() -> void:
	if current_type == AnimationData.ActionType.None:
		return 
	if anim_wait > 0:
		anim_wait -= 1
		return
	if anim_index > anim_length - 1:
		current_type = AnimationData.ActionType.None
		change_action(AnimationData.ActionType.Idle)
	var frame = current_action.frames[anim_index]
	player_event.calls(frame.type,[frame,current_action.data])
		
	anim_index += 1
	if anim_index > anim_length - 1:
		if current_type == AnimationData.ActionType.Idle or current_type == AnimationData.ActionType.Walk:
			anim_index = 0
		else:
			anim_wait += 5
			
		
func setDelay(frame:AnimationData.Frame,dict:Dictionary):
	anim_wait = int( float(frame.value) * 0.5)
	
