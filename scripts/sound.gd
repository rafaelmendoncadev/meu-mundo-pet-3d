extends Node

const CLIPS := {
	"tap": "res://assets/audio/tap.wav",
	"adopt": "res://assets/audio/adopt.wav",
	"bathe": "res://assets/audio/bath.wav",
	"feed": "res://assets/audio/feed.wav",
	"pet": "res://assets/audio/pet.wav",
	"play": "res://assets/audio/play.wav",
	"dog": "res://assets/audio/dog.wav",
	"cat": "res://assets/audio/cat.wav",
	"rabbit": "res://assets/audio/rabbit.wav",
}
var _streams: Dictionary = {}
var music := AudioStreamPlayer.new()
var effect := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(music)
	add_child(effect)
	music.stream = load("res://assets/audio/vila.wav")
	for id in CLIPS:
		_streams[id] = load(CLIPS[id])
	music.finished.connect(music.play.bind(0.0))
	if DisplayServer.get_name() != "headless":
		music.play()
	Profile.changed.connect(_apply_options)
	_apply_options()

func play(id: String) -> void:
	if DisplayServer.get_name() != "headless" and CLIPS.has(id) and Profile.data.options.effects > 0:
		effect.stream = _streams[id]
		effect.play()

func stop() -> void:
	music.stop()
	effect.stop()

func _apply_options() -> void:
	var options: Dictionary = Profile.data.options
	music.volume_db = linear_to_db(maxf(.001, options.music / 100.0 * .43))
	effect.volume_db = linear_to_db(maxf(.001, options.effects / 100.0 * .65))
	music.stream_paused = options.music == 0

func _exit_tree() -> void:
	stop()
