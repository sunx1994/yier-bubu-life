extends "res://scripts/morning/dreams/home.gd"
const JourneyBook = preload("res://scripts/morning/worldtrip/pass.gd")
const AtlasUI = preload("res://scripts/morning/worldtrip/panel.gd")
const WORLD_KEYS := {KEY_F12:"back",KEY_ESCAPE:"back",KEY_K:"back",KEY_E:"go",KEY_ENTER:"go",
	KEY_1:"0",KEY_2:"1",KEY_3:"2",KEY_4:"3",KEY_C:"snap",KEY_V:"view",KEY_TAB:"swap"}
const SkiRun = preload("res://scripts/morning/ski/run.gd")
const SkiUI = preload("res://scripts/morning/ski/panel.gd")
var ski:SkiRun
var atlas:JourneyBook
var vista

func route_checkpoint() -> void:
	pass

func can_depart() -> bool:
	return life.weekend() and on_date() and can_transit() and slot.allowed(self,false) and not waiting

func travel_book() -> bool:
	return life.souvenirs.has("worldtrip") and can_view_villa()

func leave_stop() -> void:
	if vista: vista.free()
	vista = null
	atlas.change("map")

func swap_slope(path:String,session) -> bool:
	if DisplayServer.get_name()=="headless": return true
	var scene = load(path)
	if not scene or not scene.can_instantiate(): return false
	if vista: vista.free()
	vista = scene.new()
	add_child(vista)
	vista.build(self,session)
	return true

func close_ski() -> void:
	if not swap_slope("res://scripts/morning/worldtrip/visit.gd",atlas): return
	ski = null
	wait_release = true
	releasing = axes()!=Vector2.ZERO

func _notification(what:int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and ski: ski.stop_keys()

func world_command(cmd:String) -> void:
	if ski: return
	if cmd=="ski" and atlas.mode=="visit" and atlas.index==0 and atlas.paid():
		var session := SkiRun.new(life)
		if swap_slope("res://scripts/morning/ski/visit.gd",session): ski = session
		else: atlas.hint = "雪场暂时未开放。"
		return
	if cmd=="back":
		if atlas.mode!="map": leave_stop()
		else:
			atlas = null
			life.panel = ""
			wait_release = true
			releasing = axes()!=Vector2.ZERO
			play_cue("tap")
		return
	if atlas.mode=="map":
		if cmd in ["0","1","2","3","swap"]:
			atlas.index = (atlas.index+1)%4 if cmd=="swap" else cmd.to_int()
			atlas.hint = ""
			play_cue("tap")
		elif cmd=="go" and not atlas.home:
			var model
			if DisplayServer.get_name()!="headless":
				model = load("res://scripts/morning/worldtrip/visit.gd")
				if not model or not model.can_instantiate():
					atlas.hint = "景区暂时未开放，没有扣款。"
					return
			if atlas.start(self) and model:
				vista = model.new()
				add_child(vista)
				vista.build(self,atlas)
		return
	if atlas.mode!="visit": return
	if cmd=="view": atlas.wide = not atlas.wide
	elif cmd in ["0","1","swap"] and not atlas.complete:
		atlas.choice = 1-atlas.choice if cmd=="swap" else cmd.to_int()
		atlas.hint = ""
		play_cue("tap")
	elif cmd=="go":
		if atlas.complete and (atlas.action<0. or atlas.action>=2.5): atlas.action = 0.
		else: atlas.finish(self)
	elif cmd=="snap" and vista and vista.flash<=0. and atlas.age>.45:
		if not testing and vista.photo(self):
			vista.flash = .28
			atlas.hint = "合影已收进双熊相册。"
			if atlas.complete:
				atlas.diary(self,vista.saved_basename)
				atlas.save(self)
			play_cue("bell")
		else: atlas.hint = "照片未保存，请检查相册目录。"

func request(id:String) -> void:
	if not atlas:
		if id!="world_open":
			if not id.begins_with("world_"): super.request(id)
			return
		var home_read := travel_book()
		if not home_read and not can_depart(): return
		atlas = JourneyBook.new(life,home_read)
		life.panel = "worldtrip"
		play_cue("pop")
	elif id=="pause":
		if ski: ski.stop_keys()
		interact(id)
		return
	elif ski and not paused and id.begins_with("ski_"): ski.command(self,id.trim_prefix("ski_"))
	elif not paused and id.begins_with("world_"): world_command(id.trim_prefix("world_"))
	else: return
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click else ""
	if not atlas:
		if id=="world_open" or (key and e.keycode==KEY_F12 and (can_depart() or travel_book())): request("world_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if ski:
		if e is InputEventKey:
			if e.pressed: ski.held[e.keycode] = true
			else: ski.held.erase(e.keycode)
			if key and SkiRun.KEYS.has(e.keycode): id = "ski_"+SkiRun.KEYS[e.keycode]
	elif key and e.keycode==KEY_R: id = "world_ski"
	elif key and WORLD_KEYS.has(e.keycode): id = "world_"+WORLD_KEYS[e.keycode]
	if id!="": request(id)

func _process(delta:float) -> void:
	if not atlas:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		var dt := minf(.1,delta)
		if ski: ski.tick(self,dt)
		else: atlas.tick(self,dt)
		if vista: vista.refresh(dt)
	queue_redraw()

func _draw() -> void:
	if not atlas:
		super._draw()
		if can_depart() or travel_book():
			var r := Notebook.free_spot(self,Rect2(1072,531,180,42))
			if r.has_area(): house_button(r,"world_open","旅行手册" if travel_book() else "世界旅行","F12")
		return
	buttons.clear()
	if ski and vista: SkiUI.draw(self,ski,vista)
	elif atlas.mode=="map": AtlasUI.map_page(self,atlas)
	elif vista:
		AtlasUI.scene(self,atlas,vista)
		if atlas.mode=="visit" and atlas.index==0:
			cta(Rect2(456,23,202,46),"去滑雪","world_ski","R",false,18)
	draw_activity_pause()
