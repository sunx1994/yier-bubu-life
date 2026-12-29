extends "res://scripts/morning/grocery/wednesday.gd"
## The Thursday conversation can start at the gate or at home. It never
## reallocates an order, changes the work clock or starts another save slot.
const Care = preload("res://scripts/morning/comfort/care.gd")
var care := Care.new()

func thursday() -> bool:
	return life.day%7==4 and shift.active and life.flags.has("off") and not shift.brown

func can_sit() -> bool:
	return thursday() and life.place=="night" and available() and phase==Phase.FREE \
		and room_dest.x<0 and not breakfast.carrying(life) and "relax" in flat.options(life)

func check_in() -> bool:
	if not thursday() or not foot_trip() or shift.order in ["pickup","deliver"] or life.flags.has("care_asked"): return false
	if shift.meet=="met": return offer_stroll()
	return shift.can_split(self) and shift.meet in ["none","cancelled"] and not walking and not has_route \
		and shift.feet.distance_to(Shift.GATE)<4. and life.position.distance_to(Vector2(Life.OFFICE,334))<=56 \
		and life.minutes<=shift.end(life)+Shift.GRACE

func sit_down() -> void:
	if not can_sit(): return
	switch_to(false)
	care.start(self,"sit")

func commit(id:String) -> void:
	super.commit(id)
	if id=="wake" and breakfast.active and life.place=="home" and life.day%7==5:
		var last := Care.memory(life,1)
		if not last.is_empty(): message("布布："+Care.morning(last),timer+5.)
	if not thursday(): return
	if id=="leave" and check_in() and Care.feeling(self)!="easy":
		message("布布今天话有点少，去问问吧。",4.)
	if id=="return" and life.place=="night" and can_sit():
		match Care.feeling(self):
			"easy": message("布布：沙发上给你留了个位置。",4.)
			"hungry": message("布布：好饿呀，咱们先吃饭吧。",4.)
			"missed_meet": message("布布：你回来了。我刚才没等到你。",4.)
			_: message("布布轻轻叹了口气。去沙发上陪布布坐坐吧。",4.)

func _process(delta:float) -> void:
	super._process(delta)
	if care.scene!="" and not paused and phone.page=="": care.advance(self,delta)

func _input(event:InputEvent) -> void:
	if paused or phone.page!="":
		super._input(event)
		return
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if care.scene!="":
		if event is InputEventKey and event.pressed and not event.echo:
			var choices := care.options()
			var n:int = event.keycode-KEY_1
			if event.keycode==KEY_ESCAPE: id = "care_exit"
			elif n>=0 and n<choices.size(): id = choices[n]
			elif event.keycode in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER] and choices.size()==1: id = choices[0]
		if id.begins_with("care_"): request(id)
		return
	if id.begins_with("care_"):
		request(id)
		return
	super._input(event)

func request(id:String) -> void:
	if care.scene!="":
		if not paused and phone.page=="" and life.panel=="comfort": care.command(self,id)
		return
	if not id.begins_with("care_"):
		super.request(id)
		return
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or ride or stroll or crossing!="" or curtain>0 or phase!=Phase.FREE or has_route: return
	match id:
		"care_start":
			if life.place=="bed" and life.day==1:
				life.day = 4
				super.request("wake_pair")
		"care_ask":
			if not check_in(): return
			if shift.meet!="met": shift.command(self,"pair_meet")
			if shift.meet=="met" and breakfast.accompanied:
				stop_route()
				care.start(self,"gate")
		"care_sit":
			if not can_sit(): return
			stop_pair()
			if not breakfast.approach_pair(self,"care",Flat.SPOTS.relax,Evening.COUCH):
				stop_pair()
				message("沙发旁有点挤，挪一步再试试吧。")

func walk(delta:float,input_dir:=Vector2.ZERO) -> void:
	if has_route and auto_action=="return" and life.flags.has("care_slow") and shift.meet=="met" and foot_trip():
		delta *= .79
	super.walk(delta,input_dir)

func draw_vehicles_and_people() -> void:
	# Street traffic draws in screen coordinates, outside the close-up lens.
	if care.scene in ["gate","going"]:
		street_actor()
		return
	super.draw_vehicles_and_people()

func street_actor() -> void:
	if care.scene in ["gate","going"] or (thursday() and offer_stroll() and not life.flags.has("care_asked")):
		var p := life.position-Vector2(camera_x,camera_y)
		var other := p+Vector2(126,-7)
		shadow(other,109,30,.48)
		var nod:int = flat.nod_frame(self)
		if care.scene=="gate" and care.mood!="easy":
			nod = roundi(lerpf(nod,6.,smoothstep(0.,.64,care.age))*(1.-smoothstep(1.42,2.36,care.age)))
		elif care.scene=="going": nod = 0
		image_at("morning/comfort/gate%02d"%nod,other+Vector2(0,sin(elapsed*3.)),188,.936)
		draw_pose("idle_blink" if blinking() else "idle",p+Vector2(0,1.7*sin(elapsed*3.3)),179,true)
		return
	super.street_actor()

func reunion_options(x:=328.) -> void:
	if not check_in():
		super.reunion_options(x)
		return
	super.reunion_options(x-160)
	cta(Rect2(x+480,451,300,60),"问问布布","care_ask","",false,22)

func paint_world() -> void:
	if care.scene=="": super.paint_world()
	else: flat.care_scene(self)

func draw_ui() -> void:
	if care.scene!="":
		buttons.clear()
		flat.care_controls(self)
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or room_dest.x>=0 or phase!=Phase.FREE or has_route or ride or stroll or curtain>0: return
	if life.place=="bed" and life.day==1:
		chip(Vector2(395,413),"care_start","直达周四陪布布","heart",true,false)
	elif check_in() and shift.meet!="met":
		cta(Rect2(490,451,300,60),"去问问布布","care_ask","",false,21)
	elif can_sit():
		chip(Vector2(635,462),"care_sit","陪布布坐坐","heart",true,false)
