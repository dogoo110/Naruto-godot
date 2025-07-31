extends RefCounted
class_name PlayerEvent

var player:Node2D
var player_base : PlayerBase
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

var d_sound : AudioStream

func init(py : Node2D,spbody:Sprite2D,audioBy:AudioStreamPlayer,base : PlayerBase):
	player = py
	player_base = base
	spriteBody = spbody
	audioBody = audioBy
	register("",frameName)
	register("setDSound",setDSound)
	register("setSound",setSound)
	register("setMove",setMove)
	register("setJump",setJump)
	register("stopJump",stopJump)
	register("setCharge",setCharge)
	register("setChargeB",setChargeB)
	register("setAttackBox",setAttackBox)
	register("setCommand",setCommand)

var _registry := {}

# 允许注册任意 Callable（普通方法或闭包）
func register(alias: StringName, fn: Callable) -> void:
	_registry[alias] = fn

func calls(alias: StringName, assg: Array = []) -> Variant:
	if not _registry.has(alias):
		push_error("FuncHub: alias '%s' not found" % alias)
		return null
	return _registry[alias].callv(assg)
	
func frameName(frame:AnimationData.Frame,dict:Dictionary):
	if frame.sprite:
		spriteBody.texture = frame.sprite
		spriteBody.offset = frame.offset
		
func play_sound(audio_clip : AudioStream):
	if audio_clip:
		var playback = audioBody.get_stream_playback() as AudioStreamPlaybackPolyphonic
		playback.play_stream(audio_clip)
			
func setSound(frame:AnimationData.Frame,dict:Dictionary):
	if frame.audio_clip:
		play_sound(frame.audio_clip)
		
func setDSound(frame:AnimationData.Frame,dict:Dictionary):
	if frame.audio_clip:
		d_sound = frame.audio_clip

func setMove(frame:AnimationData.Frame,dict:Dictionary):	
	var value = float(frame.value)
	player._charge_event(value,true)


func setAttackBox(frame: AnimationData.Frame, dict: Dictionary) -> void:
	# 1. 读取攻击配置
	var attack_type: String   = str(dict.get("attackType", "nAttack"))
	var attack_value: float   = float(dict.get("attackValue",  0.0))
	var attack_range_x: float = float(dict.get("attackRangeX", 0.0))
	var attack_range_y: float = float(dict.get("attackRangeY", 0.0))
	
	# 2. 是否方向性攻击（nAttack / cAttack 为 true；aAttack 为 false）
	var is_fil_attack: bool = attack_type != "aAttack"
	
	# 3. 计算攻击者包围盒中心
	var attacker_center := Vector2(player_base.baseX,player_base.baseY)
	var scale : Vector2 = spriteBody.scale
	var sprite_size : Vector2 = spriteBody.texture.get_size()
	var half_w := sprite_size.x * scale.x * 0.5
	var half_h := sprite_size.y * scale.y * 0.5
	
	# 4. 遍历所有潜在目标
	var all_targets := player.get_tree().get_nodes_in_group("damageable")  # 需提前将可受伤节点放入该组
	var is_target = false
	for target in all_targets:
		if not is_instance_valid(target) or target == player:
			continue
		if not target.can_attack_normal(player_base.team):
			continue
		# 5. 计算目标中心
		var target_center : Vector2 = target.global_position
		var dx := target_center.x - attacker_center.x
		var dy := target_center.y - attacker_center.y
		# 6. 判断是否在攻击盒内
		var in_range : bool = abs(dx) <= attack_range_x + half_w and abs(dy) <= attack_range_y + half_h
		# 7. 方向性过滤
		if is_fil_attack:
			var facing_right := not spriteBody.flip_h
			if (facing_right and dx < 0) or (not facing_right and dx > 0):
				in_range = false
		# 8. 触发受击
		if in_range:
			is_target = true
			var attackVal = NXPlayer.AttackBoxVal.new()
			attackVal.form_one = player_base
			attackVal.value = attack_value
			attackVal.attackValue = frame.value
			target.bf_attack_box(attackVal)   # 在目标脚本实现受击逻辑
	if is_target and d_sound:
		play_sound(d_sound)
	

func setCommand(frame:AnimationData.Frame,dict:Dictionary):
	if frame.value == "setInvisible":
		player_base.visible = false
	elif frame.value == "reInvisible":
		player_base.visible = true
	elif frame.value == "setInvincible":
		player_base.vincible = true
	elif frame.value == "reInvincible":
		player_base.vincible = false	
	
	
func setCharge(frame:AnimationData.Frame,dict:Dictionary):
	var value = float(frame.value)
	player._charge_event(value,true)

func setChargeB(frame:AnimationData.Frame,dict:Dictionary):
	var value = float(frame.value)
	player._charge_event(value,false)


func setJump(frame:AnimationData.Frame,dict:Dictionary):
	spriteBody.position.y = -100
	player_base.jump = true

func stopJump(frame:AnimationData.Frame,dict:Dictionary):
	var time = float(frame.value) * 0.01
	player.delay_action(time,stopJumpEvent)
	
func stopJumpEvent():
	player_base.jump = false	
	spriteBody.position.y = 0
	
