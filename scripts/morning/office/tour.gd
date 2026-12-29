extends SubViewport
## A miniature with its own camera and pose, never its own game clock or inventory.
const Model = preload("res://assets/morning/office/studio.glb")
const Staff = preload("res://assets/morning/office/staff.glb")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Lights = preload("res://scripts/bear3d_lab/lighting.gd")
const Tailor = preload("res://scripts/morning/closet/tailor.gd")
const Contact = preload("res://scripts/morning/ride/stage.gd")
const ROOMS := ["Stairs","Cafe","Studio","Garden"]
const LABELS := ["全景","松果咖啡","薄荷事务所","紫藤花园"]
const LANE := [0.,7.,5.55,7.]
var camera := Camera3D.new()
var levels := []
var people := []
var bear := Actor.new()
var shadow := Contact.contact(Vector2(1.43,1.13))
var floor_id := 0
var age := 0.
var angle := -.18
var pitch := .20
var zoom := 1.
var dx := 0.
var target := 10.
var held := false
var moved := false
var grab := Vector2.ZERO
var intro := 0
var stepping := 0.
var distance_scale := 1.

func _init() -> void:
	own_world_3d = true
	transparent_bg = true
	size = Vector2i(1280,720)
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS

func build(c) -> void:
	var model := Model.instantiate()
	add_child(model)
	var lamps := Lights.new()
	add_child(lamps)
	lamps.build(model)
	lamps.apply("dusk" if c.life.minutes>=990 else "day")
	lamps.env.ambient_light_energy = .30
	lamps.key.light_energy = .26
	lamps.key.shadow_opacity = .61
	lamps.key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	lamps.key.directional_shadow_max_distance = 59.
	lamps.key.shadow_normal_bias = .6
	lamps.key.shadow_bias = .04
	lamps.env.tonemap_exposure = .84
	lamps.env.tonemap_white = 1.62
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/morning/office/paint.gdshader")
	for i in ROOMS.size():
		# Blender can append a suffix when a camera also bears the room name.
		var part:MeshInstance3D = model.find_child(ROOMS[i]+"*",true,false)
		part.material_override = paint
		levels.append(part)
		part.position.y = maxf(0,(i-1)*5.)
	var staff := Staff.instantiate()
	levels[2].add_child(staff)
	for i in 7:
		var worker:Node3D = staff.find_child("Pal%d"%i,true,false)
		worker.material_override = paint
		people.append(worker)
		if i==6:
			worker.position = Vector3(17.48,.09,1.318)
			continue
		worker.visible = not c.hq.Social.absent(c.life,i)
		if c.hq.gathering and c.hq.delegate_routes.has(i):
			worker.position = Vector3(1.205+(i%2)*2.39,.12,1.427)
		else:
			worker.position = Vector3(c.hq.DESKS[i/2]+(-1.83 if i%2==0 else 1.83),.0,7.28)
	add_child(shadow)
	add_child(bear)
	bear.set_nap_size(512)
	bear.scale = Vector3.ONE*.685
	bear.apply_light_response(.02,.18,.9,.63)
	var look:Array = c.Looks.read(c.life)[0]
	if look!=c.Looks.ORIGINAL: Tailor.new(bear).fit(bear,look)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 17.
	camera.far = 65.
	camera.make_current()
	show_floor(0)

func show_floor(n:int) -> void:
	floor_id = n
	for i in levels.size(): levels[i].visible = n==0 or n==i
	zoom = 1.
	distance_scale = 1.13
	dx = 0.
	angle = [-.18,-.24,.115,-.16][n]
	pitch = [.209,.52,.62,.43][n]
	target = [10.,10.5,10.,9.4][n]
	var floor_y := 5.*(maxi(1,n)-1) if n else 5.
	bear.position = Vector3(target,floor_y+.04,LANE[n if n else 2])
	bear.rotation.y = .07
	held = false
	refresh(0.)

func refresh(dt:float) -> void:
	age += dt
	intro = mini(intro+1,4)
	var previous := bear.position.x
	bear.position.x = move_toward(previous,target,dt*3.5)
	var speed := absf(bear.position.x-previous)
	var moving := speed>.0001
	var dir := signf(target-previous)
	bear.rotation.y = lerp_angle(bear.rotation.y,dir*PI*.5 if moving else .07,1.-exp(-dt*11.))
	bear.reset_joints()
	stepping += speed*3.7
	if moving: bear.set_walk_pose(stepping,1.)
	bear.bear.rotate_joint("Head",Vector3(-5.+sin(age*1.9),sin(age*1.22)*7.,0.))
	shadow.position = bear.position-Vector3.UP*.007
	for i in people.size():
		people[i].rotation.x = .032*sin(age*2.9+i*6.62)
		people[i].rotation.y = .08*sin(age*1.3+i*2.)
	var group := floor_id==0
	var center := Vector3(11.2,6.34,5.) if group else Vector3(10.,5.*(floor_id-1)+1.35,5.)
	var close := clampf((zoom-1.)*1.65,0.,1.)
	if not group: center = center.lerp(bear.position+Vector3.UP*1.07,close)
	var height := 21.45 if group else 14.2
	distance_scale = lerpf(distance_scale,1./zoom,1.-exp(-dt*7.))
	camera.size = height*distance_scale
	var yaw := angle+.041*sin(age*.65)
	var axis := Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	camera.look_at_from_position(center+axis*38.,center)
	dx = -sin(yaw)*67.

func pointer(e:InputEvent) -> void:
	if e is InputEventMouseMotion and held:
		if e.position.distance_to(grab)>4: moved = true
		if moved:
			angle = wrapf(angle-e.relative.x*.006,-PI,PI)
			pitch = clampf(pitch+e.relative.y*.004,.09,.97)
	if not e is InputEventMouseButton: return
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
		magnify(.17 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.17)
	elif e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			held=true
			moved=false
			grab=e.position
		elif held:
			held=false
			if not moved and floor_id!=0:
				var ray := camera.project_ray_normal(e.position)
				var pos := camera.project_ray_origin(e.position)
				var hit = Plane(Vector3.UP,bear.position.y).intersects_ray(pos,ray)
				if hit!=null: target=clampf(hit.x,2.,18.)

func magnify(delta:float) -> void:
	zoom = clampf(zoom+delta,.84,1.56 if floor_id==0 else 2.72)

func controls(c) -> void:
	c.hq.sky(c,c.elapsed+age,dx)
	if intro>1: c.draw_texture_rect(get_texture(),c.SCREEN,false)
	else: c.text_at("薄荷事务所",Vector2(640,360),26)
	c.box(Rect2(28,22,240,52),26,Color("154956f5"),c.CREAM,2,3)
	c.icon("home",Vector2(60,48),.84)
	c.text_at("薄荷事务所  ·  云上参观",Vector2(161,48),17,c.CREAM)
	c.cta(Rect2(1080,22,167,44),"回办公室","sky_exit","V",true,17)
	c.box(Rect2(333,16,614,53),26,Color("fff9edfa"),Color("ffffff"),2,4)
	for i in 4:
		var r := Rect2(340+151*i,21,147,43)
		var hot:bool = c.hit(r,"sky_"+str(i))
		var active := i==floor_id
		if hot or active: c.box(r,17,c.TEAL if active else Color("ffebc8"))
		var col:Color = c.CREAM if active else c.INK
		c.text_at(str(i),r.position+Vector2(44 if i==0 else 22,22),16,c.GOLD if active else c.TEAL,1,true)
		c.text_at(LABELS[i],r.position+Vector2(84,22),18,col)
	var hint := "拖动旋转  ·  滚轮缩放  ·  选一层进去看看" if floor_id==0 else "左右点地板，陪一二走走  ·  拖动旋转  ·  滚轮缩放"
	c.box(Rect2(412,643,456,48),23,Color("183f4be6"),c.CREAM,1,2)
	c.text_at(hint,Vector2(640,667),18,c.CREAM)
	for i in 3:
		var p := Vector2(1043+i*78,645)
		c.cta(Rect2(p,Vector2(71,42)),["−","重置","+"][i],["sky_less","sky_reset","sky_more"][i],"",true,18 if i==1 else 24)
