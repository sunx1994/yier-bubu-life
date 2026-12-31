extends "res://scripts/morning/islet/home.gd"
## The café is optional. Do not update the street, date or apartment under it.
const ShopShift = preload("res://scripts/morning/roastery/shift.gd")
const ShopUI = preload("res://scripts/morning/roastery/panel.gd")
const SHOP_VIEW := "res://scripts/morning/roastery/counter.gd"
const SHOP_KEYS := {KEY_1:"one",KEY_2:"two",KEY_3:"three",KEY_E:"go",KEY_ENTER:"go",
	KEY_SPACE:"go",KEY_TAB:"swap",KEY_P:"shop",KEY_R:"fill",KEY_V:"reset",KEY_C:"photo",
	KEY_K:"back",KEY_ESCAPE:"back",KEY_N:"back",KEY_H:"group"}
var baristas:ShopShift
var counter_view
var cashbook

func can_open_shop() -> bool:
	return on_date() and can_neighbors() and life.minutes<=ShopShift.Ledger.LAST

func can_read_accounts() -> bool:
	return life.souvenirs.get("roastery") is Dictionary and can_dress()

func _close_shop() -> void:
	if counter_view: counter_view.free()
	counter_view = null
	cashbook = null
	baristas = null
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func request(id:String) -> void:
	if cashbook:
		if id in ["beans_back","beans_go"]: _close_shop()
		return
	if baristas:
		if not id.begins_with("beans_"): return
		if id=="beans_photo":
			if counter_view.flash>0. or counter_view.age<.35 or baristas.phase in ["stock","close","receipt"]: return
			if baristas.phase=="group" and baristas.t<1.65: return
			if not testing and counter_view.photo(self,life.minutes):
				counter_view.flash = .22
				baristas.tell("小店的照片已经放进双熊相册。")
				play_cue("bell")
			else: baristas.tell("没存好，请检查相册目录。")
		else: baristas.command(id.trim_prefix("beans_"),self)
		if baristas.closed: _close_shop()
	elif id=="beans_open":
		if not can_open_shop(): return
		var model = load(SHOP_VIEW)
		if not model or not model.can_instantiate():
			message("小店暂时没开门。")
			return
		baristas = ShopShift.new(life)
		life.panel = "roastery"
		counter_view = model.new()
		add_child(counter_view)
		counter_view.build(self,baristas)
		play_cue("pop")
	elif id=="beans_book" and can_read_accounts():
		cashbook = ShopShift.Ledger.new(life,true)
		life.panel = "cashbook"
	else:
		if not id.begins_with("beans_"): super.request(id)
		return
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	if baristas or cashbook:
		if press and SHOP_KEYS.has(e.keycode): request("beans_"+SHOP_KEYS[e.keycode])
		elif tap: request(button_id(e.position))
		return
	if press and e.keycode==KEY_N and (can_open_shop() or can_read_accounts()):
		request("beans_open" if can_open_shop() else "beans_book")
	elif tap and button_id(e.position) in ["beans_open","beans_book"]: request(button_id(e.position))
	else: super._input(e)

func _process(delta:float) -> void:
	if not baristas and not cashbook:
		super._process(delta)
		return
	var dt := minf(delta,.08)
	if baristas:
		baristas.advance(dt)
		counter_view.refresh(dt)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_open_shop(): chip(Vector2(294,119),"beans_open","一起开店 · N","cup",true,false)
	if can_read_accounts(): house_button(Rect2(22,368,146,45),"beans_book","小店账本","N")
	if can_neighbors() and on_date() and not life.flags.has("date_visited") and ShopShift.Ledger.traded_today(life) \
			and not (at_airport() and life.souvenirs.has("cloud_isle")):
		chip(Vector2(504,119),"sat_home","一起回家","home",true,false)

func _draw() -> void:
	if baristas:
		buttons.clear()
		draw_texture_rect(counter_view.get_texture(),SCREEN,false)
		ShopUI.draw(self,baristas)
		if counter_view.flash>0.: draw_rect(SCREEN,Color(1,1,1,counter_view.flash*2.7))
		return
	super._draw()
	if cashbook:
		buttons.clear()
		draw_rect(SCREEN,Color("261a1680"))
		ShopUI.receipt(self,cashbook,null)
