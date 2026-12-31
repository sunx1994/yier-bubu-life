extends "res://scripts/flat_view.gd"
## Same camera, furniture, lighting and action cut-ins as the original flat.
const FRAME := SIZE * 3.47 / 3.285
const FOOT := .936
const LABELS := {"greet_pair":"打招呼","embrace":"抱一下","stop_pair":"取消",
	"holding":"抱抱中","to_yier":"切回一二"}
const Pose = preload("res://scripts/morning/pose.gd")

var pose := Pose.new()

func caption(id: String, l) -> String:
	if id in LABELS: return LABELS[id]
	return super.caption(id,l)

func marker(c,id:String) -> Vector2:
	if id=="event" and c.memories.print_image: return Vector2(782,179)
	return super.marker(c,id)

# Returning home unlocks evening activities even on a short daytime outing.
func night_light(l) -> bool:
	return l.place=="night" and l.minutes>=18*60

func backdrop(c,night:bool,tint:=Color.WHITE) -> void:
	c.draw_texture_rect(c.tex("flat/night" if night else "flat/day"),c.SCREEN,false,tint)

func focus_bounds(origin:Vector2,zoom:float) -> Vector2:
	return origin.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO)

func draw(c) -> void:
	if not c.together():
		super.draw(c)
		return
	var night := night_light(c.life)
	var base := "flat/night" if night else "flat/day"
	var hugging: bool = c.phase == c.Phase.HUG
	var center := (screen(c.bubu)+screen(c.room_pos))*.5
	if hugging:
		var ease := smoothstep(0,.91,minf(c.gesture,c.LENGTH-c.gesture))
		var zoom := 1.+ease*.82
		var origin := (Vector2(640,429)-center)*ease + center*(1.-zoom)
		origin = focus_bounds(origin,zoom)
		c.lens = Transform2D(0,Vector2.ONE*zoom,0,origin)
		c.local_frame()
	backdrop(c,night)
	decorate(c,night,false)
	kitchen(c,night)
	guest(c)
	if c.has_method("draw_companion"): c.draw_companion(base,night)
	if hugging:
		embrace(c,center,night)
		occlude(c,base,night,(c.room_pos+c.bubu)*.5)
		c.lens = Transform2D.IDENTITY
		c.local_frame()
	else:
		var brown_first: bool = screen(c.bubu).y < screen(c.room_pos).y
		for brown in [brown_first,not brown_first]:
			if brown: partner(c,night)
			else: avatar(c,night)
			occlude(c,base,night,c.bubu if brown else c.room_pos)
	if c.available(): prompts(c)

func prompts(c) -> void:
	if c.phase == c.Phase.FREE:
		actions(c)
		var other := screen(c.room_pos if c.lead_bubu else c.bubu)
		# Preserve the small action badges even with a bear standing in front of furniture.
		var rect := Rect2(other-Vector2(37,106),Vector2(74,100))
		if c.hit(rect,"greet_pair"): c.icon("heart",other-Vector2(0,126),.92)
		for id in options(c.life):
			var at := marker(c,id)
			if rect.has_point(at): c.hit(Rect2(at-Vector2(18,18),Vector2(36,36)),id)
		if c.lead_bubu and c.path.cursor<c.path.route.size():
			c.draw_arc(screen(c.path.route[-1]),10,0,TAU,24,c.CREAM,2,true)
		if c.switched > 0:
			var feet := screen(c.bubu if c.lead_bubu else c.room_pos)
			c.local_frame(feet,0,Vector2(1,.30))
			c.draw_arc(Vector2.ZERO,44+3*sin(c.elapsed*8),0,TAU,48,c.GOLD,5,true)
			c.local_frame()
		controls(c)
	elif c.phase == c.Phase.ASK:
		c.chip(Vector2(577,555),"embrace","抱一下","heart",true,false)
		c.chip(Vector2(712,555),"stop_pair","取消","close",false,false)
	elif c.phase == c.Phase.WALK:
		c.chip(Vector2(640,555),"stop_pair","取消","close",false,false)

func occlude(c, base: String, night: bool, feet: Vector2) -> void:
	# The original two mask passes read room_pos. Scope that substitution to drawing only.
	var previous: Vector2 = c.room_pos
	c.room_pos = feet
	foreground(c,base)
	decorate(c,night,true)
	c.room_pos = previous

func partner(c, night: bool) -> void:
	var feet := screen(c.bubu)
	var shot: Dictionary = pose.sample(c)
	var shade: Vector2 = pose.shadow_size(c)
	c.shadow(feet+Vector2(0,-2),shade.x,shade.y,.48)
	c.image_at("morning/"+shot.frame,feet+Vector2(0,shot.bob),FRAME,FOOT,shot.flip,0,Color("edc9b9") if night else Color.WHITE)

func embrace(c, center: Vector2, night: bool) -> void:
	var at := minf(c.gesture,c.LENGTH-c.gesture)
	var frame := mini(22,roundi(22*at/c.TURN))
	var gap := 49.5-26*smoothstep(5,16,frame)-2*smoothstep(15,22,frame)
	for side in [-1,1]: c.shadow(center+Vector2(side*gap,-2),85,22,.46)
	c.local_frame(center,0,Vector2(-1 if c.bubu.x>c.room_pos.x else 1,1))
	c.daily.frame(c,"morning/hug%02d"%frame,Rect2(-FRAME,-FRAME*FOOT,2*FRAME,FRAME),
		Color("edc9b9") if night else Color.WHITE)
	c.local_frame()
	var love := smoothstep(.79,1.1,at)
	if love>.01:
		c.icon("heart",center-Vector2(0,122+14*love+2*sin(c.gesture*6)),love*(.86+.09*sin(c.gesture*9)))

func portrait(c, brown: bool, center: Vector2, radius: float) -> void:
	c.disk(center,radius,Color("f3d2a4") if brown else Color("f6d79d"),Color("ab805e"),2.2)
	var key := "morning/front" if brown else "bear/front"
	var face_uv := Rect2(46,10,196,176) if brown else Rect2(32,0,256,242)
	var portrait_rect := Rect2(center-Vector2(radius*0.92,radius*0.98),Vector2(radius*1.84,radius*1.78))
	var inner: Rect2 = face_uv.intersection(Rect2(0,0,c.tex(key).get_width(),c.tex(key).get_height()))
	var factor := portrait_rect.size/face_uv.size
	c.draw_texture_rect_region(c.tex(key),Rect2(portrait_rect.position+(inner.position-face_uv.position)*factor,inner.size*factor),inner)

func controls(c) -> void:
	# Keep the original click targets used by the Stage A playthrough.
	c.paper(Rect2(404,528,472,58),28)
	for brown in [false,true]:
		var r := Rect2(417 if not brown else 531,537,110,42)
		var active: bool = brown == c.lead_bubu
		var hot: bool = c.hit(r,"to_bubu" if brown else "to_yier")
		if active or hot:
			c.box(r,21,c.GOLD if active else Color("ffe7b8"),c.INK if active else Color("c9a57a"),1.6)
		var p := r.get_center()
		portrait(c,brown,p+Vector2(-28,0),16)
		c.text_at("布布" if brown else "一二",p+Vector2(16,-6 if active else 0),18,c.INK)
		if active:
			c.text_at("主控",p+Vector2(16,11),12,Color("8a5a28"))
	c.text_at("Tab 换人 · 点同伴",Vector2(748,558),16,c.FAINT)

func header(c) -> void:
	if not c.available() or (c.phase == c.Phase.FREE and not c.lead_bubu):
		super.header(c)
		return
	var tip := "点一二，和她抱一下"
	if c.phase == c.Phase.WALK: tip = "走近一点…"
	elif c.phase == c.Phase.ASK: tip = "要抱一下吗？"
	elif c.phase == c.Phase.HUG: tip = "早安，布布"
	elif c.note_time>0: tip = c.note
	var width := maxf(305,c.face.get_string_size(tip,0,-1,17).x+148)
	c.box(Rect2(640-width*.5,20,width,47),23,Color("142d40de"),Color("f5d8a774"),1.5)
	c.icon("heart",Vector2(669-width*.5,43),.82)
	c.text_at("布布" if c.lead_bubu else "一二",Vector2(715-width*.5,43),18,Color("ffdb94"))
	c.stroke([Vector2(751-width*.5,31),Vector2(751-width*.5,56)],Color("fff1d770"),1)
	c.text_at(tip,Vector2(696,43),17,c.CREAM)
