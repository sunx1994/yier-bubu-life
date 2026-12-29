extends "res://scripts/morning/diary/week.gd"
const Layout = preload("res://scripts/morning/nest/layout.gd")
var nest := Layout.new()
var draft:Layout
var sitting := 0.

func refresh_nest() -> void:
	nest = Layout.new()
	nest.restore(self)

func use_slot(restore:bool) -> void:
	var previous = life
	super.use_slot(restore)
	if previous!=life: refresh_nest()

func interact(id:String) -> void:
	super.interact(id)
	if id=="reset": refresh_nest()

func _process(delta:float) -> void:
	super._process(delta)
	if not draft: return
	draft.age += delta
	sitting += delta
	flat.follow(draft,delta)

func _input(event:InputEvent) -> void:
	var key:bool = event is InputEventKey and event.pressed and not event.echo
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if draft:
		if draft.page=="move" and draft.editor.input(self,draft,event,id): return
		if key:
			match event.keycode:
				KEY_ESCAPE: id = "nest_back"
				KEY_ENTER,KEY_E: id = "nest_yes" if draft.page=="review" else "nest_back" if draft.page in ["inspect","done"] else "nest_review"
		if id.begins_with("nest_"): request(id)
		return
	if key and event.keycode==KEY_U and free_to_read(): id = "nest_open"
	if id.begins_with("nest_"):
		request(id)
		return
	super._input(event)

func open_catalogue() -> void:
	if not available(): return
	draft = Layout.new()
	draft.restore(self,true)
	life.panel = "nest"
	sitting = 0.
	buttons.clear()
	play_cue("pop")

func leave_catalogue() -> void:
	draft = null
	life.panel = ""
	wait_release = true
	buttons.clear()
	play_cue("tap")

func request(id:String) -> void:
	if draft:
		if life.panel!="nest" or paused or phone.page!="" or not id.begins_with("nest_"): return
		buttons.clear()
		if draft.page in ["inspect","done"]:
			if id=="nest_back": leave_catalogue()
			return
		var editor = draft.editor
		if draft.page=="review":
			if id in ["nest_back","nest_edit"]:
				editor.comparing = false
				draft.change("move" if editor.reviewing else "items")
			elif id=="nest_compare" and editor.reviewing:
				editor.comparing = not editor.comparing
			elif editor.comparing:
				editor.comparing = false
				draft.say("再看一眼新位置，喜欢就确认吧。")
			elif id=="nest_yes" and draft.confirm(self):
				refresh_nest()
				if draft.changed:
					var toy:String = nest.toys.get("shelf",nest.toys.get("desk",nest.toys.get("sofa","")))
					Journal.note(life,life.day,"nest",[nest.spot,toy])
				play_cue("bell")
			return
		if draft.page=="move" and (id in ["nest_undo","nest_redo","nest_reset","nest_gifts","nest_basics","nest_light"] or id.begins_with("nest_store_") or id.begins_with("nest_color_")):
			if id=="nest_light":
				editor.light_override = int(not editor.lighting(flat.night_light(life)))
				editor.warning = ""
				draft.say("只看看灯光，家里的时间不会变。")
			else: editor.command(draft,id)
			play_cue("tap")
			return
		var before:Dictionary = editor.snapshot(draft)
		if id=="nest_review":
			editor.reviewing = draft.page=="move" or not draft.points.is_empty() or not flat.positions.is_empty()
			editor.comparing = false
			editor.warning = ""
		match id:
			"nest_board":
				draft.change("move")
				editor.warning = ""
			"nest_back":
				leave_catalogue()
				return
			"nest_items","nest_photos","nest_toys","nest_review": draft.change(id.trim_prefix("nest_"))
			_:
				match draft.page:
					"items": draft.arrange(self,id)
					"photos": draft.photographs(id)
					"toys": draft.display(self,id)
		editor.record(draft,before)
		play_cue("tap")
		return
	if id.begins_with("nest_"):
		if not free_to_read(): return
		if id=="nest_open":
			stop_pair()
			if not breakfast.approach_pair(self,"nest",Flat.SPOTS.relax,Evening.COUCH):
				stop_pair()
				message("沙发旁有点挤，挪一步再试试吧。")
		elif id=="nest_zoom" and nest.spot!="":
			draft = Layout.new()
			draft.restore(self)
			for i in 2:
				if draft.prints[i]: draft.prints[i] = draft.gallery._load_photo(draft.pair[i],false)
			draft.change("inspect")
			life.panel = "nest"
			buttons.clear()
			play_cue("pop")
		return
	super.request(id)

func draw_ui() -> void:
	if draft:
		buttons.clear()
		flat.catalogue(self,draft)
		return
	super.draw_ui()
	if free_to_read(): flat.entry(self)

func paint_world() -> void:
	if draft and draft.page!="inspect": flat.preview(self,draft,sitting)
	else: super.paint_world()
