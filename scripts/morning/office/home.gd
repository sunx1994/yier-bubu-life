extends "res://scripts/morning/closet/home.gd"
## Only the pair edition swaps the office art. The tour is a transient overlay.
const Office = preload("res://scripts/morning/office/floor.gd")
const TOUR = "res://scripts/morning/office/tour.gd"
var tour

func _ready() -> void:
	hq = Office.new()
	super._ready()

func can_tour() -> bool:
	return life.place=="office" and not shift.brown and not paused and phone.page=="" \
		and life.panel=="" and pending=="" and timer<=0 and room_dest.x<0 and not walking \
		and phase==Phase.FREE and bento=="" and rain_scene=="" and not ride and curtain<=0.

func request(id:String) -> void:
	if not tour:
		if id=="sky_open" and can_tour():
			var scene = load(TOUR)
			if not scene or not scene.can_instantiate():
				message("全景暂时打不开，可以继续上班。")
				return
			buttons.clear()
			life.panel = "sky"
			tour = scene.new()
			add_child(tour)
			tour.build(self)
			play_cue("pop")
			queue_redraw()
		elif not id.begins_with("sky_"): super.request(id)
		return
	match id:
		"sky_exit":
			tour.free()
			tour=null
			life.panel=""
			buttons.clear()
			wait_release=true
			play_cue("tap")
			queue_redraw()
		"sky_0","sky_1","sky_2","sky_3": tour.show_floor(id.right(1).to_int())
		"sky_reset": tour.show_floor(tour.floor_id)
		"sky_more": tour.magnify(.34)
		"sky_less": tour.magnify(-.34)

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	var id := button_id(e.position) if click else ""
	if not tour:
		if (id=="sky_open" or (key and e.keycode==KEY_V)) and can_tour():
			request("sky_open")
		else: super._input(e)
		return
	if key:
		match e.keycode:
			KEY_ESCAPE,KEY_V: request("sky_exit")
			KEY_0,KEY_1,KEY_2,KEY_3: request("sky_"+str(e.keycode-KEY_0))
			KEY_LEFT,KEY_RIGHT: tour.angle += .28 if e.keycode==KEY_RIGHT else -.28
			KEY_EQUAL,KEY_PLUS,KEY_UP: request("sky_more")
			KEY_MINUS,KEY_DOWN: request("sky_less")
	elif click and id.begins_with("sky_"): request(id)
	else: tour.pointer(e)

func _process(delta:float) -> void:
	if not tour:
		super._process(delta)
		return
	mouse=get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_DRAG if tour.held else Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	tour.refresh(minf(delta,.08))
	queue_redraw()

func _draw() -> void:
	if tour:
		buttons.clear()
		tour.controls(self)
	else: super._draw()

func draw_ui() -> void:
	super.draw_ui()
	if can_tour():
		var r := Rect2(1110,91,144,39)
		var hot := hit(r,"sky_open")
		box(r,20,TEAL if hot else Color("17475af5"),CREAM,2,3)
		text_at("云上全景",r.get_center()-Vector2(15,0),17,CREAM)
		box(Rect2(1210,99,28,23),8,CREAM)
		text_at("V",Vector2(1224,110),16,INK,1,true)
