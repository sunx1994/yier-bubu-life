extends RefCounted
## Off-line rendering in the same PCM format as sounds.gd. Both the hit chart
## and the two bears' vowel voices use the beat grid below.
const RATE := 22050
const TITLE := ["晚风留一盏灯","云朵邮局"]
const BEAT := [.5,.625]
const TEXT := [
	["街灯眨眨眼","小路弯呀弯","你把麦递给我","晚风也来伴唱","留一盏灯等你","我们慢慢回家"],
	["白云贴邮票","飘到你窗口","信封装着海风","还有一颗星星","说好明天见呀","再牵一次手吧"]]
const MELODY := [
	[64,67,69,67,62,64,67,0,69,72,71,67,65,64,62,0,67,69,72,76,74,71,72,0],
	[67,71,74,71,69,66,62,0,64,67,71,69,67,62,64,0,69,71,74,76,71,69,67,0]]
const BASS := [[48,43,45,41,48,43,41,48],[43,50,40,45,48,47,50,43]]
const COUNT := 32

static func singer(beat:float,lead:int) -> int:
	if beat<4. or beat>=28.: return -1
	if beat>=20.: return 2
	return (lead+int(beat/4.)-1)%2

static func render(song:int,lead:int) -> AudioStreamWAV:
	var seconds:float = BEAT[song]
	var stride := roundi(RATE*seconds)
	var bytes := PackedByteArray()
	bytes.resize(roundi(RATE*COUNT*seconds)*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 831
	var tail := 0.
	var samples := {}
	for i in COUNT:
		var base:int = BASS[song][i/4]
		var note:int = MELODY[song][i-4] if i>=4 and i<28 else 0
		var who := singer(i,lead)
		var long := i%8==2 and i>4
		var n := 2 if long else 1
		var key := Vector3i(note,who,n)
		# Render each syllable once. The long notes occupy the following rest.
		if note and not samples.has(key):
			var voice := PackedFloat32Array()
			voice.resize(stride*n)
			for j in voice.size():
				var t := float(j)/RATE
				var a := TAU*440.*pow(2.,(note-69)/12.)*(t-.004*exp(-t*38.)+.00018*sin(t*33.))
				var env := minf(1.,t*33.)*smoothstep(seconds*n-.028,seconds*n-.19,t)
				var hi := sin(a)+.28*sin(2.*a)+.16*sin(3.*a)
				var low := sin(.5*a)+.45*sin(a)+.15*sin(1.5*a)
				voice[j] = env*(hi if who==0 else (low if who==1 else .65*(low+hi)))
			samples[key] = voice
		var hz := TAU*440.*pow(2.,(base-69)/12.)
		var pluck:float = hz*[4.,6.,8.,6.][i%4]
		var start := roundi(i*seconds*RATE)
		for j in range(roundi((i+1)*seconds*RATE)-start):
			var t := float(j)/RATE
			var pulse := .16*sin(hz*t)*exp(-5.*t)*minf(1.,t*90.)
			pulse += .15*sin(pluck*t+.32*sin(2.*pluck*t))*exp(-10.*t)
			var noise := rng.randf_range(-1.,1.)
			pulse += .064*noise*exp(-90.*absf(t-seconds*.5))
			if i%2==0: pulse += .28*sin(345.*t+13.*(1.-exp(-50.*t)))*exp(-16.*t)
			else: pulse += .145*noise*exp(-25.*t)
			if note: pulse += .31*float(samples[key][mini(j,stride-1)])
			elif i>=4 and i<28:
				pulse += .31*float(samples[Vector3i(MELODY[song][i-5],who,2)][stride+mini(j,stride-1)])
			tail = .26*tail+.74*pulse
			bytes.encode_s16((start+j)*2,clampi(roundi(29500.*tail),-32767,32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	return wav
