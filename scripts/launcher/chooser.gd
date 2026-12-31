extends "res://scripts/canvas.gd"
## This layer is last in the tree so a switch click never reaches either game.
signal selected(mode: int)
const MENU := -1
const NONE := -2
enum { CLASSIC, LAB, DUO }
const CLASSIC_BUTTON := Rect2(828,613,312,58)
const CARD_MODES := [DUO, LAB]
var last_2d := DUO
var loading_morning := false
const PREVIEWS := [preload("res://assets/flat/day.png"),preload("res://assets/launcher/pair.png")]
const CARDS := [Rect2(80,181,542,394),Rect2(658,181,542,394)]
const HOME := Rect2(0,104,43,40)
const SWAP := Rect2(43,104,74,40)
const NIGHT := Color("1d3e46")
const MINT := Color("9ddcca")
var mode := MENU
var opened := [false,false,false]
var hover := NONE
var error := ""
var sky := GradientTexture2D.new()

func _ready() -> void:
	setup_canvas()
	sky.fill = GradientTexture2D.FILL_RADIAL
	sky.fill_from = Vector2(0.5,0.38)
	sky.fill_to = Vector2(0.5,1.12)
	sky.gradient = Gradient.new()
	sky.gradient.colors = PackedColorArray([Color("386569"),Color("183447")])
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func refresh(current: int, available: Array) -> void:
	mode = current
	opened = available
	if mode in [CLASSIC, DUO]: last_2d = mode
	error = ""
	hover = NONE
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	queue_redraw()

func failed(title: String) -> void:
	error = title+" 暂时无法打开，已保留当前进度"
	queue_redraw()

func _other() -> int:
	return last_2d if mode == LAB else LAB

func _target(p: Vector2) -> int:
	if mode == MENU:
		if CLASSIC_BUTTON.has_point(p): return CLASSIC
		for i in CARDS.size():
			if CARDS[i].has_point(p): return CARD_MODES[i]
	else:
		if HOME.has_point(p): return MENU
		if SWAP.has_point(p): return MENU if mode == DUO else _other()
	return NONE

func _input(event: InputEvent) -> void:
	if loading_morning: return
	var choice := NONE
	if event is InputEventKey and event.pressed and not event.echo and not event.alt_pressed and not event.is_command_or_control_pressed():
		match event.keycode:
			KEY_F1:
				if mode != MENU: choice = MENU
			KEY_F4:
				if mode != MENU: choice = _other()
			KEY_1, KEY_KP_1, KEY_ENTER, KEY_KP_ENTER:
				if mode == MENU: choice = DUO
			KEY_2, KEY_KP_2:
				if mode == MENU: choice = LAB
			KEY_3, KEY_KP_3:
				if mode == MENU: choice = CLASSIC
	elif event is InputEventMouseMotion:
		var target := _target(event.position)
		if hover != target:
			hover = target
			if mode == MENU:
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover >= 0 else Input.CURSOR_ARROW)
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		choice = _target(event.position)
	if choice != NONE:
		get_viewport().set_input_as_handled()
		selected.emit(choice)

func _draw() -> void:
	if mode == MENU: _menu()
	elif mode == DUO:
		box(Rect2(-18,104,134,40),20,Color("15373af2"),Color("fff4d795"),1,3)
		text_at("F1 选择页",Vector2(55,124),16,GOLD if hover==MENU else CREAM)
	else: _tabs()
	if error != "":
		box(Rect2(415,578,450,44),22,NIGHT)
		text_at(error,Vector2(640,600),18,CREAM)

func _spark(p: Vector2, r: float, tint: Color) -> void:
	var pts := []
	for i in 8:
		pts.append(p+Vector2.UP.rotated(i*PI/4.)*r*(1.0 if i%2==0 else 0.35))
	polygon(pts,tint)

func _menu() -> void:
	draw_texture_rect(sky,SCREEN,false)
	for side in [-1,1]:
		_spark(Vector2(640+side*228,84),13,GOLD)
		_spark(Vector2(640+side*247,106),6,MINT)
		for i in 3:
			var foot := Vector2(640+side*(368+84*i),124-i%2*47)
			local_frame(foot,side*0.42)
			for toe in [Vector2(-10,-8),Vector2(0,-14),Vector2(10,-8)]:
				draw_circle(toe,4.0,Color("ffffff12"),true,-1,true)
			draw_circle(Vector2(0,3),9.0,Color("ffffff12"),true,-1,true)
			local_frame()
	text_at("熊熊的模拟人生",Vector2(640,95),54,NIGHT)
	text_at("熊熊的模拟人生",Vector2(640,91),54,CREAM)
	text_at("和布布一起起床，骑车时从 2D 走进 3D",Vector2(640,143),20,Color("c4e1d9"))
	for i in 2: _card(i)
	_key("F1",Vector2(174,642))
	text_at("返回选择页",Vector2(210,642),19,CREAM,HORIZONTAL_ALIGNMENT_LEFT)
	_key("F4",Vector2(378,642))
	text_at("切换版本",Vector2(414,642),19,CREAM,HORIZONTAL_ALIGNMENT_LEFT)
	draw_line(Vector2(528,630),Vector2(528,654),Color("749494"),1.5)
	text_at("各版本存档独立",Vector2(660,642),18,Color("c4e1d9"))
	box(CLASSIC_BUTTON,29,TEAL if hover == CLASSIC else NIGHT,MINT,2)
	_key("3",Vector2(873,642))
	text_at("经典 2D  ·  "+("继续游戏" if opened[CLASSIC] else "原版存档"),Vector2(1012,642),20,CREAM)

func _key(key: String, p: Vector2) -> void:
	box(Rect2(p-Vector2(23,16),Vector2(46,32)),9,NIGHT,Color("8fb8b4"),1)
	text_at(key,p,17,CREAM,HORIZONTAL_ALIGNMENT_CENTER,true)

func _picture(image: Texture2D, r: Rect2, zoom := 1.0) -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var inset := r.grow(-19)
	for i in 4:
		var center := [inset.position,Vector2(inset.end.x,inset.position.y),inset.end,Vector2(inset.position.x,inset.end.y)][i] as Vector2
		for j in 9:
			var at := center+Vector2.LEFT.rotated(PI/2.*(i+j/8.))*19.
			points.append(at)
			uvs.append((at-r.get_center())/r.size/zoom+Vector2(.5,.5))
	draw_polygon(points,PackedColorArray([Color.WHITE]),uvs,image)

func _card(index: int) -> void:
	var rect: Rect2 = CARDS[index]
	var accent := GOLD if index == 0 else MINT
	var target: int = CARD_MODES[index]
	if hover == target:
		rect.position.y -= 5
		box(rect.grow(5),34,accent)
	paper(rect,29)
	_picture(PREVIEWS[index],Rect2(rect.position+Vector2(11,11),Vector2(520,292)),1.65 if target == DUO else 1.0)
	if target == DUO:
		var feet := rect.position+Vector2(271,266)
		shadow(feet,280,40,.43)
		draw_texture_rect(tex("morning/hug21"),Rect2(feet-Vector2(221,209),Vector2(442,221)),false)
	var key := rect.position+Vector2(40,40)
	box(Rect2(key-Vector2(17,17),Vector2(34,34)),11,NIGHT)
	text_at(str(index+1),key,19,CREAM,HORIZONTAL_ALIGNMENT_CENTER,true)
	var title := "早安，布布  ·  双熊 2D" if target == DUO else "独立 3D  ·  自由探索"
	text_at(title,rect.position+Vector2(27,332),28,INK,HORIZONTAL_ALIGNMENT_LEFT)
	var hint := "自动保存  ·  F2 存档  ·  继续 / 新游戏" if target == DUO else "按 E 起床进入 3D  ·  F2 保存 / F3 读取"
	if opened[target]: hint = "本次游戏已暂停，可从离开的地方继续"
	text_at(hint,rect.position+Vector2(28,367),17,Color("785e50"),HORIZONTAL_ALIGNMENT_LEFT)
	var arrow := rect.position+Vector2(482,348)
	box(Rect2(arrow-Vector2(42,23),Vector2(84,46)),22,accent)
	var action := "继续" if opened[target] else "进入"
	if target == DUO and loading_morning: action = "加载中"
	text_at(action,arrow-Vector2(10,0),18,NIGHT)
	stroke([arrow+Vector2(18,-5),arrow+Vector2(23,0),arrow+Vector2(18,5)],NIGHT,2.6)

func _tabs() -> void:
	# Keep both actions in the left margin below the clock and away from the main HUD.
	box(Rect2(-18,104,135,40),20,Color("15373af2"),Color("fff4d795"),1,3)
	var ink := GOLD if hover == MENU else CREAM
	stroke([Vector2(12,124),Vector2(21,116),Vector2(30,124)],ink,2.3)
	stroke([Vector2(15,123),Vector2(15,131),Vector2(27,131),Vector2(27,123)],ink,2.1)
	draw_line(Vector2(43,114),Vector2(43,134),Color("ffffff55"),1.5)
	ink = GOLD if hover == _other() else CREAM
	stroke([Vector2(54,121),Vector2(68,121),Vector2(64,117)],ink,2)
	stroke([Vector2(68,127),Vector2(54,127),Vector2(58,131)],ink,2)
	text_at("3D" if mode==CLASSIC else "2D",Vector2(89,124),18,ink,HORIZONTAL_ALIGNMENT_CENTER,true)
