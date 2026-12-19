# Placeholder music: short loops made with Synth. Each track is a chord
# progression (one chord per bar) played as a bass line, a soft pad, an
# arpeggio and, for some tracks, a simple melody and drums. Seeded, so the
# same track comes out every time.
class_name MusicTracks
extends RefCounted

const SINE := Synth.Wave.SINE
const SQUARE := Synth.Wave.SQUARE
const TRIANGLE := Synth.Wave.TRIANGLE

## Chords as semitones above the track's root note.
const MINOR := [0, 3, 7]
const MAJOR := [0, 4, 7]


## One track's recipe.
class Recipe:
	var bpm: float = 90.0
	## MIDI note of the key's root (57 = A3).
	var root: int = 57
	## Per bar: [semitones from root, chord shape].
	var bars: Array = []
	var arpeggio_wave: Synth.Wave = TRIANGLE
	var arpeggio_volume: float = 0.08
	var melody: bool = false
	var drums: bool = false
	var seed_value: int = 1


## Every track's recipe by file name (make() turns one into sound).
static func recipes() -> Dictionary[String, Recipe]:
	return {
		"title": _title(),
		"climb": _climb(),
		"battle": _battle(),
		"boss": _boss(),
		"tower": _tower(),
		"sea": _sea(),
	}


static func make(recipe: Recipe) -> Synth:
	var beat := 60.0 / recipe.bpm
	var bar_length := beat * 4.0
	var song := Synth.new(bar_length * recipe.bars.size())
	var random := RandomNumberGenerator.new()
	random.seed = recipe.seed_value
	for bar: int in recipe.bars.size():
		var start := bar * bar_length
		var chord_root: int = recipe.root + int(recipe.bars[bar][0])
		var shape: Array = recipe.bars[bar][1]
		# Bass on beats 1 and 3.
		for half: int in 2:
			song.note(start + half * beat * 2.0, beat * 1.9, Synth.midi_to_hz(chord_root - 12), 0.22, TRIANGLE, 0.01, 0.2)
		# A quiet pad holding the chord.
		for tone: int in shape:
			song.note(start, bar_length, Synth.midi_to_hz(chord_root + tone), 0.045, SINE, 0.3, 0.4)
		# Arpeggio in eighth notes.
		for step: int in 8:
			var tone: int = shape[step % shape.size()] + (12 if step >= 4 else 0)
			song.note(start + step * beat / 2.0, beat / 2.0, Synth.midi_to_hz(chord_root + 12 + tone), recipe.arpeggio_volume, recipe.arpeggio_wave, 0.005, 0.1)
		if recipe.melody:
			_add_melody(song, random, start, beat, chord_root, shape)
		if recipe.drums:
			_add_drums(song, start, beat)
	return song


# Four notes a bar, mostly chord tones, sometimes a rest.
static func _add_melody(song: Synth, random: RandomNumberGenerator, start: float, beat: float, chord_root: int, shape: Array) -> void:
	for step: int in 4:
		if random.randf() < 0.25:
			continue
		var tone: int = shape[random.randi_range(0, shape.size() - 1)]
		var length := beat * (2.0 if step % 2 == 0 and random.randf() < 0.4 else 1.0)
		song.note(start + step * beat, length * 0.95, Synth.midi_to_hz(chord_root + 24 + tone), 0.07, SQUARE, 0.01, 0.12)


# Kick on 1 and 3, a snare-ish noise on 2 and 4, soft hats on the eighths.
static func _add_drums(song: Synth, start: float, beat: float) -> void:
	for step: int in 4:
		var time := start + step * beat
		if step % 2 == 0:
			song.note(time, 0.16, 110.0, 0.35, SINE, 0.002, 0.12, -14.0)
		else:
			song.noise_burst(time, 0.12, 0.12)
	for eighth: int in 8:
		song.noise_burst(start + eighth * beat / 2.0, 0.03, 0.04)


static func _title() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 72
	recipe.root = 55
	recipe.bars = [[0, MAJOR], [-3, MINOR], [-7, MAJOR], [-5, MAJOR], [0, MAJOR], [4, MINOR], [-7, MAJOR], [-5, MAJOR]]
	recipe.arpeggio_wave = SINE
	recipe.arpeggio_volume = 0.1
	recipe.melody = true
	recipe.seed_value = 3
	return recipe


static func _climb() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 84
	recipe.root = 57
	recipe.bars = [[0, MINOR], [-4, MAJOR], [-9, MAJOR], [-2, MAJOR], [0, MINOR], [-4, MAJOR], [-7, MINOR], [-5, MAJOR]]
	recipe.seed_value = 5
	return recipe


static func _battle() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 140
	recipe.root = 52
	# Twice through, so the loop is longer (the melody differs each time).
	recipe.bars = [[0, MINOR], [0, MINOR], [-4, MAJOR], [-2, MAJOR], [0, MINOR], [3, MAJOR], [-2, MAJOR], [-1, MAJOR]]
	recipe.bars.append_array(recipe.bars.duplicate())
	recipe.arpeggio_wave = SQUARE
	recipe.arpeggio_volume = 0.05
	recipe.melody = true
	recipe.drums = true
	recipe.seed_value = 7
	return recipe


static func _boss() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 150
	recipe.root = 50
	recipe.bars = [[0, MINOR], [1, MAJOR], [0, MINOR], [-2, MAJOR], [0, MINOR], [1, MAJOR], [3, MAJOR], [-1, MAJOR]]
	recipe.bars.append_array(recipe.bars.duplicate())
	recipe.arpeggio_wave = SQUARE
	recipe.arpeggio_volume = 0.06
	recipe.melody = true
	recipe.drums = true
	recipe.seed_value = 11
	return recipe


static func _tower() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 96
	recipe.root = 60
	recipe.bars = [[0, MAJOR], [5, MAJOR], [-3, MINOR], [7, MAJOR], [0, MAJOR], [5, MAJOR], [2, MINOR], [7, MAJOR]]
	recipe.melody = true
	recipe.seed_value = 13
	return recipe


static func _sea() -> Recipe:
	var recipe := Recipe.new()
	recipe.bpm = 66
	recipe.root = 50
	recipe.bars = [[0, MINOR], [-2, MAJOR], [-4, MAJOR], [-5, MINOR], [0, MINOR], [3, MAJOR], [-2, MAJOR], [-5, MAJOR]]
	recipe.arpeggio_wave = SINE
	recipe.arpeggio_volume = 0.09
	recipe.seed_value = 17
	return recipe
