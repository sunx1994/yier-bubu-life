extends "res://scripts/morning/comfort/thursday.gd"
## Friday borrows the ordinary shop ticket, its two films and the weekend walking
## cursor. The companion is never assigned a colleague slot.
const Screening = preload("res://scripts/morning/friday/show.gd")
var friday := Screening.new()

func cinema_date() -> bool:
	return life.day%7==5 and shift.active and shift.meet=="met" \
		and life.flags.get("film_offer")=="yes" and life.place in ["street","mall","store"] \
		and store.pal.who(life)<0 and not City.bikes(life)

func on_date() -> bool:
	return cinema_date() or super.on_date()

func at_screen() -> bool:
	return cinema_date() and life.place=="store" and store.kind=="cinema" and not life.flags.has("mall_floor")

func at_gate() -> bool:
	if life.day%7!=5 or not shift.active or not foot_trip() or life.work!=3 or life.minutes>Screening.LATE: return false
	if life.flags.has("ticket") or life.flags.has("cinema") or life.flags.get("film_offer") in ["no","yes"]: return false
	if has_route or walking or shift.target!="" or shift.order in ["pickup","deliver"] or timer>0 or pending!="": return false
	if life.panel!="" or phone.page!="" or paused or curtain>0 or crossing!="" or phase!=Phase.FREE: return false
	if shift.meet=="met": return offer_stroll()
	return shift.meet=="none" and shift.can_split(self) and shift.feet.distance_to(Shift.GATE)<4. \
		and life.position.distance_to(Vector2(Life.OFFICE,334))<=56 and life.minutes<=shift.end(life)+Shift.GRACE

func film_at_home() -> bool:
	return life.place=="night" and available() and phase==Phase.FREE and room_dest.x<0 \
		and not breakfast.carrying(life) and Screening.memory(life).get("answer")==""

func talk_film() -> void:
	if not film_at_home(): return
	switch_to(false)
	var m := Screening.memory(life)
	friday.film = m.film
	friday.shared = m.share
	friday.change(self,"talk")

func commit(id:String) -> void:
	super.commit(id)
	# The original shop resets breakfast on each transaction. The invitation
	# and the actual reunion remain in force through checkout and the exit.
	if cinema_date(): breakfast.accompanied = true
	if id=="next":
		friday = Screening.new()
	elif id=="return" and film_at_home():
		message("布布：票根还在口袋里，去沙发上聊聊电影吧。",5.)
	elif id=="wake" and life.place=="home" and life.day%7==6 and breakfast.active:
		var m := Screening.memory(life,1)
		if not m.is_empty(): message("布布："+Screening.next_morning(m),timer+5.)

func _process(delta:float) -> void:
	super._process(delta)
	if paused or phone.page!="": return
	if friday.scene!="":
		friday.advance(self,delta)
	elif not life.flags.has("film_offer") and at_gate():
		friday.gate_time += delta
		if friday.gate_time>=.92: request("fri_ask")
	else: friday.gate_time = 0.

func follow_companion(delta:float,goal:=Vector2.INF) -> void:
	if at_screen() and room_action=="seat": goal = store.seat_peer()
	super.follow_companion(delta,goal)

func interact(id:String) -> void:
	if id=="reset": friday = Screening.new()
	if id=="fri_door":
		if at_screen() and room_pos.distance_to(store.spots.shop_exit)<.16:
			store.leave(self)
			super.request("guide")
		return
	if id=="seat" and at_screen() and timer<=0 and not paused and phone.page=="" and life.panel=="" \
			and life.flags.has("checked") and not life.flags.has("cinema") and life.flags.get("ticket") in [0,1] \
			and room_pos.distance_to(store.spots.seat)<.15:
		stop_route()
		vertical = -1
		friday.change(self,"gather")
		return
	super.interact(id)

func _input(event:InputEvent) -> void:
	if paused or phone.page!="":
		super._input(event)
		return
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if friday.scene!="":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE:
				friday.cancel(self)
				buttons.clear()
				return
			var keys := friday.options(life)
			var n:int = event.keycode-KEY_1
			if n>=0 and n<keys.size(): id = keys[n]
			elif event.keycode in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and keys.size()==1: id = keys[0]
		if id.begins_with("fri_"): request(id)
		return
	if id.begins_with("fri_"):
		request(id)
		return
	super._input(event)

func request(id:String) -> void:
	if friday.scene!="":
		if not paused and phone.page=="" and life.panel=="friday":
			if id=="fri_cancel": friday.cancel(self)
			else: friday.command(self,id)
		return
	if not id.begins_with("fri_"):
		if at_screen() and life.panel=="tickets" and id in ["pick0","pick1"] and life.minutes>Screening.LATE:
			super.request("close_shop")
			message("今晚已经散场了，明天再来吧。")
			return
		super.request(id)
		return
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or phase!=Phase.FREE or has_route or ride or stroll or curtain>0: return
	match id:
		"fri_start":
			if life.place=="bed" and life.day==1:
				life.day = 5
				super.request("wake_pair")
		"fri_ask":
			if at_gate():
				stop_route()
				friday.change(self,"invite")
				play_cue("pop")
		"fri_go":
			if cinema_date() and life.place=="street" and not life.flags.has("cinema"): store.depart(self,"cinema")
		"fri_home":
			if cinema_date() and life.place=="street": super.request("guide")
			elif at_screen() and life.flags.has("cinema"): target_floor(store.spots.shop_exit,"fri_door")
		"fri_sofa":
			if not film_at_home(): return
			stop_pair()
			if not breakfast.approach_pair(self,"film",Flat.SPOTS.relax,Evening.COUCH):
				stop_pair()
				message("等沙发旁边空一点再过去吧。")

func draw_vehicles_and_people() -> void:
	if friday.scene=="invite":
		var p := life.position-Vector2(camera_x,camera_y)
		var other := p+Vector2(126,-7)
		shadow(other,109,30,.48)
		image_at("morning/look4",other+Vector2(0,2.*sin(elapsed*3.)),188,.936)
		draw_pose("idle_blink" if blinking() else "idle",p,179,true)
		icon("heart",p+Vector2(64,-159+sin(elapsed*4.)*2),.8)
		return
	super.draw_vehicles_and_people()

func paint_world() -> void:
	if friday.scene in ["","gather","ready"]: super.paint_world()
	else: flat.friday_scene(self,friday)

func reunion_options(x:=328.) -> void:
	if not at_gate() and not cinema_date():
		super.reunion_options(x)
		return
	super.reunion_options(x-160)
	var back := life.flags.has("cinema")
	var id := "fri_ask" if not cinema_date() else ("fri_home" if back else "fri_go")
	cta(Rect2(x+480,451,300,60),"一起回家" if back else "今晚看电影",id,"",false,22)

func draw_ui() -> void:
	if friday.scene!="":
		buttons.clear()
		flat.friday_controls(self,friday)
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or phase!=Phase.FREE or room_dest.x>=0 or has_route or ride or stroll or curtain>0: return
	if life.place=="bed" and life.day==1:
		chip(Vector2(860,413),"fri_start","直达周五电影","heart",true,false)
	elif at_gate() and shift.meet!="met":
		cta(Rect2(490,451,300,60),"布布想约你看电影","fri_ask","",false,21)
	elif cinema_date() and life.place=="street" and not offer_stroll():
		var back := life.flags.has("cinema")
		chip(Vector2(640,498),"fri_home" if back else "fri_go","一起回家" if back else "去北街影院","heart",true,false)
	elif at_screen() and life.flags.has("cinema"):
		chip(Vector2(633,519),"fri_home","一起回家","home",true,false)
	elif film_at_home():
		chip(Vector2(635,462),"fri_sofa","聊聊电影","heart",true,false)
