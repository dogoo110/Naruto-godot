extends Node



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


# 创建一个名称到值的映射
static func get_enum_value_by_name(enum_type: Dictionary, name: String) -> int:
	if enum_type.has(name):
		return enum_type[name]
	else:
		push_error("枚举中找不到名称: " + name)
		return -1
