extends Node
## Playable kitchen. One bear walks the real room; food stays where it was put.

const SessionScript = preload("res://scripts/kitchen_session.gd")
const SCENE := "res://assets/kitchen/kitchen.glb"
const HITS := {
	"FridgeBack": "fridge",
	"FridgeLeft": "fridge",
	"FridgeRight": "fridge",
	"FridgeTop": "fridge",
	"FridgeBottom": "fridge",
	"DoorPanel": "fridge",
	"ItemEgg": "egg",
	"ItemMilk": "milk",
	"ItemTomato": "tomato",
	"ItemGreens": "greens",
	"ItemMeat": "meat",
}
const ITEM_NODES := {
	"egg": "ItemEgg",
	"milk": "ItemMilk",
	"tomato": "ItemTomato",
	"greens": "ItemGreens",
	"meat": "ItemMeat",
}
const OPEN := 1.75
const SPEED := 1.75
const FEET := 0.0

var active := false
var hovered := ""
var ready_scene := false
var session = SessionScript.new()
var viewport: SubViewport
var world: Node3D
var cam: Camera3D
var body: CharacterBody3D
var hinge: Node3D
var hand: Node3D
var bulb: OmniLight3D
var glow: StandardMaterial3D
var items := {}
var homes := {}
var prep_point := Vector3.ZERO
var inside_pose := Transform3D.IDENTITY
var inside_fov := 40.0
var rest_basis: Basis
var rest_origin: Vector3
var door := 0.0
var yaw := 0.0
var walk := 0.0
var bob := 0.0
var leg_l: Node3D
var leg_r: Node3D
var torso: Node3D
var scripted_on := false
var scripted := Vector2.ZERO


func _ready() -> void:
	viewport = SubViewport.new()
	viewport.name = "KitchenView"
	viewport.size = Vector2i(1280, 720)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.positional_shadow_atlas_size = 2048
	add_child(viewport)


func open_scene() -> bool:
	if ready_scene:
		active = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		return true
	if not ResourceLoader.exists(SCENE):
		push_error("Missing " + SCENE)
		return false
	var packed: PackedScene = load(SCENE)
	world = packed.instantiate()
	viewport.add_child(world)
	for node in world.find_children("*", "Camera3D", true, false):
		(node as Camera3D).current = false
	_lights()
	_bodies()
	_block("Cabinet")
	_block("FridgeShell")
	_block("WallBack")
	_block("WallLeft")
	cam = Camera3D.new()
	cam.current = true
	cam.near = 0.05
	cam.far = 40.0
	cam.fov = 42.0
	viewport.add_child(cam)
	hinge = _need("HingeFridge")
	var spot := _need("SpotPrep")
	var inside := _need("CamInside")
	if hinge == null or spot == null or inside == null:
		return false
	rest_basis = hinge.global_transform.basis
	rest_origin = hinge.global_transform.origin
	prep_point = spot.global_position
	inside_pose = _upright(inside)
	if inside is Camera3D:
		inside_fov = (inside as Camera3D).fov
	var aisle := hinge.global_position.z - 1.15
	session.stand["fridge"] = Vector2(hinge.global_position.x + 0.32, aisle)
	session.stand["prep"] = Vector2(prep_point.x, aisle)
	session.stand["stove"] = Vector2(0.55, aisle)
	session.stand["sink"] = Vector2(1.25, aisle)
	for id in SessionScript.FOOD.keys():
		var node := _need(ITEM_NODES[id])
		if node == null:
			continue
		items[id] = node
		homes[id] = _center(node)
	_bear()
	_glow()
	_follow_cam(1.0)
	ready_scene = true
	active = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	return true


func close() -> void:
	active = false
	hovered = ""
	if viewport:
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED


func tick(delta: float) -> void:
	if not active or body == null:
		return
	var wish := scripted if scripted_on else _keys()
	scripted_on = false
	if session.inspecting:
		wish = Vector2.ZERO
	_slide(wish, delta)
	_animate(delta, wish.length() > 0.1)
	session.player = Vector2(body.global_position.x, body.global_position.z)
	session.facing = Vector2(sin(yaw), cos(yaw))
	session.tick_note(delta)
	_sync_items()
	_door(delta)
	_follow_cam(delta)
	hovered = session.nearest()


func press_e() -> void:
	if not active:
		return
	session.use_primary()
	_cue()


func press_f() -> void:
	if not active:
		return
	session.use_close()


func pick(screen: Vector2) -> void:
	if not active or not session.inspecting:
		return
	var id := _ray_id(screen)
	if not (id in SessionScript.FOOD):
		id = _food_on_screen(screen)
	if id != "":
		session.click_food(id)
		_cue()


func paint(canvas) -> void:
	var tex := viewport.get_texture()
	if tex:
		canvas.draw_texture_rect(tex, canvas.SCREEN, false)
	canvas.paper(Rect2(24, 22, 360, 64), 24)
	var title := "查看冰箱" if session.inspecting else "厨房"
	canvas.text_at(title, Vector2(204, 54), 26)
	canvas.paper(Rect2(24, 618, 900, 76), 22)
	canvas.text_at(session.prompt(), Vector2(474, 656), 22)
	if session.inspecting:
		canvas.cta(Rect2(1046, 618, 200, 76), "退出查看", "kitchen_back", "E", true, 22)
	else:
		canvas.cta(Rect2(1046, 618, 200, 76), "离开", "kitchen_back", "", true, 22)


func _keys() -> Vector2:
	var x := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
	x -= float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var y := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	y -= float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var wish := Vector2(x, y)
	if wish.length() < 0.1 or cam == null:
		return Vector2.ZERO
	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	var right := cam.global_transform.basis.x
	right.y = 0.0
	if forward.length() < 0.001 or right.length() < 0.001:
		return Vector2.ZERO
	var world := right.normalized() * wish.x + forward.normalized() * wish.y
	return Vector2(world.x, world.z).normalized()


func _slide(wish: Vector2, delta: float) -> void:
	body.velocity = Vector3(wish.x, 0.0, wish.y) * SPEED
	body.move_and_slide()
	var p := body.global_position
	p.y = FEET
	body.global_position = p
	if wish.length() > 0.1:
		yaw = lerp_angle(yaw, atan2(wish.x, wish.y), 1.0 - exp(-delta * 12.0))
	body.rotation.y = yaw


func _animate(delta: float, moving: bool) -> void:
	if moving:
		walk += delta * 9.0
		leg_l.rotation.x = sin(walk) * 0.7
		leg_r.rotation.x = sin(walk + PI) * 0.7
		bob = absf(sin(walk)) * 0.035
	else:
		walk = 0.0
		leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, 0.25)
		leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, 0.25)
		bob = sin(Time.get_ticks_msec() * 0.003) * 0.012
	torso.position.y = 0.46 + bob


func _follow_cam(delta: float) -> void:
	var goal := Transform3D.IDENTITY
	var fov := 42.0
	if session.inspecting:
		goal = inside_pose
		fov = inside_fov
	else:
		var feet := body.global_position
		var from := feet + Vector3(0.2, 2.45, -2.7)
		var at := feet + Vector3(0.0, 0.7, 0.4)
		goal = Transform3D(Basis.looking_at((at - from).normalized(), Vector3.UP), from)
	var weight := 1.0 if delta >= 1.0 else 1.0 - exp(-delta * 5.0)
	cam.global_transform = cam.global_transform.interpolate_with(goal, weight)
	cam.fov = lerpf(cam.fov, fov, weight)


func _door(delta: float) -> void:
	var target := 1.0 if session.door_open else 0.0
	door = move_toward(door, target, delta / 0.55)
	if hinge:
		hinge.global_transform = Transform3D(Basis(Vector3.UP, -door * OPEN) * rest_basis, rest_origin)
	if bulb:
		bulb.light_energy = lerpf(0.0, 3.2, door)
	if glow:
		glow.emission_energy_multiplier = lerpf(0.0, 1.6, door)


func _sync_items() -> void:
	for id in items.keys():
		var node: Node3D = items[id]
		if session.held == id:
			if node.get_parent() != hand:
				_attach(node)
		elif node.get_parent() == hand:
			var rest: Vector3 = prep_point + Vector3(0.0, 0.05, 0.0) if str(session.where[id]) == "prep" else homes[id]
			_place(node, rest)


func _attach(node: Node3D) -> void:
	var center := _center(node)
	node.reparent(hand)
	node.global_position += hand.global_position + Vector3(0.0, -0.02, 0.08) - center


func _place(node: Node3D, point: Vector3) -> void:
	if node.get_parent() != world:
		node.reparent(world)
	node.global_position += point - _center(node)


func _bear() -> void:
	body = CharacterBody3D.new()
	body.name = "Cook"
	body.collision_layer = 2
	body.collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.16
	capsule.height = 0.78
	shape.shape = capsule
	shape.position = Vector3(0, 0.42, 0)
	body.add_child(shape)
	body.position = Vector3(0.35, FEET, -2.25)
	viewport.add_child(body)
	torso = Node3D.new()
	torso.position = Vector3(0, 0.46, 0)
	body.add_child(torso)
	_ball(torso, Vector3(0, 0.05, 0), Vector3(0.24, 0.22, 0.18), Color("f7f4ef"))
	_ball(torso, Vector3(0, -0.02, 0.02), Vector3(0.2, 0.16, 0.14), Color("8ec8e4"))
	_ball(torso, Vector3(0, 0.3, 0.02), Vector3(0.16, 0.15, 0.15), Color("f7f4ef"))
	_ball(torso, Vector3(-0.09, 0.42, 0.0), Vector3(0.06, 0.05, 0.04), Color("3a3330"))
	_ball(torso, Vector3(0.09, 0.42, 0.0), Vector3(0.06, 0.05, 0.04), Color("3a3330"))
	_ball(torso, Vector3(-0.06, 0.27, 0.1), Vector3(0.035, 0.025, 0.02), Color("f0b0a8"))
	_ball(torso, Vector3(0.06, 0.27, 0.1), Vector3(0.035, 0.025, 0.02), Color("f0b0a8"))
	leg_l = _leg(-0.08)
	leg_r = _leg(0.08)
	hand = Node3D.new()
	hand.position = Vector3(0.2, 0.08, 0.16)
	torso.add_child(hand)
	_ball(hand, Vector3.ZERO, Vector3(0.07, 0.06, 0.06), Color("f7f4ef"))


func _leg(x: float) -> Node3D:
	var hip := Node3D.new()
	hip.position = Vector3(x, 0.28, 0)
	body.add_child(hip)
	_ball(hip, Vector3(0, -0.12, 0), Vector3(0.06, 0.12, 0.06), Color("f4f1ea"))
	return hip


func _ball(parent: Node3D, pos: Vector3, scale: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 18
	sphere.rings = 10
	mesh.mesh = sphere
	mesh.position = pos
	mesh.scale = scale
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mesh.material_override = mat
	parent.add_child(mesh)


func _block(node_name: String) -> void:
	var node := _need(node_name)
	if node == null:
		return
	var box := node.global_transform * _local_aabb(node)
	if box.size.length() < 0.01:
		return
	var solid := StaticBody3D.new()
	solid.collision_layer = 1
	solid.collision_mask = 0
	solid.position = box.get_center()
	var shape := CollisionShape3D.new()
	var block := BoxShape3D.new()
	block.size = box.size
	shape.shape = block
	solid.add_child(shape)
	viewport.add_child(solid)


func _lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f4eadc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff3e4")
	env.ambient_light_energy = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	var holder := WorldEnvironment.new()
	holder.environment = env
	viewport.add_child(holder)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_color = Color(1, 0.94, 0.84)
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 0.6
	sun.directional_shadow_max_distance = 12.0
	viewport.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 150, 0)
	fill.light_color = Color(0.86, 0.91, 1.0)
	fill.light_energy = 0.28
	viewport.add_child(fill)
	bulb = OmniLight3D.new()
	bulb.light_color = Color(1, 0.95, 0.86)
	bulb.omni_range = 1.5
	bulb.light_energy = 0.0
	bulb.shadow_enabled = false
	viewport.add_child(bulb)


func _glow() -> void:
	var bar := _need("FridgeGlowBar")
	if bar == null or not (bar is MeshInstance3D):
		return
	var mesh := bar as MeshInstance3D
	var base: Material = mesh.get_active_material(0)
	if base == null:
		return
	glow = base.duplicate() as StandardMaterial3D
	if glow == null:
		return
	glow.emission_enabled = true
	glow.emission = Color(1, 0.94, 0.82)
	glow.emission_energy_multiplier = 0.0
	mesh.set_surface_override_material(0, glow)
	if hinge:
		bulb.global_position = hinge.global_position + Vector3(0.32, 0.35, 0.28)


func _bodies() -> void:
	for node_name in HITS.keys():
		var node := _need(node_name)
		if node == null:
			continue
		var box := _local_aabb(node)
		if box.size.length() < 0.001:
			continue
		var blocker := StaticBody3D.new()
		blocker.position = box.get_center()
		blocker.set_meta("hit", HITS[node_name])
		var shape := CollisionShape3D.new()
		var solid := BoxShape3D.new()
		solid.size = box.size
		shape.shape = solid
		blocker.add_child(shape)
		node.add_child(blocker)


func _local_aabb(node: Node3D) -> AABB:
	var list: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		list.append(node)
	for child in node.find_children("*", "MeshInstance3D", true, false):
		list.append(child)
	var box := AABB()
	var first := true
	for mesh in list:
		var xf: Transform3D = node.global_transform.affine_inverse() * mesh.global_transform
		var piece: AABB = xf * mesh.mesh.get_aabb()
		box = piece if first else box.merge(piece)
		first = false
	return box


func _center(node: Node3D) -> Vector3:
	return node.global_transform * _local_aabb(node).get_center()


func _food_on_screen(screen: Vector2) -> String:
	var best := ""
	var best_d := 96.0
	for id in items.keys():
		if session.held == id or str(session.where[id]) != "fridge":
			continue
		var node: Node3D = items[id]
		var point := cam.unproject_position(_center(node))
		var gap := screen.distance_to(point)
		if gap < best_d:
			best = id
			best_d = gap
	return best


func _ray_id(screen: Vector2) -> String:
	if cam == null:
		return ""
	var origin := cam.project_ray_origin(screen)
	var end := origin + cam.project_ray_normal(screen) * 12.0
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.collision_mask = 1
	var space := cam.get_world_3d().direct_space_state
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return ""
	var node: Object = hit.collider
	while node is Node:
		if (node as Node).has_meta("hit"):
			return str((node as Node).get_meta("hit"))
		node = (node as Node).get_parent()
	return ""


func _upright(marker: Node3D) -> Transform3D:
	var forward := -marker.global_transform.basis.z
	if absf(forward.dot(Vector3.UP)) > 0.95:
		forward = Vector3(0, -0.2, 1)
	return Transform3D(Basis.looking_at(forward.normalized(), Vector3.UP), marker.global_position)


func _need(node_name: String) -> Node3D:
	if world == null:
		return null
	if world.name == node_name and world is Node3D:
		return world
	var found := world.find_child(node_name, true, false)
	if found == null:
		push_error("Kitchen is missing " + node_name)
		return null
	return found as Node3D


func _cue() -> void:
	var host := get_parent()
	if host and host.has_method("play_cue"):
		host.play_cue("tap")
