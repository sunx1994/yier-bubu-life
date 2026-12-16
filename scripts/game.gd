extends "res://scripts/hud.gd"

const Sounds = preload("res://scripts/sounds.gd")
const LENGTHS := {"wash":1.9}
const PRICES := {"coffee":12,"bread":8,"snack":6,"soap":5,"plant":18,"lamp":15,"scarf":16,"coat":22,"hat":14,"jianbing":7,"milktea":9,"bouquet":10}
const HELD := ["wash","lunch","work","dinner","play","breakfast","snooze","rest","chat","sleep","park","snack","soap","plant","scarf","lamp","greet"]
var audio := Sounds.new()
var testing := false
var pending := ""
var fade := 0.0
var saved_position := Vector2.ZERO

func _ready() -> void:
	# Layout guides remain editable in Godot. Redraw their animated counterparts on the game canvas.
	$BedroomLayout.hide()
	setup_canvas()
	acting.setup(self)
	add_child(audio)
	if not testing: life.load_game()
	for i in 5: displayed[i] = life.needs[i]
	sync_camera()
	queue_redraw()

func sync_camera() -> void:
	if life.place == "street":
		# Older saves and pre-fix spawn points can be inside a lane.
		life.position.y = Traffic.pavement(life.position.y)
		if traffic.upright().has_point(life.position): traffic.taxi_y = 850.0
	camera_x = clampf(life.position.x-640,WORLD_LEFT,1280)
	facing_right = life.flags.has("off")
	vertical = 0

func save() -> void:
	if testing: return
	if not life.store_game(): message("无法存档，请检查存储空间。")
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
	paint_world()
	draw_ui()
	if fade > 0: draw_rect(SCREEN,Color(1.0,0.96,0.87,fade*0.6))

func _process(delta: float) -> void:
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if not paused:
		elapsed += delta
		fade = maxf(0,fade-delta*4)
		note_time = maxf(0,note_time-delta)
		if life.place == "street":
			traffic.tick(minf(delta,0.1),elapsed,life.position)
		if timer > 0:
			if animation=="work" and not life.muted and not testing:
				acting.key_tap(duration-timer,minf(duration,duration-timer+delta))
			timer = maxf(0,timer-delta)
			if timer <= 0:
				var done := animation
				animation = ""
				if done == "wake": room_pos = RUG
				if pending != "":
					commit(pending)
					pending = ""
		elif life.place == "street" and life.panel == "":
			walk(minf(delta,0.1))
		elif life.place in ["home","night"] and life.panel == "":
			walk_room(minf(delta,0.1))
		for i in 5:
			if animation=="work":
				displayed[i] = lerpf(life.needs[i],acting.target_stats[i],acting.progress(duration-timer))
			else:
				displayed[i] = move_toward(displayed[i],life.needs[i],delta*92)
	queue_redraw()

func stop_route() -> void:
	destination = Vector2(-1,-1)
	auto_action = ""
	has_route = false
	walking = false
	room_dest = Vector2(-1,-1)
	room_action = ""

func action_time(id: String) -> float:
	if CLIPS.has(id): return float(CLIPS[id][2])
	return float(LENGTHS.get(id, 0.0))

func walk_room(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if not testing:
		input_dir = Vector2(
			int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var before := room_pos
	var speed := 170.0
	if input_dir != Vector2.ZERO:
		room_dest = Vector2(-1,-1)
		room_action = ""
		room_pos += input_dir.normalized() * Vector2(1.0, 0.72) * speed * delta
	elif room_dest.x >= 0:
		var step := speed * delta
		room_pos = Vector2(move_toward(before.x, room_dest.x, step), move_toward(before.y, room_dest.y, step))
	room_pos = room_pos.clamp(Vector2(150, 420), Vector2(1080, 600))
	var diff := room_pos - before
	walking = diff.length() > 0.01
	if walking and absf(diff.x) > 0.01: facing_right = diff.x > 0
	if walking: step_phase = fmod(step_phase + diff.length() / 14.0, 8)
	if room_dest.x >= 0 and room_pos.distance_to(room_dest) < 8:
		var action := room_action
		stop_route()
		room_pos = room_pos.clamp(Vector2(150, 420), Vector2(1080, 600))
		if action != "": interact(action)

func approach(id: String) -> bool:
	if timer > 0 or paused or life.panel != "" or not life.place in ["home", "night"]: return false
	if not ROOM_SPOTS.has(id): return false
	var spot: Vector2 = ROOM_SPOTS[id]
	if room_pos.distance_to(spot) < 46: return false
	room_dest = spot
	room_action = id
	note_time = 0
	play_cue("tap")
	return true

func route(x: float, y: float, on_arrival: String) -> void:
	destination = Vector2(clampf(x,-2460,2490),Traffic.pavement(clampf(y,320,640)))
	auto_action = on_arrival
	has_route = true
	note_time = 0

func doorway() -> String:
	if life.place != "street" or life.panel != "" or paused or timer > 0:
		return ""
	if life.position.distance_to(PARK) < 52:
		return "park"
	if life.position.y > 325:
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

func walk(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if not testing:
		input_dir = Vector2(
			int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var running: bool = Input.is_key_pressed(KEY_SHIFT) and life.needs[1] > 5
	var speed := 395.0 if running else 230.0
	var before: Vector2 = life.position
	var wish := before
	if input_dir != Vector2.ZERO:
		stop_route()
		wish += input_dir.normalized() * Vector2(1.0,0.68)*speed*delta
	elif has_route:
		var step := speed*delta
		var to := Traffic.waypoint(before,destination)
		wish = Vector2(move_toward(before.x,to.x,step),move_toward(before.y,to.y,step*0.68))
	life.position = traffic.move_feet(before,wish)
	var diff: Vector2 = life.position-before
	walking = diff.length() > 0.01
	if walking:
		if absf(diff.x) > 0.01: facing_right = diff.x>0
		vertical = int(signf(diff.y)) if absf(diff.y)>absf(diff.x) else 0
		step_phase = fmod(step_phase+diff.length()/17,8)
		life.travel(diff.length(),running)
		camera_x = clampf(life.position.x-640,WORLD_LEFT,1280)
	if has_route and not Traffic.in_road(life.position.y) and life.position.distance_to(destination) < 10:
		var action := auto_action
		stop_route()
		if action != "": interact(action)
	elif not has_route:
		try_door()
	if not walking and saved_position != life.position: save()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		if key == KEY_ESCAPE:
			if confirming: interact("back")
			elif life.panel in ["cafe","mart","snackbar","cloth"] and not paused: interact("cancel")
			else: interact("pause")
		elif key in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
			if paused and not confirming: interact("pause")
			elif not paused and life.panel == "":
				if life.primary() == "sleep" and approach("sleep"): return
				interact(life.primary())
		elif key in [KEY_1,KEY_2] and not paused and life.panel != "":
			var choices: Array = ["bonus","team"]
			if life.panel == "cafe": choices = ["coffee","bread"]
			elif life.panel == "snackbar": choices = ["jianbing","milktea"]
			elif life.panel == "mart": choices = ["snack","soap"]
			elif life.panel == "cloth": choices = ["coat","hat"]
			elif life.panel != "boss": choices = []
			if choices.size() == 2: interact(choices[0 if key == KEY_1 else 1])
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var p: Vector2 = event.position
		var id := button_id(p)
		if id != "":
			if approach(id): return
			interact(id)
		elif not paused and timer <= 0 and life.panel == "":
			if life.place=="street" and p.y>=280 and p.y<540:
				route(clampf(p.x+camera_x,-2460,2490),clampf(p.y,320,620),"")
			elif life.place in ["home","night"] and p.x>140 and p.x<1120 and p.y>=400 and p.y<620:
				room_dest = Vector2(clampf(p.x,150,1080), clampf(p.y,420,600))
				room_action = ""

func interact(id: String) -> void:
	match id:
		"pause":
			paused = not paused
			confirming = false
			play_cue("pop")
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
			life = Life.new()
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
	if life.panel=="boss" and not id in ["bonus","team"]: return
	if life.panel=="cafe" and not id in ["coffee","bread","cancel"]: return
	if life.panel=="mart" and not id in ["snack","soap","plant","lamp","scarf","cancel"]: return
	if life.panel=="snackbar" and not id in ["jianbing","milktea","cancel"]: return
	if life.panel=="cloth" and not id in ["coat","hat","scarf","cancel"]: return
	if life.place == "street" and life.position.y > Traffic.NORTH:
		if id in ["enter","return"]:
			route(life.target(),334,id)
			return
		if id == "cafe":
			route(Life.CAFES[0] if life.position.x < 1280 else Life.CAFES[1],334,id)
			return
	if id == "cafe":
		life.venue = 0 if absf(life.position.x - Life.CAFES[0]) <= absf(life.position.x - Life.CAFES[1]) else 1
	if PRICES.has(id):
		var owned := life.flags.has(id) or (id == "plant" and life.plant) or (id == "lamp" and life.lamp) or (id == "scarf" and life.scarf) or (id == "coat" and life.coat) or (id == "hat" and life.hat)
		if owned:
			message("已经有这个了。" if id in ["plant","lamp","scarf","coat","hat"] else "今天已经买过啦，明天再来吧。")
			play_cue("no")
			return
		if life.coins < int(PRICES[id]):
			message("金币不够，今天先不买了。")
			play_cue("no")
			return
	if id == "work" and (life.place != "office" or life.work >= 3): return
	if id == "work" and (life.needs[1] < 25 or life.needs[0] < 15):
		message("有点累了，先吃午饭或歇一会吧。")
		play_cue("no")
		return
	play_cue("tap")
	note_time = 0
	if id in ["shop0","shop1"]:
		life.venue = 0 if id == "shop0" else 1
		route(Life.CAFES[0 if id=="shop0" else 1],368,"cafe")
		return
	if id == "mart":
		route(MART.x, MART.y, "open_mart")
		return
	if id == "park" and life.position.distance_to(PARK) > 36:
		route(PARK.x, PARK.y, "park")
		return
	if id == "park": skipped_door = "park"
	if id == "cloth":
		route(CLOTH.x, CLOTH.y, "open_cloth")
		return
	if id == "snackbar":
		route(SNACKBAR.x, SNACKBAR.y, "open_snack")
		return
	if id == "flower" and life.position.distance_to(FLOWER) > 36:
		route(FLOWER.x, FLOWER.y, "bouquet")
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
		var lines: Array = ["路人说：今天风挺舒服。", "路人说：过马路记得看灯。", "路人说：西街新开了花店。"]
		if int(npc.get("pet", 2)) < 2:
			lines = ["路人说：它很乖，你可以摸摸。", "路人说：宠物也喜欢在这边散步。"]
		life.greet_note = lines[(life.day + int(npc.kind)) % lines.size()]
	if id in ["guide","entrance"]:
		route(life.target(),334,"return" if life.flags.has("off") else "enter")
		return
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
	var prev: String = life.place
	var result := life.execute(id)
	if prev != life.place:
		sync_camera()
		fade = 1.0
		if life.place == "night": room_pos = ROOM_SPOTS["out"]
		elif life.place == "home": room_pos = Vector2(647, 390)
	if result!="" and life.panel=="": message(result,timer+2.1)
	if id=="sleep": play_cue("sleep")
	elif id in ["next","enter"]: play_cue("start")
	elif id in ["work","wash","bonus","team"]: play_cue("done")
	save()
