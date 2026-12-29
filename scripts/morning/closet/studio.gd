extends SubViewport
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Atelier = preload("res://scripts/morning/closet/atelier.gd")
const Tailor = preload("res://scripts/morning/closet/tailor.gd")
const RideStage = preload("res://scripts/morning/ride/stage.gd")
var actors := []
var tailors := []
var camera := Camera3D.new()
var room := Atelier.new()

func _init() -> void:
	size = Vector2i(1280,720)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS

func build(s) -> void:
	add_child(room)
	room.build()
	for i in 2:
		var a := Actor.new("yier" if i==0 else "bubu")
		room.add_child(a)
		a.set_nap_size(1024)
		a.apply_light_response(.022,.17,.92,.64)
		a.position.x = (i*2-1)*1.147
		actors.append(a)
		tailors.append(Tailor.new(a))
		var shadow := RideStage.contact(Vector2(1.85,1.39))
		shadow.position = a.position+Vector3.UP*.012
		room.add_child(shadow)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.52
	camera.look_at_from_position(Vector3(0,3.24,9),Vector3(0,1.53,0))
	camera.make_current()
	dress(s)
	refresh(s)

func dress(s) -> void:
	var tall := false
	for i in 2:
		tailors[i].fit(actors[i],s.pair[i])
		tall = tall or s.pair[i][3]>=4
	camera.size = 4.98 if tall else 4.52
	camera.position.y = 3.41 if tall else 3.24

func refresh(s) -> void:
	for i in 2:
		var a:Actor = actors[i]
		var side := 1. if i==0 else -1.
		var t:float = s.age*2.4+i*.38
		a.reset_joints()
		a.position.y = .01+sin(t)*.006
		a.rotation.y = side*.117+s.angle
		if s.pose==1:
			a.set_walk_pose(t*2.55,1.)
			a.position.y += absf(sin(t*2.55))*.032
		elif s.pose==2:
			a.bear.rotate_joint("ArmR" if i==0 else "ArmL",Vector3(-38.,side*(63.+12.*sin(t*1.8)),0))
		a.bear.rotate_joint("Head",Vector3(-3.+sin(t),sin(t*.6)*3.,side*(6. if s.pose==2 else 1.5)+sin(t)*1.5))
		a.bear.turn_joint("Spine",2.*sin(t*.6))

func photograph(c) -> bool:
	if c.album.is_empty() or DirAccess.make_dir_recursive_absolute(c.album)!=OK: return false
	var photo := get_texture().get_image()
	if not photo or photo.get_size()!=size: return false
	var stamp := Time.get_datetime_string_from_system().replace(":","-")
	var file := "style-%s-%d-d%d-m%d.png"%[stamp,Time.get_ticks_usec(),c.life.day,c.life.minutes]
	return photo.save_png(c.album.path_join(file))==OK

