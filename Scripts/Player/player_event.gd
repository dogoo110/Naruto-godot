extends RefCounted
class_name PlayerEvent

var player:Node2D
var player_base : PlayerBase
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

var d_sound : AudioStream
var lastFrame : AnimationData.Frame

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
	register("setShadow",setShadow)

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
		lastFrame = frame
		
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
	
	attack_value += (player_base.lv - 1) * 0.3 * attack_value
	
	var base_x = player_base.baseX
	var base_y = player_base.baseY
	# 2. 是否方向性攻击（nAttack / cAttack 为 true；aAttack 为 false）
	var is_fil_attack: bool = attack_type != "aAttack"
	
	# 3. 计算攻击者包围盒中心
	var attacker_center := player.position
	var attacker_scale := spriteBody.scale 
	var attacker_width := spriteBody.texture.get_width() * 0.5
	
	attack_range_x = attacker_width * attacker_scale.x + attack_range_x
	attack_range_y = attack_range_y * attacker_scale.y

	# 9. 显示攻击范围
	show_attack_range(attacker_center, attack_range_x, attack_range_y, is_fil_attack)
	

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
		var in_range : bool = abs(dx) <= attack_range_x and abs(dy) <= attack_range_y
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
		d_sound = null
	

func show_attack_range(attacker_center: Vector2, attack_range_x: float, attack_range_y: float, is_fil_attack: bool) -> void:
	# 创建一个 ColorRect 节点来显示攻击范围
	var attack_range_node : ColorRect = ColorRect.new()
	attack_range_node.size = Vector2(attack_range_x, attack_range_y)
	attack_range_node.global_position = attacker_center - Vector2(attack_range_x * 0.5, attack_range_y * 0.5)
	attack_range_node.modulate = Color(0, 0, 1, 0.5)  # 红色，半透明
	attack_range_node.z_index = 90
	# 如果是方向性攻击，调整矩形的位置
	if is_fil_attack:
		var facing_right := not spriteBody.flip_h
		if facing_right:
			attack_range_node.global_position.x = attacker_center.x
		else:
			attack_range_node.global_position.x = attacker_center.x - attack_range_x * 2

	# 将攻击范围节点添加到场景树中
	player.get_tree().current_scene.add_child(attack_range_node)
	player.delay_action(1,destory,[attack_range_node])

func destory(node : Node):
	node.queue_free()
	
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

const COLOR_GREEN := Color(0, 1, 0)           # 绿色
const COLOR_RED  := Color(1, 0, 0)           # 红色

func setShadow(frame:AnimationData.Frame,dict:Dictionary):
	if lastFrame == null:
		return
	var group = player_base.team
	var shadow_opacity = 0.7
	
	var shadow_lifetime = float(frame.value) * 0.01
	# 1. 创建独立的阴影节点
	var shadow := Sprite2D.new()
	shadow.centered = true
	shadow.scale = spriteBody.scale
	shadow.texture = lastFrame.sprite
	shadow.offset = lastFrame.offset
	shadow.flip_h = spriteBody.flip_h
	shadow.modulate = Color(COLOR_RED if group > 0 else COLOR_GREEN, shadow_opacity)
	shadow.global_position = spriteBody.position
	shadow.z_index = spriteBody.z_index - 1
	shadow.visible = false
	spriteBody.get_parent().add_child(shadow)

	# 2. 两段式定时（先隐藏→后显示→后销毁）
	var half : float = shadow_lifetime * 0.5
	player.delay_action(half,enableShadow ,[shadow])
	player.delay_action(shadow_lifetime * 3,disableShadow,[shadow])
	
func enableShadow(shadow : Node):
	shadow.visible = true
	
func disableShadow(shadow : Node):
	shadow.queue_free()	
