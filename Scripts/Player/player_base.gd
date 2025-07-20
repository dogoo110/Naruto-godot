extends RefCounted
class_name PlayerBase

var name : String
var lv : int = 1
var exp : int  = 0
var hp : float = 0
var hpAll : float = 0
var speed : float = 0
var baseX : float = 0
var baseY : float = 0

var dead : bool = false

func init_by_idle(data : AnimationData.Action):
	var dict = data.data
	name = dict['attackType']
	hpAll = float(dict['attackValue'])
	hp = hpAll
	speed = float(dict['coldDown'])
	baseX = float(dict['attackRangeX'])
	baseY = float(dict['attackRangeY'])
