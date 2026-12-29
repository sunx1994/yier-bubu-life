extends "res://scripts/bear3d_lab/kitchen/room.gd"
const Layout = preload("res://scripts/bear3d_lab/home/layout.gd")
const START := [Vector3(21,0,3.7),Vector3(23.55,0,3.7)]
const FOYER := [Vector3(9.25,0,-1.68),Vector3(11.88,0,-1.68)]
const ACTION := {"wash":"洗漱","out":"出门","visit":"邀请朋友","relax":"沙发小憩","play":"玩电脑","read":"看书","bath":"泡澡","sleep":"睡觉"}
var suite := Layout.new()
var solo := false
var seated := false
var stand := Vector3.ZERO

func _ready() -> void:
	super._ready()
	add_child(suite)
	suite.build(interior)
	nav = Navigation.new(Layout.Bounds,interior.solids,[])

func enter(c) -> void:
	seated = false
	solo = not c.district.day_state.together
	super.enter(c)
	if not c.life.flags.has("kitchen8"):
		var spawn := FOYER if c.life.place=="night" else START
		for i in 2: actors[i].position = spawn[i]
		view = 0
	for light in suite.lamps:
		light.light_energy = 0.62 if c.life.minutes>=1080 else 0.12
	sync_company(c)
	focus = actors[lead].position
	advance(c,0,Vector3.ZERO)

func sync_company(c) -> void:
	var d = c.district.day_state
	solo = not d.together or d.meet_at>=0 or d.bubu.activity not in d.IDLE
	actors[1].visible = not solo
	if solo:
		lead = 0
		if holder==1: holder=0
		if interior.extras.cup_bearer==1: interior.extras.reset(self)

func _move(motion: Vector3) -> void:
	if solo:
		actors[0].position = nav.slide(actors[0].position,actors[0].position+motion,RADIUS)
	else:
		super._move(motion)

func valid_pair(a: Vector3,b: Vector3) -> bool:
	if solo: return nav.project(a,RADIUS).is_equal_approx(a)
	return super.valid_pair(a,b)

func can_pass() -> bool:
	if solo or not super.can_pass(): return false
	# A thin wall may separate nearby hands.
	return nav.slide(actors[0].position,actors[1].position,RADIUS).is_equal_approx(actors[1].position)

func area(p: Vector3) -> String:
	if p.x>16: return "卧室"
	if p.x<6.6 and p.z<4.2: return "厨房"
	if p.x<2.2: return "浴室"
	return "客厅"

func nearest() -> String:
	var p := actors[lead].position
	if area(p)=="厨房": return super.nearest()
	var best := 1.68
	var id := ""
	for key in Layout.SPOTS:
		var target: Vector3 = Layout.SPOTS[key]
		var distance := p.distance_to(target)
		if distance<best and area(target)==area(p):
			id = key
			best = distance
	return id

func action_for(c,id: String) -> String:
	return "event" if id=="visit" and c.life.place=="home" else id

func allowed(c,id: String) -> bool:
	if id=="wash" and c.life.flags.has("wash"): return false
	return action_for(c,id) in c.flat.options(c.life)

func use(c) -> void:
	var id := nearest()
	if not Layout.SPOTS.has(id):
		super.use(c)
		return
	if not allowed(c,id):
		if id=="out" and c.life.place=="home": say("先去左下方浴室洗漱")
		elif id=="read" and not c.life.shelf and c.life.library.is_empty(): say("有藏书或买了书架后可阅读")
		else: say("现在不用"+ACTION[id]+"了")
		return
	if id in ["out","sleep"]:
		c.leave_kitchen()
		c.commit(id)
		return
	if holder==lead or interior.extras.cup_bearer==lead:
		say("先放下手里的东西")
		return
	if id=="read" and not c.life.library.is_empty():
		# Preserve book selection, paging and the original once-a-day reward.
		c.leave_kitchen()
		c.store.show_panel(c,"library")
		c.entering = true
		return
	actors[lead].rotation.y = 0 if id=="play" else -PI/2 if id=="bath" else PI
	c.commit(action_for(c,id))
	say(c.note)
	c.play_cue("done")
	busy = 0.68
	if id=="relax":
		seated = true
		stand = actors[lead].position
		busy = 1.7

func advance(c,delta: float,direction: Vector3,running := false) -> void:
	var active := actors[lead]
	if seated:
		active.position = stand
		if busy<=delta:
			seated = false
			active.set_pose("rest")
	super.advance(c,delta,direction,running)
	if seated:
		active.set_pose("sit")
		active.seat_to(Vector3(11.7,1.05,4.14),0)
	interior.walls[2].hide()

func _camera(delta: float) -> void:
	focus = focus.lerp(actors[lead].position,1-exp(-8*delta))
	var overview := view==2
	var center := Vector3(9.4,0.7,4.2) if overview else focus+Vector3.UP*1.18
	var tilt := 1.05 if overview else clampf(pitch+0.19,0.52,1.28)
	var distance := 36.0 if overview else (7.8 if view==1 else 13.2)*zoom
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL if overview else Camera3D.PROJECTION_PERSPECTIVE
	cam.size = 22.2*zoom
	cam.fov = 47
	cam.position = center + Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,yaw)*distance
	cam.look_at(center)
	suite.cutaway(cam.position,center,overview)
