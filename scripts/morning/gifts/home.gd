extends "res://scripts/morning/rail/home.gd"
## The same G shortcut opens the keepsake box at home and the shop on the pier.
const CoastBook = preload("res://scripts/morning/gifts/book.gd")
const Showcase = preload("res://scripts/morning/gifts/case.gd")
var showcase:Showcase

func can_unpack() -> bool:
	return life.souvenirs.has("qinghai") and can_dress() and not excursion

func request(id:String) -> void:
	if showcase:
		if id=="case_close":
			showcase = null
			life.panel = ""
			wait_release = true
			play_cue("tap")
		elif id.begins_with("case_"): showcase.command(self,id.trim_prefix("case_"))
		else: return
		buttons.clear()
		queue_redraw()
		return
	if not id.begins_with("case_"):
		super.request(id)
		return
	if id!="case_open" or not can_unpack(): return
	var data := CoastBook.read(life)
	if not CoastBook.any(data): return
	showcase = Showcase.new(data)
	life.panel = "keepsakes"
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if showcase:
		if key and Showcase.KEYS.has(e.keycode): request("case_"+Showcase.KEYS[e.keycode])
		elif tap: request(button_id(e.position))
		return
	if (key and e.keycode==KEY_G and can_unpack()) or (tap and button_id(e.position)=="case_open"):
		request("case_open")
		return
	super._input(e)

func _process(delta:float) -> void:
	if not showcase:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	showcase.age += delta
	showcase.elapsed += delta
	queue_redraw()

func draw_ui() -> void:
	if showcase:
		buttons.clear()
		showcase.draw(self)
		return
	super.draw_ui()
	if life.souvenirs.has("qinghai") and can_transit() and at_terminal() and on_date() and not life.flags.has("date_visited"):
		chip(Vector2(502,119),"sat_home","带礼物回家","home",true,false)
	if can_unpack():
		var data := CoastBook.read(life)
		if CoastBook.any(data):
			var caption := "晴海收藏"
			if not data.cards.is_empty() and not data.cards[0].seen: caption = "晴海来信"
			if not data.gifts.is_empty() and not data.gifts[0].seen: caption = "晴海礼物"
			house_button(Rect2(22,479,146,45),"case_open",caption,"G")
