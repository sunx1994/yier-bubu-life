extends AudioStreamPlayer
## Tiny, local two-note cues. No sound assets or audio plug-ins required.
const RATE := 22050
const NOTES := {"tap":[587,740], "start":[523,659,784], "done":[659,880,987,1318], "sleep":[659,523,392], "no":[349,294], "pop":[740]}
var sounds := {}

func _ready() -> void:
	volume_db = -12
	for cue in NOTES:
		var notes: Array = NOTES[cue]
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = RATE
		var data := PackedByteArray()
		data.resize(2 * int(RATE * (notes.size()*0.09 + 0.17)))
		for i in range(data.size()/2):
			var value := 0.0
			for j in notes.size():
				var t := i / float(RATE) - j * 0.09
				if t < 0.0: break
				var phase: float = TAU * notes[j] * t
				value += (sin(phase) + sin(phase*2)*0.15) * minf(t*150,1.0) * exp(-20*t)
			data.encode_s16(i*2,int(value*13500))
		wav.data = data
		sounds[cue] = wav

func chime(cue: String) -> void:
	if sounds.has(cue):
		stream = sounds[cue]
		play()
