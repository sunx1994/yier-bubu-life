extends Node3D
## Surface dressing only. Never calls kit.block or moves SPOTS / furniture.
const CREAM := "fff1ce"
const HONEY := "b46a41"
const MINT := "88b9a0"
const PEACH := "ef7755"
const BRASS := "ffbe60"
const DARK := "345455"
const LAV := "aaa5d4"
var kit
var suite
var glows: Array[MeshInstance3D] = []

func dress(host) -> void:
	suite = host
	kit = host.kit
	_foyer()
	_lounge()
	_bath()
	_bedroom()
	set_process(true)

func _panel(x: float, z: float) -> Node3D:
	for panel in suite.screens:
		if is_equal_approx(panel.position.x, x) and is_equal_approx(panel.position.z, z):
			return panel
	return self

func _box(host: Node3D, world: Vector3, size: Vector3, color: String, r := 0.04) -> MeshInstance3D:
	return kit.box(host, world - host.position, size, color, r) as MeshInstance3D

func _pot(host: Node3D, world: Vector3, radius: float, height: float, color: String, taper := 1.0) -> MeshInstance3D:
	return kit.pot(host, world - host.position, radius, height, color, taper) as MeshInstance3D

func _oval(host: Node3D, world: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	return kit.oval(host, world - host.position, size, color) as MeshInstance3D

func _glow(world: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var mesh: MeshInstance3D = kit.oval(self, world, size, color)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.emission_enabled = true
	mat.emission = Color(color)
	mat.emission_energy_multiplier = 0.22
	mat.roughness = 0.42
	mesh.material_override = mat
	glows.append(mesh)
	return mesh

func _foyer() -> void:
	var wall: Node3D = _panel(16.0, -4.21)
	_box(wall, Vector3(8.02, 2.18, -3.88), Vector3(0.62, 0.38, 0.05), HONEY, 0.03)
	_box(wall, Vector3(8.02, 2.18, -3.84), Vector3(0.48, 0.24, 0.03), CREAM, 0.02)
	kit.part(wall, Vector3(8.02, 2.18, -3.82) - wall.position, _digit(), DARK)
	_box(wall, Vector3(10.48, 1.72, -3.86), Vector3(0.08, 0.72, 0.08), "b16c47", 0.02)
	for y in [1.52, 1.78, 2.04]:
		_oval(wall, Vector3(10.48, y, -3.72), Vector3(0.16, 0.05, 0.16), HONEY)
	_box(self, Vector3(10.55, 0.09, -3.62), Vector3(0.42, 0.16, 0.28), "5b4034", 0.05)
	_box(self, Vector3(10.55, 0.18, -3.62), Vector3(0.36, 0.08, 0.22), "3d2a24", 0.03)
	_box(self, Vector3(10.92, 0.08, -3.58), Vector3(0.34, 0.14, 0.22), "8a5a3a", 0.04)
	_oval(self, Vector3(13.18, 1.22, -3.42), Vector3(0.42, 0.06, 0.42), BRASS)
	_oval(self, Vector3(13.18, 1.26, -3.42), Vector3(0.08, 0.04, 0.22), DARK)
	_oval(self, Vector3(13.18, 1.26, -3.28), Vector3(0.08, 0.04, 0.22), DARK)

func _digit() -> Mesh:
	var shape := BoxMesh.new()
	shape.size = Vector3(0.08, 0.16, 0.02)
	return shape

func _lounge() -> void:
	var north: Node3D = _panel(16.0, -4.21)
	_box(north, Vector3(11.15, 2.55, -3.92), Vector3(1.12, 0.86, 0.05), CREAM, 0.03)
	_box(north, Vector3(11.15, 2.55, -3.88), Vector3(0.92, 0.66, 0.03), "f4c9a0", 0.02)
	_oval(north, Vector3(11.02, 2.48, -3.84), Vector3(0.22, 0.22, 0.03), PEACH)
	_oval(north, Vector3(11.28, 2.62, -3.84), Vector3(0.18, 0.28, 0.03), MINT)
	_box(north, Vector3(12.42, 2.42, -3.92), Vector3(0.72, 0.58, 0.05), HONEY, 0.03)
	_box(north, Vector3(12.42, 2.42, -3.88), Vector3(0.54, 0.40, 0.03), "88b9a0", 0.02)
	_box(self, Vector3(11.7, 1.12, 4.05), Vector3(1.85, 0.12, 0.85), "c45c4a", 0.08).rotation.z = 0.08
	_box(self, Vector3(11.05, 0.82, 8.05), Vector3(0.42, 0.05, 0.22), DARK, 0.02)
	_box(self, Vector3(11.05, 0.86, 8.05), Vector3(0.18, 0.04, 0.28), "364551", 0.01)
	_box(self, Vector3(10.55, 0.86, 8.18), Vector3(0.28, 0.04, 0.36), CREAM, 0.02)
	_oval(self, Vector3(10.72, 0.92, 8.18), Vector3(0.12, 0.08, 0.16), PEACH)
	_box(self, Vector3(11.7, 2.28, 11.55), Vector3(0.08, 0.42, 0.08), "ffce81")
	kit._plant(self, Vector3(9.45, 0.76, 11.86))
	_glow(Vector3(12.4, 1.82, -3.18), Vector3(0.55, 0.22, 0.55), "ffd8a3")

func _bath() -> void:
	var west: Node3D = _panel(-6.63, 8.4)
	_box(west, Vector3(-6.42, 1.85, 7.15), Vector3(0.08, 0.12, 1.15), HONEY, 0.02)
	for z in [6.72, 7.15, 7.58]:
		_box(west, Vector3(-6.28, 1.55, z), Vector3(0.12, 0.72, 0.38), ["de8268", CREAM, "6aaba3"][int((z - 6.72) / 0.4)], 0.06)
	_box(self, Vector3(0.12, 1.48, 5.35), Vector3(0.22, 0.28, 0.22), CREAM, 0.05)
	_pot(self, Vector3(0.12, 1.66, 5.35), 0.07, 0.22, PEACH, 0.7)
	_pot(self, Vector3(0.92, 1.52, 5.42), 0.09, 0.16, "77a6c1", 0.82)
	_oval(self, Vector3(1.18, 1.46, 5.28), Vector3(0.22, 0.06, 0.16), "86bbca")
	_box(self, Vector3(1.18, 1.50, 5.28), Vector3(0.12, 0.04, 0.08), CREAM)
	_pot(self, Vector3(-4.35, 1.28, 8.35), 0.11, 0.22, PEACH, 0.75)
	_pot(self, Vector3(-4.12, 1.30, 8.62), 0.09, 0.28, MINT, 0.7)
	_box(self, Vector3(-4.55, 1.24, 9.15), Vector3(0.85, 0.05, 0.28), CREAM, 0.03)
	_oval(self, Vector3(-5.35, 1.28, 10.55), Vector3(0.28, 0.16, 0.22), "ffce81")
	var north: Node3D = _panel(1.26, 4.21)
	_box(north, Vector3(0.6, 3.42, 4.48), Vector3(1.15, 0.08, 0.08), HONEY, 0.02)

func _bedroom() -> void:
	_box(self, Vector3(22.0, 1.58, 1.35), Vector3(5.2, 0.16, 1.15), "de8268", 0.12)
	_box(self, Vector3(22.0, 1.66, 1.35), Vector3(4.6, 0.08, 0.72), CREAM, 0.08)
	_box(self, Vector3(20.72, 1.72, -2.15), Vector3(1.55, 0.22, 0.55), LAV, 0.12)
	_box(self, Vector3(23.28, 1.72, -2.15), Vector3(1.55, 0.22, 0.55), CREAM, 0.12)
	_box(self, Vector3(21.05, 0.07, 2.55), Vector3(0.38, 0.08, 0.22), "5b4034", 0.03)
	_box(self, Vector3(21.48, 0.07, 2.58), Vector3(0.38, 0.08, 0.22), "8a5a3a", 0.03)
	_box(self, Vector3(17.72, 3.05, -3.22), Vector3(0.42, 0.12, 0.42), CREAM, 0.04)
	_oval(self, Vector3(17.72, 3.16, -3.22), Vector3(0.18, 0.08, 0.18), DARK)
	_oval(self, Vector3(17.48, 3.12, -3.22), Vector3(0.12, 0.16, 0.12), PEACH)
	_box(self, Vector3(20.35, 1.48, 9.55), Vector3(1.15, 0.04, 0.42), DARK, 0.02)
	for i in 4:
		_box(self, Vector3(19.95 + i * 0.18, 1.52, 9.55), Vector3(0.12, 0.05, 0.36), CREAM)
	_box(self, Vector3(22.55, 1.44, 9.35), Vector3(0.42, 0.05, 0.32), CREAM, 0.02)
	_pot(self, Vector3(22.85, 1.52, 9.55), 0.08, 0.16, "77a6c1", 0.8)
	_oval(self, Vector3(22.85, 1.62, 9.55), Vector3(0.10, 0.06, 0.10), PEACH)
	_box(self, Vector3(23.35, 1.46, 9.72), Vector3(0.36, 0.08, 0.28), "fffaf2", 0.03)
	_box(self, Vector3(23.35, 1.52, 9.72), Vector3(0.28, 0.04, 0.22), "de8268", 0.02)
	kit._plant(self, Vector3(18.55, 1.35, 9.15))
	var east: Node3D = _panel(25.4, 4.2)
	_box(east, Vector3(25.18, 2.55, 1.15), Vector3(0.05, 0.92, 0.72), CREAM, 0.03)
	_box(east, Vector3(25.14, 2.55, 1.15), Vector3(0.03, 0.72, 0.52), "f4c9a0", 0.02)
	_oval(east, Vector3(25.10, 2.50, 1.08), Vector3(0.03, 0.22, 0.22), PEACH)
	_oval(east, Vector3(25.10, 2.62, 1.22), Vector3(0.03, 0.16, 0.16), MINT)
	_box(east, Vector3(25.18, 2.35, 3.85), Vector3(0.06, 2.4, 0.18), "de8268", 0.03)
	_box(east, Vector3(25.05, 2.35, 3.85), Vector3(0.18, 2.15, 1.35), "f7ca99", 0.04)
	_glow(Vector3(19.25, 1.85, 10.15), Vector3(0.5, 0.2, 0.5), "ffd8a3")

func _process(_delta: float) -> void:
	if suite == null or suite.lamps.is_empty():
		return
	var lamp: float = suite.lamps[0].light_energy
	var energy: float = 0.08 + lamp * 1.35
	for mesh in glows:
		var mat := mesh.material_override as StandardMaterial3D
		if mat:
			mat.emission_energy_multiplier = energy
		mesh.visible = lamp > 0.08
