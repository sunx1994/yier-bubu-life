extends "res://scripts/morning/pets/home.gd"
const Garden = preload("res://scripts/morning/farm/garden.gd")
const FarmPanel = preload("res://scripts/morning/farm/panel.gd")
const FARM_KEYS := {KEY_1:"tomato",KEY_2:"carrot",KEY_3:"berry",KEY_E:"go",KEY_ENTER:"go",
	KEY_F:"cook",KEY_N:"send",KEY_C:"photo",KEY_V:"lens",KEY_K:"back",KEY_ESCAPE:"back"}
var garden:Garden
var farm_view

func request(id:String) -> void:
	if not garden:
		if not id.begins_with("farm_"):
			super.request(id)
			return
		if id!="farm_open" or not can_pet(): return
		var scene = load("res://scripts/morning/farm/visit.gd")
		if not scene or not scene.can_instantiate():
			message("阳台暂时打不开。")
			return
		garden = Garden.new(life)
		life.panel = "farm"
		if DisplayServer.get_name()!="headless":
			farm_view = scene.new()
			add_child(farm_view)
			farm_view.build(self,garden)
		play_cue("pop")
	elif id=="pause":
		interact("pause")
	elif not paused and id.begins_with("farm_"):
		match id.trim_prefix("farm_"):
			"back":
				if garden.kitchen!="" and garden.action!="":
					return
				if garden.kitchen!="":
					garden.command(self,"cancel")
				else:
					if farm_view: farm_view.free()
					farm_view = null
					garden = null
					life.panel = ""
					wait_release = true
					releasing = axes()!=Vector2.ZERO
				play_cue("tap")
			"lens":
				if farm_view: farm_view.close = not farm_view.close
			"photo":
				if not farm_view or testing or farm_view.flash>0. or farm_view.age<.25: return
				if farm_view.photo(self,life.minutes):
					garden.remember(life,"photo",farm_view.saved_basename)
					farm_view.flash = .22
					garden.line = "拍好啦！去双熊相册里看看吧。"
					play_cue("bell")
				else: garden.line = "没存好，请检查相册目录。"
			_:
				if garden.action!="": return
				garden.command(self,id.trim_prefix("farm_"))
				play_cue("bell" if garden.action in ["pick","send","eat"] else "tap")
	else: return
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	if garden:
		if activity_paused(e): return
		if press and FARM_KEYS.has(e.keycode): request("farm_"+FARM_KEYS[e.keycode])
		elif tap: request(button_id(e.position))
		return
	if (press and e.keycode==KEY_H and can_pet()) or (tap and button_id(e.position)=="farm_open"):
		request("farm_open")
	else: super._input(e)

func _process(delta:float) -> void:
	if not garden:
		super._process(delta)
		return
	if not paused:
		var dt := minf(delta,.08)
		garden.advance(dt)
		if farm_view: farm_view.refresh(dt)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_pet():
		var r := Notebook.free_spot(self,Rect2(1102,359,156,45))
		if not r.has_area(): r = Notebook.free_spot(self,Rect2(22,359,156,45))
		if r.has_area(): house_button(r,"farm_open","阳台农场","H")

func _draw() -> void:
	if not garden:
		super._draw()
		return
	buttons.clear()
	if farm_view: draw_texture_rect(farm_view.get_texture(),SCREEN,false)
	FarmPanel.draw(self,garden)
	if farm_view and farm_view.flash>0.: draw_rect(SCREEN,Color(1,1,1,farm_view.flash*2.7))
	draw_activity_pause()
