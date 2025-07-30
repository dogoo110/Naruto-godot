extends RefCounted
class_name PlayerEvent

var player:Node2D
var player_base : PlayerBase
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

func init(py : Node2D,spbody:Sprite2D,audioBy:AudioStreamPlayer,base : PlayerBase):
	player = py
	player_base = base
	spriteBody = spbody
	audioBody = audioBy
	register("",frameName)
	register("setDSound",setSound)
	register("setSound",setSound)
	register("setMove",setMove)
	register("setJump",setJump)
	register("stopJump",stopJump)
	register("setCharge",setCharge)
	register("setChargeB",setChargeB)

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
			
func setSound(frame:AnimationData.Frame,dict:Dictionary):
	if frame.audio_clip:
		var playback = audioBody.get_stream_playback() as AudioStreamPlaybackPolyphonic
		playback.play_stream(frame.audio_clip)

func setMove(frame:AnimationData.Frame,dict:Dictionary):	
	var value = float(frame.value)
	player._charge_event(value,true)

func setAttackBox(frame:AnimationData.Frame,dict:Dictionary):
	#TODO 
	pass
	
	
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
	
