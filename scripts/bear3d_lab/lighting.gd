extends Node
## Studio, daylight, dusk backlight and night lamp. Does not touch the core studio scene.

var world: WorldEnvironment
var env: Environment
var key: DirectionalLight3D
var fill: DirectionalLight3D
var rim: DirectionalLight3D
var lamp: OmniLight3D
var current := "day"

func build(host: Node3D) -> void:
	world = WorldEnvironment.new()
	env = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment = env
	host.add_child(world)
	key = _dir(host, "Key")
	fill = _dir(host, "Fill")
	rim = _dir(host, "Rim")
	lamp = OmniLight3D.new()
	lamp.name = "ParkLamp"
	lamp.omni_range = 7.5
	lamp.omni_attenuation = 1.6
	lamp.position = Vector3(2.1, 2.4, 1.4)
	lamp.visible = false
	host.add_child(lamp)
	apply("day")

func _dir(host: Node3D, label: String) -> DirectionalLight3D:
	var lamp_dir := DirectionalLight3D.new()
	lamp_dir.name = label
	lamp_dir.shadow_enabled = true
	lamp_dir.directional_shadow_max_distance = 24.0
	host.add_child(lamp_dir)
	return lamp_dir

func _aim(light: DirectionalLight3D, from: Vector3) -> void:
	light.look_at_from_position(from, Vector3(0, 1.2, 0))

func apply(kind: String) -> void:
	current = kind
	key.shadow_opacity = 1.0
	key.light_specular = 0.5
	fill.light_specular = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.tonemap_white = 1.0
	match kind:
		"studio":
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color("f1e4d6")
			env.ambient_light_color = Color("fffbff")
			env.ambient_light_energy = 0.402
			key.light_color = Color("fff9f2")
			key.light_energy = 0.402
			key.shadow_enabled = false
			_aim(key, Vector3(-3.6, 5.2, 4.9))
			fill.light_color = Color("e2efff")
			fill.light_energy = 0.235
			fill.shadow_enabled = false
			_aim(fill, Vector3(4.0, 2.0, 3.0))
			rim.light_color = Color("fff6e8")
			rim.light_energy = 0.295
			rim.shadow_enabled = false
			_aim(rim, Vector3(1.5, 3.6, -5.0))
			lamp.visible = false
		"day":
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color("c8def0")
			env.ambient_light_color = Color("fff4ea")
			env.ambient_light_energy = 0.30
			env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			env.tonemap_exposure = 0.90
			env.tonemap_white = 1.45
			key.light_color = Color("fff8f2")
			key.light_energy = 0.28
			key.light_specular = 0.06
			key.shadow_enabled = true
			key.shadow_opacity = 0.28
			_aim(key, Vector3(-4.4, 5.2, 4.6))
			fill.light_color = Color("d9e3f2")
			fill.light_energy = 0.12
			fill.light_specular = 0.04
			fill.shadow_enabled = false
			_aim(fill, Vector3(4.4, 2.2, 3.2))
			rim.light_color = Color("fff3e6")
			rim.light_energy = 0.08
			rim.shadow_enabled = false
			_aim(rim, Vector3(-1.2, 4.2, -6.0))
			lamp.visible = false
		"dusk":
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color("e39a68")
			env.ambient_light_color = Color("ffc8a0")
			env.ambient_light_energy = 0.22
			env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			env.tonemap_exposure = 0.94
			env.tonemap_white = 1.8
			key.light_color = Color("ffd8b0")
			key.light_energy = 0.28
			key.shadow_enabled = true
			key.shadow_opacity = 0.55
			_aim(key, Vector3(3.2, 2.4, 4.6))
			fill.light_color = Color("ffb07a")
			fill.light_energy = 0.18
			fill.shadow_enabled = false
			_aim(fill, Vector3(-2.4, 1.8, 3.0))
			rim.light_color = Color("ff8a4a")
			rim.light_energy = 0.85
			rim.shadow_enabled = false
			_aim(rim, Vector3(0.4, 2.8, -6.2))
			lamp.visible = false
		"night":
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color("1a2438")
			env.ambient_light_color = Color("8aa0c8")
			env.ambient_light_energy = 0.16
			env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			env.tonemap_exposure = 1.0
			env.tonemap_white = 2.0
			key.light_color = Color("cdd8ff")
			key.light_energy = 0.22
			key.shadow_enabled = true
			key.shadow_opacity = 0.7
			_aim(key, Vector3(-4.0, 8.0, 2.2))
			fill.light_color = Color("9bb0d8")
			fill.light_energy = 0.10
			fill.shadow_enabled = false
			_aim(fill, Vector3(5.0, 2.0, 2.0))
			rim.light_color = Color("a8b8ff")
			rim.light_energy = 0.16
			rim.shadow_enabled = false
			_aim(rim, Vector3(2.0, 3.5, -5.0))
			lamp.visible = true
			lamp.light_color = Color("ffd7a8")
			lamp.light_energy = 1.35
		_:
			push_error("unknown light " + kind)

func next() -> String:
	var order: PackedStringArray = ["studio", "day", "dusk", "night"]
	apply(order[(order.find(current) + 1) % order.size()])
	return current
