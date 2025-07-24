extends Node

var client_id : String
var client_name : String

var chooseName : String
var chooseTeam : int = 0


# 创建一个名称到值的映射
static func get_enum_value_by_name(enum_type: Dictionary, name: String) -> int:
	if enum_type.has(name):
		return enum_type[name]
	else:
		push_error("枚举中找不到名称: " + name)
		return -1
