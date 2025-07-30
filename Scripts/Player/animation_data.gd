extends RefCounted
class_name AnimationData


	

enum ActionType{
	None,
	Idle,Walk,Hurt,AirHurt,KnockDown,Float,Dead,nAttack,
	skill01,skill02,skill03,skill04,skill05
	#skill06,skill07,skill08,skill09,skill10,skill11,skill12
}

var actionTypeDict : Dictionary = {
	ActionType.Idle:"Idle",
	ActionType.Walk:"Walk",
	ActionType.Hurt:"Hurt",
	ActionType.AirHurt:"AirHurt",
	ActionType.KnockDown:"KnockDown",
	ActionType.Float:"Float",
	ActionType.Dead:"Dead",
	ActionType.nAttack:"nAttack",
	ActionType.skill01:"skill01",
	ActionType.skill02:"skill02",
	ActionType.skill03:"skill03",
	ActionType.skill04:"skill04",
	ActionType.skill05:"skill05",
}
	
	
	

# ==========================
# 数据结构
# ==========================
class FrameEvent:
	var type: String
	var value: String
	func _init(p_type: String, p_value: String):
		type = p_type
		value = p_value

class Frame:
	var frame_name: String = ""
	var type : String = ""
	var value : String = ""
	var sprite : Texture2D = null
	var audio_clip : AudioStream = null
	var offset : Vector2

class Action:
	var name: String
	var data: Dictionary = {}
	var frames: Array[Frame] = []

# 所有动作
var actions: Dictionary[String, Action] = {}



# ==========================
# 主入口
# ==========================
func load_from_xml(path: String) -> void:
	var audio_path = "res://Assert/"
	var sprite_path = path.split(".")[0] + "/"
		
	actions.clear()
	var parser := XMLParser.new()
	var err := parser.open(path)
	if err != OK:
		push_error("无法打开 XML: %s" % path)
		return

	var current_action: Action = null
	var current_frames: Array[Frame] = []

	while parser.read() == OK:
		var t := parser.get_node_type()
		if t == XMLParser.NODE_TEXT or t == XMLParser.NODE_COMMENT or t == XMLParser.NODE_CDATA:
			continue

		var node := parser.get_node_name()

		match t:
			XMLParser.NODE_ELEMENT:
				match node:
					"action":
						var act_name := _xml_attr_by_name(parser, "value")
						current_action = Action.new()
						current_action.name = act_name
						actions[act_name] = current_action
						current_frames = []

					"date":
						pass # 只是一个容器，不需要额外操作

					"frame":		
						current_action.frames = current_frames
					

					"dateName", "coldName":
						if current_action:
							parser.read() # 移动到下一个节点（文本）
							if parser.get_node_type() == XMLParser.NODE_TEXT:
								var key := _xml_attr_by_name(parser, "type") # 获取上一个节点的 type 属性
								var value: String = parser.get_node_data().strip_edges()
								if not value.is_empty():
									current_action.data[key] = value

					"frameName":
						parser.read()
						if parser.get_node_type() == XMLParser.NODE_TEXT:
							var value: String = parser.get_node_data().strip_edges()
							if not value.is_empty():
								var current_frame = Frame.new() 
								current_frame.frame_name = "frameName"
								current_frame.value = value
								var sprite = load(sprite_path + value) as Texture2D
								if sprite:
									current_frame.sprite = sprite 
									var offset = Vector2.ZERO
									current_frame.offset = offset
									var height = sprite.get_height() * 0.5
									var offset_y = 35 - height
									offset.y = offset_y
									current_frame.offset = offset
					
								current_frames.append(current_frame)

					"eventName":
							var ev_type := _xml_attr_by_name(parser, "type")
							parser.read()
							var ev_val = ""
							if parser.get_node_type() == XMLParser.NODE_TEXT:
								ev_val = parser.get_node_data().strip_edges()
							var current_frame = Frame.new() 
							current_frame.frame_name = "eventName"
							if not ev_val.is_empty():
								current_frame.value = ev_val
							if ev_type: 
								current_frame.type = ev_type
								if ev_type == "setSound" or ev_type == "setDSound":
									var clip = load(audio_path+ev_val)
									if clip:
										current_frame.audio_clip = clip
							
							current_frames.append(current_frame)
									

			XMLParser.NODE_ELEMENT_END:
				pass

	
# ==========================
# 工具：按名字取属性值
# ==========================
static func _xml_attr_by_name(parser: XMLParser, name: String) -> String:
	for i in parser.get_attribute_count():
		if parser.get_attribute_name(i) == name:
			return parser.get_attribute_value(i)
	return ""
