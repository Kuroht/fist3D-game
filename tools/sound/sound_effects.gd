# Placeholder sound effects, made with Synth. Each function returns the
# finished sound; tools/make_placeholder_sounds.gd saves them by name.
class_name SoundEffects
extends RefCounted

const SINE := Synth.Wave.SINE
const SQUARE := Synth.Wave.SQUARE
const TRIANGLE := Synth.Wave.TRIANGLE


## Every sound effect by file name.
static func all() -> Dictionary[String, Synth]:
	return {
		"ui_move": ui_move(),
		"ui_accept": ui_accept(),
		"ui_back": ui_back(),
		"hit": hit(),
		"weak_hit": weak_hit(),
		"shatter": shatter(),
		"heal": heal(),
		"knock_out": knock_out(),
		"flame": flame(),
		"bell_toll": bell_toll(),
		"victory": victory(),
		"defeat": defeat(),
		"chest": chest(),
		"coins": coins(),
		"level_up": level_up(),
		"talk": talk(),
	}


static func ui_move() -> Synth:
	var sound := Synth.new(0.05)
	sound.note(0.0, 0.05, 880.0, 0.18, SQUARE, 0.002, 0.03)
	return sound


static func ui_accept() -> Synth:
	var sound := Synth.new(0.14)
	sound.note(0.0, 0.06, 660.0, 0.2, SQUARE, 0.002, 0.03)
	sound.note(0.06, 0.08, 990.0, 0.2, SQUARE, 0.002, 0.05)
	return sound


static func ui_back() -> Synth:
	var sound := Synth.new(0.12)
	sound.note(0.0, 0.12, 520.0, 0.18, SQUARE, 0.002, 0.06, -5.0)
	return sound


## A dull thump with a crack of noise on top.
static func hit() -> Synth:
	var sound := Synth.new(0.2)
	sound.note(0.0, 0.18, 150.0, 0.55, SINE, 0.002, 0.12, -12.0)
	sound.noise_burst(0.0, 0.08, 0.3)
	return sound


## A hit on a weakness rings out higher.
static func weak_hit() -> Synth:
	var sound := hit()
	sound.samples.resize(int(0.3 * Synth.MIX_RATE))
	sound.note(0.02, 0.25, 1400.0, 0.2, TRIANGLE, 0.002, 0.2, -3.0)
	return sound


## Breaking guard: glassy shards over a crunch.
static func shatter() -> Synth:
	var sound := Synth.new(0.6)
	sound.noise_burst(0.0, 0.25, 0.3)
	sound.note(0.0, 0.2, 90.0, 0.45, SINE, 0.002, 0.15, -12.0)
	for shard: int in 6:
		sound.note(0.03 * shard, 0.3, 1800.0 + shard * 330.0, 0.12, TRIANGLE, 0.002, 0.25)
	return sound


static func heal() -> Synth:
	var sound := Synth.new(0.55)
	for step: int in 4:
		sound.note(step * 0.08, 0.3, Synth.midi_to_hz(72 + [0, 4, 7, 12][step]), 0.2, SINE, 0.01, 0.2)
	return sound


static func knock_out() -> Synth:
	var sound := Synth.new(0.6)
	sound.note(0.0, 0.55, 300.0, 0.25, SQUARE, 0.005, 0.3, -14.0)
	return sound


## Spending flames: a soft rising whoosh.
static func flame() -> Synth:
	var sound := Synth.new(0.3)
	sound.note(0.0, 0.3, 200.0, 0.15, TRIANGLE, 0.05, 0.15, 12.0)
	sound.noise_burst(0.0, 0.25, 0.12)
	return sound


## The Carillon's bell: a deep note with the uneven overtones of a real bell.
static func bell_toll() -> Synth:
	var sound := Synth.new(3.0)
	var base := 98.0
	for partial: Vector2 in [Vector2(1.0, 0.5), Vector2(2.0, 0.3), Vector2(2.4, 0.22), Vector2(3.0, 0.15), Vector2(4.2, 0.1)]:
		sound.note(0.0, 3.0, base * partial.x, partial.y, SINE, 0.005, 2.8)
	return sound


static func victory() -> Synth:
	var sound := Synth.new(1.3)
	var melody: Array[int] = [67, 72, 76, 79, 76, 79, 84]
	for step: int in melody.size():
		var length := 0.5 if step == melody.size() - 1 else 0.11
		sound.note(step * 0.11, length, Synth.midi_to_hz(melody[step]), 0.2, SQUARE, 0.005, 0.08)
	sound.note(0.66, 0.6, Synth.midi_to_hz(48), 0.3, TRIANGLE, 0.01, 0.4)
	return sound


static func defeat() -> Synth:
	var sound := Synth.new(1.6)
	var melody: Array[int] = [69, 67, 65, 64, 60]
	for step: int in melody.size():
		sound.note(step * 0.25, 0.4, Synth.midi_to_hz(melody[step]), 0.18, TRIANGLE, 0.01, 0.3)
	sound.note(1.0, 0.6, Synth.midi_to_hz(41), 0.3, SINE, 0.01, 0.5)
	return sound


## A lid creaks open, then something glints.
static func chest() -> Synth:
	var sound := Synth.new(0.7)
	sound.note(0.0, 0.25, 140.0, 0.2, SQUARE, 0.02, 0.1, 5.0)
	for step: int in 3:
		sound.note(0.25 + step * 0.07, 0.35, Synth.midi_to_hz(84 + step * 4), 0.15, SINE, 0.005, 0.3)
	return sound


## The day's takings.
static func coins() -> Synth:
	var sound := Synth.new(0.45)
	sound.note(0.0, 0.2, 1975.0, 0.15, SQUARE, 0.002, 0.15)
	sound.note(0.08, 0.35, 2637.0, 0.15, SQUARE, 0.002, 0.3)
	return sound


static func level_up() -> Synth:
	var sound := Synth.new(0.9)
	for step: int in 5:
		sound.note(step * 0.07, 0.5, Synth.midi_to_hz(67 + [0, 5, 7, 12, 17][step]), 0.16, SQUARE, 0.005, 0.3)
	return sound


## A tiny blip while dialogue types out.
static func talk() -> Synth:
	var sound := Synth.new(0.03)
	sound.note(0.0, 0.03, 600.0, 0.08, SQUARE, 0.002, 0.02)
	return sound
