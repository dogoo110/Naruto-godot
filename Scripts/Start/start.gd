extends Node
# 拖拽 TextureButton 到检查器，或直接通过路径获取
@onready var texture_button: TextureButton = $CanvasLayer/TextureButton
@onready var soundAll : AudioStreamPlayer = $CanvasLayer/soundAll
@onready var bgSound : AudioStreamPlayer = $CanvasLayer/bgSound



# 目标场景路径（根据你的实际路径修改）
@export_file("*.tscn") var menu_scene_path: String 

func _ready():
	texture_button.hide()
	await get_tree().create_timer(0.5).timeout
	var stream_clip = load("res://Assert/Audio/Menu/intro.ogg") as AudioStream
	if stream_clip:
		soundAll.stream = stream_clip
		soundAll.play()
	var clip_length = stream_clip.get_length()
	if !clip_length:
		clip_length = 0.2
	get_tree().create_timer(clip_length + 0.2).timeout.connect(next_sound)
	
		 
	
	
	
func next_sound():
	var stream_clip = load("res://Assert/Audio/Menu/intro2.ogg") as AudioStream
	if stream_clip:
		soundAll.stream = stream_clip
		soundAll.play()
	get_tree().create_timer(0.3).timeout.connect(btn_event	)
	get_tree().create_timer(stream_clip.get_length() + 0.2).timeout.connect(loadBgMuic)

func btn_event():
	texture_button.show()
	# 连接按钮的 pressed 信号到当前脚本的函数
	texture_button.pressed.connect(_on_texture_button_pressed)	
	_start_flash()


#开始按钮闪动
func _start_flash():
	while !texture_button.disabled:  # 无限循环
		texture_button.modulate.a = 0  # 半透明
		await get_tree().create_timer(0.5).timeout
		texture_button.modulate.a = 1.0  # 恢复
		await get_tree().create_timer(0.5).timeout
	
func loadBgMuic():
	bgSound.play()


func _on_texture_button_pressed():
	# 禁用按钮，防止重复点击,并且恢复透明度
	texture_button.disabled = true
	texture_button.modulate.a = 1.0
	
	EventSound.event_sound_play(EventSound.event_sound_emus.confirm2)
	 
	# 创建 0.5 秒的延迟计时器
	var timer = get_tree().create_timer(0.5)
	timer.timeout.connect(_switch_to_menu)

func _switch_to_menu():
	# 切换到菜单场景
	get_tree().change_scene_to_file(menu_scene_path)
	
