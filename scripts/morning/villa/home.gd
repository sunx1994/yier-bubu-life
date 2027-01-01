extends "res://scripts/morning/party/home.gd"
const House = preload("res://scripts/morning/villa/deed.gd")
const HouseUI = preload("res://scripts/morning/villa/panel.gd")
const HOUSE_KEYS := {KEY_F10:"back",KEY_K:"back",KEY_ESCAPE:"back",KEY_E:"go",KEY_ENTER:"go",
	KEY_1:"yard",KEY_2:"hall",KEY_3:"loft",KEY_TAB:"next",KEY_G:"stairs",KEY_B:"bank",KEY_R:"refund",KEY_V:"view",KEY_C:"photo"}
var villa:House
var residence

func can_view_villa() -> bool:
	return can_pet() and can_calendar() and not life.flags.has("visit") and (breakfast.active or life.place=="night")

func leave_villa() -> void:
	if residence: residence.free()
	residence = null
	villa = null
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func interact(id:String) -> void:
	if id=="lease" and House.state(life).moved:
		message("已经搬进独栋啦。回家按 F10 去庭院。")
		return
	super.interact(id)

func request(id:String) -> void:
	if not villa:
		if id!="villa_open":
			if not id.begins_with("villa_"): super.request(id)
			return
		if not can_view_villa(): return
		villa = House.new(life)
		life.panel = "villa"
		if DisplayServer.get_name()!="headless":
			var model = load("res://scripts/morning/villa/visit.gd")
			if not model or not model.can_instantiate():
				leave_villa()
				message("看房暂时不可用。")
				return
			residence = model.new()
			add_child(residence)
			residence.build(self,villa)
		buttons.clear()
		queue_redraw()
		return
	if id=="pause":
		interact(id)
		return
	if paused or not id.begins_with("villa_"): return
	var cmd := id.trim_prefix("villa_")
	if cmd=="back":
		if villa.mode in ["bank","confirm"]: villa.change("tour")
		else: leave_villa()
	elif cmd=="photo" and villa.mode=="live" and not villa.stairs and residence and residence.flash<=0.:
		if not testing and residence.photo(self):
			residence.flash = .25
			var row = Journal.book(life).days.get(life.day,{}).get("villa",[villa.pick,4]).slice(0,2)
			row.append(residence.saved_basename)
			Journal.note(life,life.day,"villa",row)
			villa.hint = "新家的合影收进相册和日记啦。"
			villa_checkpoint()
			play_cue("bell")
		else: villa.hint = "合影未保存，请检查相册目录。"
	else: villa.command(self,cmd)
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click else ""
	if not villa:
		if (key and e.keycode==KEY_F10 and can_view_villa()) or id=="villa_open": request("villa_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if key and HOUSE_KEYS.has(e.keycode): id = "villa_"+HOUSE_KEYS[e.keycode]
	if id!="": request(id)

func _process(delta:float) -> void:
	if not villa:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		var dt := minf(delta,.1)
		villa.tick(self,dt)
		if residence: residence.refresh(dt)
	queue_redraw()

func _draw() -> void:
	if not villa:
		super._draw()
		if can_view_villa():
			var r := Notebook.free_spot(self,Rect2(1055,236,198,44))
			if r.has_area(): house_button(r,"villa_open",House.caption(life),"F10")
		return
	buttons.clear()
	if residence: HouseUI.draw(self,villa,residence)

func villa_checkpoint() -> void:
	# The full launcher overrides this hook. Replays without profiles stay in memory.
	pass
