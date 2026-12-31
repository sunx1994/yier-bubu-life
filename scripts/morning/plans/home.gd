extends "res://scripts/morning/roastery/home.gd"
## AA is opt-in. Until the bears leave together the plan is only a pencil mark.
const Agenda = preload("res://scripts/morning/plans/book.gd")
const Notebook = preload("res://scripts/morning/plans/panel.gd")
var agenda_page := ""
var plan_stops := []
var planner_time := 0.
var planner_note := ""
var early_walk := false
var page_offset := 0

func plan_available() -> bool:
	if paused or phone.page!="" or life.panel!="" or shift.brown or waiting or crossing!="" or releasing: return false
	match life.place:
		"home": return breakfast.active and can_dress()
		"night": return can_dress() and (life.souvenirs.has("daybook") or life.flags.has("agenda"))
		"street": return can_neighbors() and on_date() and not cinema_date()
		"office": return shift.active and can_tour() and not has_route and not stepping
	return false

func can_clock_out() -> bool:
	return life.place=="office" and shift.active and not shift.brown and life.work in [1,2] \
		and life.minutes<shift.end(life) and not life.flags.has("paid") and not life.flags.has("assignment") \
		and not rain_waiting() and shift.order not in ["pickup","deliver"] and shift.target=="" \
		and shift.feet.distance_to(Shift.GATE)<4. and shift.meet in ["none","booked","cancelled"]

func _open_agenda() -> void:
	if not plan_available(): return
	plan_stops = Agenda.remaining(life)
	agenda_page = {"home":"choose","night":"history","office":"office","street":"route"}[life.place]
	if agenda_page=="route" and not life.flags.has("agenda"): agenda_page = "choose"
	if plan_stops.is_empty() and agenda_page=="choose": plan_stops.append(Agenda.suggest(life))
	planner_time = 0.
	page_offset = 0
	planner_note = ""
	life.panel = "agenda"
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func _close_agenda() -> void:
	agenda_page = ""
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func _visit_stop(k:String) -> void:
	if not can_neighbors() or not on_date(): return
	match k:
		"park": request("meadow_open")
		"shop": request("beans_open")
		"trip": request("rail_open" if at_terminal() else "trip_open")

func _plan_command(cmd:String) -> void:
	if cmd=="close":
		_close_agenda()
		return
	planner_note = ""
	if cmd=="history": agenda_page = "history"
	elif cmd=="older" and agenda_page=="history" and page_offset+4<Agenda.past(life).size(): page_offset += 4
	elif cmd=="newer" and agenda_page=="history": page_offset = maxi(0,page_offset-4)
	elif cmd=="back":
		agenda_page = {"home":"choose","night":"history","office":"office","street":"route"}[life.place]
	elif agenda_page=="choose":
		if cmd in Agenda.STOPS:
			if cmd in plan_stops: plan_stops.erase(cmd)
			elif not Agenda.done(life,cmd): plan_stops.append(cmd)
		elif cmd=="separate" and life.place=="home" and not life.weekend():
			life.flags.agenda = []
			life.flags.independent = Agenda.solo(self)
			_close_agenda()
			message("布布：一起出门吧。你到公司后，我去"+Agenda.TITLE[life.flags.independent]+"。",4.)
			return
		elif cmd=="clear" and life.place=="home":
			life.flags.erase("agenda")
			life.flags.erase("independent")
			life.flags.plan_later = true
			_close_agenda()
			message("今天照常过，想换个安排就按 Q。")
			return
		elif cmd=="save":
			if plan_stops.is_empty(): planner_note = "先选一个想去的地方吧。"
			else:
				planner_note = Agenda.blocked(self,plan_stops[0])
				if planner_note=="":
					life.flags.agenda = plan_stops.duplicate()
					life.flags.erase("independent")
					_close_agenda()
					message("布布：先去"+Agenda.TITLE[plan_stops[0]]+"吧。"+("记得选「一起出门」哦。" if life.place=="home" else "按 Q 就能出发。"),4.)
					return
	elif agenda_page=="route":
		if cmd=="edit": agenda_page = "choose"
		elif cmd=="home":
			_close_agenda()
			request("sat_home")
			return
		elif cmd=="go" and not plan_stops.is_empty():
			planner_note = Agenda.blocked(self,plan_stops[0])
			if planner_note=="":
				_close_agenda()
				_visit_stop(plan_stops[0])
				return
	elif agenda_page=="office":
		if cmd=="early" and can_clock_out(): agenda_page = "confirm"
		elif cmd=="manual":
			life.flags.erase("independent")
			_close_agenda()
			message("布布：好呀，按 Tab 就能找我。")
			return
		elif cmd=="auto" and shift.order=="none" and not rain_waiting() and life.minutes<shift.end(life) and not Agenda.done(life,"garden"):
			life.flags.agenda = []
			life.flags.independent = Agenda.solo(self)
			_close_agenda()
			return
	elif agenda_page=="confirm" and cmd=="leave" and can_clock_out():
		_close_agenda()
		# A cancelled walk to the lift must leave work, pay and meetings untouched.
		early_walk = target_floor(hq.spot("leave",life),"leave")
		return
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func interact(id:String) -> void:
	if id=="leave" and early_walk and room_dest.x<0:
		early_walk = false
		if not can_clock_out() or room_pos.distance_to(hq.spot("leave",life))>.16: return
		life.flags.pair_early = true
		shift.meet = "booked"
	super.interact(id)

func has_canopy() -> bool:
	return not on_date() and super.has_canopy()

func commit(id:String) -> void:
	var prev := life.place
	if id=="out" and prev=="home" and life.flags.has("agenda"):
		if not breakfast.accompanied:
			life.flags.erase("agenda")
			life.flags.erase("independent")
		elif not Agenda.route(life).is_empty() and not life.weekend():
			# Use the existing off-duty itinerary without advancing the calendar.
			life.flags.pair_leave = true
			life.souvenirs.last_pair_leave = life.day
			life.flags.weekend = true
			life.start_weekend()
	super.commit(id)
	if id=="out" and prev=="home" and on_date() and not Agenda.route(life).is_empty():
		message("布布：第一站是"+Agenda.TITLE[Agenda.route(life)[0]]+"！按 Q 看路线。",4.)
	elif id=="lift" and life.place=="office" and life.flags.has("independent"):
		message("布布：我去"+Agenda.TITLE.get(life.flags.independent,"转转")+"啦。忙完再见！",4.)
	elif id=="leave" and prev=="office" and life.place=="street" and life.flags.has("pair_early"):
		Agenda.stamp(life,"early")
		message("布布：今天还早，我们一起走回去吧！",4.)
	elif id=="return" and life.place=="night" and life.flags.has("agenda"):
		if Agenda.done(life,"garden"): message("布布：小薄荷有新叶子了，按 Q 一起喝杯薄荷茶吧。",5.)
		elif not Agenda.remaining(life).is_empty(): message("布布：剩下的下次再去，今天一起回家也很好。",4.)
		elif not Agenda.route(life).is_empty(): message("布布：今天想去的地方都去啦。按 Q 看看今天的小事吧！",4.)

func request(id:String) -> void:
	if agenda_page!="":
		if id=="plan_tea" and agenda_page=="history" and life.place=="night" and Agenda.done(life,"garden") and not life.flags.has("mint_tea"):
			life.flags.mint_tea = true
			life.change(0,10,[0,6,0,4,0])
			breakfast.needs[1] = mini(100,breakfast.needs[1]+6)
			planner_note = "两杯薄荷茶  ·  双熊精力 +6"
			play_cue("done")
		elif id.begins_with("plan_"): _plan_command(id.trim_prefix("plan_"))
		return
	if id=="plan_open":
		_open_agenda()
		return
	if id.begins_with("plan_"): return
	var watching := shift.brown
	var paid := baristas.ledger.paid if baristas else 0
	super.request(id)
	if id=="pair_switch" and not watching and shift.brown:
		life.flags.erase("independent")
	if life.flags.has("agenda"):
		if baristas and baristas.ledger.paid>paid: Agenda.stamp(life,"shop")
		if meadow and meadow.reel==3: Agenda.stamp(life,"park")

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if agenda_page!="":
		if click: request(button_id(e.position))
		elif press:
			match e.keycode:
				KEY_Q,KEY_ESCAPE: request("plan_close")
				KEY_1,KEY_2,KEY_3:
					if agenda_page=="choose": request("plan_"+Agenda.STOPS[e.keycode-KEY_1])
				KEY_E,KEY_ENTER:
					if agenda_page=="choose": request("plan_save")
					elif agenda_page=="route": request("plan_go" if plan_stops else "plan_home")
		return
	if (press and e.keycode==KEY_Q and plan_available()) or (click and button_id(e.position)=="plan_open"):
		request("plan_open")
	else: super._input(e)

func _bubu_day(dt:float) -> void:
	if life.place!="office" or not shift.active or shift.brown or life.panel!="" or paused or phone.page!="" or rain_waiting(): return
	if timer>0. and animation!="work": return
	match life.flags.get("independent",""):
		"garden":
			if shift.now(self)>=570 and life.work>=1 and Agenda.stamp(life,"garden"):
				life.flags.erase("independent")
				shift.say("布布：小薄荷浇好啦，回家泡给你喝！",5.)
				play_cue("bell")
		"delivery":
			# Voluntary background walking follows the same pavement and pickup
			# checks. Never consume Yier's directional input or write a second fee.
			if shift.order=="none": shift.take_order(self)
			if shift.order in ["pickup","deliver"]:
				# Workday advances street traffic only under manual control.
				# Let cars clear the crossing while Bubu walks on her own, too.
				traffic.tick(dt,elapsed,shift.feet,Vector2.INF)
				shift.target = "pair_pick" if shift.order=="pickup" else "pair_drop"
				shift.walk_route(self,dt,Vector2.ZERO)
				shift.stop()
			if shift.order=="paid":
				Agenda.stamp(life,"delivery")
				life.flags.erase("independent")
				shift.say("布布：拿铁送到啦！今天想早点一起回家吗？",5.)

func _process(delta:float) -> void:
	if agenda_page!="":
		planner_time += minf(delta,.08)
		mouse = get_local_mouse_position()
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
		queue_redraw()
		return
	super._process(delta)
	if room_action!="leave": early_walk = false
	if life.flags.has("independent"): _bubu_day(minf(delta,.08))
	if not life.flags.has("agenda"): return
	if meadow and (meadow.shared>0 or meadow.best>0) and not meadow.has_meta("noted"):
		Agenda.stamp(life,"park")
		meadow.set_meta("noted",true)
	if excursion and excursion.paid and excursion.phase=="shore" and not excursion.stay.booked and not excursion.has_meta("noted"):
		Agenda.stamp(life,"trip")
		excursion.set_meta("noted",true)

func draw_ui() -> void:
	super.draw_ui()
	if plan_available(): Notebook.tab(self)
	elif life.place=="office" and not shift.brown and life.flags.has("independent") and animation=="work" and not paused and phone.page=="" and life.panel=="": Notebook.progress(self)

func _draw() -> void:
	super._draw()
	if agenda_page!="":
		buttons.clear()
		Notebook.draw(self)
	elif phone.page=="home" and not shift.brown and life.flags.has("agenda"):
		Notebook.post(self)
