extends "res://scripts/morning/seasons/home.gd"
const Gathering = preload("res://scripts/morning/party/party.gd")
const FeastUI = preload("res://scripts/morning/party/panel.gd")
const PARTY_KEYS := {KEY_1:"pick0",KEY_2:"pick1",KEY_3:"pick2",KEY_E:"go",KEY_ENTER:"go",
	KEY_M:"menu",KEY_TAB:"next",KEY_T:"talk",KEY_V:"view",KEY_C:"photo",KEY_ESCAPE:"back",KEY_K:"back",KEY_F9:"back"}
var gathering:Gathering
var feast_view

func can_host() -> bool:
	return can_pet() and can_calendar() and not life.flags.has("visit") and not life.flags.has("hosted_today") \
		and life.minutes+Gathering.DURATION<1440 and (breakfast.active or life.place=="night")

func end_party() -> void:
	if feast_view: feast_view.free()
	feast_view = null
	gathering = null
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func request(id:String) -> void:
	if not gathering:
		if id=="party_open":
			if not can_host(): return
			gathering = Gathering.new(life)
			life.panel = "party"
			buttons.clear()
			play_cue("pop")
			queue_redraw()
		elif not id.begins_with("party_"): super.request(id)
		return
	if id=="pause":
		interact("pause")
		return
	if paused or not id.begins_with("party_"): return
	var cmd := id.trim_prefix("party_")
	if cmd=="back" or (cmd=="go" and gathering.stage=="farewell"):
		end_party()
		return
	if cmd=="view" and feast_view:
		feast_view.near_view = not feast_view.near_view
	elif cmd=="photo" and gathering.stage=="dinner":
		if not feast_view or feast_view.flash>0.: return
		if not testing and feast_view.photo(self):
			feast_view.flash = .29
			gathering.photo = feast_view.saved_basename
			Journal.note(life,life.day,"party",gathering.receipt())
			gathering.hint = "布布  ·  合影收进相册啦，日记里也有一张。"
			play_cue("bell")
		else: gathering.hint = "合影没存好，请检查相册目录。"
	else:
		gathering.command(self,cmd)
		if gathering.stage=="welcome" and not feast_view and DisplayServer.get_name()!="headless":
			var model = load("res://scripts/morning/party/visit.gd")
			if not model or not model.can_instantiate():
				gathering.enter("invite")
				gathering.hint = "餐厅还没准备好，稍后再试吧。"
				return
			feast_view = model.new()
			add_child(feast_view)
			feast_view.build(self,gathering)
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click else ""
	if not gathering:
		if (key and e.keycode==KEY_F9 and can_host()) or id=="party_open": request("party_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if key and PARTY_KEYS.has(e.keycode): id = "party_"+PARTY_KEYS[e.keycode]
	if id!="": request(id)

func _process(delta:float) -> void:
	if not gathering:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		var dt := minf(delta,.1)
		gathering.age += dt
		if feast_view: feast_view.refresh(dt)
		if gathering.stage=="farewell" and gathering.age>=1.75: end_party()
	queue_redraw()

func _draw() -> void:
	if not gathering:
		super._draw()
		if can_host():
			var r := Notebook.free_spot(self,Rect2(1067,177,186,44))
			if r.has_area(): house_button(r,"party_open","生日会" if Gathering.Record.birthday(life.day)>=0 else "请客吃饭","F9")
		return
	if not feast_view:
		super._draw()
		buttons.clear()
		FeastUI.invite(self,gathering)
		if paused: draw_activity_pause()
	else:
		buttons.clear()
		FeastUI.feast(self,gathering,feast_view)
