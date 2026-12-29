extends "res://scripts/morning/friday/friday.gd"
const Journal = preload("res://scripts/morning/diary/journal.gd")
const Pages = preload("res://scripts/morning/diary/pages.gd")
const Stars = Journal.Stars
var diary := Pages.new()
var old_print := {}

func use_slot(restore:bool) -> void:
	var previous = life
	# Snapshot the same dated receipts on both sides of a round trip, including
	# weekend photos taken immediately before an F2 save.
	if not restore and slot.allowed(self,false): Journal.collect(life)
	super.use_slot(restore)
	if life!=previous:
		diary = Pages.new()
		Journal.collect(life)

func free_to_read() -> bool:
	return available() and phase==Phase.FREE and room_dest.x<0 and not has_route and pending=="" \
		and not walking and not stepping and not breakfast.carrying(life) and not ride and not stroll and curtain<=0.

func shared_moment(kind:String) -> void:
	if Journal.complete(life,kind):
		play_cue("bell")
		message("布布：早饭吃完啦。小搭档，我们说到做到！" if kind=="breakfast" else "布布：小搭档，这就是说好的那个抱抱。",5.)
	if Stars.finish(life,Journal.book(life),kind): play_cue("bell")

func commit(id:String) -> void:
	var meal := id in Breakfast.MEALS and breakfast.sharing and not life.flags.has(id)
	var tucked := evening.shared_bed and life.place=="night"
	if id=="next" and life.place=="report": Journal.collect(life)
	super.commit(id)
	if meal and life.flags.has(id):
		if id=="breakfast": shared_moment("breakfast")
		elif life.flags.get("groceries",{}).get("state")!="shared" or id=="dinner": shared_moment("dinner")
	elif id=="sleep" and tucked and life.place=="report": Journal.note(life,life.day,"bed")
	elif id=="wake" and life.place=="home":
		diary = Pages.new()
		var j := Journal.collect(life)
		var plan := Journal.pending(j,life.day)
		if breakfast.active: Stars.suggest(life,j,not plan.is_empty())
		if breakfast.active and not plan.is_empty() and plan.made<life.day:
			message("布布：小搭档，还记得吗？说好要"+Journal.WISH[plan.goal]+"。",timer+5.)
	elif id=="return" and life.place=="night" and not Stars.offer(life).is_empty():
		if Stars.finish(life,Journal.collect(life),"return"): play_cue("bell")

func walk_room(delta:float,input_dir:=Vector2.ZERO) -> void:
	var hugging := phase==Phase.HUG and not evening.bedtime_hug
	super.walk_room(delta,input_dir)
	if hugging and phase==Phase.FREE: shared_moment("hug")

func _finish_cover() -> void:
	# Only record completed rides and names actually returned by the camera.
	if crossing in ["back","enter"] and stage:
		if stroll and stage.last_photo!="": Journal.note(life,life.day,"river",[stage.last_photo.get_file()])
		if ride and ride.travelled: Journal.note(life,life.day,"bridge")
	super._finish_cover()

func meet() -> void:
	# The two sofa landing spots are separated by furniture. When the player
	# asks for a hug there, walk both bears out into the clear aisle first.
	if phase==Phase.ASK and room_pos.is_equal_approx(Flat.SPOTS.relax) and bubu.is_equal_approx(Evening.COUCH):
		var left := Vector2(7.125,2.25)
		if clear_between(left,left+GAP) and breakfast.approach_pair(self,"",left+GAP,left): return
	super.meet()

func walk_to_book() -> void:
	if not free_to_read(): return
	switch_to(false)
	stop_pair()
	if not breakfast.approach_pair(self,"diary",Flat.SPOTS.relax,Evening.COUCH):
		stop_pair()
		message("沙发旁有点挤，挪一步再试试吧。")

func read_together() -> void:
	if not available() or diary.kind=="" or diary.scene!="": return
	diary.change(self,"talk")
	note_time = 0.
	play_cue("pop")

func _process(delta:float) -> void:
	super._process(delta)
	var topic := "film" if friday.scene=="invite" else ("cafe" if inviting=="ask" else "")
	if topic=="": old_print = {}
	elif old_print.is_empty():
		var p := Stars.offer(life)
		if p.get("kind")==topic: old_print = Pages.print_of(self,p.origin,topic)
	if diary.scene!="" and not paused and phone.page=="":
		diary.age += delta
		diary.turn = maxf(0.,diary.turn-delta)

func _input(event:InputEvent) -> void:
	var press:bool = event is InputEventKey and event.pressed and not event.echo
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if diary.scene!="":
		if press:
			match event.keycode:
				KEY_ESCAPE,KEY_J: id = "log_close"
				KEY_LEFT: id = "log_prev"
				KEY_RIGHT: id = "log_next"
				KEY_TAB: id = "log_other"
				KEY_E,KEY_ENTER,KEY_SPACE: id = "log_read" if diary.scene=="pages" else "log_close"
				_:
					if event.keycode>=KEY_1 and event.keycode<=KEY_7: id = "log_day"+str(event.keycode-KEY_1)
		if id.begins_with("log_"): request(id)
		return
	if id in ["log_open","log_post"] or (press and event.keycode==KEY_J and free_to_read()):
		request("log_post" if id=="log_post" else "log_open")
		return
	super._input(event)

func request(id:String) -> void:
	if diary.scene!="":
		if id.begins_with("log_") and not paused and phone.page=="" and life.panel=="diary": diary.command(self,id)
		return
	if id in ["log_open","log_post"]:
		if free_to_read():
			if id=="log_post" and diary.post_kind(life)=="": return
			stop_pair()
			diary.open(self)
			if id=="log_post": diary.post(self)
		return
	if not id.begins_with("log_"): super.request(id)

func interact(id:String) -> void:
	if id=="reset": diary = Pages.new()
	super.interact(id)

func paint_world() -> void:
	if diary.scene in ["talk","signed"]: flat.reading(self,diary)
	else: super.paint_world()

func draw_ui() -> void:
	if diary.scene!="":
		buttons.clear()
		flat.diary_controls(self,diary)
		return
	super.draw_ui()
	if free_to_read():
		flat.bookmark(self)
	elif not old_print.is_empty() and not paused and phone.page=="" and (inviting=="ask" or friday.scene=="invite"):
		flat.star_hint(self,old_print,invite_time if inviting=="ask" else friday.age)
