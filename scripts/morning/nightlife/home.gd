extends "res://scripts/morning/worldtrip/home.gd"
const Outing = preload("res://scripts/morning/nightlife/evening.gd")
const MusicUI = preload("res://scripts/morning/nightlife/panel.gd")
const CLUB_KEYS := {KEY_K:"back",KEY_ESCAPE:"back",KEY_E:"go",KEY_ENTER:"go",KEY_T:"talk",KEY_C:"photo",KEY_M:"song",
	KEY_N:"host",KEY_B:"food",KEY_H:"help",KEY_W:"warm",KEY_S:"spice",KEY_D:"serve",KEY_O:"order",KEY_R:"music"}
var club:Outing
var club_view

func evening_checkpoint() -> void:
	pass

func can_club() -> bool:
	if not can_transit() or waiting or not slot.allowed(self,false): return false
	return (life.weekend() and on_date()) or (life.flags.has("off") and shift.meet=="met" and breakfast.accompanied and not cinema_date())

func had_wine() -> bool:
	var data = life.souvenirs.get("nightlife")
	return data is Dictionary and data.get("wine") is int and data.wine==life.day

func can_motor() -> bool:
	return super.can_motor() and not had_wine()

func close_club() -> void:
	club.stop_audio()
	if club_view: club_view.free()
	club_view = null
	club = null
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	if had_wine(): message("今晚喝过酒啦，一起走路或坐公交回家吧。")
	queue_redraw()

func request(id:String) -> void:
	if not club:
		if id in ["bike","ride_start","motor_open"] and life.place=="street" and had_wine():
			message("今晚喝过酒啦，走路或搭公交吧。")
			return
		if id!="club_open":
			super.request(id)
			return
		if not can_club(): return
		var model
		if DisplayServer.get_name()!="headless":
			model = load("res://scripts/morning/nightlife/visit.gd")
			if not model or not model.can_instantiate():
				message("夜场还没准备好。")
				return
		club = Outing.new(life)
		life.panel = "nightlife"
		if model:
			club_view = model.new()
			add_child(club_view)
			club_view.build(self,club)
			club.player = AudioStreamPlayer.new()
			club_view.add_child(club.player)
			club.live = AudioServer.get_driver_name()!="Dummy"
	elif id=="pause":
		interact("pause")
		if club.player: club.player.stream_paused = paused
	elif not paused and id.begins_with("club_"):
		club.command(self,id.trim_prefix("club_"))
	else: return
	buttons.clear()
	queue_redraw()

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and club and not paused and club.stage in ["sing","cook"]:
		request("pause")

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click else ""
	if not club:
		if (key and e.keycode==KEY_K and can_club()) or id=="club_open": request("club_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if club.stage=="sing":
		if e is InputEventKey and not e.echo and e.keycode==KEY_SPACE:
			club.hit(e.pressed)
			return
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and (id=="club_hit" or not e.pressed):
			club.hit(e.pressed)
			return
	if key:
		if e.keycode in CLUB_KEYS: id = "club_"+CLUB_KEYS[e.keycode]
		elif e.keycode>=KEY_1 and e.keycode<=KEY_6: id = "club_"+str(e.keycode-KEY_1)
		elif e.keycode==KEY_TAB: id = "club_swap" if club.scene==0 else "club_share"
	if id!="": request(id)

func _process(delta:float) -> void:
	if not club:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		club.tick(self,delta)
		if club_view: club_view.refresh(delta)
	queue_redraw()

func _draw() -> void:
	if not club:
		super._draw()
		if can_club():
			for x in [1072,20,853,194,628,405]:
				var r := Notebook.free_spot(self,Rect2(x,359,180,42))
				if r.has_area():
					house_button(r,"club_open","唱歌夜宵","K")
					break
		return
	buttons.clear()
	if club_view: MusicUI.draw(self,club,club_view)
	draw_activity_pause()
