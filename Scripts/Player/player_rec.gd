extends RefCounted
class_name PlayerRec


var player:Node2D
var player_base : PlayerBase
var spriteBody : Sprite2D
var audioBody : AudioStreamPlayer

func init(py : Node2D,spbody:Sprite2D,audioBy:AudioStreamPlayer,base : PlayerBase):
	player = py
	player_base = base
	spriteBody = spbody
	audioBody = audioBy


func bf_attack_box(attackVal : NXPlayer.AttackBoxVal):
	
	pass
	
