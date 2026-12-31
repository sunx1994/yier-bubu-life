extends "res://scripts/bear3d_lab/phase10.gd"
## A view of the existing mall/store controller. Never dispatch a purchase here.
const Retail = preload("res://scripts/bear3d_lab/retail/room.gd")
const RetailSlot = preload("res://scripts/bear3d_lab/retail/checkpoint.gd")
const RetailBar = preload("res://scripts/bear3d_lab/retail/bar.gd")
var shops: Retail
var retail_3d := true
var clean_atrium := false
@export var preview_atrium := false

func _init() -> void:
	checkpoint = RetailSlot.new()

func prepare_life() -> void:
	if preview_atrium: checkpoint.filename = "bear_mall1_demo_v1.bin"
	super.prepare_life()
	get_window().title = "熊熊的模拟人生 · 松果商场    V 切镜头    K 切换室内"

func _ready() -> void:
	super._ready()
	if preview_atrium:
		var d := district.day_state
		d.yier.pos = d.stop("mall","yier")
		mall.enter(self)
		venue_changed()
		fade = 0.
		get_window().title = "松果商场 1F    右键旋转 · 滚轮缩放 · 中键平移 · V 跟随 · R 复位 · H 界面 · K 对比"

func retail_id() -> String:
	if outdoors or in_kitchen: return ""
	if life.place=="mall": return "mall"+str(mall.level)
	if life.place=="store" and store.kind in ["cloth","cafe"]: return store.kind
	return ""

func sync_shops(refresh := false) -> void:
	if retail_id()!="mall1": clean_atrium = false
	var id := retail_id() if retail_3d else ""
	if id=="":
		if shops and shops.visible:
			shops.hide()
			shops.cam.current = false
			shops.dragging = false
			_lock_input()
		return
	if not shops:
		shops = Retail.new()
		add_child(shops)
	if refresh or not shops.visible or shops.venue!=id:
		shops.enter(self,id)
		_lock_input()

func set_view() -> void:
	super.set_view()
	sync_shops()

func _load_progress() -> void:
	var old := life
	super._load_progress()
	if old!=life:
		retail_3d = true
		sync_shops(true)

func _process(delta: float) -> void:
	super._process(delta)
	sync_shops()
	if shops and shops.visible and not paused and phone.page=="":
		shops.sync(self,delta)

func walk_room(delta: float,input_dir := Vector2.ZERO) -> void:
	if not retail_3d or not shops or not shops.visible or retail_id()=="":
		super.walk_room(delta,input_dir)
		return
	var nav = navigator()
	var old: float = nav.steering_angle
	if testing and input_dir==Vector2.ZERO:
		input_dir = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
				int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	nav.steering_angle = 0. if shops.overview else shops.yaw
	if shops.overview and shops.suite.atrium:
		nav.steering_angle = shops.suite.atrium.azimuth
	super.walk_room(delta,input_dir)
	nav.steering_angle = old

func _input(event: InputEvent) -> void:
	if retail_id()=="":
		super._input(event)
		return
	var key: Key = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var ready_now := not paused and phone.page=="" and life.panel=="" and timer<=0.
	if ready_now and retail_id()=="mall1":
		if key==KEY_H:
			clean_atrium = not clean_atrium
			buttons.clear()
			queue_redraw()
			return
		if key==KEY_R and retail_3d and shops and shops.suite.atrium:
			shops.suite.atrium.reset_view(shops)
			return
	if ready_now and key==KEY_K:
		retail_3d = not retail_3d
		sync_shops()
		message("已回到 3D" if retail_3d else "按 K 回到 3D")
		return
	if ready_now and retail_3d and shops:
		if key==KEY_V:
			shops.overview = not shops.overview
			shops.dragging = false
			shops.camera_pose()
			return
		if event is InputEventMouse:
			shops.mouse_event(event)
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and button_id(event.position)=="":
				# Never let 3D clicks fall through to the 2D floor projection.
				var p := shops.floor_at(event.position)
				if Rect2(0,0,20,10).has_point(p):
					target_floor(p)
				return
	if shops and (not ready_now or key!=KEY_NONE): shops.dragging = false
	super._input(event)
	sync_shops()

func _draw() -> void:
	if clean_atrium and retail_id()=="mall1" and not paused and phone.page=="" and life.panel=="" and timer<=0.:
		buttons.clear()
		if not retail_3d:
			mall.scene(self,1)
			mall.people(self)
		return
	super._draw()

func paint_world() -> void:
	# Keep the original close-ups, including the coffee service and lift ride.
	if not shops or not shops.visible or retail_id()=="" or animation in ["mall_ride","mall_shot","mall_seal","mall_gift","pay"]:
		super.paint_world()
		return
	RetailBar.draw(self,shops)
