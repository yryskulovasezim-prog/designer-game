class_name Sfx
extends Node

## Procedurally generated sound effects + a soft looping ambient pad.
## No audio files needed — everything is synthesised into AudioStreamWAV.

const RATE := 22050

var _streams: Dictionary = {}
var _pool: Array = []
var _music: AudioStreamPlayer
var _idx := 0

func _ready() -> void:
	_streams["click"] = _gen([784.0], 0.06, 0.30)
	_streams["place"] = _gen([659.3, 987.8], 0.075, 0.32)
	_streams["pickup"] = _gen([523.3, 784.0], 0.06, 0.28)
	_streams["rotate"] = _gen([440.0, 587.3], 0.05, 0.22)
	_streams["error"] = _gen([233.1, 185.0], 0.12, 0.30)
	_streams["coin"] = _gen([1046.5, 1568.0], 0.075, 0.30)
	_streams["unlock"] = _gen([523.3, 659.3, 784.0, 1046.5], 0.09, 0.30)
	_streams["complete"] = _gen([523.3, 659.3, 784.0], 0.13, 0.34)
	_streams["buy"] = _gen([392.0, 523.3, 659.3, 880.0], 0.08, 0.30)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -6.0
		add_child(p)
		_pool.append(p)

	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	_music.volume_db = -24.0
	_music.stream = _pad()
	add_child(_music)
	_music.play()

func play(sname: String, pitch := 1.0) -> void:
	if not _streams.has(sname):
		return
	var p: AudioStreamPlayer = _pool[_idx]
	_idx = (_idx + 1) % _pool.size()
	p.stream = _streams[sname]
	p.pitch_scale = pitch
	p.play()

func _envelope(x: float, atk := 0.06, rel := 1.4) -> float:
	var a := minf(x / atk, 1.0)
	var r := pow(maxf(1.0 - x, 0.0), rel)
	return a * r

func _gen(freqs: Array, note_len: float, amp: float, harmonic := 0.35) -> AudioStreamWAV:
	var total := int(RATE * note_len * freqs.size())
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in range(total):
		var t := float(i) / RATE
		var idx := int(t / note_len)
		if idx >= freqs.size():
			idx = freqs.size() - 1
		var local := t - idx * note_len
		var f: float = freqs[idx]
		var env := _envelope(local / note_len)
		var s := sin(TAU * f * local) * (1.0 - harmonic) + sin(TAU * f * 2.0 * local) * harmonic
		var v := int(clampf(s * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w

func _pad() -> AudioStreamWAV:
	var notes := [261.6, 392.0, 329.6, 523.3, 392.0, 329.6, 261.6, 440.0]
	var note_len := 1.1
	var total := int(RATE * note_len * notes.size())
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in range(total):
		var t := float(i) / RATE
		var idx := int(t / note_len)
		if idx >= notes.size():
			idx = notes.size() - 1
		var local := t - idx * note_len
		var x := local / note_len
		var f: float = notes[idx]
		var env := minf(x / 0.25, 1.0) * minf((1.0 - x) / 0.35, 1.0)
		var s := (sin(TAU * f * local) + 0.5 * sin(TAU * f * 0.5 * local)) * 0.5
		var v := int(clampf(s * env * 0.22, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = total
	return w