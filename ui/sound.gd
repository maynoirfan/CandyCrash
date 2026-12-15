extends Node

var music = AudioStreamPlayer.new()

func _ready():
	add_child(music)
	music.stream = load("res://ui/theme.wav")
	music.volume_db = -14
	music.finished.connect(music.play.bind(0.0))

func play_note(pitch):
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = load("res://ui/pop.wav")
	player.pitch_scale = pitch
	player.finished.connect(player.queue_free)
	player.play()
