extends "res://scripts/bear3d_lab/phase8.gd"
## One home, one household clock. The original report and wake scene stay 2D.
const Home = preload("res://scripts/bear3d_lab/home/room.gd")
const HomeBar = preload("res://scripts/bear3d_lab/home/bar.gd")
var entering := false
var remote := false

func _init() -> void:
	checkpoint.filename = "bear_home_3d_v1.bin"

func prepare_life() -> void:
	super.prepare_life()
	get_window().title = "熊熊的模拟人生 · 双熊的家   |   K 切换住宅    V 切换镜头"

func _entry_button() -> void:
	var screen := Bar._screen(self)
	var r := Rect2(screen.x*0.5-110,mini(89,int(screen.y*0.14)),220,42)
	box(r,21,Bar.TEAL if not hit(r,"kitchen8") else Color("357165"),Bar.PAPER,2)
	text_at("K    回到 3D 住宅",r.get_center(),19,Bar.PAPER)

func enter_kitchen() -> void:
	if not can_enter(): return
	if not kitchen:
		kitchen = Home.new()
		add_child(kitchen)
	in_kitchen = true
	resting = false
	walking = false
	fade = 0
	kitchen.interior.extras.reset(kitchen)
	kitchen.enter(self)
	_lock_input()

func commit(id: String) -> void:
	var before := life.place
	super.commit(id)
	if before!=life.place and id in ["wake","return"] and life.place in ["home","night"]:
		# Original wake runs inside a timed commit. Wait for pending to clear.
		entering = true

func _process(delta: float) -> void:
	super._process(delta)
	if entering and can_enter():
		entering = false
		enter_kitchen()

func _allow_plans() -> bool:
	return true

func plan(key: Key) -> void:
	if in_kitchen and key in [KEY_2,KEY_3] and (kitchen.holder==1 or kitchen.interior.extras.cup_bearer==1):
		district.day_state.announce("请先让布布放下手中物品")
		return
	super.plan(key)
	if in_kitchen: (kitchen as Home).sync_company(self)

func _input(event: InputEvent) -> void:
	var key: Key = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	if key==KEY_TAB and phone.page=="" and not resting and not district.paused:
		if in_kitchen and (kitchen as Home).solo:
			if kitchen.busy>0: return
			leave_kitchen()
			remote = true
		elif remote and outdoors and life.place in ["home","night"]:
			super._input(event)
			if not outdoors:
				remote = false
				enter_kitchen()
			return
	super._input(event)

func _load_progress() -> void:
	var old := life
	super._load_progress()
	if old!=life:
		entering = false
		remote = outdoors and life.place in ["home","night"] and life.flags.has("kitchen8")

func _draw() -> void:
	if not in_kitchen or phone.page!="":
		super._draw()
		return
	buttons.clear()
	HomeBar.draw(self,kitchen)
