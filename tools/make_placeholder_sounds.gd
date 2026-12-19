# Makes the placeholder sounds and music into game/audio/. Run with:
#   npm run sounds              (keeps existing files)
#   npm run sounds -- --force   (remakes them all)
# Swap any of them by replacing the WAV with your own (same name).
extends SceneTree

const SOUND_DIR := "res://game/audio/sounds"
const MUSIC_DIR := "res://game/audio/music"

var _force := false


func _initialize() -> void:
	_force = OS.get_cmdline_user_args().has("--force")
	var sounds := SoundEffects.all()
	for sound_name: String in sounds:
		if _should_make(SOUND_DIR, sound_name):
			_save(sounds[sound_name], SOUND_DIR, sound_name)
	# Music takes a few seconds a track, so only kept files skip the work.
	var recipes := MusicTracks.recipes()
	for track_name: String in recipes:
		if _should_make(MUSIC_DIR, track_name):
			_save(MusicTracks.make(recipes[track_name]), MUSIC_DIR, track_name)
	quit()


func _should_make(folder: String, file_name: String) -> bool:
	var path := "%s/%s.wav" % [folder, file_name]
	if FileAccess.file_exists(path) and not _force:
		print("kept     ", path)
		return false
	return true


func _save(sound: Synth, folder: String, file_name: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var path := "%s/%s.wav" % [folder, file_name]
	sound.save(ProjectSettings.globalize_path(path))
	print("made     ", path)
