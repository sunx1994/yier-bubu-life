extends "res://scripts/morning/office/home.gd"
## One lazy park viewport at a time. The 2D game owns all date and save state.
const PARKS := {"neighbors":"res://scripts/morning/neighbors/visit.gd",
	"swing":"res://scripts/morning/park/swing.gd",
	"meadow":"res://scripts/morning/meadow/outing.gd","lake":"res://scripts/morning/lake/outing.gd"}
const KEYS := {KEY_U:"neighbors_open",KEY_G:"swing_open",KEY_T:"meadow_open",KEY_L:"lake_open"}
var park_visit
var park_intro := 0
var swing:
	get: return park_visit if life.panel=="swing" else null
var meadow:
	get: return park_visit if life.panel=="meadow" else null

var lake:
	get: return park_visit if life.panel=="lake" else null

var neighbors:
	get: return park_visit if life.panel=="neighbors" else null

func can_swing() -> bool:
	return on_date() and _sidewalk()

func can_neighbors() -> bool:
	return _sidewalk() and phase==Phase.FREE and not City.bikes(life) and store.pal.who(life)<0 \
		and not shift.brown and not shift.moving and shift.target=="" and shift.order not in ["pickup","deliver"] \
		and shift.meet!="booked" and rain_scene=="" and crossing=="" and not stepping

func _sidewalk() -> bool:
	return life.place=="street" and not paused and life.panel=="" \
		and phone.page=="" and not walking and not has_route and room_dest.x<0 \
		and timer<=0. and pending=="" and mall.waiting=="" and not ride and not stroll \
		and curtain<=0. and not releasing and not Traffic.in_road(life.position.y)

func _enter_park(kind:String) -> void:
	var model = load(PARKS[kind])
	if not model or not model.can_instantiate():
		message("公园还没准备好，先在街上逛逛吧。")
		return
	if park_visit: park_visit.free()
	park_visit = model.new()
	add_child(park_visit)
	if kind=="neighbors":
		park_visit.build(life,on_date() or breakfast.accompanied or shift.meet=="met")
	else: park_visit.build(life)
	life.panel = kind
	park_intro = 0
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func request(id:String) -> void:
	if id in KEYS.values():
		var allowed := can_neighbors() if id=="neighbors_open" else can_swing()
		if park_visit:
			allowed = park_intro>=2 and id!=life.panel+"_open" and on_date()
		if allowed:
			_enter_park(id.trim_suffix("_open"))
		return
	if not park_visit:
		if not PARKS.has(id.get_slice("_",0)): super.request(id)
		return
	if id==life.panel+"_back":
		park_visit.free()
		park_visit = null
		life.panel = ""
		buttons.clear()
		wait_release = true
		releasing = axes()!=Vector2.ZERO
		play_cue("tap")
	elif park_intro>=2 and id.begins_with(life.panel+"_"):
		if id==life.panel+"_photo":
			if park_visit.flash>0. or (neighbors and neighbors.journal): return
			if not testing and park_visit.photo(self):
				park_visit.flash = .29
				park_visit.say("合影已存好，去相册选作相框吧。")
				play_cue("bell")
			else: park_visit.say("照片没存好，请检查相册目录。")
		else: park_visit.command(id)
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click and e.pressed else ""
	if key and e.keycode in KEYS and (park_visit or (can_neighbors() if e.keycode==KEY_U else can_swing())):
		id = KEYS[e.keycode]
	if id in KEYS.values():
		request(id)
		return
	if not park_visit:
		super._input(e)
		return
	if key:
		match e.keycode:
			KEY_C: request(life.panel+"_photo")
			KEY_V: request(life.panel+"_view")
			KEY_K,KEY_ESCAPE: request(life.panel+"_back")
			_:
				if not swing: request(park_visit.key(e.keycode))
				else:
					match e.keycode:
						KEY_E,KEY_ENTER,KEY_SPACE: request("swing_push")
						KEY_H: request("swing_hand")
						KEY_S: request("swing_stop")
	elif click:
		park_visit.drag = e.pressed and id==""
		if id!="": request(id)
	elif e is InputEventMouseMotion and park_visit.drag:
		park_visit.target_pan = clampf(park_visit.target_pan-e.relative.x*.004,-.65,.65)

func _process(delta:float) -> void:
	if not park_visit:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	park_intro = mini(park_intro+1,3)
	park_visit.refresh(minf(delta,.1))
	Input.set_default_cursor_shape(Input.CURSOR_DRAG if park_visit.drag else Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	queue_redraw()

func _draw() -> void:
	if not park_visit:
		super._draw()
		return
	buttons.clear()
	if park_intro>=2: park_visit.controls(self)
	else:
		draw_rect(SCREEN,CREAM)
		text_at("去松果集市" if neighbors else "一起去滨河公园",Vector2(640,360),24,TEAL)

func draw_ui() -> void:
	super.draw_ui()
	if can_neighbors(): chip(Vector2(1162,119),"neighbors_open","拜访街坊 · U","heart",false,false)
	if can_swing():
		chip(Vector2(389,498),"swing_open","公园秋千 · G","heart",false,false)
		chip(Vector2(1059 if cafe_invited() else 889,498),"meadow_open","草地放风筝 · T","heart",false,false)
		chip(Vector2(171 if cafe_invited() else 1128,498),"lake_open","湖上划船 · L","heart",false,false)
