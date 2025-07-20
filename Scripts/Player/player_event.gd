extends RefCounted
class_name PlayerEvent

var player:NXPlayer
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

func init(py : NXPlayer):
	player = py
	spriteBody = py.spriteBody
	audioBody = py.audioBody
	register("",frameName)
	register("setDSound",setSound)
	register("setSound",setSound)
	register("setMove",setMove)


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
			
func setSound(frame:AnimationData.Frame,dict:Dictionary):
	if frame.audio_clip:
		var playback = audioBody.get_stream_playback() as AudioStreamPlaybackPolyphonic
		playback.play_stream(frame.audio_clip)

func setMove(frame:AnimationData.Frame,dict:Dictionary):	
	var tween = player.create_tween().set_loops()
	var distance = float(frame.value)
	if spriteBody.flip_h:
		distance = -1 * distance
	var duration = distance * 1.0 / player.player_base.speed
	tween.tween_property(player, "position:x", player.position.x + distance, duration)
	
	
