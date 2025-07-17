extends TextureRect


@export var distance := 100.0      # 左右移动总距离
@export var duration := 1.0        # 单程时间（秒）

func _ready():
	var tween = create_tween().set_loops()
	tween.tween_property(self, "position:x", position.x + distance, duration)
	tween.tween_property(self, "position:x", position.x,           duration)
