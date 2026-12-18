extends AudioStreamPlayer
## Tiny, local two-note cues. No sound assets or audio plug-ins required.
const RATE := 22050
const NOTES := {"tap":[587,740], "start":[523,659,784], "done":[659,880,987,1318], "sleep":[659,523,392], "no":[349,294], "pop":[740]}
var sounds := {}

func _ready() -> void:
	volume_db = -12
	var notes_by_key:=NOTES.duplicate()
	for tone in [294,330,349,392,440,493,523,587,659,784,880]: notes_by_key[str(tone)]=[tone]
	for cue in notes_by_key:
		var notes: Array = notes_by_key[cue]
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

func cafe_sound(cue:String) -> AudioStreamWAV:
	# Short mechanical hum, water, steam and ceramic contact, generated once.
	var len_sec:float={"grinder":1.08,"espresso":1.52,"foam":1.07,"cup":.37}[cue]
	var rng:=RandomNumberGenerator.new()
	rng.seed=54
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=RATE
	var data:=PackedByteArray()
	data.resize(2*int(RATE*len_sec))
	var filtered:=0.
	for i in data.size()/2:
		var t:=float(i)/RATE
		var noise:=rng.randf_range(-1.,1.)
		filtered=lerpf(filtered,noise,.17)
		var value:=0.
		match cue:
			"grinder": value=.22*sin(923*t+sin(32*t))+.6*filtered+.1*noise
			"espresso": value=.53*filtered+.13*sin(t*3520+sin(t*52)*7.)*pow(absf(sin(t*24)),6.)
			"foam": value=(noise-filtered)*.17+.14*filtered
			"cup": value=(sin(8354*t)+.55*sin(11964*t))*exp(-18*t)*.75
		var env:=smoothstep(0.,.025,t)*(1.-smoothstep(len_sec-.12,len_sec,t))
		data.encode_s16(2*i,clampi(int(value*env*16000),-32767,32767))
	wav.data=data
	return wav

func chime(cue: String) -> void:
	if cue in ["grinder","espresso","foam","cup"] and not sounds.has(cue):
		sounds[cue]=cafe_sound(cue)
	if sounds.has(cue):
		stream = sounds[cue]
		play()
