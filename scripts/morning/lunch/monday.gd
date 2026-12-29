extends "res://scripts/morning/sunday/invite.gd"
## A single opt-in detour. The original office owns the pantry walk and the
## only call to Life.execute("lunch"), including its clock, stats and guards.
const Box = preload("res://scripts/morning/lunch/box.gd")
const LunchView = preload("res://scripts/morning/lunch/view.gd")
const LunchPhone = preload("res://scripts/morning/lunch/phone.gd")
var bento := ""
var dish := ""
var helping := false
var age := 0.
var flash := 0.

func offer_bento() -> bool:
	return life.place=="home" and life.day%7==1 and not life.weekend() and breakfast.active and available() and phase==Phase.FREE and room_dest.x<0 and not breakfast.carrying(life) and not life.flags.has("bento")

func set_bento(next:String) -> void:
	bento = next
	age = 0.
	flash = 0.
	buttons.clear()
	note_time = 0.
	life.panel = "" if next in ["","walking","eating"] else "bento"

func walk_to_kitchen(both:bool) -> void:
	helping = both
	var white:Vector2 = Flat.SPOTS.stove if both else room_pos
	stop_pair()
	for spot in [Flat.SPOTS.prep,Flat.SPOTS.fridge,Flat.SPOTS.stove]:
		if white.distance_to(spot)<CLEARANCE: continue
		if breakfast.approach_pair(self,"bento",white,spot):
			set_bento("walking")
			return
	stop_pair()
	set_bento("")
	message("灶台这边有点挤，挪一步再来吧。")

func start_packing() -> void:
	if bento!="walking": return
	direction = -1
	if helping: vertical = -1
	set_bento("packing")
	play_cue("tap")

func _process(delta:float) -> void:
	super._process(delta)
	if bento=="" or paused or phone.page!="": return
	age += delta
	flash = maxf(0.,flash-delta)
	if bento=="packing" and age>=4.8:
		Box.pack(life,dish,helping)
		set_bento("")
		switch_to(false)
		message("便当装进包啦，午休去茶水间打开吧。",4.)
		play_cue("bell")
	elif bento=="opening" and age>=1.18:
		set_bento("open")
		play_cue("pop")

func _input(event:InputEvent) -> void:
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if bento!="" and not paused:
		if bento=="eating":
			if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE: request("pause")
			return
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE: id = "bento_cancel"
				KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:
					id = {"choose":"bento_egg","help":"bento_solo","closed":"bento_open","open":"bento_eat"}.get(bento,"")
				KEY_1: id = "bento_egg" if bento=="choose" else "bento_solo"
				KEY_2: id = "bento_toast" if bento=="choose" else "bento_both"
				KEY_C: id = "bento_snap"
		if id.begins_with("bento_"): request(id)
		return
	if id.begins_with("bento_") and phone.page=="":
		request(id)
		return
	super._input(event)

func request(id:String) -> void:
	if bento=="eating" and not paused and id!="pause": return
	if bento!="" and bento!="eating":
		if id=="bento_cancel":
			if bento=="walking": stop_pair()
			set_bento("")
		elif bento=="choose" and id in ["bento_egg","bento_toast"]:
			dish = id.trim_prefix("bento_")
			set_bento("help")
		elif bento=="help" and id in ["bento_solo","bento_both"]:
			walk_to_kitchen(id=="bento_both")
		elif bento=="closed" and id=="bento_open":
			set_bento("opening")
			play_cue("tap")
		elif bento=="open":
			var b := Box.today(life)
			if id=="bento_snap" and not b.photo:
				b.photo = true
				flash = .42
				buttons.clear()
				play_cue("bell")
			elif id=="bento_eat" and not life.flags.has("lunch"):
				set_bento("eating")
				super.interact("lunch")
		return
	if id=="bento_offer" and offer_bento():
		stop_pair()
		set_bento("choose")
		play_cue("pop")
		return
	if id=="bento_message" and phone.page=="" and life.place=="office" and not shift.brown and Box.today(life).get("arrived",false):
		request("phone")
		if phone.page=="home": phone.command(self,"bento_chat")
		return
	if id=="phone" and phone.page=="" and not phone is LunchPhone and not Box.today(life).is_empty():
		var remaining := phone.notice_time
		phone = LunchPhone.new()
		phone.notice_time = remaining
	super.request(id)

func interact(id:String) -> void:
	if id=="reset":
		set_bento("")
	elif id=="lunch" and life.place=="office" and not shift.brown and not paused and life.panel=="" and phone.page=="" and timer<=0 and "lunch" in hq.options(life) and Box.today(life).get("arrived",false):
		if approach(id): return
		stop_route()
		set_bento("closed")
		return
	super.interact(id)

func action_time(id:String) -> float:
	if id=="lunch" and bento=="eating": return 3.6
	return super.action_time(id)

func commit(id:String) -> void:
	super.commit(id)
	if id=="wake" and breakfast.active:
		if life.day%7==1: message("布布：一二，今天的午餐交给我，好吗？",timer+4.)
		elif Box.yesterday(life)!="": message(Box.yesterday(life),timer+4.)
	var b := Box.today(life)
	if b.is_empty(): return
	if id=="lift" and life.place=="office" and not b.arrived:
		b.arrived = true
		message("布布发来一条消息。午休记得去茶水间。",4.)
		play_cue("bell")
	elif id=="lunch" and bento=="eating":
		Box.remember(life)
		set_bento("")
		message("布布：小熊也去上班啦！点手机看回信。" if b.photo else "便当吃完了，把小纸条收好。",4.)
	elif id=="return" and life.place=="night":
		message("布布：回来啦。要不要到沙发上靠一会儿？",4.)

func paint_world() -> void:
	if bento in ["packing","closed","opening","open","eating"]:
		LunchView.scene(self)
	else: super.paint_world()

func draw_ui() -> void:
	if bento!="" and not paused:
		buttons.clear()
		LunchView.controls(self)
		return
	super.draw_ui()
	if paused or timer>0 or life.panel!="" or phone.page!="" or room_dest.x>=0: return
	if offer_bento():
		chip(Vector2(393,122),"bento_offer","布布做便当","heart",true)
	elif life.place=="office" and not shift.brown:
		var b := Box.today(life)
		if b.is_empty() or not b.arrived: return
		if not b.read:
			chip(Vector2(989,117),"bento_message","布布的消息","heart",true,false)
		elif b.eaten and b.photo:
			chip(Vector2(989,117),"bento_message","看看布布的回信","heart",false,false)
		if "lunch" in hq.options(life):
			chip(Vector2(803,260),"lunch","打开便当","food",life.work==1)
