extends "res://scripts/morning/together/home.gd"
const Dates = preload("res://scripts/morning/seasons/calendar.gd")
const Almanac = preload("res://scripts/morning/seasons/panel.gd")
var festival_view
var season_ready := false

func sky_kind() -> int:
	return Dates.sky(life)

func paint_sky() -> void:
	if sky_kind()==2: super.paint_sky()
	else: Dates.drift(self,false)

func paint_world() -> void:
	super.paint_world()
	if life.place in ["home","bed","night"] and life.panel=="" and animation=="" and not flat.expanded and not evening.shared_bed and bento=="" and rain_scene=="":
		Dates.drift(self,true)

func can_calendar() -> bool:
	if alone() or paused or phone.page!="" or life.panel!="" or phase!=Phase.FREE or inviting!="" or draft: return false
	if life.place=="street": return can_neighbors()
	return life.place in ["home","bed","night"] and slot.allowed(self,false)

func season_command(id:String) -> void:
	if id=="season_open":
		if not can_calendar(): return
		season_ready = can_neighbors() and (on_date() or shift.meet=="met" or breakfast.accompanied) and life.minutes<=1424
		life.panel = "seasons"
	elif life.panel!="seasons": return
	elif id in ["season_back","season_book"]:
		if festival_view:
			festival_view.free()
			festival_view = null
		if id=="season_back":
			life.panel = ""
			wait_release = true
			releasing = axes()!=Vector2.ZERO
	elif id=="season_go" and season_ready and not festival_view:
		# Keep the GLB, shaders and 3D actor rig out of the launcher's threaded 2D load.
		var scene = load("res://scripts/morning/seasons/outing.gd")
		if not scene or not scene.can_instantiate():
			message("湖畔暂时没有准备好。")
			return
		festival_view = scene.new()
		add_child(festival_view)
		festival_view.build(life)
	elif festival_view:
		var s = festival_view
		if id=="season_view": s.close = not s.close
		elif id=="season_photo":
			if s.flash>0. or s.age<.25: return
			if not testing and s.photo(self):
				s.flash = .28
				if s.stage==3: Journal.note(life,life.day,"season",[s.season,s.field.festival,s.saved_basename])
				s.say("合影已存进相册，回家放进相框吧。")
				play_cue("bell")
			else: s.say("未保存照片，请检查相册目录。")
			return
		elif id=="season_again" and s.stage==3: s.reset()
		elif id in ["season_pick0","season_pick1","season_pick2"]: s.select(int(id.right(1)))
	else: return
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func request(id:String) -> void:
	if id.begins_with("season_"):
		if not paused: season_command(id)
	elif life.panel=="seasons":
		if id=="pause": interact("pause")
	else: super.request(id)

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	var id := button_id(e.position) if click else ""
	if life.panel!="seasons":
		if (key and e.keycode==KEY_F8 and can_calendar()) or id=="season_open": request("season_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if key:
		match e.keycode:
			KEY_ESCAPE,KEY_K,KEY_F8: id = "season_back"
			KEY_E,KEY_ENTER,KEY_SPACE:
				if not festival_view: id = "season_go"
				elif festival_view.stage==3: id = "season_book"
				elif festival_view.season==3 and festival_view.stage<2: id = "season_pick1"
			KEY_1,KEY_2,KEY_3: id = "season_pick"+str(e.keycode-KEY_1)
			KEY_C: id = "season_photo"
			KEY_R: id = "season_again"
			KEY_V: id = "season_view"
	if id!="": request(id)

func _process(delta:float) -> void:
	if life.panel!="seasons":
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if festival_view and not paused: festival_view.tick(self,minf(delta,.1))
	queue_redraw()

func _draw() -> void:
	if life.panel!="seasons":
		super._draw()
		if can_calendar():
			var r := Notebook.free_spot(self,Rect2(30,177,176,44))
			if r.has_area():
				var i := Dates.season(life.day)
				house_button(r,"season_open",Dates.FESTS[i] if Dates.festive(life.day) else Dates.NAMES[i]+"季日历","F8")
		return
	if not festival_view:
		super._draw()
		buttons.clear()
		Almanac.book(self,season_ready)
		if paused: draw_activity_pause()
	else:
		buttons.clear()
		Almanac.outing(self,festival_view)
		draw_activity_pause()
