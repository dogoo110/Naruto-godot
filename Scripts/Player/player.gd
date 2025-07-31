extends CharacterBody2D
class_name NXPlayer

@export var spriteBody : Sprite2D
@export var audioBody : AudioStreamPlayer
var poly_stream : AudioStreamPolyphonic

@export var isPlayer:bool

var anim_data: AnimationData
var player_base : PlayerBase
var player_event : PlayerEvent
var player_rec : PlayerRec


var current_action : AnimationData.Action
var anim_index : int
var anim_length : int
var anim_wait : int

var catskillkeys:Dictionary = {AnimationData.ActionType.Idle:1,
AnimationData.ActionType.Walk:1,
AnimationData.ActionType.nAttack:1}

class InitPerson:
	var player_name : String
	var isPlayer : bool
	var isBack : bool
	var team : int
	var tag : int

func can_attack_normal(person_team : int):
	if not player_base:
		return false
	if player_base.dead:
		return false
	if player_base.team == person_team:
		return false
	return true
	



func init_person(init_person : InitPerson):
	player_base = PlayerBase.new()
	player_event = PlayerEvent.new()
	anim_data = AnimationData.new()
	player_rec = PlayerRec.new()
	
	poly_stream = AudioStreamPolyphonic.new() 
	
	var player_name = init_person.player_name
	isPlayer = init_person.isPlayer
	if init_person.isBack:
		spriteBody.flip_h = true
	player_base.team = init_person.team
	player_base.tag = init_person.tag
	
	
	audioBody.stream = poly_stream
	audioBody.play()
	
	anim_data.load_from_xml("res://Assert/Element/"+player_name+"/"+player_name+".xml")   # 你的 XML 文件名
	
	player_base.init_by_idle(anim_data.actions['Idle'])
	player_event.init(self,spriteBody,audioBody,player_base)
	player_rec.init(self,spriteBody,audioBody,player_base)
	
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
	if player_base.pd_idle_walk():	 
		velocity = Input.get_vector("left","right","up","down") * player_base.speed	
	
var anim_during_base = 0.034
var anim_during = 0
var last_pro = 0

var charge_timer : float
var is_coll : bool
var charge_velocity : Vector2
	
func _physics_process(delta: float) -> void:
	if player_base.dead:
		return 
	if player_base.pd_idle_walk():
		player_contrl()
	if charge_timer > 0:
		_charge_process(delta)
	else:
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
	if player_base.pd_current(actionTp):
		return
	if not player_base.pd_current(AnimationData.ActionType.None):
		if not strong and not player_base.pd_currents(catskillkeys):
				return	
	if actionTp == AnimationData	.ActionType.Walk:
		anim_during = anim_during_base *  500 / (player_base.speed + 1)  
		anim_during = max(0.01,anim_during)
	else:
		anim_during = anim_during_base
	
	var actionTpStr : String = anim_data.actionTypeDict[actionTp]
	current_action = anim_data.actions[actionTpStr]
	anim_index = 0
	anim_wait = 0
	anim_length = current_action.frames.size()
	player_base.set_current(actionTp)
	velocity = Vector2.ZERO
	if player_base.jump:
		spriteBody.position.y = 0
	player_base.re_init()
		

func _charge_process(delta : float) -> void:
	var collision = move_and_collide(charge_velocity * delta)
	charge_timer -= delta
	if is_coll and collision:
		# 碰到障碍或敌人，立即停止冲刺
		charge_timer = 0.0
		charge_velocity = Vector2.ZERO
			
func _anim_process() -> void:
	if player_base.pd_current( AnimationData.ActionType.None):
		return 
	if anim_wait > 0:
		anim_wait -= 1
		return
	if anim_index > anim_length - 1:
		player_base.set_current(AnimationData.ActionType.None)
		change_action(AnimationData.ActionType.Idle)
	var frame = current_action.frames[anim_index]
	player_event.calls(frame.type,[frame,current_action.data])
		
	anim_index += 1
	if anim_index > anim_length - 1:
		if player_base.pd_idle_walk():
			anim_index = 0
		else:
			anim_wait += 5

			
		
func setDelay(frame:AnimationData.Frame,dict:Dictionary):
	var framewait = float(frame.value) * 0.01 / anim_during_base
	anim_wait = int(framewait)
	
#delay_action事件
func delay_action(seconds: float, callback: Callable,args : Array = []) -> void:
	await get_tree().create_timer(seconds).timeout
	callback.callv(args)
	
	
func _charge_event(dis : float,isColl : bool):
	var time = 0.1
	if not isColl:
		set_collision_layer_value(2,false)
		set_collision_mask_value(2,false)
		time = 0.4
	var direc : int  = 1
	if spriteBody.flip_h:
		direc = -1
	charge_velocity = Vector2(direc * dis / time, 0)
	charge_timer = time
	is_coll = isColl
	if not isColl:
		await get_tree().create_timer(time).timeout
		set_collision_layer_value(2,true)
		set_collision_mask_value(2,true)

class AttackBoxVal:
	var form_one : PlayerBase
	var value : float
	var attackValue : String 
	
func bf_attack_box(attackVal : AttackBoxVal):
	print("bf_attack:",attackVal.form_one.name)
	print("bf_attack:",attackVal.value)
	print("bf_attack:",attackVal.attackValue)
	
