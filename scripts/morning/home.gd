extends "res://scripts/game.gd"
## Shared 2D home. Life and room_pos always belong to Yier.

const PairView = preload("res://scripts/morning/terrace/view.gd")
const Evening = preload("res://scripts/morning/night/evening.gd")
var evening := Evening.new()
const Breakfast = preload("res://scripts/morning/breakfast.gd")
const Album = preload("res://scripts/morning/memory/album.gd")
const PairPhone = preload("res://scripts/morning/memory/phone.gd")
var memories := Album.new()
var album := "user://morning/river"
var breakfast := Breakfast.new()
const Indoor = preload("res://scripts/indoor.gd")
const SOFA := Vector2(5.875, 5.375)
const GAP := Vector2(1.5, -0.25)
const REACH := 1.92
const TURN := 1.1
const HOLD := 1.05
const LENGTH := 2 * TURN + HOLD
enum Phase { FREE, ASK, WALK, HUG, OFFER, PASS, MEAL, EXIT, BEDSIDE }

var phase := Phase.FREE
var bubu := Evening.BEDSIDE
var lead_bubu := false
var path := Indoor.new()
var stepping := false
var stride := 0.0
var direction := 0
var right := false
var gesture := 0.0
var cancel_after := 0.0
var switched := 0.0
var wait_release := false
var warmup: Array[String] = []

func _ready() -> void:
	if testing and album.begins_with("user://"): album = ""
	flat = PairView.new()
	# A fresh, in-memory morning. Skip the original load while retaining normal controls.
	var was_testing := testing
	testing = true
	super._ready()
	testing = was_testing
	life.phone_preview = testing
	path.grid = flat.grid
	path.steering_angle = Flat.YAW
	for name_key in ["front","blink","look1","look2","look3","look4"]: warmup.append(name_key)
	for key in ["walk","down","back"]:
		for frame in (8 if key == "walk" else 4): warmup.append(key+str(frame))
	for frame in 23: warmup.append("hug%02d" % frame)
	for frame in 12: warmup.append("breakfast/pass%02d" % frame)
	for frame in 10:
		for who in ["bubu","yier"]: warmup.append("breakfast/"+who+str(frame))
	for frame in range(1,12): warmup.push_front("night/rise%02d" % (12-frame))
	for frame in 25: warmup.push_front("night/bed%02d" % frame)

func _process(delta: float) -> void:
	if life.place in ["home","night","bed"] and memories.directory!=album:
		memories.restore(album)
	# Spread uploads over the original wake-up sequence, before either bear can move.
	if not warmup.is_empty(): tex("morning/"+warmup.pop_front())
	var waking := animation=="wake"
	super._process(delta)
	if waking and animation=="" and life.place=="home":
		room_pos = Evening.landing(life,false)
		evening.shared_bed = false

func save() -> void:
	# The classic save hook runs mid-action. The pair scene saves after both bears settle.
	pass

func together() -> bool:
	return life.place in ["home","night"] and animation not in ["wake","sleep","snooze"]

func available() -> bool:
	return together() and timer <= 0 and not paused and phone.page == "" and life.panel == ""

func near() -> bool:
	return room_pos.distance_to(bubu) <= REACH and clear_between(room_pos, bubu)

func clear_between(a: Vector2, b: Vector2) -> bool:
	var count := maxi(1, ceili(a.distance_to(b)*Indoor.GRID*2))
	for i in count+1:
		if not flat.can_stand(a.lerp(b, float(i)/count)): return false
	return true

func stop_pair() -> void:
	breakfast.arrival = ""
	stop_route()
	path.clear()
	stepping = false
	wait_release = true
	gesture = 0.0
	phase = Phase.FREE

func switch_to(brown: bool) -> void:
	if brown == lead_bubu: return
	stop_pair()
	lead_bubu = brown
	switched = 1.25
	note_time = 0
	play_cue("tap")

func ask() -> void:
	if breakfast.carrying(life):
		message("先把鸡蛋放好，腾出手再抱吧。")
		return
	stop_pair()
	phase = Phase.ASK
	note_time = 0
	play_cue("pop")

func meet() -> void:
	if phase != Phase.ASK: return
	var partner := room_pos if lead_bubu else bubu
	var player := bubu if lead_bubu else room_pos
	var origin := Vector2(flat.cell(partner))/Indoor.GRID
	var toward := 1 if player.x > partner.x else -1
	# First try the partner's current spot. A doorway may need a small sidestep.
	# Both paths have to exist, and the entire short final step must stay on clear floor.
	for offset in [Vector2.ZERO,Vector2(.25,0),Vector2(-.25,0),Vector2(0,.375),
			Vector2(0,-.375),Vector2(.5,.375),Vector2(-.5,.375),Vector2(0,.75),Vector2(0,-.75)]:
		for side in [toward,-toward]:
			var target: Vector2 = origin+offset
			var other: Vector2 = target+side*GAP
			if not clear_between(target, other): continue
			if not flat.plan(room_pos, target if lead_bubu else other): continue
			if not path.plan(bubu, other if lead_bubu else target): continue
			phase = Phase.WALK
			cancel_after = elapsed+.25
			switched = 0
			play_cue("tap")
			return
	stop_pair()
	message("这儿有点挤，换块空地再抱吧。")

func axes() -> Vector2:
	if testing: return Vector2.ZERO
	return Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
		-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))

func walk_room(delta: float, input_dir := Vector2.ZERO) -> void:
	if not together():
		super.walk_room(delta,input_dir)
		return
	switched = maxf(0,switched-delta)
	if phase in [Phase.ASK,Phase.OFFER,Phase.MEAL,Phase.EXIT,Phase.BEDSIDE]: return
	if phase == Phase.PASS:
		gesture += delta
		if gesture >= Breakfast.PASS_SECONDS: breakfast.finish_pass(self)
		return
	if phase == Phase.HUG:
		gesture += delta
		if gesture >= LENGTH:
			stop_pair()
			evening.after_hug(self)
		return
	if not testing: input_dir = axes()
	if wait_release:
		wait_release = input_dir != Vector2.ZERO
		if wait_release and phase != Phase.WALK: return
	if phase == Phase.FREE and not lead_bubu:
		if input_dir != Vector2.ZERO and !clear_step(room_pos,input_dir,bubu,delta):
			stop_route()
			return
		super.walk_room(delta,input_dir)
		return
	var old := bubu
	if phase == Phase.WALK:
		var start := room_pos
		room_pos = flat.advance(room_pos,delta)
		var diff := Flat.screen(room_pos)-Flat.screen(start)
		walking = diff.length() > .01
		if walking:
			facing_right = diff.x > 0
			vertical = int(signf(diff.y)) if absf(diff.y)>absf(diff.x) else 0
			step_phase = fmod(step_phase+diff.length()/10.,8.)
		if room_pos.distance_to(Flat.SPOTS.fridge)>1.2: flat.door_open = false
		bubu = path.advance(bubu,delta)
		if path.cursor >= path.route.size() and flat.cursor >= flat.route.size():
			var target := breakfast.arrival
			stop_pair()
			if not evening.arrive(self,target): breakfast.arrive(self,target)
			return
	elif input_dir != Vector2.ZERO:
		path.clear()
		if clear_step(bubu,input_dir,room_pos,delta): bubu = path.manual(bubu,input_dir,delta)
	else:
		bubu = path.advance(bubu,delta)
	if lead_bubu and bubu.distance_to(Flat.SPOTS.fridge)>1.2: flat.door_open = false
	var motion := Flat.screen(bubu)-Flat.screen(old)
	stepping = motion.length()>.01
	if stepping:
		right = motion.x > 0
		direction = int(signf(motion.y)) if absf(motion.y)>absf(motion.x) else 0
		stride = fmod(stride+motion.length()/10.,8.)

func suggested() -> String:
	if life.place=="bed" and timer<=0: return "wake_pair"
	if available():
		var extra := breakfast.suggested(self)
		if extra!="": return extra
		if phase == Phase.BEDSIDE: return "night_tuck"
		if phase == Phase.ASK: return "embrace"
		if phase == Phase.WALK: return "stop_pair"
		if phase == Phase.HUG: return "holding"
		# Landing together shouldn't turn the normal first E (wash) into a hug.
		if life.place=="home" and not lead_bubu and not life.flags.has("wash") \
				and room_pos==Evening.landing(life,false) and bubu==Evening.landing(life,true):
			return "wash"
		if near(): return "greet_pair"
		if lead_bubu: return "to_yier"
	return super.suggested()

func _input(event: InputEvent) -> void:
	if not available():
		super._input(event)
		return
	var press: bool = event is InputEventKey and event.pressed and not event.echo
	var tap: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not press and not tap: return
	var id := button_id(event.position) if tap else ""
	if press:
		match event.keycode:
			KEY_F2,KEY_F3:
				breakfast.remember(self,event.keycode==KEY_F3)
				return
			KEY_TAB: id = "to_yier" if lead_bubu else "to_bubu"
			KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER: id = suggested()
			KEY_ESCAPE: id = "pause" if phase == Phase.FREE else "stop_pair"
			KEY_P: id = "phone"
	if phase == Phase.BEDSIDE and id not in ["mute","pause"]:
		if id!="night_tuck" or tap or elapsed>=cancel_after: evening.request(self,id)
		return
	if id.begins_with("night_"):
		request(id)
		return
	if id in ["mute","pause","phone"]:
		super._input(event)
		return
	if phase in [Phase.OFFER,Phase.MEAL,Phase.EXIT,Phase.PASS]:
		request(id)
		return
	if phase != Phase.FREE:
		if id == "stop_pair" and phase != Phase.HUG:
			if tap or event.keycode == KEY_ESCAPE or elapsed >= cancel_after: stop_pair()
		elif id == "embrace" and phase == Phase.ASK: meet()
		return
	match id:
		"to_yier","to_bubu":
			switch_to(id == "to_bubu")
		"greet_pair":
			if life.place=="home" and breakfast.carrying(life): offer_egg()
			else: ask()
		"stop_pair","embrace","holding":
			return
		_:
			if id=="frame_album" or (life.place=="night" and id in ["cook","dinner"] and breakfast.dining(self)):
				request(id)
			elif life.place=="home" and (id in Breakfast.TEXT or id in ["fridge","breakfast"]):
				request(id)
			elif not lead_bubu:
				super._input(event)
			elif id != "":
				message("这件事交给一二吧，点她的头像切换。")
			elif tap:
				var goal := flat.click_floor(event.position)
				if goal!=Vector2.INF and not around(path,bubu,goal,room_pos):
					message("这里走不过去，试试旁边的空地。")

func offer_egg() -> void:
	breakfast.offer(self)

func single_action(id: String) -> void:
	if id=="out": super.interact(id)
	else: super.request(id)

func request(id: String) -> void:
	if id.begins_with("night_") or (phase==Phase.BEDSIDE and available() and id not in ["pause","mute"]):
		evening.request(self,id)
		return
	if id=="frame_album":
		if available() and phase==Phase.FREE and memories.print_image:
			request("phone")
			phone.command(self,id)
		return
	# The base game reinstalls its phone on reset and checkpoint load.
	if id=="phone" and phone.page=="" and not phone is PairPhone:
		phone = PairPhone.new()
	if id=="wake_pair":
		if life.place=="bed" and timer<=0 and not paused and phone.page=="":
			breakfast.active = true
			super.request("wake")
		return
	if id not in ["phone","pause","mute"] and available():
		if id=="sleep" and life.place=="night":
			evening.request(self,id)
			return
		if life.place=="home" or (breakfast.dining(self) and (phase==Phase.MEAL or id in ["cook","dinner"])):
			if breakfast.handle(self,id): return
	if id in Breakfast.TEXT: return
	super.request(id)

func action_time(id: String) -> float:
	if id=="relax" and evening.resting: return Evening.REST
	if id=="sleep" and evening.shared_bed: return Evening.SETTLE
	if id=="wake" and evening.shared_bed: return Evening.RISE
	if id in Breakfast.MEALS and breakfast.sharing: return Breakfast.EAT_SECONDS
	return super.action_time(id)

func commit(id: String) -> void:
	var cooked := Flat.ingredient(life)=="plate"
	super.commit(id)
	evening.finish(self,id)
	if id in Breakfast.MEALS and breakfast.sharing:
		breakfast.finish_meal(self,cooked)
	if id=="wake" and breakfast.active: message("早安！洗漱后，换布布去冰箱拿鸡蛋吧。",4.)
	if id=="wash" and breakfast.active and flat.hungry(life): message("换布布去冰箱拿鸡蛋，或点餐桌直接吃。",4.)
	if life.place not in ["home","street"]:
		# The fridge and temporary snapshot belong to the morning, not Bubu's needs.
		var stats := breakfast.needs
		breakfast = Breakfast.new()
		breakfast.needs = stats

func interact(id: String) -> void:
	if id=="out" and life.place=="home" and available():
		if id not in flat.options(life) or approach(id): return
		stop_pair()
		breakfast.active = true
		phase = Phase.EXIT
		return
	if id=="reset":
		evening = Evening.new()
		breakfast = Breakfast.new()
	var was_home := together()
	super.interact(id)
	if id == "reset" or (was_home and not together()):
		stop_pair()
		lead_bubu = false
		bubu = Evening.BEDSIDE if id in ["reset","sleep"] else SOFA
		switched = 0

const CLEARANCE := .78

func clear_step(start: Vector2, input_dir: Vector2, other: Vector2, delta: float) -> bool:
	var end := flat.manual(start,input_dir,delta)
	return end.distance_to(other)>=minf(CLEARANCE,start.distance_to(other))

func around(nav: Indoor, start: Vector2, goal: Vector2, other: Vector2) -> bool:
	# Temporarily reserve the other bear's footprint, then restore just the cells
	# we changed. Owner and partner use the same furniture grid.
	var center := nav.cell(other)
	var cells: Array[Vector2i] = []
	var limit := CLEARANCE + .006 # Allow for the diagonal chord between grid points.
	for x in range(-7,8):
		for y in range(-7,8):
			var at := center+Vector2i(x,y)
			var p := Vector2(at)/Indoor.GRID
			if p.distance_to(other)<limit and nav.can_stand(p):
				cells.append(at)
				nav.grid.set_point_solid(at,true)
	var ok := nav.plan(start,goal)
	for at in cells: nav.grid.set_point_solid(at,false)
	return ok

func target_floor(goal: Vector2, id := "") -> bool:
	if not together(): return super.target_floor(goal,id)
	stop_route()
	if not around(flat,room_pos,goal,bubu) or (id!="" and flat.route[-1].distance_to(goal)>.14):
		flat.clear()
		message("布布挡住啦，切换到布布让一让吧。")
		return false
	room_dest = flat.route[-1]
	room_action = id
	note_time = 0
	play_cue("tap")
	return true

func street_actor() -> void:
	if breakfast.accompanied and not City.bikes(life) and store.pal.who(life)<0:
		var p := life.position-Vector2(camera_x,camera_y)+Vector2(126,-7)
		var frame := "front"
		if walking:
			frame = "walk%d"%(int(step_phase)%8) if vertical==0 else ("back" if vertical<0 else "down")+str(int(step_phase/2)%4)
		shadow(p,109,30,.48)
		image_at("morning/"+frame,p,188,.936,walking and vertical==0 and facing_right)
	super.street_actor()
