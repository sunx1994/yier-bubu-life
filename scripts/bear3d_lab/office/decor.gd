extends Node3D
## Surface dressing only. Never calls block or moves HQ seats, paths or walls.
const Floor = preload("res://scripts/bear3d_lab/office/floor.gd")
const HQ = preload("res://scripts/hq.gd")
const CREAM := "fff1ce"
const HONEY := "b46a41"
const MINT := "88b9a0"
const DARK := "345455"
const PEACH := "ef7755"
const BRASS := "ffbe60"
const SLATE := "5b6f7a"
const TEAL := "519688"
const CORAL := "de8263"
const BLUE := "628fbd"
var suite

func dress(host) -> void:
	suite = host
	_elevator()
	_meeting()
	_break_room()
	_boss()
	_departments()
	_signs()
	_staff()
	_lamps()

func _at(x: float, z: float, y := 0.0) -> Vector3:
	return Floor.world(Vector2(x, z), y)

func _box(pos: Vector3, size: Vector3, color: String, r := 0.04) -> MeshInstance3D:
	return suite.box(self, pos, size, color, r) as MeshInstance3D

func _pot(pos: Vector3, radius: float, height: float, color: String, taper := 1.0) -> MeshInstance3D:
	return suite.pot(self, pos, radius, height, color, taper) as MeshInstance3D

func _oval(pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	return suite.oval(self, pos, size, color) as MeshInstance3D

func _glow(pos: Vector3, size: Vector3, color: String, energy := 0.28) -> MeshInstance3D:
	var mesh: MeshInstance3D = suite.oval(self, pos, size, color)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.emission_enabled = true
	mat.emission = Color(color)
	mat.emission_energy_multiplier = energy
	mat.roughness = 0.4
	mesh.material_override = mat
	return mesh

func _label(pos: Vector3, title: String, color: String, size := 42) -> Label3D:
	var n := Label3D.new()
	n.text = title
	n.font_size = size
	n.pixel_size = 0.012
	n.modulate = Color(color)
	n.outline_modulate = Color(DARK)
	n.outline_size = 10
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = false
	n.position = pos
	add_child(n)
	return n

func _seat(at: Vector2, color: String, yaw := 0.0) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = _at(at.x, at.y)
	root.rotation.y = yaw
	suite.box(root, Vector3(0, 0.46, 0), Vector3(0.78, 0.12, 0.76), color, 0.06)
	suite.pot(root, Vector3(0, 0.22, 0), 0.09, 0.44, DARK)
	suite.box(root, Vector3(0, 0.82, -0.32), Vector3(0.78, 0.7, 0.1), color, 0.05)

func _omni(at: Vector2, y: float, energy: float, color: String, reach := 7.2) -> void:
	var light := OmniLight3D.new()
	light.position = _at(at.x, at.y, y)
	light.light_color = Color(color)
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	add_child(light)

func _elevator() -> void:
	_box(_at(7.625, 1.42, 0.03), Vector3(3.15, 0.05, 2.05), "6a8f8c", 0.02)
	_box(_at(7.625, 1.42, 0.05), Vector3(2.55, 0.03, 1.55), "d5ece8", 0.02)
	_box(_at(7.16, 0.28, 2.05), Vector3(0.12, 0.55, 0.08), SLATE, 0.02)
	_box(_at(8.09, 0.28, 2.05), Vector3(0.12, 0.55, 0.08), SLATE, 0.02)
	for i in 3:
		var y := 1.72 + i * 0.22
		_glow(_at(7.625, 0.28, y), Vector3(0.12, 0.08, 0.08), BRASS if i == 2 else CREAM, 0.45 if i == 2 else 0.12)
	_box(_at(7.625, 0.26, 3.42), Vector3(0.55, 0.16, 0.08), DARK, 0.02)
	_label(_at(7.625, 0.34, 3.58), "3F", BRASS, 28)
	suite._plant(self, _at(6.42, 1.15, 0.0))
	suite._plant(self, _at(8.82, 1.15, 0.0))

func _meeting() -> void:
	_box(_at(2.55, 0.22, 2.42), Vector3(2.35, 1.28, 0.06), "f4efe4", 0.03)
	_box(_at(2.55, 0.26, 2.42), Vector3(2.05, 0.98, 0.04), "d7e4ea", 0.02)
	_box(_at(1.92, 0.28, 2.18), Vector3(0.16, 0.42, 0.03), TEAL)
	_box(_at(2.22, 0.28, 2.28), Vector3(0.16, 0.62, 0.03), CORAL)
	_box(_at(2.52, 0.28, 2.12), Vector3(0.16, 0.28, 0.03), BLUE)
	_oval(_at(3.18, 0.28, 2.48), Vector3(0.42, 0.42, 0.03), PEACH)
	_oval(_at(3.18, 0.28, 2.48), Vector3(0.22, 0.22, 0.04), CREAM)
	_pot(_at(4.42, 0.22, 2.72), 0.22, 0.08, HONEY)
	_oval(_at(4.42, 0.22, 2.86), Vector3(0.28, 0.28, 0.04), DARK)
	_glow(_at(4.42, 0.22, 2.86), Vector3(0.08, 0.08, 0.04), BRASS, 0.35)
	for x in [0.42, 0.62, 0.82]:
		_box(_at(x, 0.18, 1.85), Vector3(0.12, 2.55, 0.06), HONEY, 0.02)
	_box(_at(2.05, 2.76, 1.38), Vector3(0.42, 0.03, 0.32), CREAM, 0.02)
	_box(_at(2.55, 2.58, 1.38), Vector3(0.28, 0.04, 0.22), "fffaf2", 0.02)
	_pot(_at(3.05, 2.92, 1.42), 0.07, 0.16, PEACH, 0.7)
	_oval(_at(3.05, 2.92, 1.52), Vector3(0.08, 0.05, 0.08), CREAM)
	_box(_at(1.55, 2.48, 1.38), Vector3(0.34, 0.03, 0.26), BLUE, 0.02)
	for p in [Vector2(1.12, 3.72), Vector2(2.27, 3.78), Vector2(3.42, 3.72)]:
		_seat(p, TEAL, 0)
	for p in [Vector2(1.12, 1.78), Vector2(2.27, 1.72), Vector2(3.42, 1.78)]:
		_seat(p, TEAL, PI)
	suite._plant(self, _at(0.55, 3.55, 0.0))

func _break_room() -> void:
	_box(_at(12.55, 2.55, 1.52), Vector3(0.42, 0.08, 0.42), CREAM, 0.04)
	_pot(_at(12.04, 3.22, 1.78), 0.11, 0.18, PEACH, 0.75)
	_oval(_at(12.04, 3.22, 1.88), Vector3(0.12, 0.05, 0.12), CREAM)
	_pot(_at(12.55, 3.55, 1.72), 0.09, 0.14, "77a6c1", 0.8)
	_box(_at(13.28, 3.05, 1.52), Vector3(0.36, 0.05, 0.28), "fffaf2", 0.03)
	_box(_at(13.42, 3.42, 1.52), Vector3(0.22, 0.04, 0.22), CORAL, 0.02)
	_box(_at(13.55, 2.72, 2.05), Vector3(0.55, 1.55, 0.42), CREAM, 0.08)
	_box(_at(13.55, 2.72, 2.12), Vector3(0.42, 0.08, 0.08), SLATE, 0.02)
	_box(_at(13.55, 2.72, 2.55), Vector3(0.38, 0.55, 0.04), "b4e4ed", 0.02)
	_glow(_at(12.35, 2.97, 2.35), Vector3(0.22, 0.12, 0.22), BRASS, 0.32)
	_seat(Vector2(11.95, 4.05), CORAL, 0.4)
	_seat(Vector2(13.72, 4.08), CORAL, -0.5)
	_box(_at(12.87, 3.28, 0.04), Vector3(2.35, 0.04, 2.15), "f3c4a0", 0.03)
	suite._plant(self, _at(14.05, 2.15, 0.0))

func _boss() -> void:
	_box(_at(17.35, 2.42, 1.42), Vector3(0.55, 0.05, 0.38), "fffaf2", 0.03)
	_box(_at(17.55, 2.62, 1.44), Vector3(0.28, 0.04, 0.22), DARK, 0.02)
	_pot(_at(16.55, 2.58, 1.58), 0.08, 0.28, SLATE)
	_oval(_at(16.55, 2.58, 1.76), Vector3(0.22, 0.08, 0.22), BRASS)
	_glow(_at(16.55, 2.58, 1.82), Vector3(0.18, 0.12, 0.18), "ffd8a3", 0.4)
	_box(_at(18.55, 2.48, 1.42), Vector3(0.42, 0.06, 0.28), CREAM, 0.03)
	_box(_at(18.72, 2.62, 1.46), Vector3(0.18, 0.04, 0.22), BLUE, 0.02)
	_seat(Vector2(17.75, 1.72), HONEY, PI)
	_box(_at(19.35, 1.55, 1.55), Vector3(0.85, 2.35, 0.42), HONEY, 0.08)
	for i in 3:
		_box(_at(19.35, 1.42, 0.55 + i * 0.72), Vector3(0.72, 0.08, 0.06), DARK, 0.02)
		for j in 4:
			_box(_at(19.18 + (j % 2) * 0.28, 1.48, 0.42 + i * 0.72 + (j / 2) * 0.18), Vector3(0.18, 0.28, 0.08), [CREAM, BLUE, PEACH, MINT][(i + j) % 4], 0.02)
	_box(_at(16.55, 0.22, 2.55), Vector3(0.72, 0.92, 0.05), CREAM, 0.03)
	_box(_at(16.55, 0.26, 2.55), Vector3(0.52, 0.68, 0.03), "f4c9a0", 0.02)
	_oval(_at(16.48, 0.28, 2.48), Vector3(0.16, 0.16, 0.03), PEACH)
	_box(_at(17.75, 2.58, 0.04), Vector3(4.15, 0.04, 1.35), "b7cfc4", 0.03)
	suite._plant(self, _at(15.85, 1.55, 0.0))

func _departments() -> void:
	for i in 3:
		var x: float = HQ.DESKS[i]
		var hue: String = Floor.TEAMS[i]
		_box(_at(x, 7.85, 0.06), Vector3(6.05, 0.02, 3.55), ["cfe6d8", "f8d3c0", "c9dcea"][i], 0.02)
		for offset in [-1.83, 0.0, 1.83]:
			var px: float = x + offset
			_box(_at(px, 7.72, 1.38), Vector3(0.72, 0.04, 0.28), DARK, 0.02)
			_box(_at(px, 7.78, 1.41), Vector3(0.55, 0.03, 0.16), SLATE, 0.01)
			_oval(_at(px + 0.28, 7.62, 1.40), Vector3(0.12, 0.04, 0.16), DARK)
			_pot(_at(px - 0.32, 7.55, 1.44), 0.06, 0.12, hue, 0.7)
			_oval(_at(px - 0.32, 7.55, 1.52), Vector3(0.07, 0.04, 0.07), CREAM)
			_box(_at(px + 0.38, 7.92, 1.38), Vector3(0.22, 0.05, 0.16), CREAM, 0.02)
			_box(_at(px - 0.22, 8.02, 1.38), Vector3(0.18, 0.08, 0.12), ["fffaf2", BRASS, BLUE][i], 0.02)
		_box(_at(x - 2.35, 8.13, 0.72), Vector3(0.08, 0.12, 0.08), BRASS, 0.02)
		_box(_at(x + 2.35, 8.13, 0.72), Vector3(0.08, 0.12, 0.08), BRASS, 0.02)
		_label(_at(x, 9.28, 1.62), HQ.where(Vector2(x, 7.2)), hue, 40)

func _signs() -> void:
	for item in [
		[2.27, 1.15, "会议室", TEAL],
		[7.625, 1.15, "电梯厅", BRASS],
		[12.87, 1.55, "茶水间", CORAL],
		[17.75, 1.15, "老板办公室", HONEY]
	]:
		_box(_at(item[0], item[1], 2.42), Vector3(1.15, 0.28, 0.06), DARK, 0.03)
		_label(_at(item[0], item[1] + 0.08, 2.42), item[2], item[3], 34)
	for i in 3:
		var x: float = [5.62, 9.68, 14.12][i]
		_box(_at(x, 4.05, 2.05), Vector3(0.08, 0.38, 0.85), Floor.TEAMS[i], 0.03)

func _staff() -> void:
	var extras := [
		["apron", CREAM],
		["camera", SLATE],
		["phones", DARK],
		["flower", MINT],
		["glasses", DARK],
		["scarf", BLUE],
		["tie", BRASS]
	]
	for i in suite.colleagues.size():
		var pal: Node3D = suite.colleagues[i]
		var hue: String = Floor.TEAMS[i / 2] if i < 6 else DARK
		suite.box(pal, Vector3(0, 0.42, -0.28), Vector3(0.95, 0.14, 0.85), hue, 0.08)
		suite.box(pal, Vector3(0, 0.92, -0.48), Vector3(0.95, 0.85, 0.12), hue, 0.06)
		suite.pot(pal, Vector3(0, 0.22, -0.12), 0.1, 0.4, DARK)
		match extras[i][0]:
			"apron":
				suite.box(pal, Vector3(0, 0.72, 0.42), Vector3(0.72, 0.85, 0.08), CREAM, 0.04)
				suite.oval(pal, Vector3(0.42, 1.05, 0.55), Vector3(0.16, 0.12, 0.16), PEACH)
			"camera":
				suite.box(pal, Vector3(0.42, 1.15, 0.55), Vector3(0.22, 0.14, 0.16), SLATE, 0.03)
				suite.pot(pal, Vector3(0.42, 1.15, 0.66), 0.07, 0.08, DARK)
			"phones":
				suite.oval(pal, Vector3(0.55, 1.92, 0.12), Vector3(0.18, 0.18, 0.08), DARK)
				suite.oval(pal, Vector3(-0.55, 1.92, 0.12), Vector3(0.18, 0.18, 0.08), DARK)
				suite.box(pal, Vector3(0, 2.08, 0.05), Vector3(0.95, 0.06, 0.06), DARK, 0.02)
			"flower":
				suite.pot(pal, Vector3(0.48, 1.05, 0.52), 0.08, 0.16, PEACH, 0.7)
				suite.oval(pal, Vector3(0.48, 1.22, 0.52), Vector3(0.16, 0.12, 0.16), MINT)
			"glasses":
				suite.box(pal, Vector3(-0.22, 1.86, 0.68), Vector3(0.18, 0.08, 0.04), DARK, 0.01)
				suite.box(pal, Vector3(0.22, 1.86, 0.68), Vector3(0.18, 0.08, 0.04), DARK, 0.01)
				suite.box(pal, Vector3(0, 1.86, 0.68), Vector3(0.12, 0.03, 0.03), DARK)
			"scarf":
				suite.box(pal, Vector3(0, 1.42, 0.42), Vector3(0.85, 0.18, 0.22), BLUE, 0.08)
				suite.box(pal, Vector3(0.22, 1.12, 0.48), Vector3(0.18, 0.42, 0.12), BLUE, 0.05)
			"tie":
				suite.box(pal, Vector3(0, 1.22, 0.52), Vector3(0.12, 0.55, 0.06), BRASS, 0.03)
				suite.box(pal, Vector3(0, 1.55, 0.48), Vector3(0.55, 0.12, 0.08), CREAM, 0.03)

func _lamps() -> void:
	_omni(Vector2(7.625, 1.6), 3.15, 0.22, "fff1d2", 6.5)
	_omni(Vector2(2.27, 2.76), 3.05, 0.18, "fff6e4", 6.8)
	_omni(Vector2(12.87, 3.28), 2.85, 0.2, "ffd8a3", 6.2)
	_omni(Vector2(16.55, 2.58), 2.15, 0.16, "ffce81", 4.8)
