extends RefCounted
class_name PlayerEvent

var NXPlayer:NXPlayer
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

func init(py : NXPlayer):
	NXPlayer = py
	spriteBody = py.spriteBody
	audioBody = py.audioBody
	register("",frameName)
	register("setDSound",setSound)
	register("setSound",setSound)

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
