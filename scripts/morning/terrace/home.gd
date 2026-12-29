extends "res://scripts/morning/nest/home.gd"
## F6 changes the footprint only at rest. F7 is a transient camera preference.
var drawing_house := false
var room_frame := Transform2D.IDENTITY

func sync_camera() -> void:
	super.sync_camera()
	if life.place=="report": flat.setup(life)
	if life.place not in ["home","night"]: flat.close = false

func at_rest() -> bool:
	if life.place=="bed":
		return not paused and timer<=0 and phone.page=="" and life.panel=="" and curtain<=0.
	return free_to_read() and path.cursor>=path.route.size()

func swap_home() -> void:
	if not at_rest(): return
	if flat.expanded: life.souvenirs.erase("terrace")
	else: life.souvenirs.terrace = true
	flat.setup(life)
	refresh_nest()
	# On downgrade the terrace may disappear under a bear. Keep valid feet
	# in place, snap only the others, and never land on the other bear.
	if together():
		if not flat.can_stand(room_pos):
			room_pos = safe_landing(room_pos,bubu)
		if not flat.can_stand(bubu):
			bubu = safe_landing(bubu,room_pos)
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func safe_landing(feet:Vector2,other:Vector2) -> Vector2:
	var point := Vector2(flat.nearest(feet))/flat.GRID
	if point.distance_to(other)>=CLEARANCE: return point
	return Flat.START if Flat.START.distance_to(other)>=CLEARANCE else Evening.BEDSIDE

func _input(event:InputEvent) -> void:
	var id := ""
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F6: id = "terrace_swap"
		if event.keycode==KEY_F7: id = "terrace_camera"
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		id = button_id(event.position)
	if id=="terrace_swap":
		swap_home()
		return
	if id=="terrace_camera":
		if flat.expanded and available() and phase==Phase.FREE:
			flat.close = not flat.close
			play_cue("tap")
		return
	super._input(event)

func _process(delta:float) -> void:
	super._process(delta)
	flat.track(self,delta)

# Apply the room camera only to the world. Close-ups ease back to the
# original lens so both bears retain the original detail and framing.
func house_view(on:bool) -> void:
	if drawing_house==on: return
	drawing_house = on
	room_frame = flat.camera if on else Transform2D.IDENTITY
	mouse = (flat.camera.affine_inverse() if on else flat.camera)*mouse
	local_frame()

func frame_backdrop() -> void:
	# Freeze the camera before drawing props. Plush toys use their own local
	# lens scale and must never change their distance from their shelf.
	if drawing_house:
		room_frame = flat.camera.interpolate_with(Transform2D.IDENTITY,smoothstep(1.,1.82,lens.get_scale().x))
		local_frame()

func local_frame(anchor:=Vector2.ZERO,rot:=0.,size:=Vector2.ONE) -> void:
	if drawing_house: draw_set_transform_matrix(room_frame*lens*Transform2D(rot,size,0.,anchor))
	else: super.local_frame(anchor,rot,size)

func hit(r:Rect2,id:String) -> bool:
	if not drawing_house: return super.hit(r,id)
	buttons.append({"rect":room_frame*lens*r,"id":id})
	return r.has_point(mouse)

func house_button(r:Rect2,id:String,title:String,shortcut:String) -> void:
	var p := r.get_center()
	box(r,22,Color("326f63") if hit(r,id) else Color("193e40f5"),Color("eedab3"),1.6,3)
	text_at(title,p-Vector2(20,0),17,CREAM)
	box(Rect2(p+Vector2(20,-13),Vector2(33,26)),7,Color("fff0c9"))
	text_at(shortcut,p+Vector2(36,0),15,INK,1,true)

func draw_ui() -> void:
	super.draw_ui()
	if at_rest():
		house_button(Rect2(1124,535,136,46),"terrace_swap","原户型" if flat.expanded else "扩建房","F6")
	if flat.expanded and available() and phase==Phase.FREE:
		house_button(Rect2(1124,93,136,40),"terrace_camera","全景" if flat.close else "跟随","F7")
