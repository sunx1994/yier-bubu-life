extends "res://scripts/morning/lunch/monday.gd"
## Tuesday is part of the shared workday. Only the two close-ups suspend control.
const RainPhone = preload("res://scripts/morning/rain/phone.gd")
const RainView = preload("res://scripts/morning/rain/view.gd")
const SHELTER := Shift.CAFE - Vector2(114,0)
var rain_scene := ""
var rain_age := 0.

func commit(id:String) -> void:
	super.commit(id)
	if id=="wake" and breakfast.active and life.day%7==2 and life.place=="home":
		life.flags.rain_day = true
		if Box.yesterday(life)=="": message("布布：下雨啦，出门记得拿伞哦。",timer+4.)
	if not life.flags.has("rain_day") or not shift.active: return
	if id=="work" and life.work==2 and shift.meet not in ["booked","met"]:
		message("布布发来一条消息。外面雨下大了。",4.)
		play_cue("bell")
	if id=="leave" and rain_waiting():
		message("松果咖啡的屋檐下见。按 E 去接布布。" if life.flags.has("rain_umbrella") else "忘带伞了？按 E 借把伞去接布布。",4.)
	if id=="return" and life.place=="night":
		if shared_rain():
			message("布布：等一下，你的脸都淋湿啦！",4.)
		elif rain_waiting(): cancel_rain("missed")

func rain_contact() -> bool:
	return life.flags.has("rain_day") and shift.active and life.work>=2 and not shift.brown and (life.place=="office" or (life.place=="street" and life.flags.has("off")) or life.place=="night")

func can_promise() -> bool:
	return rain_contact() and life.place!="night" and life.minutes<=shift.end(life)+Shift.GRACE and shift.meet in ["none","cancelled"] and shift.order not in ["pickup","deliver"] and life.flags.get("rain_answer","") in ["","rain_later"]

func rain_waiting() -> bool:
	return shift.active and life.flags.get("rain_answer")=="rain_yes" and shift.meet not in ["met","home"]

func shared_rain() -> bool:
	return life.flags.get("rain_answer")=="rain_yes" and shift.meet in ["met","home"]

func cancel_rain(reason:="cancelled") -> void:
	life.flags.rain_answer = reason
	if auto_action=="rain_arrive": stop_route()

func foot_trip() -> bool:
	return life.place=="street" and life.flags.has("off") and not shift.brown and not City.bikes(life) and store.pal.who(life)<0 and not ride and not stroll

func can_dry() -> bool:
	return life.place=="night" and shared_rain() and not life.flags.has("rain_dried") and available() and phase==Phase.FREE and room_dest.x<0 and not breakfast.carrying(life)

func scene_change(next:String) -> void:
	rain_scene = next
	rain_age = 0.
	life.panel = "" if next=="" else "rain"
	note_time = 0.
	buttons.clear()
	play_cue("tap")

func _process(delta:float) -> void:
	super._process(delta)
	if paused or phone.page!="": return
	if rain_scene!="":
		rain_age += delta
		return
	if not rain_waiting(): return
	if shift.now(self)>shift.end(life)+Shift.GRACE or life.place in ["night","report"]:
		cancel_rain("missed")
		message("雨还没停，布布先回家了。",4.)
		return
	# Same pavement and same clock as delivery. No additional charge for the walk.
	shift.feet = shift.feet.move_toward(Shift.CAFE,210.*minf(delta,.1))
	if foot_trip() and timer<=0 and life.panel=="" and not has_route and at_shelter() and shift.feet.distance_to(Shift.CAFE)<2:
		arrive_shelter()

func at_shelter() -> bool:
	# Never interrupt a road crossing, even if the café is close in screen space.
	return life.position.y<=Traffic.NORTH and life.position.distance_to(Shift.CAFE)<=150.

func arrive_shelter() -> void:
	if not rain_waiting() or not foot_trip() or life.minutes>shift.end(life)+Shift.GRACE or not at_shelter(): return
	if shift.feet.distance_to(Shift.CAFE)>2.:
		message("布布正在赶来，稍等一会儿。")
		return
	if not life.flags.has("rain_umbrella"): life.flags.rain_umbrella = "borrowed"
	stop_route()
	facing_right = true
	scene_change("meet")

func next_rain() -> String:
	match rain_scene:
		"meet": return "rain_share"
		"lean": return "rain_walk"
		"towel": return "rain_tea"
		"tea": return "rain_toast"
		"toast": return "rain_done"
	return ""

func _input(event:InputEvent) -> void:
	if not paused and phone.page=="":
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			var id := button_id(event.position)
			if id.begins_with("rain_"):
				request(id)
				return
		if rain_scene!="":
			if event is InputEventKey and event.pressed and not event.echo:
				if event.keycode in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]: request(next_rain())
				elif event.keycode==KEY_ESCAPE: request("rain_exit")
			return
	super._input(event)

func request(id:String) -> void:
	if rain_scene!="":
		if id=="rain_exit":
			if rain_scene=="meet": cancel_rain()
			scene_change("")
		elif id==next_rain():
			match id:
				"rain_share":
					shift.meet = "met"
					shift.stop()
					breakfast.accompanied = true
					scene_change("lean")
				"rain_walk":
					scene_change("")
					route(Life.HOME,334,"return")
				"rain_tea":
					life.flags.rain_dried = true
					life.souvenirs.last_rain = {"day":life.day,"umbrella":life.flags.rain_umbrella}
					scene_change("tea")
				"rain_toast":
					scene_change("toast")
				"rain_done":
					scene_change("")
					message("布布：雨还在下呢，去沙发上靠一会儿吧。",4.)
		return
	if phone.page!="":
		super.request(id)
		return
	if id=="phone" and rain_contact() and not phone is RainPhone:
		var ttl := phone.notice_time
		phone = RainPhone.new()
		phone.notice_time = ttl
	if id.begins_with("rain_"):
		if paused or timer>0 or pending!="" or life.panel!="" or crossing!="": return
		if id=="rain_start" and life.place=="bed" and life.day==1:
			life.day = 2
			super.request("wake_pair")
		elif id=="rain_take" and life.place=="home" and life.flags.has("rain_day") and phase==Phase.FREE and room_dest.x<0 and not life.flags.has("rain_umbrella"):
			life.flags.rain_umbrella = "home"
			play_cue("pop")
			message("带上了小黄伞。两只熊也撑得下。",3.)
		elif id=="rain_message" and rain_contact():
			request("phone")
			if phone.page=="home": phone.command(self,"rain_chat")
		elif id=="rain_pick" and foot_trip() and rain_waiting():
			if not life.flags.has("rain_umbrella"): life.flags.rain_umbrella = "borrowed"
			if at_shelter(): arrive_shelter()
			else: route(SHELTER.x,SHELTER.y,"rain_arrive")
		elif id=="rain_walk" and shared_rain() and foot_trip():
			super.request("guide")
		elif id=="rain_dry" and can_dry():
			stop_pair()
			scene_change("towel")
		return
	if id in ["guide","entrance"] and rain_waiting() and foot_trip():
		request("rain_pick")
		return
	super.request(id)

func interact(id:String) -> void:
	if id=="rain_arrive":
		arrive_shelter()
		return
	super.interact(id)

func suggested() -> String:
	if life.panel=="" and timer<=0 and not has_route and foot_trip():
		if rain_waiting() and super.suggested() not in ["date_meet","date_wait"]: return "rain_pick"
		if shared_rain() and super.suggested()=="guide": return "rain_walk"
	return super.suggested()

func cta(r:Rect2,title:String,id:String,key:="",secondary:=false,size:=22) -> void:
	if id=="rain_pick":
		title = "去接布布" if life.flags.has("rain_umbrella") else "借伞去接布布"
		size = 22
	elif id=="rain_walk": title = "一起回家"
	super.cta(r,title,id,key,secondary,size)

func has_canopy() -> bool:
	return life.flags.has("rain_umbrella") and not shift.brown and not City.bikes(life) and store.pal.who(life)<0 and animation=="" and (not breakfast.accompanied or shared_rain() or not life.flags.has("off"))

func street_actor() -> void:
	if not has_canopy():
		super.street_actor()
		return
	draw_canopy(false)

func draw_canopy(reflection:bool) -> void:
	var p := life.position-Vector2(camera_x,camera_y)
	var pair := breakfast.accompanied
	var flip := not facing_right
	var center := p+Vector2((58 if pair else 21)*(-1 if flip else 1),0)
	var pose := "stand" if pair else "solo"
	if walking: pose = ("step" if pair else "walk")+str(int(step_phase)%8)
	RainView.umbrella(self,center,382,pose,flip,reflection)

func draw_vehicles_and_people() -> void:
	if has_canopy(): draw_canopy(true)
	if rain_waiting() and not shift.brown and shift.feet.distance_to(Shift.CAFE)<2:
		var p := shift.feet-Vector2(camera_x,camera_y)
		if SCREEN.grow(140).has_point(p):
			shadow(p,112,31,.44)
			image_at("morning/blink" if blinking() else "morning/front",p,188,.936)
	super.draw_vehicles_and_people()

func paint_sky() -> void:
	if life.flags.has("rain_day") or (shift.brown and life.day%7==2): RainView.weather(self)
	else: super.paint_sky()

func paint_world() -> void:
	if rain_scene!="":
		RainView.scene(self)
		return
	super.paint_world()
	if life.flags.has("rain_day") and life.place in ["home","night"] and animation=="" and bento=="" and not evening.shared_bed:
		RainView.window(self)

func header() -> void:
	super.header()
	if life.flags.has("rain_day"): RainView.cloud(self,Vector2(65,54))

func draw_ui() -> void:
	if rain_scene!="":
		buttons.clear()
		RainView.controls(self)
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or room_dest.x>=0 or phase!=Phase.FREE: return
	if life.flags.has("rain_day") and life.place=="street" and store.pal.who(life)<0 and not shift.brown:
		draw_rect(Rect2(418,39,46,26),city.DEEP)
		text_at("阵雨" if life.flags.has("off") else "小雨",Vector2(441,53),15,Color("aad8d3"))
	if life.place=="bed" and life.day==1:
		chip(Vector2(640,483),"rain_start","直达周二接布布","heart",true,false)
	elif life.place=="home" and life.flags.has("rain_day") and not life.flags.has("rain_umbrella"):
		chip(Vector2(532,210),"rain_take","带上小黄伞","heart",true)
	elif can_promise() and not life.flags.has("rain_answer"):
		chip(Vector2(936,112),"rain_message","布布的雨天消息","heart",true,false)
	elif can_promise() and life.flags.get("rain_answer")=="rain_later":
		chip(Vector2(936,112),"rain_message","回复布布","heart",true,false)
	elif rain_waiting() and foot_trip():
		RainView.guide(self)
	elif rain_waiting() and life.place=="office":
		chip(Vector2(936,112),"rain_message","已约好 · 松果咖啡","cup",false,false)
	elif can_dry():
		chip(Vector2(640,497),"rain_dry","帮一二擦擦脸","heart",true,false)
