extends "res://scripts/morning/saturday/date.gd"
## The invitation is a morning event. Walking, the exit choice and the two
## outdoor routes still belong to the original flat and weekend systems.
const Coffee = preload("res://scripts/morning/sunday/coffee.gd")
var coffee := Coffee.new()
var inviting := ""
var invite_time := 0.

func commit(id:String) -> void:
	var shared := evening.shared_bed
	super.commit(id)
	if id=="wake" and life.day%7==0 and life.place=="home" and breakfast.active:
		if shared: life.flags.shared_morning = true
		if not life.flags.has("sunday_invite"): inviting = "waking"
	elif id=="breakfast" and life.place=="home" and life.flags.get("sunday_invite")=="later":
		invite()
	elif id=="return" and life.place=="night" and life.flags.get("bubu_date",false):
		if life.flags.has("cafe_print"): message("合影洗好啦！在手机的双熊相册里，挑张摆在窗边吧。",4.)
		elif life.flags.get("shared_cake",false): message("布布说，下次还要和你分一块蛋糕。",4.)
		elif not flat.night_light(life) and not life.flags.has("mall_print"): message("到家啦，阳光还在窗台上。",3.)
	elif id=="next":
		coffee = Coffee.new()

func invite() -> void:
	stop_pair()
	invite_time = 0.
	inviting = "approach"
	note_time = 0.
	if near(): return
	for offset in [Evening.BEDSIDE-Flat.START,GAP,-GAP,Vector2(1.5,0),Vector2(0,1.5),Vector2(0,-1.5)]:
		var goal:Vector2 = room_pos+offset
		if flat.can_stand(goal) and clear_between(room_pos,goal) and around(path,bubu,goal,room_pos): return
	path.clear()

func available() -> bool:
	return inviting=="" and super.available()

func walk_room(delta:float,input_dir:=Vector2.ZERO) -> void:
	if coffee.stage=="gather": return
	if inviting=="":
		super.walk_room(delta,input_dir)
		return
	if inviting=="waking": invite()
	if inviting!="approach": return
	invite_time += delta
	var old := bubu
	bubu = path.advance(bubu,delta)
	var step := bubu-old
	stepping = step.length()>.001
	if stepping:
		stride = fmod(stride+step.length()*2.8,8.)
		direction = int(signf(step.y)) if absf(step.y)>absf(step.x) else 0
		right = step.x>0
	if invite_time>.55 and path.cursor>=path.route.size():
		stop_pair()
		direction = 0
		right = room_pos.x>bubu.x
		facing_right = not right
		vertical = 0
		invite_time = 0.
		inviting = "ask"
		buttons.clear()
		play_cue("pop")

func answer(choice:String) -> void:
	stop_pair()
	inviting = ""
	buttons.clear()
	life.flags.sunday_invite = choice
	match choice:
		"accepted":
			coffee.Stars.accept(life,"cafe")
			switch_to(false)
			message("走吧，点门口的「出门」，再选「一起出门」。" if life.flags.has("wash") else "布布等你洗漱好，一起出门。",4.)
		"later": message("好呀，吃完早餐我再来叫你。",3.)
		"home": message("那就慢慢过个周日吧。",3.)

func cafe_ready() -> bool:
	return cafe_invited() and on_date() and life.place=="store" and store.kind=="cafe" and not life.flags.has("paid_cafe") and not life.flags.has("mall_floor")

func follow_companion(delta:float,goal:=Vector2.INF) -> void:
	if cafe_ready() and (room_action=="sun_seat" or coffee.stage=="gather"): goal = Coffee.PEER
	super.follow_companion(delta,goal)

func interact(id:String) -> void:
	if id=="sun_seat":
		if cafe_ready() and life.panel=="" and room_pos.distance_to(store.spots.seat)<.15:
			coffee.set_stage("gather")
			buttons.clear()
		return
	if id=="reset":
		inviting = ""
		coffee = Coffee.new()
	super.interact(id)

func _process(delta:float) -> void:
	super._process(delta)
	if inviting=="ask": invite_time += delta
	if coffee.stage!="" and not paused and phone.page=="": coffee.tick(self,delta)

func _input(event:InputEvent) -> void:
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var press:bool = event is InputEventKey and event.pressed and not event.echo
	var id := button_id(event.position) if tap else ""
	if inviting!="" or coffee.stage!="":
		if press:
			if event.keycode==KEY_ESCAPE: id = "sun_stay" if inviting!="" else "sun_back"
			elif event.keycode in [KEY_ENTER,KEY_E,KEY_KP_ENTER,KEY_SPACE]:
				id = "sun_yes" if inviting=="ask" else coffee.primary(self)
			elif event.keycode in [KEY_1,KEY_2,KEY_3] and coffee.stage=="menu":
				id = "sun_pick"+str(event.keycode-KEY_1)
		if id.begins_with("sun_"): request(id)
		return
	if id.begins_with("sun_"):
		request(id)
		return
	super._input(event)

func request(id:String) -> void:
	if coffee.stage!="":
		if not paused and phone.page=="": coffee.command(self,id)
		return
	if not id.begins_with("sun_"):
		# A direct morning action (e.g. a queued wash) skips this optional invitation.
		if inviting!="":
			if id!="wash": return
			answer("home")
		super.request(id)
		return
	if paused or phone.page!="" or timer>0 or pending!="" or life.panel!="" or crossing!="": return
	if inviting!="":
		if id=="sun_stay": answer("home")
		elif inviting=="ask" and id=="sun_yes": answer("accepted")
		elif inviting=="ask" and id=="sun_later" and not life.flags.has("breakfast"): answer("later")
		return
	if id=="sun_start" and life.place=="bed" and life.day==1:
		life.day = 7
		life.start_weekend()
		super.request("wake_pair")
	elif id=="sun_go" and on_date() and cafe_invited() and life.place=="street":
		store.depart(self,"cafe")
	elif id=="sun_table" and cafe_ready() and room_dest.x<0:
		target_floor(store.spots.seat,"sun_seat")

func paint_world() -> void:
	if life.panel=="sunday": coffee.scene(self)
	elif inviting=="ask":
		var u := smoothstep(0.,.58,invite_time)
		var center:Vector2 = (flat.screen(room_pos)+flat.screen(bubu))*.5
		var zoom := 1.+1.06*u
		var offset := (Vector2(640,354)-center)*u+center*(1.-zoom)
		lens = Transform2D(0.,Vector2.ONE*zoom,0.,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
		local_frame()
		super.paint_world()
		icon("heart",center-Vector2(0,109+2.*sin(elapsed*3.)),.68)
		lens = Transform2D.IDENTITY
		local_frame()
	else: super.paint_world()

func draw_ui() -> void:
	if life.panel=="sunday":
		coffee.controls(self)
		return
	if inviting=="ask":
		buttons.clear()
		coffee.prompt(self)
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="": return
	if life.place=="bed" and life.day==1:
		chip(Vector2(910,552),"sun_start","直达周日邀约","heart",true,false)
	if inviting!="":
		buttons.clear()
	elif cafe_ready() and room_dest.x<0 and coffee.stage=="":
		chip(Vector2(960,407),"sun_table","和布布坐一桌","heart",true)
	elif cafe_invited() and on_date() and life.place=="street" and not has_route and life.position.distance_to(store.entrance(self,"cafe"))<100.:
		chip(Vector2(842,498),"sat_home","一起回家","home",false,false)
