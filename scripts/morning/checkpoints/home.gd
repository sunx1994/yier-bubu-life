extends "res://scripts/morning/swim/home.gd"
## Only the full pair scene owns autosaves. Replays opt in with a private path.
const Profiles = preload("res://scripts/morning/checkpoints/profiles.gd")
const SaveUI = preload("res://scripts/morning/checkpoints/menu.gd")
var profiles:Profiles
var save_page := ""
var save_hint := ""
var save_confirm := ""
var quit_requested := false
var first_morning := {}
var waiting_for_stop := false

func _ready() -> void:
	super._ready()
	if not testing and get_tree().get_script()==null: start_profiles()

func start_profiles() -> void:
	if profiles or slot.path=="": return
	profiles = Profiles.new()
	profiles.base = slot.path
	first_morning = slot.snapshot(self)
	if profiles.refresh(self,true):
		save_page = "welcome"
		paused = true
		audio.stream_paused = true
	else:
		profiles.autosave(self)

# The normal slot does not accept a mall-in-progress. Use the same
# street landing as Mall.exit_mall without interrupting the current date.
func pendant_checkpoint(home:bool) -> bool:
	if not profiles: return true
	if home:
		life.panel = ""
		var safe := slot.allowed(self,false)
		if safe: flush_progress()
		life.panel = "pendant"
		return safe and not profiles.failed
	var record := slot.snapshot(self)
	record.game.panel = ""
	record.game.place = "street"
	record.game.position = mall.DOOR+Vector2(0,78)
	record.game.flags.erase("mall_floor")
	record.game.flags.erase("mall_feet")
	record.vertical = 1
	var ok := slot.persist(self,slot.path+".auto",record)
	profiles.failed = not ok
	if ok:
		record.erase("stamp")
		profiles.last = record
		profiles.saved = "自动保存  ·  "+Profiles.describe(record)
	return ok

func studio_checkpoint() -> bool:
	if not profiles: return true
	life.panel = ""
	var safe := slot.allowed(self,false) and not quit_requested and save_page!="welcome"
	if safe: flush_progress()
	life.panel = "studio"
	return safe and not profiles.failed

func swim_checkpoint() -> bool:
	if not profiles: return true
	life.panel = ""
	var safe := slot.allowed(self,false) and not quit_requested and save_page!="welcome"
	if safe: flush_progress()
	life.panel = "swim"
	return safe and not profiles.failed

func evening_checkpoint() -> void:
	if not profiles: return
	life.panel = ""
	flush_progress()
	life.panel = "nightlife"
	club.save_failed = profiles.failed

func route_checkpoint() -> void:
	if not profiles: return
	life.panel = ""
	flush_progress()
	life.panel = "worldtrip"
	if profiles.failed: atlas.hint = "自动保存失败，请返回街道后手动存档。"

func dream_checkpoint() -> void:
	if not profiles: return
	life.panel = ""
	flush_progress()
	life.panel = "dreams"
	if profiles.failed: dreams.hint = "自动保存失败，请回家后手动存档。"

func villa_checkpoint() -> void:
	# Only the existing stable 2D landing is serialized. Never persist a tour or a moving van.
	if not profiles: return
	life.panel = ""
	flush_progress()
	life.panel = "villa"
	if profiles.failed: villa.hint = "自动保存失败，回起居室后请手动存档。"

func flush_progress() -> void:
	if profiles and not quit_requested and save_page!="welcome":
		profiles.autosave(self)

func _notification(what:int) -> void:
	super._notification(what)
	if what in [NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_EXIT_TREE]:
		flush_progress()

func _process(delta:float) -> void:
	if save_page=="welcome":
		queue_redraw()
		return
	super._process(delta)
	if not profiles or paused or quit_requested: return
	profiles.cooldown -= delta
	# Save on the first idle frame after an action, even if a second panel
	# opens before the next periodic check.
	if not slot.allowed(self,false):
		waiting_for_stop = true
	elif profiles.cooldown<=0. or (waiting_for_stop and not profiles.failed):
		waiting_for_stop = false
		profiles.cooldown = .4
		flush_progress()

func use_slot(restore:bool) -> void:
	if not profiles:
		super.use_slot(restore)
		return
	var kind := "手动保存"
	if restore:
		if slot.source=="":
			var row := profiles.inspect_slot(self,profiles.current,true)
			if row.file=="": row = profiles.inspect_slot(self,profiles.current)
			slot.source = row.file
			kind = row.kind
		else: kind = profiles.rows[profiles.selected-1].kind
	super.use_slot(restore)
	slot.source = ""
	if slot.last_ok:
		profiles.remember(self,kind)
		save_hint = ("已读取%s" % kind if restore else "已保存")+"  ·  存档 %d"%profiles.current
		message(save_hint)
	else:
		save_hint = "读取失败，当前进度已保留。" if restore else "保存失败，请检查磁盘空间和写入权限。"

func _resume_pair() -> void:
	save_page = ""
	save_confirm = ""
	save_hint = ""
	# Rail and other restored scenes can intercept ordinary pause commands.
	paused = false
	confirming = false
	audio.stream_paused = false
	buttons.clear()

func _switch_profile(action:String) -> void:
	var index := profiles.selected
	var row:Dictionary = profiles.rows[index-1]
	var old := profiles.current
	var target := profiles.filename(index)
	if action=="load" and row.file=="": return
	if action=="new":
		if not slot.persist(self,target,first_morning.duplicate(true)):
			save_hint = "新游戏保存失败，原进度已保留。"
			return
		profiles.refresh(self)
		profiles.selected = index
	profiles.current = index
	slot.path = target
	paused = false
	if action=="load": slot.source = row.file
	elif action=="new": slot.source = target
	use_slot(action!="copy")
	paused = true
	if not slot.last_ok:
		profiles.current = old
		slot.path = profiles.filename(old)
		return
	_resume_pair()

func _exit_pair() -> void:
	quit_requested = true
	if not testing: get_tree().quit()

func save_action(action:String) -> void:
	buttons.clear()
	queue_redraw()
	if save_confirm!="":
		var pending_action := save_confirm
		if action not in ["yes","back"]: return
		save_confirm = ""
		if action=="back": return
		if pending_action=="discard": _exit_pair()
		else: _switch_profile(pending_action)
		return
	if save_page!="":
		if action.begins_with("row_"):
			profiles.selected = clampi(action.right(1).to_int(),1,3)
			save_hint = ""
		elif action=="back" and save_page!="welcome":
			save_page = ""
			save_hint = ""
		elif action in ["load","new","copy"]:
			if action=="copy" and save_page!="manage": return
			if not slot.allowed(self,true,true): return
			if (action!="load" and profiles.rows[profiles.selected-1].occupied) or (action=="load" and save_page=="manage"):
				save_confirm = action
			else: _switch_profile(action)
		return
	match action:
		"back","resume": _resume_pair()
		"manage":
			if not slot.allowed(self,false,true): return
			profiles.refresh(self)
			save_page = "manage"
			save_hint = ""
		"discard": save_confirm = action
		"save","save_exit":
			if not slot.allowed(self,false,true): return
			paused = false
			use_slot(false)
			paused = true
			if slot.last_ok and action=="save_exit": _exit_pair()

func _save_menu_open() -> bool:
	return profiles!=null and paused and phone.page=="" and life.panel=="" and not ride and not stroll

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	if _save_menu_open():
		if e is InputEventMouseMotion:
			mouse = e.position
			queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			save_action(button_id(e.position))
		elif press:
			if e.keycode==KEY_ESCAPE: save_action("back")
			elif save_confirm=="":
				if e.keycode in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
					if save_page=="": save_action("resume")
					elif save_page=="welcome" and not profiles.rows[profiles.selected-1].occupied: save_action("new")
					else: save_action("load")
				elif save_page!="" and e.keycode in [KEY_1,KEY_2,KEY_3]: save_action("row_%d"%(e.keycode-KEY_0))
				elif e.keycode==KEY_F2 and save_page=="": save_action("save")
		return
	if profiles and press and e.keycode in [KEY_F2,KEY_F3] and not paused and phone.page=="" and life.panel=="" and not ride and not stroll:
		if slot.allowed(self,e.keycode==KEY_F3): use_slot(e.keycode==KEY_F3)
		else: message("请等动作结束，在家、办公室或人行道上存读档。")
		return
	var was_paused := paused
	super._input(e)
	if not was_paused and paused and profiles:
		save_hint = ""
		flush_progress()

func pause_menu() -> void:
	if not profiles: super.pause_menu()
	elif not _save_menu_open():
		# Some classic dialogs have their own input routing while open.
		buttons.clear()
		dim()
		paper(Rect2(360,236,560,248),24)
		text_at("请先关掉当前面板再保存。",Vector2(640,310),22)
		cta(Rect2(485,368,310,60),"继续游戏","pause","E")

func _draw() -> void:
	super._draw()
	if _save_menu_open():
		buttons.clear()
		SaveUI.draw(self)
