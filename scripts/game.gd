extends "res://scripts/hud.gd"

const Sounds = preload("res://scripts/sounds.gd")
const LENGTHS := {"wash":1.9}
const PRICES := {"coffee":12,"bread":8,"snack":6,"soap":5,"plant":18,"lamp":15,"scarf":16,"coat":22,"hat":14,"jianbing":7,"milktea":9,"bouquet":10,"sofa":26,"shelf":20,"kitchen":18,"lease":28}
const HELD := ["wash","lunch","work","dinner","play","breakfast","snooze","rest","chat","sleep","park","snack","soap","plant","scarf","lamp","greet","sofa","shelf","kitchen","lease","cook","visit","stove","bath","relax","read","meeting","assist","bonus","team","lift","raise","leave"]
var audio := Sounds.new()
var testing := false
var save_path := Life.FILE
var pending := ""
var fade := 0.0
var saved_position := Vector2.ZERO

func prepare_life() -> void:
	life.phone_preview = testing

func _ready() -> void:
	# Layout guides remain editable in Godot. Redraw their animated counterparts on the game canvas.
	$BedroomLayout.hide()
	setup_canvas()
	acting.setup(self)
	add_child(audio)
	prepare_life()
	if not testing: life.load_game(save_path)
	if Life.Phone.deliver(life): phone.notify()
	for i in 5: displayed[i] = life.needs[i]
	sync_camera()
	queue_redraw()

func sync_camera() -> void:
	store.restore(self)
	if life.place=="mall": mall.restore(self)
	if life.place in ["bed", "home", "night"]:
		flat.setup(life)
		room_pos = Flat.DOOR if life.place == "night" else Flat.START
		var restored = life.flags.get("home_feet")
		if life.place != "bed" and restored is Vector2 and restored.is_finite() and flat.can_stand(restored):
			room_pos = restored
		flat.door_open = false
		flat.guest_time = 2.3 if life.flags.has("visit") else 0.0
	if life.place == "office":
		hq.arrive(life)
		room_pos = HQ.ENTRY
		var restored = life.flags.get("office_feet")
		if restored is Vector2 and restored.is_finite() and hq.can_stand(restored):
			room_pos = restored
		elif life.panel=="boss":
			room_pos = HQ.ROOMS.director
	if life.place == "street":
		# Older saves and pre-fix spawn points can be inside a lane.
		life.position.y = Traffic.pavement(life.position.y)
		life.position=road.snap(life.position)
		if life.panel=="metro": city.from_stop=City.nearest(life.position)
		if traffic.upright().has_point(life.position): traffic.taxi_y = 850.0
	follow_street()
	facing_right = life.flags.has("off")
	vertical = 0

func follow_street() -> void:
	var north:=life.position.y<=-385
	camera_x=clampf(life.position.x-640,WORLD_LEFT,3200 if north else 1600)
	var plaza:=smoothstep(2230.,3220.,life.position.x) if north else 0.
	camera_y=clampf(life.position.y-390.-131.*plaza,-1240,1010)

func save() -> void:
	if life.place=="store": life.flags.shop_feet=room_pos
	if life.place=="mall": life.flags.mall_feet=room_pos
	if testing: return
	if life.place in ["home","night"]: life.flags.home_feet = room_pos
	if life.place=="office": life.flags.office_feet = room_pos
	if not life.store_game(save_path): message("无法存档，请检查存储空间。")
	saved_position = life.position

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): save()

func message(msg: String, seconds := 2.2) -> void:
	note = msg
	note_time = seconds

func play_cue(id: String) -> void:
	if not life.muted and not testing: audio.chime(id)

func _draw() -> void:
	buttons.clear()
	var pointer := mouse
	if phone.page != "": mouse = Vector2(-1,-1)
	paint_world()
	draw_ui()
	if fade > 0: draw_rect(SCREEN,Color(1.0,0.96,0.87,fade*0.6))
	mouse = pointer
	if phone.page != "": phone.draw(self)

func _process(delta: float) -> void:
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if not paused and phone.page == "":
		phone.notice_time = maxf(0,phone.notice_time-delta)
		if life.flags.has("date_left"):
			life.flags.erase("date_left")
			var who := int(life.phone.get("contact", -1))
			if who >= 0:
				message(Life.Colleagues.PEOPLE[who][0]+"：我先回去了，周一办公室见。", 3.2)
				phone.notify()
		elapsed += delta
		if life.place == "night" and (animation == "visit" or life.flags.has("visit")):
			flat.guest_time += delta
		fade = maxf(0,fade-delta*4)
		note_time = maxf(0,note_time-delta)
		if life.place=="office": hq.tick(self,delta)
		if life.place == "street":
			traffic.tick(minf(delta,0.1),elapsed,life.position,store.pal.feet if store.pal.who(life)>=0 else Vector2.INF)
		if timer > 0:
			if animation=="work" and not life.muted and not testing:
				acting.key_tap(duration-timer,minf(duration,duration-timer+delta))
			# A restaurant order advances with the server, never on a fixed deadline.
			if animation!="table": timer = maxf(0,timer-delta)
			if timer <= 0:
				var done := animation
				animation = ""
				if done == "wake": room_pos = RUG
				if pending != "":
					commit(pending)
					pending = ""
		elif life.place == "street" and life.panel == "":
			walk(minf(delta,0.1))
		elif life.place in ["home","night","office","store","mall"] and life.panel == "":
			walk_room(minf(delta,0.1))
		store.tick(self,minf(delta,.1))
		if life.place=="mall": mall.tick(self,minf(delta,.1))
		for i in 5:
			if animation=="work":
				displayed[i] = lerpf(life.needs[i],acting.target_stats[i],acting.progress(duration-timer))
			else:
				displayed[i] = move_toward(displayed[i],life.needs[i],delta*92)
	queue_redraw()

func stop_route() -> void:
	flat.clear()
	hq.clear()
	store.clear()
	mall.clear()
	destination = Vector2(-1,-1)
	auto_action = ""
	has_route = false
	walking = false
	room_dest = Vector2(-1,-1)
	room_action = ""

func action_time(id: String) -> float:
	if id=="lift": return Lobby.seconds(life)
	if CLIPS.has(id): return float(CLIPS[id][2])
	return float(LENGTHS.get(id, 0.0))

func navigator():
	match life.place:
		"mall": return mall
		"store": return store
		"office": return hq
		_: return flat

func walk_room(delta: float, input_dir := Vector2.ZERO) -> void:
	if not testing:
		input_dir = Vector2(
			int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var nav = navigator()
	var was_walking := walking
	var before := room_pos
	if input_dir != Vector2.ZERO:
		if life.place=="store": store.crowd.player_leaves()
		stop_route()
		room_pos = nav.manual(before, input_dir, delta)
	elif room_dest.x >= 0:
		room_pos = nav.advance(before, delta)
	if room_pos.distance_to(Flat.SPOTS.fridge) > 1.2: flat.door_open = false
	var diff := HQ.screen(room_pos)-HQ.screen(before) if life.place in ["office","store","mall"] else Flat.screen(room_pos)-Flat.screen(before)
	walking = diff.length() > 0.01
	if walking:
		if absf(diff.x) > 0.01: facing_right = diff.x > 0
		vertical = int(signf(diff.y)) if absf(diff.y) > absf(diff.x) else 0
		step_phase = fmod(step_phase + diff.length()/10.0, 8)
	if room_dest.x >= 0 and nav.cursor >= nav.route.size():
		if life.place=="store" and room_action=="cash" and not store.crowd.player_turn():
			vertical=-1 if store.kind=="cinema" else 0
			facing_right=false
			return
		var action := room_action
		stop_route()
		if action != "":
			interact(action)
			return
	if not walking and (was_walking or before != room_pos): save()

func target_floor(goal: Vector2, id := "") -> bool:
	if life.place=="store" and id!="cash": store.crowd.player_leaves()
	stop_route()
	var nav = navigator()
	if life.place=="store" and store.locked(life,goal):
		message("先到检票口验票，再进入影厅。")
		return false
	if not nav.plan(room_pos, goal):
		message("这里走不过去，试试旁边的空地。")
		return false
	room_dest = nav.route[-1]
	room_action = id
	note_time = 0
	play_cue("tap")
	return true

func approach(id: String) -> bool:
	if timer > 0 or paused or life.panel != "": return false
	if life.place=="office":
		if id not in HQ.ACTIONS: return false
		if id not in hq.options(life): return true
		var target := hq.spot(id, life)
		if room_pos.distance_to(target)<.14: return false
		target_floor(target, id)
		return true
	if life.place not in ["home", "night"]: return false
	if not Flat.SPOTS.has(id): return false
	if id not in flat.options(life): return true
	var spot: Vector2 = Flat.SPOTS[id]
	if room_pos.distance_to(spot) < .15: return false
	target_floor(spot, id)
	return true

func request(id: String) -> void:
	if phone.page != "" or id == "phone":
		phone.command(self,id)
		return
	if not approach(id): interact(id)

func route(x: float, y: float, on_arrival: String) -> void:
	destination = road.plan(life.position,Vector2(x,y))
	if road.path.is_empty():
		stop_route()
		message("前面不通，换个落脚点吧。")
		return
	auto_action = on_arrival
	has_route = true
	note_time = 0

func doorway() -> String:
	if life.place != "street" or life.panel != "" or paused or timer > 0:
		return ""
	if life.position.distance_to(Mall.DOOR)<22. and not City.bikes(life): return "mall"
	if life.position.distance_to(PARK) < 52:
		return "park"
	if life.position.y > 325 or life.position.y<320 or City.bikes(life):
		return ""
	var doors: Array = [
		[Life.CAFES[0], "shop0"], [Life.CAFES[1], "shop1"], [MART.x, "mart"],
		[CLOTH.x, "cloth"], [SNACKBAR.x, "snackbar"], [FLOWER.x, "flower"],
	]
	var found := ""
	var nearest := 46.0
	for door in doors:
		var gap := absf(life.position.x - float(door[0]))
		if gap < nearest:
			nearest = gap
			found = door[1]
	if absf(life.position.x - Life.OFFICE) < nearest and not life.flags.has("off"):
		return "enter"
	if absf(life.position.x - Life.HOME) < nearest and life.flags.has("off"):
		return "return"
	return found

func try_door() -> void:
	var id := doorway()
	if id == "":
		skipped_door = ""
		return
	if id == skipped_door or has_route:
		return
	skipped_door = id
	interact(id)

func walk(delta: float, input_dir:=Vector2.ZERO) -> void:
	if not testing:
		input_dir = Vector2(
			int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var riding:=City.bikes(life)
	var running:bool=not riding and not testing and Input.is_key_pressed(KEY_SHIFT) and life.needs[1]>5
	var speed:=552. if riding else (395. if running else 230.)
	var before:Vector2=life.position
	var step:=Vector2.ZERO
	if input_dir!=Vector2.ZERO:
		stop_route()
		step=input_dir.normalized()*Vector2(1.,.68)*speed*delta
	elif has_route:
		var diff:=road.aim(before)-before
		var length:float=(diff/Vector2(1.,.68)).length()
		step=diff*minf(1.,speed*delta/maxf(.0001,length))
	life.position=road.move(traffic,before,step)
	var moved:Vector2=life.position-before
	walking=moved.length()>.01
	if walking:
		if absf(moved.x)>.01: facing_right=moved.x>0
		vertical=int(signf(moved.y)) if absf(moved.y)>absf(moved.x) else 0
		step_phase=fmod(step_phase+moved.length()/17.,8)
		if life.flags.has("arrived_at") and life.position.distance_to(City.GATES[life.flags.arrived_at])>76:
			life.flags.erase("arrived_at")
		if riding: City.ride_step(life,moved.length())
		else: life.travel(moved.length(),running)
		follow_street()
	if has_route and not Traffic.in_road(life.position.y) and life.position.distance_to(destination)<3:
		var action:=auto_action
		stop_route()
		if action!="": interact(action)
	elif not has_route and walking: try_door()
	if not walking and saved_position!=life.position: save()

func _input(event: InputEvent) -> void:
	if phone.page != "":
		if event is InputEventKey and event.pressed and not event.echo:
			phone.key(self,event.keycode)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			phone.command(self,button_id(event.position))
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		if key == KEY_P:
			request("phone")
			return
		if not paused and timer<=0 and life.place=="mall" and mall.key(self,key): return
		if not paused and timer<=0 and store.key(self,key): return
		if not paused and life.place=="office" and hq.social_key(self,key): return
		if not paused and life.place=="street" and timer<=0:
			if life.panel=="outing" and key>=KEY_1 and key<=KEY_6:
				var guests:=city.available(life)
				if key-KEY_1<guests.size(): request("invite_"+str(guests[key-KEY_1]))
				return
			if life.panel=="outing" and key in [KEY_E,KEY_ENTER,KEY_SPACE]:
				request("alone")
				return
			if life.panel=="metro" and key>=KEY_1 and key<=KEY_6:
				request("rail"+str(key-KEY_1))
				return
			if key==KEY_M and life.panel in ["","atlas"]:
				request("atlas")
				return
			if key==KEY_C and life.panel=="":
				request("stroll")
				return
			if key==KEY_B and life.panel=="":
				request("bike")
				return
		if key == KEY_ESCAPE:
			if confirming: interact("back")
			elif life.panel in ["jobs","atlas","metro","outing"] and not paused: interact("cancel")
			else: interact("pause")
		elif key in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
			if paused and not confirming: interact("pause")
			elif not paused and life.panel == "":
				request(suggested())
		elif key == KEY_F and not paused and flat.door_open:
			flat.door_open = false
			note_time = 0
		elif key in [KEY_1,KEY_2] and not paused and life.panel=="boss":
			interact("bonus" if key==KEY_1 else "team")
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var p: Vector2 = event.position
		var id := button_id(p)
		if id != "":
			request(id)
		elif not paused and timer <= 0 and life.panel == "":
			if life.place=="street" and p.y>=91 and p.y<600:
				route(p.x+camera_x,p.y+camera_y,"")
			elif life.place in ["office","store","mall"]:
				var goal := HQ.floor_at(p)
				if Rect2(0,0,20,10).has_point(goal): target_floor(goal)
			elif life.place in ["home","night"]:
				var goal := Flat.floor_at(p)
				if Rect2(0,0,16,8).has_point(goal): target_floor(goal)

func interact(id: String) -> void:
	match id:
		"open_kitchen":
			if not paused and timer <= 0 and life.place in ["home", "night"]:
				target_floor(Flat.SPOTS.fridge)
			return
		"pause":
			paused = not paused
			audio.stream_paused=paused
			confirming = false
			if animation not in ["pay","table","demo"]: play_cue("pop")
			save()
			return
		"mute":
			life.muted = not life.muted
			if life.muted:
				audio.stop()
				acting.key_sound.stop()
			else: play_cue("tap")
			save()
			return
		"confirm":
			confirming = true
			return
		"back":
			confirming = false
			return
		"quit":
			save()
			if not testing:
				get_tree().quit()
			return
		"reset":
			var silent := life.muted
			acting.release()
			audio.stop()
			audio.stream_paused=false
			life = Life.new()
			prepare_life()
			phone = PhoneView.new()
			life.muted = silent
			paused = false
			confirming = false
			animation = ""
			timer = 0
			pending = ""
			room_pos = RUG
			stop_route()
			note_time = 0
			sync_camera()
			save()
			return
	if timer > 0 or paused or id == "": return
	if id in ["date_meet", "date_wait"]:
		DateMeet.handle(self, id)
		return
	if life.place=="office" and hq.social_action(self,id): return
	if life.place=="mall":
		mall.command(self,id)
		return
	if store.command(self,id): return
	if city.command(self,id): return
	if life.place=="street" and life.panel=="" and id.begins_with("south"):
		route(float(id.trim_prefix("south")),334,"")
		return
	if life.place=="street" and life.panel=="" and id.begins_with("north"):
		route(float(id.trim_prefix("north")),-572,"")
		return
	if id in ["fridge", "prep", "stove", "cook", "read", "bath", "relax"]:
		if id not in flat.options(life) or approach(id): return
		if id in ["fridge", "prep"]:
			stop_route()
			buttons.clear()
			flat.use(self, id)
			return
	if life.place=="lobby" and id!="lift": return
	if id=="lift" and life.place!="lobby": return
	if life.panel=="boss":
		if id not in ["bonus","team"]: return
		# Commit just the choice. The assignment survives a detour or a reload.
		commit("take_"+id)
		request(id)
		return
	if id in HQ.ACTIONS:
		if life.place!="office" or approach(id): return
	if life.panel=="jobs" and not id in ["join0","join1","join2","cancel"]: return
	if life.place == "street" and (life.position.y > Traffic.NORTH or life.position.y<320):
		if id in ["enter","return"]:
			route(life.target(),334,id)
			return
	if id=="return" and life.place=="street" and life.position.distance_to(Vector2(Life.HOME,334))>51:
		route(Life.HOME,334,id)
		return
	if id=="enter":
		if life.place!="street" or life.flags.has("off"): return
		if life.position.distance_to(Vector2(Life.OFFICE,334))>51:
			route(Life.OFFICE,334,"enter")
			return
		id="lobby"
	if PRICES.has(id) and id!="lease": return # In-store purchases require the checkout counter.
	if id=="lease":
		if life.lease:
			message("已经签过租约啦。")
			play_cue("no")
			return
		if life.coins < int(PRICES[id]):
			message("金币不够，今天先不买了。")
			play_cue("no")
			return
	if id == "work" and (life.place != "office" or life.work >= 3): return
	if id == "work" and (life.needs[1] <= life.work_energy() or life.needs[0] < 15):
		message("有点累了，先吃午饭或歇一会吧。")
		play_cue("no")
		return
	play_cue("tap")
	note_time = 0
	if id == "park" and life.position.distance_to(PARK) > 36:
		route(PARK.x, PARK.y, "park")
		return
	if id == "park": skipped_door = "park"
	if id == "jobs":
		route(Life.MARKET, 368, "open_jobs")
		return
	if id == "lease" and not life.lease and life.position.distance_to(Vector2(Life.AGENCY, 368)) > 36:
		route(Life.AGENCY, 368, "lease")
		return
	if id == "west":
		route(CLOTH.x, 400, "")
		return
	if id == "greet":
		if life.flags.has("greet"):
			message("今天已经打过招呼了。")
			play_cue("no")
			return
		var npc: Dictionary = traffic.nearest_walker(life.position)
		if npc.is_empty():
			message("路人走远了。")
			play_cue("no")
			return
		traffic.greet(npc,life.position,action_time("greet"))
		facing_right = traffic.talk_x > life.position.x
		vertical = 0
		var weather := ["阳光正好，去公园坐坐吧。", "今天风好舒服。", "雨天路滑，慢点走。", "下雪了，记得戴围巾。"]
		var hello:="下班啦？明天见！" if life.flags.has("off") else "早呀，今天也加油！"
		var lines := ["松果广场往北街东边走。","周末去商场集章吧！" if life.weekend() else hello,weather[life.day%4]]
		life.greet_note = lines[int(npc.kind)]
		if int(npc.pet) == 0: life.greet_note = "它一见你就摇尾巴！"
		if int(npc.pet) == 1: life.greet_note = "小白今天也在等你呢。"
	if id in ["guide","entrance"]:
		route(life.target(),334,"return" if life.flags.has("off") else "enter")
		return
	if life.place=="street" and id in ["lobby","return","open_jobs","lease","park","greet"]:
		City.park(life)
	stop_route()
	buttons.clear()
	if id=="work": acting.stage_work(life)
	if id=="leave": acting.release()
	duration = action_time(id)
	timer = duration
	animation = id if timer > 0 else ""
	if timer > 0 and id in HELD: pending = id
	else: commit(id)

func commit(id: String) -> void:
	if id == "date_meet":
		var line := DateMeet.greet(self)
		if line != "": message(line, 3.0)
		save()
		return
	if life.place=="mall":
		mall.finish(self,id)
		return
	if life.place=="store":
		store.finish(self,id)
		return
	if id=="train":
		city.arrival(self)
		return
	if id in City.HIGHLIGHTS:
		city.finish_visit(self,id)
		return
	var prev: String = life.place
	var had_message := not life.phone.is_empty()
	var result := life.execute(id)
	if not had_message and Life.Phone.unread(life): phone.notify()
	if prev != life.place:
		sync_camera()
		fade = 1.0
	if result!="" and life.panel=="": message(result,timer+2.1)
	if id=="sleep": play_cue("sleep")
	elif id in ["next","lift"]: play_cue("start")
	elif id in ["work","wash","bonus","team","assist","meeting"]: play_cue("done")
	save()
