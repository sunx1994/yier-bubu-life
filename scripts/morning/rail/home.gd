extends "res://scripts/morning/transit/home.gd"
## A weekend interchange on the existing sixth stop. Never intercept the classic metro.
const RailTrip = preload("res://scripts/morning/rail/trip.gd")
const RailPanel = preload("res://scripts/morning/rail/panel.gd")
const TERMINAL := 5
const EXPRESS := "res://scripts/morning/rail/visit.gd"
const RAIL_KEYS := {KEY_E:"go",KEY_ENTER:"go",KEY_SPACE:"go",KEY_1:"a",KEY_2:"b",
	KEY_V:"view",KEY_H:"hand",KEY_F:"rest",KEY_D:"eat",KEY_C:"snap",KEY_K:"back",KEY_ESCAPE:"back"}
const BEACH_KEYS := {KEY_1:"shell",KEY_2:"castle",KEY_3:"splash",KEY_4:"picnic"}
var excursion: RailTrip
var express
var station_fade := 0.

func hotel_checkpoint() -> bool:
	return excursion!=null and excursion.phase=="hotel" and excursion.stay.stable() and express!=null

func resume_hotel(data:Dictionary) -> void:
	excursion = RailTrip.new(self)
	excursion.stay.restore(data,excursion,life)
	station_fade = .24
	life.panel = "rail"
	queue_redraw()

func at_terminal() -> bool:
	return City.nearest(life.position)==TERMINAL

func interact(id:String) -> void:
	if id!="rail_hall":
		if not excursion: super.interact(id)
		return
	if not can_transit() or not on_date() or life.position.distance_to(City.GATES[TERMINAL])>16.: return
	excursion = RailTrip.new(self)
	station_fade = .38
	life.panel = "rail"
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func _leave_rail(done:bool) -> void:
	var weekday:bool = done and excursion.stay.booked>0 and not life.weekend()
	if express: express.free()
	express = null
	excursion = null
	life.panel = ""
	back_light = .44
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	if weekday:
		life.place = "bed"
		breakfast.active = true
		commit("wake")
		room_pos = Evening.landing(life,false)
		message("早班车到家啦。洗漱、吃早餐，今天还来得及带便当。",4.)
	elif done:
		message("回到松果广场啦。按 X 换乘公交或地铁，按 P 看旅行合影。",4.)
		play_cue("done")
	queue_redraw()

func _transfer() -> void:
	if not on_date(): return
	if ticket and ticket.phase=="plan":
		if not at_terminal():
			super.request("trip_to5")
			return
		_close_trip(false)
	if not can_transit() or not at_terminal(): return
	var gate:Vector2 = City.GATES[TERMINAL]
	if life.position.distance_to(gate)<=16.: interact("rail_hall")
	else: route(gate.x,gate.y,"rail_hall")

func request(id:String) -> void:
	if not excursion:
		if id=="rail_open": _transfer()
		elif not id.begins_with("rail_"): super.request(id)
		return
	if not express or not id.begins_with("rail_"): return
	var action := id.trim_prefix("rail_")
	var stay := excursion.stay
	if action=="gifts" or excursion.phase=="gifts":
		if excursion.phase=="shore" and excursion.paid:
			excursion.counter.begin(life,excursion)
			excursion.go("gifts")
			play_cue("pop")
		elif excursion.phase=="gifts": excursion.counter.command(self,action)
		else: return
		buttons.clear()
		excursion.stamped = 0.
		express.speech = 0.
		express.refresh(0.)
		queue_redraw()
		return
	if action=="inn":
		if excursion.phase=="shore" and not stay.booked:
			stay.open(self)
			express.refresh(0.)
		return
	if excursion.phase=="hotel" and action in ["save","load"]:
		if hotel_checkpoint():
			use_slot(action=="load")
			if express: express.say(shift.notice)
		return
	if action=="snap":
		if (excursion.seated() or excursion.phase=="shore" or (excursion.phase=="beach" and excursion.elapsed>.48) or hotel_checkpoint()) and express.flash<=0.:
			express.photo_kind = {"shore":"seaside","beach":"beach","hotel":"hotel"}.get(excursion.phase,"express")
			if not testing and express.photo(self,excursion.clock_minutes()):
				express.flash = .3
				excursion.stamped = 1.8
				play_cue("bell")
			else:
				excursion.stamped = 0.
				express.say("照片没有保存，请检查相册目录。")
		return
	if excursion.phase=="hotel":
		stay.command(self,action)
		if express: express.refresh(0.)
		queue_redraw()
		return
	if excursion.phase=="beach" and action!="back":
		if express.beach: express.beach.command(action,self)
		return
	var old := excursion.phase
	excursion.command(action,life)
	if excursion.phase=="cancel":
		_leave_rail(false)
		return
	if old!=excursion.phase:
		if "beach" in [old,excursion.phase]:
			excursion.stamped = 0.
			express.speech = 0.
			express.refresh(0.)
		buttons.clear()
		play_cue("bell" if excursion.phase=="gate" else "start")
	elif action=="go" and old=="review": play_cue("no")
	else: play_cue("tap")
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if not excursion:
		if (tap and button_id(e.position)=="rail_open") or (key and e.keycode==KEY_Y and on_date() and ((ticket and ticket.phase=="plan") or (can_transit() and at_terminal()))):
			request("rail_open")
		else: super._input(e)
		return
	if tap:
		var id := button_id(e.position)
		if excursion.phase=="beach" and id=="" and express.beach:
			express.beach.point(express.camera,e.position)
		else: request(id)
	elif key and excursion.phase=="shore" and e.keycode==KEY_G: request("rail_gifts")
	elif key and excursion.phase=="gifts" and excursion.counter.KEYS.has(e.keycode): request("rail_"+excursion.counter.KEYS[e.keycode])
	elif key and excursion.phase=="shore" and e.keycode==KEY_J: request("rail_inn")
	elif key and excursion.phase=="hotel" and e.keycode in [KEY_F2,KEY_F3]: request("rail_save" if e.keycode==KEY_F2 else "rail_load")
	elif key and excursion.phase=="shore" and e.keycode==KEY_B: request("rail_beach")
	elif key and excursion.phase=="beach" and BEACH_KEYS.has(e.keycode): request("rail_"+BEACH_KEYS[e.keycode])
	elif key and RAIL_KEYS.has(e.keycode): request("rail_"+RAIL_KEYS[e.keycode])

func _process(delta:float) -> void:
	if not excursion:
		super._process(delta)
		return
	var dt := minf(delta,.08)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if not express:
		station_fade = maxf(station_fade-dt,0.)
		if station_fade==0.:
			var model = load(EXPRESS)
			if not model or not model.can_instantiate():
				_leave_rail(false)
				message("车站暂未开放，请稍后再来。")
				return
			express = model.new()
			add_child(express)
			express.build(self,excursion)
	else:
		var old := excursion.phase
		excursion.tick(dt,life)
		if excursion.phase=="hotel": excursion.stay.tick(self,dt)
		if excursion.phase=="done":
			_leave_rail(true)
			return
		if old!=excursion.phase:
			buttons.clear()
			if excursion.phase in ["ready","arrive","shore"]: play_cue("bell")
		if excursion.phase=="beach": express.beach.input_dir = axes()
		express.refresh(dt)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_transit() and on_date() and at_terminal():
		chip(Vector2(724,119),"rail_open","去火车站 · Y","heart",true,false)

func _draw() -> void:
	if express:
		buttons.clear()
		RailPanel.draw(self,excursion,express)
		return
	super._draw()
	if excursion:
		buttons.clear()
		draw_rect(SCREEN,Color(CREAM,1.-station_fade/.38))
	elif ticket and ticket.phase=="plan" and on_date():
		var label := "进火车站" if at_terminal() else "去 6 站换火车"
		cta(Rect2(702,114,213,45),label,"rail_open","Y",true,18)
