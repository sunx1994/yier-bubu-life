extends "res://scripts/morning/plans/home.gd"
const Family = preload("res://scripts/morning/pets/family.gd")
const PetPanel = preload("res://scripts/morning/pets/panel.gd")
const PetWalk = preload("res://scripts/morning/pets/walk.gd")
const PET_VIEW := "res://scripts/morning/pets/visit.gd"
const PET_KEYS := {KEY_1:"cat",KEY_2:"dog",KEY_R:"name",KEY_F:"eat",KEY_P:"play",KEY_S:"sleep",
	KEY_K:"back",KEY_ESCAPE:"back",KEY_C:"photo",KEY_V:"lens"}
var family:Family
var pet_view
var companion:PetWalk
var pet_mini

func _forget_companion() -> void:
	if pet_mini: pet_mini.free()
	pet_mini = null
	companion = null

func use_slot(restore:bool) -> void:
	var previous = life
	super.use_slot(restore)
	if previous!=life: _forget_companion()

func _pet_walk(dt:float) -> void:
	var p := Family.read(life) if together() or life.flags.get("solo_focus",false) else {}
	if companion and (p.is_empty() or companion.at_home!=life.place or companion.label!=p.name or companion.kind!=p.kind):
		_forget_companion()
	if p.is_empty() or paused or life.panel!="" or phone.page!="": return
	if not companion:
		companion = PetWalk.new(self,p)
		if DisplayServer.get_name()!="headless":
			pet_mini = load("res://scripts/morning/pets/mini.gd").new()
			add_child(pet_mini)
			pet_mini.build(p.kind)
	companion.advance(self,p,dt)
	if pet_mini: pet_mini.update_pose(companion)

func draw_companion(base:String,night:bool) -> void:
	if not pet_mini: return
	var point:Vector2 = flat.screen(companion.feet)
	var scale_px := 105.*Family.size_for(Family.read(life))
	draw_texture_rect(pet_mini.get_texture(),Rect2(point-Vector2(.5,.73)*scale_px,Vector2.ONE*scale_px),
		false,Color("e1c4b8") if night else Color.WHITE)
	if companion.greeting:
		icon("heart",point+Vector2(-19,-76+sin(companion.age*5.)*4.),.75)
	flat.occlude(self,base,night,companion.feet)

func can_pet() -> bool:
	return can_dress() and not waiting and crossing=="" and not shift.brown

func _pet_command(cmd:String) -> void:
	match cmd:
		"back":
			var adopted := family.adopted
			if pet_view: pet_view.free()
			pet_view = null
			family = null
			life.panel = ""
			wait_release = true
			releasing = axes()!=Vector2.ZERO
			play_cue("tap")
			if adopted:
				message("小家伙跟着双熊档保存。"+("按 F2 存档吧。" if slot.allowed(self,false) else "出门回家后记得按 F2。"),4.)
		"photo":
			if family.data.is_empty() or not pet_view or pet_view.flash>0. or pet_view.age<pet_view.ready_time: return
			if not testing and pet_view.photo(self,life.minutes):
				family.remember_photo(life,pet_view.saved_basename)
				pet_view.flash = .22
				family.line = "拍好啦！我们的合影可以放进家里的相框。"
				play_cue("bell")
			else: family.line = "没存好，请检查相册目录。"
		"lens":
			if pet_view: pet_view.close = not pet_view.close
		_:
			family.command(life,cmd)
			play_cue("pop" if cmd=="adopt" else "tap")

func request(id:String) -> void:
	if family:
		if id=="pause": interact("pause")
		elif not paused and id.begins_with("pet_"): _pet_command(id.trim_prefix("pet_"))
	elif id=="pet_open":
		if not can_pet(): return
		var view = load(PET_VIEW)
		if not view or not view.can_instantiate():
			message("小家伙还没准备好。")
			return
		family = Family.new(life)
		life.panel = "pets"
		if DisplayServer.get_name()!="headless":
			pet_view = view.new()
			add_child(pet_view)
			pet_view.build(self,family)
		play_cue("pop")
	else:
		if not id.begins_with("pet_"): super.request(id)
		return
	buttons.clear()
	queue_redraw()

func activity_paused(e:InputEvent) -> bool:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_PAUSE or (paused and e.keycode in [KEY_E,KEY_ENTER,KEY_ESCAPE]):
			request("pause")
			return true
	if paused and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if button_id(e.position)=="pause": request("pause")
		return true
	return paused

func draw_activity_pause() -> void:
	if paused:
		buttons.clear()
		dim()
		paper(Rect2(435,267,410,187))
		text_at("已暂停",Vector2(640,318),26)
		cta(Rect2(512,362,256,54),"继续游戏","pause","E")
	else:
		house_button(Rect2(685,27,130,43),"pause","暂停","Ⅱ")

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	if family:
		if activity_paused(e): return
		if press and e.keycode in [KEY_E,KEY_ENTER]: request("pet_adopt" if family.data.is_empty() else "pet_pet")
		elif press and PET_KEYS.has(e.keycode): request("pet_"+PET_KEYS[e.keycode])
		elif tap: request(button_id(e.position))
		return
	if (press and e.keycode==KEY_B and can_pet()) or (tap and button_id(e.position)=="pet_open"):
		request("pet_open")
	else: super._input(e)

func _process(delta:float) -> void:
	if not family:
		super._process(delta)
		_pet_walk(minf(delta,.08))
		return
	var dt := minf(delta,.08)
	if not paused:
		family.advance(dt)
		if pet_view: pet_view.refresh(dt)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_pet():
		var r := Notebook.free_spot(self,Rect2(1102,415,156,45))
		if not r.has_area(): r = Notebook.free_spot(self,Rect2(22,421,156,45))
		if r.has_area():
			var p := Family.read(life)
			house_button(r,"pet_open","领养伙伴" if p.is_empty() else "陪"+p.name,"B")

func _draw() -> void:
	if not family:
		super._draw()
		return
	buttons.clear()
	if pet_view:
		draw_texture_rect(pet_view.get_texture(),SCREEN,false)
		if not family.data.is_empty() and family.action!="sleep":
			var head:Vector2 = pet_view.camera.unproject_position(pet_view.pet.head.global_position)
			hit(Rect2(head-Vector2(65,55),Vector2(130,110)),"pet_pet")
	PetPanel.draw(self,family)
	if pet_view and pet_view.flash>0.: draw_rect(SCREEN,Color(1,1,1,pet_view.flash*2.7))
	draw_activity_pause()
