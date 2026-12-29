extends SceneTree
## City lighting and photo-mode contract. Drive the original route continuously.
const Scene = preload("res://bear3d_phase5.tscn")
const DT := 1.0/60.0
var p
var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func key(code: Key, repeat := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.echo = repeat
	p._unhandled_input(e)

func frames() -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw

func capture(tag: String) -> void:
	if output.is_empty():
		return
	p.hud.refresh(p)
	await frames()
	check(not p.screenshot(output.path_join(tag+".png")).is_empty(),"capture "+tag)
	# The canvas remains 1280x720 under window stretch. Test UI in canvas
	# coordinates and independently require the requested output pixels.
	var viewport := root.get_visible_rect()
	check(root.get_texture().get_image().get_size() == root.size, "window pixels "+tag)
	for control in p.hud.root.get_children()+[p.hud.photo_controls]:
		if control.is_visible_in_tree():
			check(viewport.encloses(control.get_global_rect()),"panel in bounds "+tag+" "+str(control.get_global_rect()))

func state() -> Array:
	return [p.drive.center,p.drive.heading,p.drive.speed,p.drive.steer,p.drive.distance,p.drive.braking,
		p.yier.transform,p.bubu.transform,p.vehicle.transform,p.riders,p.controller.lead_id,
		p.route_index,p.route_message,p.city_time.phase,p.city_time.elapsed,p.city_time.detailed,
		p.camera.camera.global_transform,p.camera.target,p.camera.partner,p.camera.yaw,p.camera.pitch,
		p.camera.distance,p.camera.target_distance,p.ui_hidden,p.hud.root.visible,p.view_index,p.orbit,
		p.waiting_to_walk,p.notice_time,p.world.navigation]

func photo_roundtrip(label: String) -> void:
	var original := state()
	var visible: Array = []
	for node in p.world.get_children():
		if node is Node3D:
			visible.append(node.visible)
	key(KEY_P,true)
	check(not p.photographing,label+" ignore P echo")
	key(KEY_P)
	check(p.photographing and p.photo.current and not p.hud.root.visible,label+" separate lens")
	for bear in [p.yier,p.bubu]:
		check(p.photo.is_position_in_frustum(bear.bear.anchor("Head").origin),label+" both heads in frame")
	var time: float = p.city_time.phase
	for code in [KEY_E,KEY_R,KEY_F,KEY_TAB,KEY_Y,KEY_T,KEY_Q]:
		key(code)
	p._process(0.4)
	check(p.city_time.phase==time and p.photographing,label+" clock held")
	var initial: Transform3D = p.photo.transform
	key(KEY_V)
	check(p.photo.shot==1 and p.photo.transform!=initial,label+" change composition")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	p._unhandled_input(mouse)
	var drag := InputEventMouseMotion.new()
	drag.relative = Vector2(65,16)
	var prior: Transform3D = p.photo.transform
	p._unhandled_input(drag)
	check(p.photo.transform!=prior,label+" orbit")
	mouse.pressed = false
	p._unhandled_input(mouse)
	mouse.button_index = MOUSE_BUTTON_WHEEL_UP
	mouse.pressed = true
	var distance: float = p.photo.distance
	p._unhandled_input(mouse)
	check(p.photo.distance < distance,label+" zoom")
	key(KEY_H)
	check(not p.hud.photo_controls.visible,label+" hide photo UI")
	key(KEY_ESCAPE)
	check(not p.photographing and p.camera.camera.current,label+" return camera")
	check(original == state(),label+" restore all gameplay and view state")
	var after: Array = []
	for node in p.world.get_children():
		if node is Node3D:
			after.append(node.visible)
	check(visible == after,label+" restore foreground")

# Reference patches are interior forehead pixels on the fixed bridge shot
# after the cafe driver swap. Scale the bounds with the 16:9 image.
func exposure(image: Image, label: String) -> void:
	var size := image.get_size()
	var clipped := 0
	var count := 0
	var brown := 0.0
	for y in range(roundi(size.y*0.32),roundi(size.y*0.37)):
		for x in range(roundi(size.x*0.545),roundi(size.x*0.63)):
			var white := image.get_pixel(x,y)
			var fur := image.get_pixel(x-roundi(0.168*size.x),y)
			if minf(white.r,minf(white.g,white.b)) >= 0.99:
				clipped += 1
			brown += fur.get_luminance()
			count += 1
	print("FUR ",label," bright=",clipped,"/",count," Bubu luma=",snappedf(brown/count,0.001))
	check(clipped < count*0.01, "white highlights "+label)
	check(brown/count > 0.13, "brown exposure "+label)

func clean_picture(label: String) -> void:
	if output.is_empty():
		return
	key(KEY_P)
	await capture(label+"_finder")
	key(KEY_SPACE)
	check(p.saving and not p.hud.visible, label+" hide overlay before draw")
	key(KEY_F8)
	key(KEY_P)
	check(p.photographing,label+" suppress double shutter and exit")
	await frames()
	check(not p.saving and p.hud.visible and p.hud.photo_controls.visible,label+" overlay back")
	check(FileAccess.file_exists(p.last_photo),label+" file exists")
	if FileAccess.file_exists(p.last_photo):
		var shot := Image.load_from_file(p.last_photo)
		check(shot.get_size()==root.size,label+" image size")
		if p.riders:
			exposure(shot,label)
		key(KEY_H)
		await frames()
		var clean := root.get_texture().get_image()
		check(clean.get_data()==shot.get_data(),label+" exact match to UI-free frame")
		DirAccess.rename_absolute(p.last_photo,output.path_join(label+".png"))
	key(KEY_P)

func check_light() -> void:
	var sky = p.city_time
	check(sky.automatic and sky.detailed and sky.period()==0,"day at launch")
	check(p.world.get_node("RiverDistrict").multimesh.instance_count==92,"batched skyline")
	var window: Material = p.world.get_node("HomeWindowN").material_override
	check(window.emission_energy_multiplier==0 and sky._pools.size()==4,"daylight")
	check(not sky._headlights[0].visible and not sky._pools[0].visible,"day lamps off")
	sky.step(7.5)
	check(sky.dusk>0.45 and sky.dusk<0.55 and sky.night==0,"day to dusk blend")
	sky.step(7.5)
	check(sky.period()==1 and sky.lamp_amount>0 and sky.lamp_amount<1,"dusk lamp ramp")
	sky.step(15)
	check(sky.period()==2 and window.emission_energy_multiplier>0.5,"night windows")
	check(sky._headlights[0].visible and sky._pools[0].visible,"night lights on")
	key(KEY_Q)
	check(not sky.detailed and not p.lighting.key.shadow_enabled and not sky._pools[1].visible,"lightweight")
	check(not sky._headlights[0].visible and window.emission_energy_multiplier>0.5,"keep emissive lighting")
	key(KEY_Q)
	check(sky.detailed and sky._headlights[0].visible and p.lighting.key.shadow_enabled,"detail restored")
	sky.step(30)
	check(is_zero_approx(sky.phase) and sky.period()==0,"loop to daylight")
	key(KEY_T)
	check(not sky.automatic and sky.period()==1,"manual time stops cycle")
	sky.step(16)
	check(sky.phase==1,"manual hold")
	key(KEY_T)
	check(sky.period()==2,"manual night")
	key(KEY_T)
	check(sky.period()==0,"manual day")
	key(KEY_Y)
	check(sky.automatic,"automatic resumed")

func travel(stop: String) -> void:
	var dest: Vector3 = p.world.get_location(stop).position
	for i in 245:
		if p.drive.center.z - dest.z <= p.drive.speed*p.drive.speed/(2.0*p.Drive.BRAKE):
			break
		p.ride_step(1,0,false,DT)
		p.city_time.step(DT)
		if stop=="cafe" and i==28:
			check(p.drive.speed>0,"moving")
			photo_roundtrip("in motion")
	for i in 68:
		p.ride_step(0,0,true,DT)
		p.city_time.step(DT)
	key(KEY_E)
	check(p.drive.center.distance_to(dest)<0.18 and p.drive.speed==0,"park "+stop)
	check(p.route_index == p.world.route_order.find(stop)+1,"route "+stop)
	print("RIVER ",stop," ",p.drive.center," time ",p.city_time.phase)

func walk_cycle() -> void:
	# Start at home, navigate around the parked car, then cross the same
	# bridge on foot. No clock jumps or position assignments in this run.
	key(KEY_T)
	key(KEY_Y)
	key(KEY_F)
	check(not p.riders and p.city_time.automatic and p.city_time.period()==0,"walk starts in daylight")
	p.camera.yaw = 0
	var max_gap := 0.0
	for stop in ["cafe","bridge","office"]:
		var dest: Vector3 = p.world.get_location(stop).position
		for i in 950:
			var pos: Vector3 = p.controller.lead().position
			if pos.distance_to(dest)<0.055:
				break
			var next: Vector3 = p.world.navigation.waypoint(pos,dest)
			var direction := (next - pos).normalized()
			p.controller.step(Vector2(direction.x,-direction.z),DT)
			p.city_time.step(DT)
			max_gap = maxf(max_gap,p.bubu.position.distance_to(p.yier.position))
		key(KEY_E)
		check(p.route_index == p.world.route_order.find(stop)+1,"walk reaches "+stop)
		print("WALK ", stop, " phase=", snappedf(p.city_time.phase,0.01)," gap=",snappedf(max_gap,0.01))
		if stop=="bridge":
			check(p.city_time.period()==1, "dusk on bridge")
		# Let the pair pause for nine seconds at the cafe and overlook.
		if stop!="office":
			for i in 540:
				p.controller.step(Vector2.ZERO,DT)
				p.city_time.step(DT)
	check(p.city_time.period()==2 and p.route_index==4 and max_gap<5,"arrived together at night")

func run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	p = Scene.instantiate()
	root.add_child(p)
	p.set_process(false)
	await process_frame
	p.album = output
	check_light()
	await capture("start")
	travel("cafe")
	key(KEY_F)
	check(not p.riders,"leave car")
	photo_roundtrip("walking")
	key(KEY_TAB)
	key(KEY_F)
	check(p.is_driver() and p.riders.driver==p.yier,"switch driver")
	travel("bridge")
	key(KEY_H)
	photo_roundtrip("HUD hidden")
	key(KEY_H)
	p.city_time.automatic = false
	for i in 3:
		p.city_time.set_phase(i)
		await clean_picture(["day","dusk","night"][i])
	key(KEY_Q)
	await clean_picture("night_light")
	key(KEY_Q)
	p._set_view(0)
	await capture("follow")
	travel("office")
	key(KEY_F)
	check(p.riders==null and p.route_index==4,"exit at office")
	photo_roundtrip("after finish")
	if not output.is_empty():
		root.size = Vector2i(1120,630)
		DisplayServer.window_set_size(root.size)
		await capture("office")
		await clean_picture("on_foot")
	key(KEY_R)
	check(p.riders.driver == p.bubu and p.route_index==1 and not p.photographing,"gameplay reset")
	check(p.city_time.period()==2 and p.city_time.detailed,"reset preserves lighting")
	walk_cycle()
	print("BEAR_PHASE5 ", "PASS" if failures==0 else "FAIL", " / ",checks," checks")
	quit(1 if failures else 0)
