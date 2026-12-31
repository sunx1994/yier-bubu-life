extends "res://scripts/morning/park/home.gd"
## Optional pair route. The original metro, map, bike and companion paths are unchanged.
const Ticket = preload("res://scripts/morning/transit/ticket.gd")
const Dashboard = preload("res://scripts/morning/transit/panel.gd")
const VEHICLE := "res://scripts/morning/transit/journey.gd"
var ticket: Ticket
var journey
var back_light := 0.

func can_transit() -> bool:
	return can_neighbors() and (on_date() or (shift.active and breakfast.accompanied and (not life.flags.has("off") or shift.meet=="met")))

func _close_trip(arrived:bool) -> void:
	if journey:
		journey.free()
		journey = null
		back_light = .43
	life.panel = ""
	if arrived: ticket.settle(self)
	ticket = null
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	queue_redraw()

func interact(id:String) -> void:
	if id.begins_with("platform_"):
		if not can_transit() or ticket: return
		var parts := id.split("_")
		if parts.size()!=4: return
		var pass_info := Ticket.new(self)
		pass_info.rail = parts[1]=="rail"
		pass_info.target = parts[3].to_int()
		if pass_info.origin!=parts[2].to_int() or not pass_info.valid(life): return
		if life.position.distance_to(City.GATES[pass_info.origin])>16.: return
		ticket = pass_info
		ticket.phase = "transfer"
		life.panel = "transit"
		buttons.clear()
		queue_redraw()
	elif not ticket: super.interact(id)

func _build_platform() -> void:
	var model = load(VEHICLE)
	if not model or not model.can_instantiate():
		_close_trip(false)
		message("暂时不能进站，可以继续坐原来的地铁。")
		return
	ticket.depart(life)
	buttons.clear()
	life.panel = "transit"
	journey = model.new()
	add_child(journey)
	journey.build(self,ticket)
	play_cue("pop")
	queue_redraw()

func request(id:String) -> void:
	if not id.begins_with("trip_"):
		if not ticket: super.request(id)
		return
	if not ticket:
		if id=="trip_open" and can_transit():
			ticket = Ticket.new(self)
			life.panel = "transit"
			buttons.clear()
			play_cue("tap")
			queue_redraw()
		return
	var action := id.trim_prefix("trip_")
	if action=="back":
		if ticket.phase in ["plan","transfer","approach","ready"]: _close_trip(false)
		else: ticket.command("skip")
		return
	if journey:
		if action=="snap":
			if ticket.phase in ["travel","arrive"] and journey.flash<=0.:
				if not testing and journey.photo(self,ticket.clock_minutes()):
					journey.flash = .28
					ticket.stamp = 2.
					play_cue("bell")
				else: journey.say("照片保存失败，请检查相册目录。")
		else:
			var old := ticket.phase
			ticket.command(action)
			if ticket.phase!=old: play_cue("start")
		return
	if ticket.phase!="plan": return
	if action=="rail" or action=="bus":
		ticket.rail = action=="rail"
	elif action.begins_with("to") and action.length()==3 and action[2].is_valid_int():
		var index := action[2].to_int()
		if index<City.GATES.size() and index!=ticket.origin: ticket.target = index
	elif action=="go":
		if not ticket.valid(life):
			play_cue("no")
			return
		var gate:Vector2 = City.GATES[ticket.origin]
		var stop := "platform_%s_%d_%d"%["rail" if ticket.rail else "bus",ticket.origin,ticket.target]
		_close_trip(false)
		if life.position.distance_to(gate)<=16.: interact(stop)
		else: route(gate.x,gate.y,stop)
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if not ticket:
		if (key and e.keycode==KEY_X and can_transit()) or (tap and button_id(e.position)=="trip_open"):
			request("trip_open")
		else: super._input(e)
		return
	if tap:
		request(button_id(e.position))
	elif key:
		if not journey and e.keycode>=KEY_1 and e.keycode<=KEY_6:
			request("trip_to"+str(e.keycode-KEY_1))
			return
		match e.keycode:
			KEY_K,KEY_ESCAPE: request("trip_back")
			KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: request("trip_go")
			KEY_B: request("trip_bus")
			KEY_M: request("trip_rail")
			KEY_H: request("trip_hand")
			KEY_V: request("trip_view")
			KEY_C: request("trip_snap")

func _process(delta:float) -> void:
	var dt := minf(delta,.08)
	back_light = maxf(0.,back_light-dt)
	if not ticket:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if ticket.phase=="transfer":
		ticket.elapsed += dt
		if ticket.elapsed>=.41: _build_platform()
	elif journey:
		var before := ticket.phase
		ticket.tick(dt)
		if ticket.phase=="done":
			_close_trip(true)
			return
		if before!=ticket.phase and ticket.phase in ["ready","arrive"]: play_cue("bell")
		journey.refresh(dt)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_transit(): chip(Vector2(930,119),"trip_open","一起乘车 · X","heart",false,false)

func _draw() -> void:
	if journey:
		buttons.clear()
		Dashboard.onboard(self,ticket,journey)
	else:
		super._draw()
		if ticket:
			buttons.clear()
			if ticket.phase=="transfer":
				draw_rect(SCREEN,Color(CREAM,smoothstep(.0,.38,ticket.elapsed)))
			else: Dashboard.select_trip(self,ticket)
		if back_light>0.: draw_rect(SCREEN,Color(CREAM,back_light/.43))
