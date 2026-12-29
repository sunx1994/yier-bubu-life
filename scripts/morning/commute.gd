extends "res://scripts/morning/workday.gd"
## Both excursions share one lazy street loader and one curtain. Life stays in
## the 2D game. No change_scene, second wallet or automatic checkpoint.
const Route = preload("res://scripts/morning/ride/route.gd")
const RideUI = preload("res://scripts/morning/ride/bar.gd")
const STAGE := "res://scripts/morning/ride/stage.gd"
const Pair = preload("res://scripts/morning/stroll/pair.gd")
const WalkUI = preload("res://scripts/morning/stroll/bar.gd")
const PIER := "res://scripts/morning/stroll/stage.gd"
const STREET_MESH := "res://assets/morning/ride/street.glb"
var ride: Route
var stroll: Pair
var stage
var crossing := ""
var curtain := 0.
var waiting := false
var releasing := false
var loading := false
var ready_steps := 0

func offer_ride() -> bool:
	if ride or stroll or not shift.active or shift.brown or life.place!="street" or not breakfast.accompanied: return false
	if life.flags.has("off") and shift.meet!="met": return false
	if life.weekend() or life.panel!="" or phone.page!="" or paused or timer>0 or pending!="": return false
	if has_route or walking or shift.target!="" or store.pal.who(life)>=0 or City.bikes(life): return false
	if absf(life.position.y-334.)>15. or Traffic.in_road(life.position.y): return false
	var home := life.flags.has("off")
	var start := Life.OFFICE if home else Life.HOME
	if absf(life.position.x-start)<64: return true
	var pass_key := "commute_return" if home else "commute_out"
	return life.flags.get(pass_key,0)==life.day and life.position.x>Life.OFFICE+64 and life.position.x<Life.HOME-64

func offer_stroll() -> bool:
	return shift.meet=="met" and life.flags.has("off") and offer_ride() and absf(life.position.x-Life.OFFICE)<=56.

func _input(event:InputEvent) -> void:
	if crossing!="" or curtain>0. or waiting: return
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var press:bool = event is InputEventKey and event.pressed and not event.echo
	var id := button_id(event.position) if tap else ""
	if stroll:
		if press: id = stroll.key(event.keycode)
		if stroll.photo: stroll.frame(event)
		if id.begins_with("walk_"): request(id)
		return
	if not ride:
		if id=="walk_start" or (press and event.keycode==KEY_H and offer_stroll()):
			request("walk_start")
		elif id=="ride_start" or (press and event.keycode==KEY_R and offer_ride()):
			request("ride_start")
		else: super._input(event)
		return
	if press:
		match event.keycode:
			KEY_E,KEY_ENTER,KEY_KP_ENTER: id = RideUI.action(ride)
			KEY_K: id = "ride_back"
			KEY_ESCAPE: id = "ride_brake" if ride.mounted and (ride.guided or ride.drive.speed!=0) else "ride_back"
			KEY_V: id = "ride_view"
			KEY_F2,KEY_F3,KEY_TAB,KEY_P: ride.tell("先停好车回到 2D，再使用手机或双熊档。")
	if id.begins_with("ride_"): request(id)

func request(id:String) -> void:
	if crossing!="" or curtain>0. or waiting: return
	if stroll:
		if stage.capturing: return
		if id in ["walk_back","walk_home"]:
			_cover("back" if id=="walk_back" else "enter")
		elif id=="walk_snap" and stroll.photo:
			stage.capture(stroll,album,life.day,life.minutes)
		elif id=="walk_album" and stroll.photo and stage.last_photo!="":
			OS.shell_show_in_file_manager(ProjectSettings.globalize_path(stage.last_photo))
		else:
			stroll.command(id)
		return
	if not ride:
		if id not in ["ride_start","walk_start"]:
			super.request(id)
			return
		if not offer_ride() or (id=="walk_start" and not offer_stroll()): return
		if not testing:
			# Import only the large static mesh on the worker. Initializing the
			# GDScript dependency graph there leaks references on macOS 4.8.
			if ResourceLoader.load_threaded_request(STREET_MESH)!=OK:
				message("街景暂时没准备好，可以继续走 2D。")
				return
			loading = true
			ready_steps = 0
		if id=="walk_start": stroll = Pair.new()
		else: ride = Route.new(life)
		stop_route()
		_cover("open")
		return
	match id:
		"ride_board":
			if not ride.mounted: _cover("board")
		"ride_guide":
			if ride.mounted:
				ride.guided = true
				ride.hint_time = 0.
		"ride_brake": ride.brake()
		"ride_align":
			if ride.mounted and ride.drive.speed==0: _cover("align")
		"ride_park":
			if ride.ready_to_park(): _cover("park")
		"ride_enter":
			if ride.parked: _cover("enter")
		"ride_view": stage.side = not stage.side
		"ride_back":
			ride.brake()
			waiting = true
			buttons.clear()

func _cover(kind:String) -> void:
	crossing = kind
	buttons.clear()
	play_cue("tap")

func _finish_cover() -> void:
	if crossing=="open" and loading:
		if stage:
			ready_steps += 1
			stage.prepare(ready_steps)
			if ready_steps>=stage.ALL_READY:
				loading = false
				crossing = ""
			return
		if ResourceLoader.load_threaded_get_status(STREET_MESH)==ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	var which := crossing
	crossing = ""
	match which:
		"open":
			var mesh = ResourceLoader.load_threaded_get(STREET_MESH) if loading else load(STREET_MESH)
			var loaded = load(PIER if stroll else STAGE) if mesh else null
			if not loaded or not loaded.can_instantiate() or not loaded.available():
				ride = null
				stroll = null
				loading = false
				message("街景暂时没准备好，可以继续走 2D。")
				return
			stage = loaded.new()
			add_child(stage)
			if stroll: stage.build(stroll)
			else: stage.build(ride)
			if life.souvenirs.has("closet"):
				var tailor = load("res://scripts/morning/closet/tailor.gd")
				if stroll: tailor.dress(stage.actors,life)
				else: stage.outdoor_hats = tailor.dress(stage.bears,life)
			if loading:
				crossing = "open"
				stage.prepare(0)
		"board": ride.board(life)
		"park":
			if ride.park(): play_cue("done")
		"align": ride.align()
		"enter","back":
			var arrive := which=="enter"
			if stroll:
				# The pier is a side trip from the office. The original 2D
				# street still owns the trip home, including travel and arrival.
				stroll = null
				stage.free()
				stage = null
				releasing = axes()!=Vector2.ZERO
				if arrive: super.request("guide")
				else: message("回到公司门口啦，一起回家吧。")
				return
			var home := ride.home
			if arrive or ride.parked or ride.travelled:
				var x := ride.street_x()
				if arrive or ride.parked: x = Life.HOME if home else Life.OFFICE
				life.position = road.snap(Vector2(x,334))
				vertical = 0
				facing_right = home
				follow_street()
			ride = null
			waiting = false
			stage.free()
			stage = null
			releasing = axes()!=Vector2.ZERO
			if arrive:
				super.request("return" if home else "enter")
				fade = 0.
			else:
				message("回到街上啦，继续走吧。")
			return
	if stage and which!="open": stage.refresh(ride,0.)

func _process(delta:float) -> void:
	if not ride and not stroll and curtain<=0.:
		if releasing:
			releasing = axes()!=Vector2.ZERO
			if releasing: return
		super._process(delta)
		return
	var dt := minf(.1,delta)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if crossing!="":
		# Paint one opaque frame before the very first GPU upload.
		if curtain>=1.: _finish_cover()
		else: curtain = minf(1.,curtain+dt*(3. if crossing in ["open","back","enter"] else 6.))
	elif curtain>0.:
		curtain = maxf(0.,curtain-dt*3.6)
	elif stroll:
		stroll.tick(self,dt,axes())
		stage.refresh(stroll,dt)
	elif ride:
		ride.tick(life,dt,Vector2.ZERO if waiting else axes(),waiting or (not testing and Input.is_key_pressed(KEY_SPACE)))
		stage.refresh(ride,dt)
		if waiting and ride.drive.speed==0.: _cover("back")
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if offer_ride() and curtain<=0.:
		if offer_stroll():
			reunion_options()
		else: cta(Rect2(488,451,304,60),"一起骑车 · 3D","ride_start","R",false,23)

func reunion_options(x:=328.) -> void:
	cta(Rect2(x,451,300,60),"一起骑车 · 3D","ride_start","R",true,22)
	cta(Rect2(x+320,451,300,60),"去河边 · 3D","walk_start","H",false,22)

func street_actor() -> void:
	if shift.meet!="met" or not offer_ride() or absf(life.position.x-Life.OFFICE)>56:
		super.street_actor()
		return
	# A glance between the same two actors before choosing how to go home.
	var p := life.position-Vector2(camera_x,camera_y)
	var other := p+Vector2(126,-7)
	shadow(other,109,30,.48)
	image_at("morning/look4",other+Vector2(0,sin(elapsed*3.)),188,.936)
	draw_pose("idle_blink" if blinking() else "idle",p+Vector2(0,1.7*sin(elapsed*3.3)),179,true)
	icon("heart",p+Vector2(63,-173+3*sin(elapsed*4)),.85)

func _draw() -> void:
	if not stage:
		super._draw()
	else:
		buttons.clear()
		if stroll: WalkUI.draw(self,stroll)
		elif not waiting: RideUI.draw(self,ride,stage.side)
	if curtain>0.:
		buttons.clear()
		draw_rect(SCREEN,Color(.994,.948,.852,smoothstep(0.,1.,curtain)))
		if loading and curtain>=1.:
			flat.portrait(self,false,Vector2(599,329),36)
			flat.portrait(self,true,Vector2(681,329),36)
			var caption := "一起去河边" if stroll else ("一起回家" if ride.home else "一起去上班")
			text_at(caption,Vector2(640,398),23)
			for i in 5:
				disk(Vector2(600+20*i,439),5,TEAL if stage and i<=ready_steps else Color("e2d3bf"),Color.TRANSPARENT,0)
