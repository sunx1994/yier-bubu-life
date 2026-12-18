extends RefCounted
## Shot timing lives here. Gameplay stays in Life, including the final reward.
const Life = preload("res://scripts/life.gd")
const KEYFRAMES := 24
const WORK_TIME := 3.0
const FPS := 12
const IN_FRAME := 7
const OUT_FRAME := IN_FRAME + KEYFRAMES
var frames: Array[Texture2D] = []
var target_time := 0
var target_stats: Array = []
var key_sound := AudioStreamPlayer.new()
var knocks: Array[AudioStreamWAV] = []

func setup(host: Node) -> void:
	host.add_child(key_sound)
	key_sound.volume_db = -13.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 34
	for freq in [534.0,690.0]:
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var data := PackedByteArray()
		data.resize(3200)
		for i in 1600:
			var t := i/22050.0
			var attack := sin(TAU*t*freq)*exp(-110.0*t)
			var tick := rng.randf_range(-1,1)*exp(-235*t)
			var release := sin(TAU*t*1220)*exp(-200*absf(t-0.033))
			data.encode_s16(i*2,int(7500*(attack+tick+release*0.52)))
		wav.data = data
		knocks.append(wav)

func stage_work(life: Life) -> void:
	# Preview only. No progress, wages or story transitions are written mid-shot.
	var forecast := Life.new()
	forecast.place = "office"
	forecast.flags = life.flags.duplicate()
	forecast.minutes = life.minutes
	forecast.needs = life.needs.duplicate()
	forecast.work = life.work
	forecast.job = life.job_index()
	forecast.execute("work")
	target_time = forecast.minutes
	target_stats = forecast.needs
	load_work_frames()

func load_work_frames() -> void:
	if not frames.is_empty(): return
	for i in KEYFRAMES:
		var path := "res://assets/shots/work_%04d.jpg" % (i+1)
		if not ResourceLoader.exists(path):
			frames.clear()
			return
		frames.append(load(path))

func release() -> void:
	frames.clear()

func key_tap(t0: float, t1: float) -> void:
	var f := int(t1*FPS)
	if int(t0*FPS) == f or f%2 != 0 or f%KEYFRAMES>14: return
	key_sound.stream = knocks[(f/2)%2]
	key_sound.play()

func progress(seconds: float) -> float:
	return smoothstep(0.12, WORK_TIME-0.15, seconds)

func work_clock(start: int, seconds: float) -> String:
	var m := roundi(lerpf(start,target_time,progress(seconds)))
	return "%02d:%02d" % [m/60,m%60]

func cutaway(c, seconds: float) -> bool:
	var f := int(seconds*FPS)
	if frames.is_empty() or f < IN_FRAME or f >= OUT_FRAME: return false
	# The close camera and wide sprite use the exact same pose at a given time.
	var frame := f%KEYFRAMES
	c.draw_texture_rect(frames[frame],c.SCREEN,false)
	c.clothes("close/%02d"%frame,c.SCREEN,Rect2(0,0,1088,612))
	# A thought appears as the bear comes up for air, never over the hands.
	if f>=15 and f<=29:
		var u := smoothstep(1.25,1.48,seconds)*(1.0-smoothstep(2.3,2.5,seconds))
		var p := Vector2(916,112+14*(1.0-u))
		c.disk(p+Vector2(-59,63),5,c.CREAM,c.INK,2.5)
		c.disk(p+Vector2(-43,51),9,c.CREAM,c.INK,2.5)
		c.box(Rect2(p-Vector2(73,41),Vector2(146,82)),39,c.CREAM,c.INK,3,4)
		var tired: bool = c.life.needs[1]<55
		c.icon("cup" if tired else "pc",p-Vector2(0,12),1.19)
		c.text_at("想喝咖啡" if tired else Life.SHIFTS[c.life.job_index()].thought[c.life.work],p+Vector2(0,19),18)

	return true

func bed_action(c, action: String, t: float, bed: Sprite2D, rug: Vector2, start: Vector2) -> void:
	var side := 320.0*bed.scale.x
	var p := bed.position
	var rot := bed.rotation
	var tint := Color.WHITE
	var lift := 0.0
	var frame := 0
	var clip := "rise"
	match action:
		"snooze":
			frame = roundi(4.0*sin(PI*t))
		"wake":
			# Rise first. The hop starts only once the paws are off the duvet.
			var f := minf(t*40,39.99)
			clip = "rise" if f<20 else "stretch"
			frame = int(f)%20
			var u := smoothstep(9.0,17.0,f)
			p = p.lerp(rug,u)
			lift = 26*sin(PI*u)
			rot *= 1.0-smoothstep(1.0,7.0,f)
			side = lerpf(side,126,u)
		"sleep":
			clip = "flop"
			frame = mini(19,int(t*20))
			var u := smoothstep(4.0,13.0,20*t)
			p = start.lerp(p,u)
			lift = 34*sin(PI*u)
			rot *= smoothstep(7.0,13.0,20*t)
			side = lerpf(126,side,u)
			tint = Color(0.91,0.79,0.75)
	var contact := clampf(rot/0.075,0,1)
	c.shadow(p+Vector2(5,-17*contact),88+57*contact,22+16*contact,0.41-lift*0.004)
	c.bear_frame("motion/%s/%02d" % [clip,frame],p-Vector2(0,lift),side,0.9375,false,rot,tint)
