extends "res://scripts/morning/gifts/home.gd"
## Transfer at the western terminus. The city keeps all six original stops.
const Flight = preload("res://scripts/morning/flight/route.gd")
const Boarding = preload("res://scripts/morning/flight/panel.gd")
const SKY := "res://scripts/morning/flight/visit.gd"
const AIR_KEYS := {KEY_1:"a",KEY_2:"b",KEY_E:"go",KEY_ENTER:"go",KEY_SPACE:"go",
	KEY_D:"find",KEY_H:"hand",KEY_F:"rest",KEY_V:"view",KEY_C:"snap",KEY_K:"back",KEY_ESCAPE:"back"}
var flight:Flight
var skyride
var sky_fade := 0.

func flying_date() -> bool:
	return life.weekend() and on_date()

func at_airport() -> bool:
	return City.nearest(life.position)==0

func airport_link() -> void:
	if not flying_date(): return
	if ticket and ticket.phase=="plan":
		if not at_airport():
			super.request("trip_to0")
			return
		_close_trip(false)
	if not can_transit() or not at_airport(): return
	var gate:Vector2 = City.GATES[0]
	if life.position.distance_to(gate)<=16.: interact("air_lobby")
	else: route(gate.x,gate.y,"air_lobby")

func interact(id:String) -> void:
	if flight: return
	if id!="air_lobby":
		super.interact(id)
		return
	if not can_transit() or not flying_date() or life.position.distance_to(City.GATES[0])>16.: return
	flight = Flight.new(life)
	life.panel = "flight"
	sky_fade = .36
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func _exit_air(done:bool) -> void:
	if skyride: skyride.free()
	skyride = null
	flight = null
	life.panel = ""
	buttons.clear()
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	back_light = .42
	if done:
		message("回到西花巷了。按 P 看合影，按 X 换乘回家吧。",4.)
		play_cue("done")
	queue_redraw()

func request(id:String) -> void:
	if not flight:
		if id=="air_open": airport_link()
		elif not id.begins_with("air_"): super.request(id)
		return
	if not skyride or not id.begins_with("air_"): return
	var action := id.trim_prefix("air_")
	if action=="snap":
		if flight.phase in Flight.PHOTOS and flight.age>.52 and skyride.flash<=0.:
			skyride.photo_kind = "island" if flight.phase=="island" else "air"
			if not testing and skyride.photo(self,flight.clock_minutes()):
				skyride.flash = .28
				flight.stamp = 2.
				play_cue("bell")
			else: skyride.say("未能保存照片，请检查双熊相册目录。")
		return
	var old := flight.phase
	flight.command(action,life)
	if flight.phase=="cancel":
		_exit_air(false)
		return
	if flight.phase!=old:
		buttons.clear()
		skyride.speech = 0.
		play_cue("bell" if flight.phase in ["check","belt"] else "start")
		skyride.refresh(0.)
	elif old=="buy" and action=="go": play_cue("no")
	else: play_cue("tap")
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if flight:
		if tap: request(button_id(e.position))
		elif key and AIR_KEYS.has(e.keycode): request("air_"+AIR_KEYS[e.keycode])
		return
	if (key and e.keycode==KEY_Z and flying_date() and ((ticket and ticket.phase=="plan") or (can_transit() and at_airport()))) or (tap and button_id(e.position)=="air_open"):
		request("air_open")
		return
	super._input(e)

func _process(delta:float) -> void:
	if not flight:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	var dt := minf(.08,delta)
	if not skyride:
		sky_fade = maxf(0.,sky_fade-dt)
		if sky_fade<=0.:
			var model = load(SKY)
			if not model or not model.can_instantiate():
				_exit_air(false)
				message("机场暂未开放。")
				return
			skyride = model.new()
			add_child(skyride)
			skyride.build(self,flight)
	else:
		var old := flight.phase
		flight.tick(dt,life)
		if flight.phase=="done":
			_exit_air(true)
			return
		if old!=flight.phase:
			buttons.clear()
			if flight.phase in ["pass","gate","seat","cruise","island"]: play_cue("bell")
		skyride.refresh(dt)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_transit() and flying_date() and at_airport():
		chip(Vector2(724,119),"air_open","去机场 · Z","heart",true,false)

func _draw() -> void:
	if skyride:
		buttons.clear()
		Boarding.draw(self,flight,skyride)
		return
	super._draw()
	if flight:
		buttons.clear()
		draw_rect(SCREEN,Color(CREAM,1.-sky_fade/.36))
	elif ticket and ticket.phase=="plan" and flying_date():
		cta(Rect2(548,114,143,45),"进机场" if at_airport() else "1 站机场","air_open","Z",true,16)
