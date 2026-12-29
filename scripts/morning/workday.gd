extends "res://scripts/morning/home.gd"
## The pair has its own workday and explicit save slot.
const Shift = preload("res://scripts/morning/day.gd")
const DayView = preload("res://scripts/morning/day_view.gd")
const Slot = preload("res://scripts/morning/day_slot.gd")
var shift := Shift.new()
var slot := Slot.new()
var street_view := Life.new()

func _ready() -> void:
	super._ready()
	if testing: slot.path = ""
	# Rendering context only. Prevent Yier's shop targets from appearing on a delivery.
	street_view.place = "street"
	street_view.panel = "delivery"

func commit(id: String) -> void:
	var from := life.place
	super.commit(id)
	if id=="out" and from=="home" and life.place=="street":
		shift.active = breakfast.accompanied and not life.weekend()
		if shift.active: message("一起去公司吧！进办公室后，按 Tab 换布布接单。",4.)
	if id=="next" and from=="report" and life.place=="bed":
		var coins := shift.money
		shift = Shift.new()
		shift.money = coins
		var stats := breakfast.needs
		stats[0] = clampi(stats[0]-12,32,64)
		stats[1] = clampi(stats[1]+70,78,100)
		stats[2] = clampi(stats[2]-32,20,52)
		bubu = Evening.BEDSIDE
		return
	if not shift.active: return
	if id=="lobby" and life.place=="lobby":
		shift.feet = Shift.GATE
		breakfast.accompanied = false
	if id=="lift" and life.place=="office":
		message("一二到岗啦，按 Tab 换布布接咖啡单。",3.)
	if id=="return" and life.place=="night":
		bubu = SOFA
		if shift.meet=="met":
			shift.meet = "home"
			bubu = Breakfast.THRESHOLD
			message("一起到家啦！布布今天赚了 %d 币。" % Shift.JOB.fee if shift.order=="paid" else "一起到家啦！")
		elif shift.meet=="booked":
			message("错过碰面了，布布自己回到家了。")
	shift.reconcile(self)

func interact(id:String) -> void:
	if id=="reset": shift = Shift.new()
	super.interact(id)

func walk(delta:float,input_dir:=Vector2.ZERO) -> void:
	if not shift.brown: super.walk(delta,input_dir)

func walk_room(delta:float,input_dir:=Vector2.ZERO) -> void:
	if not shift.brown: super.walk_room(delta,input_dir)

func _process(delta:float) -> void:
	super._process(delta)
	if paused or phone.page!="" or life.panel!="": return
	if shift.brown and life.place=="office":
		traffic.tick(minf(delta,.1),elapsed,shift.feet,Vector2.INF)
	shift.tick(self,minf(delta,.1))
	shift.reconcile(self)

func request(id:String) -> void:
	if id.begins_with("pair_"):
		if id=="pair_restore": use_slot(true)
		elif id=="pair_save": use_slot(false)
		else: shift.command(self,id)
		return
	if shift.brown and not paused and phone.page=="" and id not in ["mute","phone","pause"]: return
	super.request(id)

func use_slot(restore:bool) -> void:
	if not slot.allowed(self,restore):
		shift.say("请等动作结束，在安全位置存读档。")
		return
	var ok: bool = slot.read_into(self) if restore else slot.write(self)
	var line := "已继续双熊的一天。" if restore else "双熊已存档，按 F3 可继续。"
	if not ok: line = "双熊档无效或不存在，当前进度保留。" if restore else "双熊档写入失败。"
	shift.say(line)
	message(line)

func _input(event:InputEvent) -> void:
	if paused or phone.page!="" or life.panel!="":
		super._input(event)
		return
	var press:bool = event is InputEventKey and event.pressed and not event.echo
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if press and life.place!="home" and event.keycode in [KEY_F2,KEY_F3] and (shift.active or life.place=="bed"):
		use_slot(event.keycode==KEY_F3)
		return
	if press and event.keycode==KEY_TAB and shift.can_split(self):
		request("pair_switch")
		return
	if id.begins_with("pair_"):
		request(id)
		return
	if shift.brown:
		if press:
			match event.keycode:
				KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: request(shift.next_action(self))
				KEY_P: request("phone")
				KEY_ESCAPE: request("pair_stop" if shift.target!="" else "pause")
		elif tap and id in ["mute","pause","phone"]: request(id)
		return
	super._input(event)

func paint_world() -> void:
	if not shift.brown:
		super.paint_world()
		return
	# Reuse the baked street, pedestrians and depth sorting. The original Life
	# object remains untouched, including its office position, agenda and flags.
	var owner := life
	var camera := Vector2(camera_x,camera_y)
	street_view.day = owner.day
	street_view.minutes = shift.now(self)
	street_view.position = shift.feet
	if owner.flags.has("off"): street_view.flags.off = true
	else: street_view.flags.erase("off")
	life = street_view
	follow_street()
	street()
	DayView.destination(self)
	life = owner
	camera_x = camera.x
	camera_y = camera.y

func street_actor() -> void:
	if shift.brown:
		DayView.courier(self)
		return
	super.street_actor()
	if shift.meet=="met" and breakfast.accompanied and not walking and store.pal.who(life)<0 and not City.bikes(life):
		icon("heart",life.position-Vector2(camera_x,camera_y)+Vector2(63,-173+3*sin(elapsed*4)),.85)

func draw_ui() -> void:
	if shift.brown:
		DayView.route_bar(self)
		if paused:
			buttons.clear()
			pause_menu()
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="": return
	if shift.can_split(self):
		DayView.office_bar(self)
	elif life.place=="bed" and timer<=0 and slot.exists():
		chip(Vector2(640,552),"pair_restore","F3  继续双熊的一天","clock",false,false)

func pause_menu() -> void:
	super.pause_menu()
	if not confirming:
		# The trial only writes on an explicit checkpoint, unlike the classic scene.
		cta(Rect2(402,492,476,68),"退出游戏（不自动保存）","quit","",true,21)
