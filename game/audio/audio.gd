# Plays the music and sound effects. An autoload so music keeps playing (and
# crossfades) when the scene changes. Every button in the game blips on focus
# and click without any code of its own: new buttons are hooked up here.
# Music goes to the "Music" bus and sounds to the "Sound" bus (Settings sets
# their volumes).
extends Node

const MUSIC_PATH := "res://game/audio/music/%s.wav"
const SOUND_PATH := "res://game/audio/sounds/%s.wav"
const FADE_SECONDS := 0.8
## Sounds that can play at the same time.
const SOUND_PLAYERS := 8
## Focus blips only follow a key or button press this recent (seconds), so a
## menu opening and focusing its first button stays quiet.
const INPUT_WINDOW := 0.25
## Music this much quieter than full volume when it starts (it fades in).
const SILENT_DB := -40.0

## The track playing now ("" = none).
var current_track: String = ""

var _music := AudioStreamPlayer.new()
var _sound_players: Array[AudioStreamPlayer] = []
var _next_sound_player: int = 0
var _last_input_time: float = -1.0
var _music_tween: Tween
## Headless runs (the tests) play nothing, so no sound is left playing at exit.
var _silent := DisplayServer.get_name() == "headless"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keep playing while paused
	_music.bus = "Music"
	add_child(_music)
	for number: int in SOUND_PLAYERS:
		var player := AudioStreamPlayer.new()
		player.bus = "Sound"
		add_child(player)
		_sound_players.append(player)
	get_tree().node_added.connect(_on_node_added)


# Stop everything on quit, or the playing sounds are still held at exit.
func _exit_tree() -> void:
	_music.stop()
	_music.stream = null
	for player: AudioStreamPlayer in _sound_players:
		player.stop()
		player.stream = null


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event is InputEventMouseMotion:
		_last_input_time = Time.get_ticks_msec() / 1000.0


## Switches to a track (fading out the old one). Same track: keeps playing.
func play_music(track: String) -> void:
	if track == current_track:
		return
	current_track = track
	if _silent:
		return
	if _music_tween != null:
		_music_tween.kill()
	_music_tween = create_tween()
	if _music.playing:
		_music_tween.tween_property(_music, "volume_db", SILENT_DB, FADE_SECONDS / 2.0)
	_music_tween.tween_callback(_start_track.bind(track))
	_music_tween.tween_property(_music, "volume_db", 0.0, FADE_SECONDS)


## Plays a sound effect by name (a file in game/audio/sounds/).
func play_sound(sound_name: String, pitch: float = 1.0) -> void:
	if _silent:
		return
	var path := SOUND_PATH % sound_name
	if not ResourceLoader.exists(path):
		push_warning("No sound named " + sound_name)
		return
	var player := _sound_players[_next_sound_player]
	_next_sound_player = (_next_sound_player + 1) % _sound_players.size()
	player.stream = load(path) as AudioStream
	player.pitch_scale = pitch
	player.play()


func _start_track(track: String) -> void:
	var stream := load(MUSIC_PATH % track) as AudioStreamWAV
	if stream == null:
		_music.stop()
		return
	# Loop the whole file (16-bit mono: two bytes a sample).
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = stream.data.size() / 2
	_music.stream = stream
	_music.volume_db = SILENT_DB
	_music.play()


func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	if button == null:
		return
	button.focus_entered.connect(_on_button_focused)
	button.pressed.connect(play_sound.bind("ui_accept"))


func _on_button_focused() -> void:
	if Time.get_ticks_msec() / 1000.0 - _last_input_time < INPUT_WINDOW:
		play_sound("ui_move")
