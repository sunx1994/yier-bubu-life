extends "res://scripts/morning/ride/riverside.gd"
## Bright indoor 25 m heated swimming hall ("松果恒温游泳馆") with tall sunlit windows,
## procedural light-blue mosaic pool floor, crisp navy T-lines, floating lane-rope buoys,
## stainless ladders, poolside benches, rolled towels, reusable ripple/bubble pools,
## and per-instance temporary swimwear (ear-safe swim cap, goggles, striped swimsuit).

const Pool = preload("res://scripts/morning/swim/pool.gd")
const Toy = preload("res://scripts/morning/hobbies/toy.gd")
const WATER_SHADER = preload("res://scripts/morning/swim/water.gdshader")

var weather := 0
var water_mat: ShaderMaterial
var water_mesh: MeshInstance3D
var prop_root := Node3D.new()
var deck_towels: Array[MeshInstance3D] = []
var held_towel: MeshInstance3D
var heart_badge: Label3D
var score_label: Label3D

# Pre-allocated reusable visual effect pools (zero per-frame allocations)
var bubble_nodes: Array[MeshInstance3D] = []
var bubble_state: Array = [] # [pos: Vector3, vel: Vector3, life: float, max_life: float]
var ring_nodes: Array[MeshInstance3D] = []
var ring_state: Array = []   # [pos: Vector3, radius: float, life: float, max_life: float]
var ring_mats: Array[StandardMaterial3D] = []

# Temporary swimwear attachments per bear (local to this SubViewport only)
var swim_gear: Array = []    # [{cap_mat, goggle_root, goggle_mat, suit_mat}]

func _landscape(river: MeshInstance3D) -> void:
	# Replace outdoor river with indoor sunlit heated pool hall; keep inherited sky/lighting clean.
	river.visible = false
	add_child(prop_root)
	_build_pool_basin()
	_build_hall_architecture()
	_build_lane_ropes_and_blocks()
	_build_poolside_furniture()
	_build_water_surface()
	_build_fx_pools()

func _mosaic_texture() -> ImageTexture:
	# Procedural crisp light-blue/white mosaic tile pattern for underwater visibility
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var grout := Color("b8e5f0")
	var tiles := [Color("d9f5fb"), Color("c6eef7"), Color("e6f9fd"), Color("bce8f4")]
	for y in 128:
		for x in 128:
			var gx := x % 16
			var gy := y % 16
			if gx == 0 or gy == 0:
				img.set_pixel(x, y, grout)
			else:
				var idx := ((x / 16) * 5 + (y / 16) * 3) % tiles.size()
				img.set_pixel(x, y, tiles[idx])
	var tex := ImageTexture.create_from_image(img)
	return tex

func _std_mat(col: String, rough := 0.55, met := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col)
	m.roughness = rough
	m.metallic = met
	return m

func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.rotation = rot
	parent.add_child(n)
	return n

func _box_node(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = sz
	return _add_mesh(parent, m, pos, mat, rot)

func _cyl_node(parent: Node3D, pos: Vector3, r: float, h: float, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 16
	return _add_mesh(parent, m, pos, mat, rot)

func _build_pool_basin() -> void:
	var pool_w := 9.0
	var pool_l := 25.0
	var depth := 1.48
	# Mosaic pool floor
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_texture = _mosaic_texture()
	floor_mat.uv1_scale = Vector3(14.0, 5.2, 1.0)
	floor_mat.roughness = 0.35
	_box_node(prop_root, Vector3(12.5, -depth, 0.0), Vector3(pool_l, 0.14, pool_w), floor_mat)
	# Embedded corner entry steps at 0 m side wall (never covers lane T-lines!)
	var shallow_mat := _std_mat("d6f2fa", 0.36)
	for st in 3:
		var sx := 0.28 + st * 0.22
		var sy := -depth + 0.14 + (2 - st) * 0.24
		_box_node(prop_root, Vector3(sx, sy, -3.55), Vector3(0.46, 0.24, 1.55), shallow_mat)

	# Crisp navy T-shaped lane centerlines & end T-bars on bottom + touch-wall target crosses
	var line_mat := _std_mat("165c87", 0.35)
	for lane_z in [-3.35, -1.15, 1.15, 3.35]:
		_box_node(prop_root, Vector3(12.5, -depth + 0.08, lane_z), Vector3(21.4, 0.02, 0.24), line_mat)
		for end_x in [1.85, 23.15]:
			_box_node(prop_root, Vector3(end_x, -depth + 0.085, lane_z), Vector3(0.24, 0.02, 1.26), line_mat)
		# End-wall touch targets
		for wall_x in [0.06, 24.94]:
			_box_node(prop_root, Vector3(wall_x, -0.58, lane_z), Vector3(0.05, 0.56, 0.18), line_mat)
			_box_node(prop_root, Vector3(wall_x, -0.58, lane_z), Vector3(0.05, 0.18, 0.72), line_mat)

	# Inner tiled basin walls
	var wall_tile := _std_mat("bde9f4", 0.32)
	_box_node(prop_root, Vector3(12.5, -depth * 0.5 + 0.1, -pool_w * 0.5 - 0.12), Vector3(pool_l + 0.5, depth + 0.2, 0.24), wall_tile)
	_box_node(prop_root, Vector3(12.5, -depth * 0.5 + 0.1,  pool_w * 0.5 + 0.12), Vector3(pool_l + 0.5, depth + 0.2, 0.24), wall_tile)
	_box_node(prop_root, Vector3(-0.14, -depth * 0.5 + 0.1, 0.0), Vector3(0.28, depth + 0.2, pool_w + 0.5), wall_tile)
	_box_node(prop_root, Vector3(pool_l + 0.14, -depth * 0.5 + 0.1, 0.0), Vector3(0.28, depth + 0.2, pool_w + 0.5), wall_tile)

	# Cream anti-slip stone pool deck surrounding all 4 sides (y = 0.22)
	var deck_mat := _std_mat("f4ead6", 0.62)
	var coping_mat := _std_mat("fff7e6", 0.45)
	var gutter_mat := _std_mat("90c9d8", 0.4)
	_box_node(prop_root, Vector3(12.5, 0.08, -pool_w * 0.5 - 3.6), Vector3(36.0, 0.28, 7.2), deck_mat)
	_box_node(prop_root, Vector3(12.5, 0.08,  pool_w * 0.5 + 3.6), Vector3(36.0, 0.28, 7.2), deck_mat)
	_box_node(prop_root, Vector3(-3.2, 0.08, 0.0), Vector3(6.4, 0.28, pool_w + 14.4), deck_mat)
	_box_node(prop_root, Vector3(28.2, 0.08, 0.0), Vector3(6.4, 0.28, pool_w + 14.4), deck_mat)
	# Raised rounded pool coping rim & blue overflow grate strips
	_box_node(prop_root, Vector3(12.5, 0.23, -pool_w * 0.5 - 0.18), Vector3(pool_l + 0.7, 0.08, 0.36), coping_mat)
	_box_node(prop_root, Vector3(12.5, 0.23,  pool_w * 0.5 + 0.18), Vector3(pool_l + 0.7, 0.08, 0.36), coping_mat)
	_box_node(prop_root, Vector3(-0.18, 0.23, 0.0), Vector3(0.36, 0.08, pool_w + 0.7), coping_mat)
	_box_node(prop_root, Vector3(pool_l + 0.18, 0.23, 0.0), Vector3(0.36, 0.08, pool_w + 0.7), coping_mat)
	_box_node(prop_root, Vector3(12.5, 0.235, -pool_w * 0.5 - 0.48), Vector3(pool_l + 1.0, 0.04, 0.16), gutter_mat)
	_box_node(prop_root, Vector3(12.5, 0.235,  pool_w * 0.5 + 0.48), Vector3(pool_l + 1.0, 0.04, 0.16), gutter_mat)

func _build_hall_architecture() -> void:
	# Bright warm-white & soft-mint natatorium walls with tall sunlit windows on the back (-Z) wall
	var wall_mint := _std_mat("dff3f0", 0.78)
	var wainscot := _std_mat("bfe3e5", 0.55)
	var wood_beam := _std_mat("d9a36a", 0.52)
	var window_glow := StandardMaterial3D.new()
	window_glow.albedo_color = Color("f4fcff")
	window_glow.emission_enabled = true
	window_glow.emission = Color("dcf6ff")
	window_glow.emission_energy_multiplier = 0.85
	var frame_mat := _std_mat("ffffff", 0.38)
	var sun_shaft := StandardMaterial3D.new()
	sun_shaft.albedo_color = Color(1.0, 0.99, 0.90, 0.09)
	sun_shaft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sun_shaft.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sun_shaft.cull_mode = BaseMaterial3D.CULL_DISABLED
	sun_shaft.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

	# Back (-Z) tall-window wall + wainscot + 6 tall windows + soft diagonal daylight shafts
	_box_node(prop_root, Vector3(12.5, 4.4, -10.8), Vector3(38.0, 9.2, 0.4), wall_mint)
	_box_node(prop_root, Vector3(12.5, 1.0, -10.55), Vector3(37.6, 1.8, 0.18), wainscot)
	for i in 6:
		var wx := 1.2 + i * 4.5
		_box_node(prop_root, Vector3(wx, 5.2, -10.52), Vector3(3.1, 5.2, 0.12), window_glow)
		_box_node(prop_root, Vector3(wx, 5.2, -10.44), Vector3(3.26, 0.14, 0.14), frame_mat)
		_box_node(prop_root, Vector3(wx, 2.6, -10.44), Vector3(3.26, 0.16, 0.14), frame_mat)
		_box_node(prop_root, Vector3(wx, 7.8, -10.44), Vector3(3.26, 0.16, 0.14), frame_mat)
		_box_node(prop_root, Vector3(wx - 1.55, 5.2, -10.44), Vector3(0.16, 5.2, 0.14), frame_mat)
		_box_node(prop_root, Vector3(wx + 1.55, 5.2, -10.44), Vector3(0.16, 5.2, 0.14), frame_mat)
		_box_node(prop_root, Vector3(wx, 5.2, -10.44), Vector3(0.1, 5.2, 0.12), frame_mat)
		# Soft diagonal sunlight shaft falling toward the pool
		var shaft := _box_node(prop_root, Vector3(wx + 0.5, 3.0, -6.4), Vector3(2.5, 7.4, 0.08), sun_shaft, Vector3(0.62, 0.0, 0.0))
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Left (0 m) & Right (25 m) end walls + electronic scoreboard & banner
	_box_node(prop_root, Vector3(-6.2, 4.4, 0.0), Vector3(0.4, 9.2, 22.0), wall_mint)
	_box_node(prop_root, Vector3(31.2, 4.4, 0.0), Vector3(0.4, 9.2, 22.0), wall_mint)
	_box_node(prop_root, Vector3(-5.95, 1.0, 0.0), Vector3(0.18, 1.8, 21.6), wainscot)
	_box_node(prop_root, Vector3(30.95, 1.0, 0.0), Vector3(0.18, 1.8, 21.6), wainscot)

	# Warm timber arched ceiling beams & skylight strips (high up so never blocks elevated camera)
	_box_node(prop_root, Vector3(12.5, 9.2, 0.0), Vector3(38.0, 0.3, 22.4), _std_mat("f4f9f7", 0.85))
	for i in 7:
		var bx := -3.5 + i * 5.3
		_box_node(prop_root, Vector3(bx, 8.75, 0.0), Vector3(0.36, 0.62, 21.8), wood_beam)
		_box_node(prop_root, Vector3(bx, 4.4, -10.35), Vector3(0.34, 8.8, 0.34), wood_beam)

	# Wall signage & digital pool timer board on the 25 m far wall + shallow wall banner
	var board_bg := _std_mat("1a434e", 0.35)
	_box_node(prop_root, Vector3(30.85, 4.8, 0.0), Vector3(0.18, 2.2, 6.2), board_bg)
	_box_node(prop_root, Vector3(30.88, 4.8, 0.0), Vector3(0.14, 2.4, 6.4), _std_mat("ffd485", 0.4))
	score_label = Label3D.new()
	score_label.text = "松果恒温游泳馆 · 25M"
	score_label.font_size = 76
	score_label.pixel_size = 0.008
	score_label.modulate = Color("fff5d6")
	score_label.position = Vector3(30.72, 4.8, 0.0)
	score_label.rotation = Vector3(0.0, -PI * 0.5, 0.0)
	prop_root.add_child(score_label)

	# Shallow-end cheerful welcome plaque & life ring
	_box_node(prop_root, Vector3(-5.85, 4.6, 0.0), Vector3(0.18, 1.5, 5.4), board_bg)
	var sign_l := Label3D.new()
	sign_l.text = "松果恒温游泳馆  28°C"
	sign_l.font_size = 64
	sign_l.pixel_size = 0.0075
	sign_l.modulate = Color("fff6db")
	sign_l.position = Vector3(-5.72, 4.6, 0.0)
	sign_l.rotation = Vector3(0.0, PI * 0.5, 0.0)
	prop_root.add_child(sign_l)

	# Colorful bunting flags stretched high across the back side + 5 m / 20 m backstroke pennants
	var flag_cols := ["f4787c", "ffd36b", "6fd3b8", "7cb9f2"]
	for i in 18:
		var fx := 0.8 + i * 1.4
		var sag := sin(float(i) / 17.0 * PI) * 0.55
		_box_node(prop_root, Vector3(fx, 6.9 - sag, -8.2), Vector3(0.45, 0.48, 0.04), _std_mat(flag_cols[i % 4], 0.5), Vector3(0.0, 0.0, 0.06 * sin(i)))
	for bx in [5.0, 20.0]:
		_cyl_node(prop_root, Vector3(bx, 3.65, 0.0), 0.015, 11.2, _std_mat("e8f2f5", 0.4), Vector3(PI * 0.5, 0.0, 0.0))
		for k in 13:
			var fz := -4.8 + k * 0.8
			var drop := sin(float(k) / 12.0 * PI) * 0.22
			_box_node(prop_root, Vector3(bx, 3.45 - drop, fz), Vector3(0.03, 0.34, 0.28), _std_mat(flag_cols[(k + int(bx)) % 4], 0.48), Vector3(0.18, 0.0, 0.0))

func _build_lane_ropes_and_blocks() -> void:
	# Three floating lane-divider ropes separating the two central pair lanes & outer edges
	var rope_z := [-2.28, 0.0, 2.28]
	var red_m := _std_mat("ee646a", 0.35)
	var white_m := _std_mat("fffaf0", 0.35)
	var blue_m := _std_mat("4ea8de", 0.35)
	var cord_m := _std_mat("dfe8ef", 0.45)
	var buoy_mesh := CylinderMesh.new()
	buoy_mesh.top_radius = 0.072
	buoy_mesh.bottom_radius = 0.072
	buoy_mesh.height = 0.16
	buoy_mesh.radial_segments = 10

	for rz in rope_z:
		_cyl_node(prop_root, Vector3(12.5, 0.015, rz), 0.014, 24.9, cord_m, Vector3(0.0, 0.0, PI * 0.5))
		for k in 62:
			var bx := 0.32 + k * 0.398
			# First & last 5 m are coral-red warning floats; middle alternates white & sky-blue!
			var mat := red_m if (bx < 5.0 or bx > 20.0) else (white_m if (k / 2) % 2 == 0 else blue_m)
			_add_mesh(prop_root, buoy_mesh, Vector3(bx, 0.018, rz), mat, Vector3(0.0, 0.0, PI * 0.5))

	# Starting blocks at 0 m and 25 m ends for the two central lanes + numbered tiles
	var block_body := _std_mat("e8f1f5", 0.35)
	var block_top := _std_mat("246b8c", 0.55)
	for lane_idx in 2:
		var lz: float = Pool.LANE_Z[lane_idx]
		for sx in [-1, 1]:
			var bx := -0.68 if sx < 0 else 25.68
			_box_node(prop_root, Vector3(bx, 0.44, lz), Vector3(0.68, 0.42, 0.62), block_body)
			_box_node(prop_root, Vector3(bx - sx * 0.04, 0.68, lz), Vector3(0.76, 0.09, 0.68), block_top, Vector3(0.0, 0.0, sx * 0.12))

	# Stainless steel pool ladders (two on shallow end, two on deep end)
	var chrome := _std_mat("d6e2ec", 0.18, 0.78)
	for lx in [1.35, 23.65]:
		for sz in [-1, 1]:
			var edge_z: float = float(sz) * 4.52
			for dx in [-0.28, 0.28]:
				_cyl_node(prop_root, Vector3(lx + dx, -0.35, edge_z - sz * 0.16), 0.032, 1.55, chrome)
				_cyl_node(prop_root, Vector3(lx + dx, 0.56, edge_z + sz * 0.18), 0.032, 0.72, chrome)
				_cyl_node(prop_root, Vector3(lx + dx, 0.90, edge_z), 0.032, 0.42, chrome, Vector3(PI * 0.5, 0.0, 0.0))
			for rung_y in [-0.92, -0.52, -0.12]:
				_box_node(prop_root, Vector3(lx, rung_y, edge_z - sz * 0.16), Vector3(0.54, 0.05, 0.11), chrome)

func _build_poolside_furniture() -> void:
	# Warm wooden benches along the back deck (-Z) + folded coral & mint rolled towels!
	var wood := _std_mat("d69b61", 0.58)
	var leg_m := _std_mat("8a5a3a", 0.6)
	var coral_towel := _std_mat("f2767b", 0.88)
	var mint_towel := _std_mat("68cfb4", 0.88)
	var pot_m := _std_mat("e89e6b", 0.65)
	var leaf_m := _std_mat("59b378", 0.72)

	for bx in [1.8, 12.5, 23.2]:
		_box_node(prop_root, Vector3(bx, 0.64, -6.45), Vector3(2.8, 0.14, 0.72), wood)
		for dx in [-1.05, 1.05]:
			_box_node(prop_root, Vector3(bx + dx, 0.42, -6.45), Vector3(0.16, 0.42, 0.58), leg_m)

	# Two neat rolled towels resting on the shallow-end bench (and mirrored on far bench)
	deck_towels.clear()
	for i in 2:
		var tmat := coral_towel if i == 0 else mint_towel
		var roll := _cyl_node(prop_root, Vector3(1.15 + i * 0.62, 0.82, -6.45), 0.13, 0.48, tmat, Vector3(0.0, 0.25 * (i * 2 - 1), PI * 0.5))
		deck_towels.append(roll)
		_cyl_node(prop_root, Vector3(22.55 + i * 0.62, 0.82, -6.45), 0.13, 0.48, tmat, Vector3(0.0, -0.2 * (i * 2 - 1), PI * 0.5))

	# Held towel prop shown when a bear hands a towel to their partner at poolside!
	held_towel = _cyl_node(prop_root, Vector3(0.0, -10.0, 0.0), 0.11, 0.44, coral_towel, Vector3(0.0, 0.0, PI * 0.5))
	held_towel.visible = false

	# Potted indoor palms/monstera & wall life rings for cozy松果镇 vibe
	for px in [-2.8, 7.2, 17.8, 27.8]:
		_cyl_node(prop_root, Vector3(px, 0.52, -7.8), 0.34, 0.58, pot_m)
		var crown := SphereMesh.new()
		crown.radius = 0.58
		crown.height = 0.96
		_add_mesh(prop_root, crown, Vector3(px, 1.18, -7.8), leaf_m)

	# Wall-mounted life rings
	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.28
	ring_m.outer_radius = 0.48
	for rx in [4.2, 20.8]:
		_add_mesh(prop_root, ring_m, Vector3(rx, 2.2, -10.3), _std_mat("f46b6a", 0.45), Vector3(PI * 0.5, 0.0, 0.0))

	# Floating heart badge for warm moments (towel pass / catch-up)
	heart_badge = Label3D.new()
	heart_badge.text = "♥"
	heart_badge.font_size = 84
	heart_badge.pixel_size = 0.0052
	heart_badge.modulate = Color("ff657a")
	heart_badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	heart_badge.visible = false
	prop_root.add_child(heart_badge)

func _build_water_surface() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(25.0, 9.0)
	plane.subdivide_width = 72
	plane.subdivide_depth = 28
	water_mat = ShaderMaterial.new()
	water_mat.shader = WATER_SHADER
	water_mesh = MeshInstance3D.new()
	water_mesh.mesh = plane
	water_mesh.material_override = water_mat
	water_mesh.position = Vector3(12.5, 0.0, 0.0)
	water_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop_root.add_child(water_mesh)

func _build_fx_pools() -> void:
	# 28 underwater bubbles + 12 surface ripple rings (100% pre-allocated & reused)
	var bmesh := SphereMesh.new()
	bmesh.radius = 0.065
	bmesh.height = 0.13
	bmesh.radial_segments = 8
	bmesh.rings = 4
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.92, 0.99, 1.0, 0.72)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bubble_nodes.clear()
	bubble_state.clear()
	for _i in 28:
		var bn := MeshInstance3D.new()
		bn.mesh = bmesh
		bn.material_override = bmat
		bn.visible = false
		bn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop_root.add_child(bn)
		bubble_nodes.append(bn)
		bubble_state.append([Vector3.ZERO, Vector3.ZERO, 0.0, 1.0])

	var rmesh := TorusMesh.new()
	rmesh.inner_radius = 0.86
	rmesh.outer_radius = 1.0
	rmesh.rings = 24
	rmesh.ring_segments = 8
	ring_nodes.clear()
	ring_state.clear()
	ring_mats.clear()
	for _i in 12:
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(0.96, 1.0, 1.0, 0.0)
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		var rn := MeshInstance3D.new()
		rn.mesh = rmesh
		rn.material_override = rmat
		rn.visible = false
		rn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop_root.add_child(rn)
		ring_nodes.append(rn)
		ring_mats.append(rmat)
		ring_state.append([Vector3.ZERO, 0.2, 0.0, 1.0])

func spawn_bubble(pos: Vector3, vel: Vector3, life := 0.72) -> void:
	for i in bubble_state.size():
		if bubble_state[i][2] <= 0.0:
			bubble_state[i] = [pos, vel, life, life]
			bubble_nodes[i].visible = true
			bubble_nodes[i].position = pos
			return

func spawn_ripple(x: float, z: float, strength := 1.0) -> void:
	for i in ring_state.size():
		if ring_state[i][2] <= 0.0:
			var life := 0.85 * clampf(strength, 0.6, 1.35)
			ring_state[i] = [Vector3(x, 0.028, z), 0.16, life, life]
			ring_nodes[i].visible = true
			ring_nodes[i].position = Vector3(x, 0.028, z)
			return

func tick_fx(dt: float) -> void:
	for i in bubble_state.size():
		var st: Array = bubble_state[i]
		if st[2] <= 0.0:
			continue
		st[2] -= dt
		if st[2] <= 0.0 or st[0].y > 0.06:
			st[2] = 0.0
			bubble_nodes[i].visible = false
			continue
		st[0] += st[1] * dt
		st[1].y += 1.45 * dt
		st[1].x *= exp(-dt * 2.5)
		var u := clampf(st[2] / st[3], 0.0, 1.0)
		bubble_nodes[i].position = st[0]
		bubble_nodes[i].scale = Vector3.ONE * (0.45 + 0.75 * sin(u * PI))

	for i in ring_state.size():
		var st: Array = ring_state[i]
		if st[2] <= 0.0:
			continue
		st[2] -= dt
		if st[2] <= 0.0:
			st[2] = 0.0
			ring_nodes[i].visible = false
			continue
		var prog: float = 1.0 - (float(st[2]) / float(st[3]))
		var rad := 0.22 + prog * 1.12
		ring_nodes[i].position = st[0]
		ring_nodes[i].scale = Vector3(rad, 0.12, rad)
		ring_mats[i].albedo_color.a = (1.0 - prog) * 0.62

func _build_ear_safe_cap_mesh() -> ArrayMesh:
	# Snug silicone swim cap hugging the real head ellipsoid (Rx=1.125, Ry=0.935, Rz=0.955)
	# with two cleanly carved circular ear openings at (+/-0.77, +0.68, -0.09) so both round bear ears pop out!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 24
	var segs := 56
	var rx := 1.128
	var ry := 0.938
	var rz := 0.958
	var ear_l := Vector3(-0.77, 0.68, -0.09)
	var ear_r := Vector3( 0.77, 0.68, -0.09)
	var ear_rad := 0.275
	var max_theta := PI * 0.46 # Covers crown & forehead cleanly down to brow, leaving eyes & cheeks bare
	var pt := func(ri: int, si: int) -> Vector3:
		var th := max_theta * (float(ri) / float(rings))
		var ph := TAU * (float(si) / float(segs))
		var s := sin(th)
		var c := cos(th)
		# Gentle dip down the back of the head while staying slightly higher above the brow
		var back_dip := maxf(0.0, -cos(ph)) * 0.16 * (float(ri) / float(rings))
		var th2 := minf(th + back_dip, PI * 0.56)
		var s2 := sin(th2)
		var c2 := cos(th2)
		return Vector3(rx * s2 * sin(ph), 0.01 + ry * c2, 0.01 + rz * s2 * cos(ph))
	for ri in rings:
		for si in segs:
			var p00: Vector3 = pt.call(ri, si)
			var p10: Vector3 = pt.call(ri + 1, si)
			var p11: Vector3 = pt.call(ri + 1, si + 1)
			var p01: Vector3 = pt.call(ri, si + 1)
			var mid := (p00 + p10 + p11 + p01) * 0.25
			if mid.distance_to(ear_l) < ear_rad or mid.distance_to(ear_r) < ear_rad:
				continue
			var n00 := Vector3(p00.x / (rx * rx), (p00.y - 0.01) / (ry * ry), (p00.z - 0.01) / (rz * rz)).normalized()
			var n10 := Vector3(p10.x / (rx * rx), (p10.y - 0.01) / (ry * ry), (p10.z - 0.01) / (rz * rz)).normalized()
			var n11 := Vector3(p11.x / (rx * rx), (p11.y - 0.01) / (ry * ry), (p11.z - 0.01) / (rz * rz)).normalized()
			var n01 := Vector3(p01.x / (rx * rx), (p01.y - 0.01) / (ry * ry), (p01.z - 0.01) / (rz * rz)).normalized()
			st.set_normal(n00); st.add_vertex(p00)
			st.set_normal(n10); st.add_vertex(p10)
			st.set_normal(n11); st.add_vertex(p11)
			st.set_normal(n00); st.add_vertex(p00)
			st.set_normal(n11); st.add_vertex(p11)
			st.set_normal(n01); st.add_vertex(p01)
	return st.commit()

func _stripe_texture(hex: String) -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var base := Color(hex)
	var cream := Color("fff8eb")
	for y in 64:
		var band := (y / 10) % 2
		var col := base if band == 0 else cream.lerp(base, 0.14)
		for x in 64:
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _build_strap_mesh() -> ArrayMesh:
	# Elastic goggle strap hugging the actual head ellipsoid at eye level (Y = -0.17)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 44
	var rx := 1.135
	var rz := 0.962
	var y_lo := -0.225
	var y_hi := -0.115
	for si in segs:
		var a0 := TAU * float(si) / float(segs)
		var a1 := TAU * float(si + 1) / float(segs)
		# Skip front face between the two goggle rims (-38 deg .. +38 deg around +Z)
		var mid_a := (a0 + a1) * 0.5
		if cos(mid_a) > 0.78:
			continue
		var p0 := Vector3(rx * sin(a0), y_lo, 0.01 + rz * cos(a0))
		var p1 := Vector3(rx * sin(a1), y_lo, 0.01 + rz * cos(a1))
		var p2 := Vector3(rx * sin(a1), y_hi, 0.01 + rz * cos(a1))
		var p3 := Vector3(rx * sin(a0), y_hi, 0.01 + rz * cos(a0))
		var n0 := Vector3(sin(a0), 0.0, cos(a0)).normalized()
		var n1 := Vector3(sin(a1), 0.0, cos(a1)).normalized()
		st.set_normal(n0); st.add_vertex(p0)
		st.set_normal(n1); st.add_vertex(p1)
		st.set_normal(n1); st.add_vertex(p2)
		st.set_normal(n0); st.add_vertex(p0)
		st.set_normal(n1); st.add_vertex(p2)
		st.set_normal(n0); st.add_vertex(p3)
	return st.commit()

func install_swimwear(actors: Array, caps: Array, goggles: Array) -> void:
	# Local temporary swimwear inside this SubViewport only; leaves Tailor/saved closet untouched!
	swim_gear.clear()
	var cap_mesh := _build_ear_safe_cap_mesh()
	var strap_mesh := _build_strap_mesh()
	var trim_mat := _std_mat("fff8eb", 0.30)
	var gold_mat := _std_mat("ffd86b", 0.32)

	for i in 2:
		var actor = actors[i]
		var bear = actor.bear
		var rig: Skeleton3D = bear.rig
		var hs := Vector3(1.044, 1.03, 1.022) if i == 1 else Vector3.ONE
		var bs := Vector3(1.073, 1.03, 1.089) if i == 1 else Vector3.ONE
		# Hide street clothes & custom closet meshes attached by Tailor so bears wear cute swimwear
		for slot in ["Top", "Pants", "Shoes", "Pack"]:
			bear.set_slot(slot, false)
		for child in rig.get_children():
			if child is BoneAttachment3D:
				child.visible = false

		# Head attachment: align local frame cleanly to model upright space using bone rest basis inverse!
		var head_hook := BoneAttachment3D.new()
		head_hook.bone_name = "Head"
		rig.add_child(head_hook)
		var head_wrap := Node3D.new()
		var head_inv := rig.get_bone_global_rest(rig.find_bone("Head")).basis.inverse()
		head_wrap.transform = Transform3D(head_inv * Basis.from_scale(hs), Vector3.ZERO)
		head_hook.add_child(head_wrap)

		var cap_mat := _std_mat(Pool.CAP_HEX[caps[i]], 0.24)
		cap_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_add_mesh(head_wrap, cap_mesh, Vector3.ZERO, cap_mat)
		# Crisp white silicone ear-hole collars framing both bear ears cleanly
		var ear_ring := TorusMesh.new()
		ear_ring.inner_radius = 0.23
		ear_ring.outer_radius = 0.32
		ear_ring.rings = 24
		ear_ring.ring_segments = 12
		for sx in [-1.0, 1.0]:
			_add_mesh(head_wrap, ear_ring, Vector3(sx * 0.77, 0.67, -0.09), trim_mat, Vector3(0.08, 0.0, -sx * 0.74))
		# Sporty white racing stripe cleanly along the top center of cap (Y-Z plane crown arc)
		var stripe_m := TorusMesh.new()
		stripe_m.inner_radius = 0.90
		stripe_m.outer_radius = 0.955
		var stripe_n := _add_mesh(head_wrap, stripe_m, Vector3(0.0, 0.02, 0.01), trim_mat, Vector3(0.0, 0.0, PI * 0.5))
		stripe_n.scale = Vector3(1.0, 0.10, 1.0)
		# Cute little white silicone badge at cap front rim
		_box_node(head_wrap, Vector3(0.0, 0.18, 0.945), Vector3(0.28, 0.09, 0.07), trim_mat)

		# Clear round swimming goggles resting neatly on forehead brow (shows off cute bear eyes!)
		var gog_root := Node3D.new()
		head_wrap.add_child(gog_root)
		var gog_rim_mat := _std_mat(Pool.CAP_HEX[caps[i]], 0.20)
		var lens_mat := StandardMaterial3D.new()
		lens_mat.albedo_color = Color(Pool.GOGGLE_HEX[caps[i]])
		lens_mat.albedo_color.a = 0.34
		lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lens_mat.roughness = 0.06
		lens_mat.metallic = 0.18
		var rim_mesh := TorusMesh.new()
		rim_mesh.inner_radius = 0.15
		rim_mesh.outer_radius = 0.205
		rim_mesh.rings = 20
		rim_mesh.ring_segments = 10
		var inner_rim := TorusMesh.new()
		inner_rim.inner_radius = 0.14
		inner_rim.outer_radius = 0.165
		var lens_mesh := CylinderMesh.new()
		lens_mesh.top_radius = 0.152
		lens_mesh.bottom_radius = 0.152
		lens_mesh.height = 0.025
		for sx in [-1.0, 1.0]:
			# Seated snugly on brow/forehead right along the cap front rim (zero occlusion of eyes!)
			var gp := Vector3(sx * 0.36, 0.24, 0.885)
			var g_rot := Vector3(PI * 0.5 - 0.28, sx * 0.26, 0.0)
			_add_mesh(gog_root, rim_mesh, gp, gog_rim_mat, g_rot)
			_add_mesh(gog_root, inner_rim, gp + Vector3(0.0, 0.008, 0.014), trim_mat, g_rot)
			_add_mesh(gog_root, lens_mesh, gp + Vector3(0.0, 0.006, 0.010), lens_mat, g_rot)
		# Curved nose bridge + elastic silicone head strap at brow level
		_box_node(gog_root, Vector3(0.0, 0.26, 0.94), Vector3(0.38, 0.06, 0.06), trim_mat)
		var strap_mat := _std_mat(Pool.CAP_HEX[caps[i]], 0.28)
		strap_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var strap_n := _add_mesh(gog_root, strap_mesh, Vector3(0.0, 0.38, -0.02), strap_mat)
		strap_n.scale = Vector3(0.96, 0.92, 0.96)
		gog_root.visible = goggles[i]

		# Spine attachment: align local frame cleanly to model upright space!
		var body_hook := BoneAttachment3D.new()
		body_hook.bone_name = "Spine"
		rig.add_child(body_hook)
		var body_wrap := Node3D.new()
		var spine_inv := rig.get_bone_global_rest(rig.find_bone("Spine")).basis.inverse()
		body_wrap.transform = Transform3D(spine_inv * Basis.from_scale(bs), Vector3.ZERO)
		body_hook.add_child(body_wrap)

		var suit_mat := StandardMaterial3D.new()
		suit_mat.albedo_texture = _stripe_texture(Pool.CAP_HEX[caps[i]])
		suit_mat.roughness = 0.48
		suit_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var suit_solid := _std_mat(Pool.CAP_HEX[caps[i]], 0.46)

		if i == 0:
			# Yier: adorable striped one-piece swimsuit with flared swim skirt + shoulder straps + star badge
			var bodice := CylinderMesh.new()
			bodice.top_radius = 0.47
			bodice.bottom_radius = 0.56
			bodice.height = 0.56
			bodice.radial_segments = 24
			var b_n := _add_mesh(body_wrap, bodice, Vector3(0.0, 0.16, 0.0), suit_mat)
			b_n.scale = Vector3(1.04, 1.0, 0.87)
			var skirt := CylinderMesh.new()
			skirt.top_radius = 0.54
			skirt.bottom_radius = 0.64
			skirt.height = 0.22
			skirt.radial_segments = 24
			var sk_n := _add_mesh(body_wrap, skirt, Vector3(0.0, -0.14, 0.0), suit_solid)
			sk_n.scale = Vector3(1.04, 1.0, 0.88)
			# White waist ribbon & shoulder straps
			var waist := CylinderMesh.new()
			waist.top_radius = 0.565
			waist.bottom_radius = 0.565
			waist.height = 0.065
			_add_mesh(body_wrap, waist, Vector3(0.0, -0.02, 0.0), trim_mat).scale = Vector3(1.04, 1.0, 0.88)
			for sx in [-1.0, 1.0]:
				_box_node(body_wrap, Vector3(sx * 0.27, 0.46, 0.0), Vector3(0.085, 0.22, 0.64), suit_solid)
			_box_node(body_wrap, Vector3(0.0, 0.18, 0.46), Vector3(0.14, 0.14, 0.05), gold_mat, Vector3(0.0, 0.0, PI * 0.25))
		else:
			# Bubu: sporty striped swim trunks with crisp white waistband & cute drawstring bow
			var trunks := CylinderMesh.new()
			trunks.top_radius = 0.54
			trunks.bottom_radius = 0.57
			trunks.height = 0.42
			trunks.radial_segments = 24
			var t_n := _add_mesh(body_wrap, trunks, Vector3(0.0, -0.06, 0.0), suit_mat)
			t_n.scale = Vector3(1.04, 1.0, 0.88)
			var band := CylinderMesh.new()
			band.top_radius = 0.555
			band.bottom_radius = 0.555
			band.height = 0.085
			_add_mesh(body_wrap, band, Vector3(0.0, 0.13, 0.0), trim_mat).scale = Vector3(1.04, 1.0, 0.88)
			# Drawstring bow on front
			for sx in [-1.0, 1.0]:
				_box_node(body_wrap, Vector3(sx * 0.08, 0.11, 0.49), Vector3(0.11, 0.05, 0.05), gold_mat, Vector3(0.0, 0.0, sx * 0.35))

		swim_gear.append({
			"cap_mat": cap_mat,
			"gog_root": gog_root,
			"gog_mat": gog_rim_mat,
			"strap_mat": strap_mat,
			"lens_mat": lens_mat,
			"suit_mat": suit_mat,
			"suit_solid": suit_solid,
			"cap_idx": caps[i],
		})

func sync_swimwear(caps: Array, goggles: Array) -> void:
	for i in mini(2, swim_gear.size()):
		var g: Dictionary = swim_gear[i]
		if g.cap_idx != caps[i]:
			g.cap_idx = caps[i]
			var hex: String = Pool.CAP_HEX[caps[i]]
			var c := Color(hex)
			g.cap_mat.albedo_color = c
			g.gog_mat.albedo_color = c
			g.strap_mat.albedo_color = c
			g.suit_solid.albedo_color = c
			g.suit_mat.albedo_texture = _stripe_texture(hex)
			var lc := Color(Pool.GOGGLE_HEX[caps[i]])
			lc.a = 0.26
			g.lens_mat.albedo_color = lc
		g.gog_root.visible = goggles[i]
