extends Node

var anim_data: AnimationData

func _ready():
	anim_data = AnimationData.new()
	anim_data.load_from_xml("res://Assert/Element/Naruto/Naruto.xml")   # 你的 XML 文件名
	
	var anim_actions = anim_data.actions

	# 简单演示：打印 Idle 动作
	var idle : AnimationData.Action = anim_actions.get("nAttack")
	if idle:
		print("=== 动作: ", idle.name, " ===")
		print("数据: ", idle.data)
		print("节点: ", idle.frames.size())
		for f in idle.frames:
			print("  帧: ", f.frame_name, "  类型: " , f.type,  "  值:",f.value , "")
