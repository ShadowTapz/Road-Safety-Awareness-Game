extends Node

var music_player = AudioStreamPlayer.new()

func _ready():
	add_child(music_player)
	var song = load("res://soundtrack.mp3") 
	music_player.stream = song
	music_player.volume_db = -10 
	music_player.play()

func stop_music():
	music_player.stop()

func play_music():
	if not music_player.playing:
		music_player.play()
