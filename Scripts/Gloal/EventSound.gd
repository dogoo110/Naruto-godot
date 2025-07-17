extends Node


@export var sound_all : AudioStreamPlayer

enum event_sound_emus{
intro,
select,
chang_btn,
cancel,
arcade,
kill3_2,
confirm2,
kill3_3,
kill3_1,
battle_over1,
kill3_4,
training,
battle_over,
credits,
battle_start,
kill2_1,
kill4,
kill2_2,
kill2_3,
exit,
battle_start1,
intro2,
confirm,
kill2_4
}
	

var sound_dict = {
}

var audio_folder_path = "res://Assert/Audio/Menu/"

func load_all_audio_files():
	var dir = DirAccess.open(audio_folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			var full_path = audio_folder_path + file_name
			if dir.current_is_dir():
				pass  # 忽略子文件夹
			elif file_name.ends_with(".wav") or file_name.ends_with(".ogg") or file_name.ends_with(".mp3"):
				var stream = load(full_path)
				if stream:
					var steam_name = file_name.split(".")[0]
					var event_sound = GameManager.get_enum_value_by_name(event_sound_emus,steam_name)
					if event_sound:
						sound_dict[event_sound] = stream
			
			file_name = dir.get_next()
	else:
		push_error("无法打开文件夹: " + audio_folder_path)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_all_audio_files()
	
func event_sound_play(sound_name : event_sound_emus):
	if sound_all.playing:
		sound_all.stop()
	sound_all.stream = sound_dict[sound_name]
	sound_all.play()
	return sound_dict[sound_name].get_length()
