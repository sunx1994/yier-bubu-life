extends RefCounted
## A visual time preview for this scene only. No save or gameplay clock.
const SKY = preload("res://scripts/bear3d_lab/phase5_sky.gdshader")
const WATER = preload("res://scripts/bear3d_lab/phase5_water.gdshader")
const HALO = preload("res://scripts/bear3d_lab/phase5_halo.gdshader")
const TOWERS = preload("res://scripts/bear3d_lab/phase5_towers.gdshader")
const LEG_SECONDS := 15.0
const NAMES := ["白天", "黄昏", "夜晚"]
const RIVER_Z := -3.4
var phase := 0.0
var automatic := true
var detailed := true
var dusk := 0.0
var night := 0.0
var lamp_amount := 0.0
var elapsed := 0.0
var _sample_time := 0.0
var _lights
var _bears: Array
var _city
var _shaders: Array[ShaderMaterial] = []
var _bulb := StandardMaterial3D.new()
var _halo := ShaderMaterial.new()
var _glows: Array[MeshInstance3D] = []
var _pools: Array[OmniLight3D] = []
var _windows: Array[StandardMaterial3D] = []
var _sun: ShaderMaterial
var _river: ShaderMaterial
var _headlights: Array[SpotLight3D] = []

func build(host, with_car := true) -> void:
	_city = host.world
	_lights = host.lighting
	_bears = [host.yier, host.bubu]
	_lights.lamp.visible = false
	_sun = _shader(SKY)
	var sky := Sky.new()
	sky.sky_material = _sun
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	_lights.env.sky = sky
	_lights.env.background_mode = Environment.BG_SKY
	_lights.env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_water()
	_skyline()
	_practicals()
	if with_car:
		_add_headlights(host.vehicle)
	set_detail(true)
	set_phase(0.0)

func _add_headlights(vehicle: Node3D) -> void:
	for side in [-1.0,1.0]:
		var light := SpotLight3D.new()
		vehicle.add_child(light)
		light.position = Vector3(side*1.02,1.02,2.62)
		light.rotation = Vector3(-0.21,PI,0)
		light.spot_range = 7.1
		light.spot_angle = 27.0
		light.spot_angle_attenuation = 0.7
		light.light_color = Color("ffe4ba")
		light.light_specular = 0.03
		_headlights.append(light)

func _shader(source: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = source
	_shaders.append(material)
	return material

func _box(parent: Node3D, title: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	node.position = at
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func _water() -> void:
	_river = _shader(WATER)
	for side in [-1.0,1.0]:
		var river: MeshInstance3D = _city.get_node("RiverL" if side < 0 else "RiverR")
		river.material_override = _river
		# Extend the river and banks visually past the playable boundary.
		# Keep each original inner edge under the deck.
		river.mesh.size.x = 39.8
		river.position.x = 23.1 * side
		for suffix in ["N","S"]:
			var bank: MeshInstance3D = _city.get_node("RiverBank" + suffix + ("L" if side < 0 else "R"))
			bank.mesh.size.x = 39.8
			bank.position.x = 23.1 * side
	for side in [-1.0,1.0]:
		var limit: float = RIVER_Z + 2.7 * side
		var strip := _box(_city, "FarBankS" if side < 0 else "FarBankN", Vector3(0,-0.09,limit+side*22.0), Vector3(90,0.14,44), _city.sidewalk_material)
		strip.material_override = _city.home_material.duplicate()
		strip.material_override.albedo_color = Color("718b71")

func _skyline() -> void:
	# Two staggered rings in one draw call. Per-instance custom data is the
	# number of windows, the building tint and atmospheric perspective.
	var rng := RandomNumberGenerator.new()
	rng.seed = 51204
	var blocks := MultiMesh.new()
	blocks.transform_format = MultiMesh.TRANSFORM_3D
	blocks.use_custom_data = true
	blocks.mesh = BoxMesh.new()
	blocks.instance_count = 92
	var index := 0
	for layer in 2:
		var count := 40 + layer * 12
		for i in count:
			var a := TAU * (i + 0.37 * layer) / count
			var radius := 30.0 + layer * 11 + rng.randf_range(-1.4,1.4)
			var width := rng.randf_range(3.25,4.85)
			var height := rng.randf_range(2.3,7.8) + layer * 3.2
			if i % 9 == 2:
				height *= 1.55
			var at := Vector3(sin(a)*radius, height*0.5-0.23, cos(a)*radius)
			var rot := Basis(Vector3.UP, a).scaled_local(Vector3(width,height,width))
			blocks.set_instance_transform(index, Transform3D(rot, at))
			blocks.set_instance_custom_data(index, Color(roundf(width*1.4),roundf(height*1.2),rng.randf(),0.24+0.27*layer))
			index += 1
	var skyline := MultiMeshInstance3D.new()
	skyline.name = "RiverDistrict"
	skyline.multimesh = blocks
	skyline.material_override = _shader(TOWERS)
	skyline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_city.add_child(skyline)

func _add_glow(parent: Node3D, at: Vector3) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(1.45,1.45)
	var node := MeshInstance3D.new()
	node.name = "Glow%d" % _glows.size()
	node.mesh = quad
	node.position = at
	node.material_override = _halo
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	_glows.append(node)

func _practicals() -> void:
	for i in 3:
		var pane: StandardMaterial3D = _city.glass_material.duplicate()
		pane.emission_enabled = true
		pane.emission = [Color("ffb668"),Color("ffe297"),Color("a5d7ff")][i]
		_windows.append(pane)
	_halo.shader = HALO
	_bulb.emission_enabled = true
	_bulb.emission = Color("ffcb72")
	_bulb.albedo_color = Color("ffdfb4")
	for node in _city.get_children():
		if node.name.begins_with("CityLamp"):
			for part in node.get_children():
				if part is MeshInstance3D and part.mesh is SphereMesh:
					part.material_override = _bulb
					_add_glow(node,part.position)
		elif "Window" in node.name and node is MeshInstance3D:
			node.material_override = _windows[_windows_index(node.name)]
	for side in ["L","R"]:
		var rail: Node3D = _city.get_node("BridgeRail" + side)
		for i in [0,3,6]:
			var vertex: Node3D = rail.get_node("Post_%d" % i)
			var at := Vector3(0,1.36,vertex.position.z)
			_box(rail,"Lantern%d" % i,at,Vector3(0.16,0.32,0.16),_bulb)
			_add_glow(rail,at)
			_box(rail,"Cap%d" % i,at+Vector3.UP*0.18,Vector3(0.23,0.05,0.23),_city.iron)
			if i != 3:
				var light := OmniLight3D.new()
				light.position = at + Vector3.UP * 0.35
				light.light_color = Color("ffb971")
				light.light_specular = 0.08
				light.omni_range = 4.8
				light.omni_attenuation = 1.4
				light.shadow_enabled = false
				rail.add_child(light)
				_pools.append(light)

func _windows_index(label: String) -> int:
	if label.begins_with("Office"):
		return 2 if label.ends_with("_0") or label.ends_with("1_2") else 1
	return 0 if label.begins_with("Home") else 1

func set_detail(enabled: bool) -> void:
	detailed = enabled
	_lights.key.shadow_enabled = detailed
	for material in _shaders:
		material.set_shader_parameter("detail", detailed)
	_update_lamps()

func step(delta: float) -> void:
	elapsed += delta
	if automatic:
		phase = fposmod(phase + delta / LEG_SECONDS, 4.0)
	# Update the expensive light/material bindings at 20 Hz, independent
	# of the simulation frame rate. The shutter freezes both clocks.
	if elapsed - _sample_time < 0.05:
		return
	_sample_time = elapsed
	for material in [_sun, _river]:
		material.set_shader_parameter("drift",fmod(elapsed,3600.0))
	if automatic:
		_apply()

func set_phase(value: float) -> void:
	phase = fposmod(value,4.0)
	_apply()

func next_time() -> void:
	automatic = false
	set_phase(float((period()+1)%3))

func period() -> int:
	return roundi(minf(phase,4.0-phase))

func _tint(day: Color, evening: Color, midnight: Color) -> Color:
	return day.lerp(evening,dusk).lerp(midnight,night)

func _apply() -> void:
	var t := minf(phase,4.0-phase)
	dusk = smoothstep(0.0,1.0,t)
	night = smoothstep(1.0,2.0,t)
	lamp_amount = smoothstep(0.64,1.44,t)
	_lights.current = ["day","dusk","night"][period()]
	for material in _shaders:
		material.set_shader_parameter("dusk",dusk)
		material.set_shader_parameter("night",night)
	var dir := Vector3(-0.64,0.72,0.66).lerp(Vector3(0.47,0.188,0.88),dusk).normalized()
	_sun.set_shader_parameter("sun_direction",dir)
	var key_dir := dir.lerp(Vector3(-0.38,0.82,0.43),night).normalized()
	_lights.key.look_at_from_position(key_dir*8.0,Vector3.ZERO)
	_lights.env.ambient_light_color = _tint(Color("fff4ea"),Color("ffd2b8"),Color("849adb"))
	_lights.env.ambient_light_energy = 0.30-0.09*dusk-0.065*night
	_lights.key.light_color = _tint(Color("fff8f2"),Color("ffbd75"),Color("adbfff"))
	_lights.key.light_energy = 0.28+0.1*dusk-0.24*night
	_lights.key.shadow_opacity = 0.28+0.12*dusk
	_lights.fill.light_color = _tint(Color("d9e3f2"),Color("ffbb9b"),Color("ffd2b4"))
	_lights.fill.light_energy = 0.12-0.015*dusk+0.018*night
	_lights.rim.light_color = _tint(Color("fff3e6"),Color("ffad71"),Color("96c3ff"))
	_lights.rim.light_energy = 0.08+0.15*dusk-0.06*night
	var fill := 0.022*dusk+0.058*night
	_bears[0].apply_light_response(fill, 0.06*dusk, 0.74, 0.82-0.38*dusk)
	_bears[1].apply_light_response(fill*1.65, 0.06*dusk, 0.74, 0.82-0.38*dusk)
	_update_lamps()

func _update_lamps() -> void:
	for light in _headlights:
		light.visible = detailed and lamp_amount > 0.01
		light.light_energy = lamp_amount*0.75
	_bulb.emission_energy_multiplier = 0.05+lamp_amount*1.45
	_halo.set_shader_parameter("strength", lamp_amount)
	for glow in _glows:
		glow.visible = detailed and lamp_amount>0.01
	for i in _windows.size():
		_windows[i].emission_energy_multiplier = (0.64+0.27*i)*smoothstep(i*0.12,1.0,lamp_amount)
	for lamp in _pools:
		lamp.visible = detailed and lamp_amount > 0.01
		lamp.light_energy = lamp_amount*0.50
