# A tiny synthesizer for placeholder sounds: notes with simple wave shapes
# and fade-in/out envelopes, mixed into a buffer of samples (-1 to 1), then
# saved as a 16-bit mono WAV. Swap any sound by replacing its WAV file.
class_name Synth
extends RefCounted

const MIX_RATE := 22050

enum Wave { SINE, SQUARE, TRIANGLE, NOISE }

var samples := PackedFloat32Array()
var _noise := RandomNumberGenerator.new()


func _init(seconds: float) -> void:
	samples.resize(int(seconds * MIX_RATE))
	_noise.seed = 7


## Frequency of a MIDI note number (69 = A4 = 440 Hz).
static func midi_to_hz(note: float) -> float:
	return 440.0 * pow(2.0, (note - 69.0) / 12.0)


## Adds one note. `slide` bends the pitch by that many semitones over the note.
## `attack` and `release` are fade times in seconds.
func note(start: float, length: float, hz: float, volume: float, wave: Wave, attack: float = 0.01, release: float = 0.08, slide: float = 0.0) -> void:
	var first := int(start * MIX_RATE)
	var count := int(length * MIX_RATE)
	var phase := 0.0
	for offset: int in count:
		var index := first + offset
		if index < 0 or index >= samples.size():
			continue
		var time := offset / float(MIX_RATE)
		var bend := pow(2.0, slide * time / length / 12.0)
		phase += hz * bend / MIX_RATE
		var envelope := minf(1.0, time / maxf(attack, 0.001)) * minf(1.0, (length - time) / maxf(release, 0.001))
		samples[index] += _wave_value(wave, phase) * volume * maxf(envelope, 0.0)


## A short burst of noise that fades out (hits, footsteps, breaking).
func noise_burst(start: float, length: float, volume: float) -> void:
	note(start, length, 1.0, volume, Wave.NOISE, 0.002, length)


func _wave_value(wave: Wave, phase: float) -> float:
	var cycle := phase - floorf(phase)
	match wave:
		Wave.SQUARE:
			return 1.0 if cycle < 0.5 else -1.0
		Wave.TRIANGLE:
			return 4.0 * absf(cycle - 0.5) - 1.0
		Wave.NOISE:
			return _noise.randf_range(-1.0, 1.0)
	return sin(TAU * cycle)


## Saves the buffer as a WAV file (clipped to -1..1).
func save(path: String) -> void:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for index: int in samples.size():
		data.encode_s16(index * 2, int(clampf(samples[index], -1.0, 1.0) * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	stream.save_to_wav(path)
