extends Node

@onready var player: AudioStreamPlayer = $AudioStreamPlayer
# Pre-carga tus canciones
var music_menu := preload("res://assets/audio/music/mainmenusong.mp3")
var music_nivel := preload("res://assets/audio/music/der otter.mp3")
var music_volume := 0.0


var _last_scene: Node = null


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(_on_player_finished)
	get_tree().tree_changed.connect(_on_scene_changed)
	load_settings()
	_on_scene_changed()

func _on_player_finished() -> void:
	player.play()

func set_music_volume(value: float):
	music_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), value)
	save_settings()

func _on_scene_changed():
	var tree = get_tree()
	if not is_instance_valid(tree):
		return
	var scene = tree.current_scene
	if not is_instance_valid(scene) or scene == _last_scene:
		return
	_last_scene = scene

	var path := str(scene.scene_file_path).to_lower()
	if "thegame" in path:
		_play_music(music_nivel, true)
	else:
		_play_music(music_menu, false)

func _play_music(stream: AudioStream, restart: bool = false):
	if not restart and player.stream == stream and player.playing:
		return

	player.stop()
	player.stream = stream
	player.play()
func save_settings():
	
	var cfg := ConfigFile.new()
	
	if cfg.load("user://save_game.cfg") != OK:
		pass 
		
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.save("user://save_game.cfg")
func load_settings():
	var config := ConfigFile.new()
	var err := config.load("user://save_game.cfg")

	if err != OK:
		print("AudioManager: No settings file found, using defaults.")
		return

	music_volume = config.get_value("audio", "music_volume", music_volume) 
	set_music_volume(music_volume)
