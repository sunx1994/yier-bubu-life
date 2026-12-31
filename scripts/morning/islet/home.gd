extends "res://scripts/morning/flight/home.gd"
## Reuse the aircraft viewport, camera, outfits and two live actors.
const Guide = preload("res://scripts/morning/islet/passport.gd")
const ISLET := "res://scripts/morning/islet/tour.gd"
var outing
var booklet:Guide

func on_pier() -> bool:
	return is_instance_valid(outing) and outing.visible

func can_read_isle() -> bool:
	return life.souvenirs.has("cloud_isle") and can_dress() and not flight and not excursion

func _exit_air(done:bool) -> void:
	outing = null
	super._exit_air(done)

func request(id:String) -> void:
	if booklet:
		if id in ["isle_back","isle_book"]:
			booklet = null
			if not flight:
				life.panel = ""
				wait_release = true
		elif id.begins_with("isle_"): booklet.command(id.trim_prefix("isle_"),life)
		else: return
	elif id=="isle_book" and (on_pier() or can_read_isle()):
		booklet = Guide.new(life)
		if not flight: life.panel = "isle_book"
	elif on_pier():
		if not id.begins_with("isle_"): return
		outing.command(id.trim_prefix("isle_"),self)
	elif id=="isle_open":
		if not skyride or flight.phase!="island" or flight.inbound: return
		if not is_instance_valid(outing):
			var script = load(ISLET)
			if not script or not script.can_instantiate(): return
			outing = script.new()
			skyride.world.add_child(outing)
			outing.build(self)
		outing.enter(self,"walk")
		play_cue("pop")
	else:
		super.request(id)
		return
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if booklet or on_pier():
		if click:
			var id := button_id(e.position)
			if id=="" and not booklet: outing.walk_to(e.position)
			else: request(id)
		elif press and Guide.KEYS.has(e.keycode): request("isle_"+Guide.KEYS[e.keycode])
		return
	if (press and e.keycode==KEY_O and can_read_isle()) or (click and button_id(e.position)=="isle_book"):
		request("isle_book")
		return
	if flight and flight.phase=="island" and ((press and e.keycode==KEY_B) or (click and button_id(e.position)=="isle_open")):
		request("isle_open")
		return
	super._input(e)

func _process(delta:float) -> void:
	if not booklet and not on_pier():
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if not booklet: outing.advance(self,minf(.08,delta))
	queue_redraw()

func draw_ui() -> void:
	if booklet:
		buttons.clear()
		booklet.draw(self)
		return
	super.draw_ui()
	if can_read_isle(): house_button(Rect2(22,423,146,45),"isle_book","海岛手册","O")
	if can_transit() and flying_date() and at_airport() and life.souvenirs.has("cloud_isle") and not life.flags.has("date_visited"):
		chip(Vector2(504,119),"sat_home","一起回家","home",true,false)

func _draw() -> void:
	if not on_pier():
		super._draw()
		return
	buttons.clear()
	draw_texture_rect(skyride.get_texture(),SCREEN,false)
	if booklet: booklet.draw(self)
	else: outing.controls(self)
