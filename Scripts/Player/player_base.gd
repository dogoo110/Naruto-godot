extends RefCounted
class_name PlayerBase

var client_id : String
var client_name : String
var team : int = 0
var tag : int = 0

var name : String
var lv : int = 1
var exp : int  = 0
var hp : float = 0
var hpAll : float = 0
var speed : float = 0
var baseX : float = 0
var baseY : float = 0


var dead : bool = false
var jump : bool = false
var visible : bool = true
var vincible : bool = false
var current_type : AnimationData.ActionType 

func init_by_idle(data : AnimationData.Action):
	var dict = data.data
	name = dict['attackType']
	hpAll = float(dict['attackValue'])
	hp = hpAll
	speed = float(dict['coldDown'])
	baseX = float(dict['attackRangeX'])
	baseY = float(dict['attackRangeY'])

func pd_idle_walk():
	if current_type == AnimationData.ActionType.Idle or current_type == AnimationData.ActionType.Walk:
		return true
	return false	
	
func pd_current(actionTp : AnimationData.ActionType):
	if actionTp == current_type:
		return true
	return false

func pd_currents(actionTps):
	if not actionTps:
		return false
	if actionTps.has(current_type):
		return true
	return false
	
func set_current(actionTp : AnimationData.ActionType):
	current_type = actionTp
	
func re_init():
	jump = false
	visible = true
	vincible = false
