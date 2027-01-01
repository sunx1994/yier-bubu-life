extends RefCounted
## Local cabinet, glass, chute, dual-rail gantry, 3-joint mechanical claw,
## control deck, plush sheen/tag/lanyard, and display board builders for AM.2.
## Purely visual helpers; never modifies shared toy assets or rig physics.

const Toy = preload("res://scripts/morning/hobbies/toy.gd")
const Rig = preload("res://scripts/morning/clawmachine/rig.gd")

static func glass_mat(alpha := .11, tint := "dff8ff") -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.albedo_color.a = alpha
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = .08
	m.metallic = .06
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m

static func sheen_mat(alpha := .22) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1., 1., 1., alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m

static func metal_mat(col := "c7d3de", rough := .28, met := .55) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col)
	m.roughness = rough
	m.metallic = met
	return m

static func ring(parent: Node3D, p: Vector3, r: float, col: String, inner_ratio := .82, rough := .3) -> MeshInstance3D:
	var m := TorusMesh.new()
	m.inner_radius = r * inner_ratio
	m.outer_radius = r
	m.rings = 36
	m.ring_segments = 16
	var node := MeshInstance3D.new()
	node.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col)
	mat.roughness = rough
	mat.emission_enabled = true
	mat.emission = Color(col)
	mat.emission_energy_multiplier = .28
	node.material_override = mat
	parent.add_child(node)
	node.position = p
	return node

static func decorate_plush(toy: Toy) -> void:
	# Soft plush surface sheen (local cloned material overrides only, never touches shared Toy code)
	for child in toy.get_children():
		if child is MeshInstance3D and child.material_override is StandardMaterial3D:
			var src: StandardMaterial3D = child.material_override
			if src.roughness > .42 and not src.emission_enabled:
				var plush := src.duplicate() as StandardMaterial3D
				plush.roughness = maxf(.88, src.roughness)
				plush.rim_enabled = true
				plush.rim = .36
				plush.rim_tint = .3
				child.material_override = plush
	# Woven cream fabric care tag sewn onto the side hip + tiny red heart stitch
	var tag := toy.pad(.62, .42, -.16, .22, .16, .035, .014, "fff6e3")
	tag.rotation = Vector3(.08, -.28, -.16)
	var stitch := toy.ball(.65, .42, -.14, .055, .055, .025, "ee5c6a")
	stitch.rotation.y = -.28
	# Fabric ribbon loop + gold collar + keyring clasp on top of head
	var strap := toy.pad(0., 1.54, -.12, .11, .34, .065, .025, "ff8b60")
	strap.rotation.z = .04
	var strap_stripe := toy.pad(0., 1.54, -.12, .042, .345, .072, .01, "fff1cc")
	strap_stripe.rotation.z = .04
	var clasp := toy.rod(Vector3(0., 1.69, -.12), Vector3(0., 1.77, -.12), .058, "f0b94f")
	clasp.material_override = metal_mat("ffd069", .24, .65)
	var kr := ring(toy, Vector3(0., 1.88, -.12), .155, "ffcf64", .78, .22)
	kr.rotation.x = PI * .5
	kr.material_override = metal_mat("ffd56e", .22, .68)

static func build_cabinet(cab: Toy, head: Toy, font: Font) -> Dictionary:
	# Enlarged interior clearance: X in [-3.36, 3.36], Z in [-2.22, 2.22]
	# Guarantees outermost claw elbow/tip (max |x| ~ 3.22, max |z| ~ 2.05) never clips frame!
	var refs := {
		"front_only": [],
		"side_right": [],
		"arms": [],
		"elbows": [],
		"sublinks": [],
		"tips": [],
		"pads": [],
		"stick_pivots": [],
		"drop_buttons": [],
		"dots": [],
		"status_led": null,
		"beam": null,
		"beam_cars": [],
		"cable": null,
		"cart": null,
		"drum": null,
		"focus": null,
		"chute_flap": null,
	}
	var cx := 3.50
	var cz := 2.30
	var top_y := 4.38
	# 1. Lower base cabinet & cushioned prize floor
	cab.pad(0, -.74, 0, cx * 2. + .38, 1.18, cz * 2. + .28, .24, "e5646f")
	cab.pad(0, -.24, 0, cx * 2. + .42, .18, cz * 2. + .32, .08, "ffd080")
	cab.pad(0, -.06, 0, cx * 2. + .04, .14, cz * 2. + .02, .05, "ffe5b4")
	# Base front decorative molding & coin-slot detail plate
	cab.pad(1.15, -.74, cz + .13, 3.55, .74, .08, .035, "f4858d")
	cab.pad(1.15, -.74, cz + .16, 3.26, .52, .05, .025, "fff2d4")
	cab.label("松 果 精 品 屋", 1.15, -.74, cz + .2, .22, "c94e5a")
	# 2. Complete recessed prize chute & front transparent pickup flap
	var ex: Vector2 = Rig.EXIT
	# Deep recessed chute well on deck + inner cushion + safety rim collar
	cab.ball(ex.x, .012, ex.y, 1.44, .04, 1.44, "2e1b33")
	var well := cab.rod(Vector3(ex.x, -.68, ex.y), Vector3(ex.x, .01, ex.y), .69, "38223d")
	well.material_override = cab.fresh_mat("38223d", .92)
	var collar := ring(cab, Rig.world(ex, .055), .76, "ff785c", .78, .35)
	collar.rotation.x = 0.
	# Inner acrylic corner guard around exit hole (keeps nearby toys visibly separated)
	cab.pad(ex.x + .82, .22, ex.y, .08, .44, 1.56, .025, "ff9e85").material_override = glass_mat(.32, "ffd7cc")
	cab.pad(ex.x, .22, ex.y - .82, 1.62, .44, .08, .025, "ff9e85").material_override = glass_mat(.32, "ffd7cc")
	cab.label("出 口", ex.x, .48, ex.y - .82, .185, "c64852")
	# Front lower prize pickup hatch & translucent push-flap
	cab.pad(ex.x, -.74, cz + .14, 1.68, .82, .14, .05, "c54957")
	cab.pad(ex.x, -.76, cz + .18, 1.36, .62, .08, .03, "2f1c35")
	var flap := cab.pad(ex.x, -.72, cz + .23, 1.3, .54, .04, .018, "e6f9ff")
	flap.material_override = glass_mat(.38, "e4f8ff")
	refs.chute_flap = flap
	cab.pad(ex.x, -.42, cz + .23, 1.32, .08, .06, .02, "ffd98a")
	# 3. Back panel (pastel striped booth wall + marquee warm fairy bulbs)
	cab.pad(0, 2.15, -cz - .08, cx * 2. + .3, 4.6, .2, .08, "3f8d9a")
	for j in range(-7, 8):
		cab.pad(j * .47, 2.13, -cz + .05, .45, 4.4, .12, .05, "75cecb" if j % 2 else "88d8cd")
		var b := cab.ball(j * .47, 4.02, -cz + .18, .105, .105, .105, "ffec8c")
		cab.glow(b, "ffd264", 1.15)
		if j % 3 == 0:
			cab.label("✦", j * .47, 1.62 + .58 * cos(j), -cz + .16, .4, "fff5ad")
	# 4. Top header marquee lightbox & pastel awning crown (hidden in side view so gantry & claw stay unobstructed)
	var header := cab.pad(0, top_y + .34, 0, cx * 2. + .44, .62, cz * 2. + .36, .16, "f26b75")
	var header_trim := cab.pad(0, top_y + .04, 0, cx * 2. + .48, .12, cz * 2. + .4, .05, "ffd584")
	var marquee := cab.pad(0, top_y + .35, cz + .19, 3.9, .44, .06, .04, "fff6dc")
	cab.glow(marquee, "ffe8a3", .55)
	var m_txt := cab.label("★  LUCKY CLAW  ★", 0, top_y + .35, cz + .24, .23, "d94e5c")
	# Slim rear top rail stays visible in side view so cabinet silhouette remains crisp without blocking claw
	cab.pad(0, top_y + .04, -cz, cx * 2. + .32, .16, .22, .06, "ed737d")
	for hn in [header, header_trim, marquee, m_txt]:
		refs.front_only.append(hn)
	# 5. Four corner pillars, horizontal top/bottom frames & transparent glass walls with highlights
	var g_side := glass_mat(.11, "d9f5ff")
	var g_front := glass_mat(.075, "e3f8ff")
	var g_sheen := sheen_mat(.24)
	for sx in [-1, 1]:
		var x: float = sx * cx
		var back_p := cab.pad(x, 2.13, -cz, .26, 4.52, .26, .11, "ee7770")
		var top_rail := cab.pad(x, top_y, 0, .2, .18, cz * 2. + .16, .08, "ed737d")
		var bot_rail := cab.pad(x, .01, 0, .19, .16, cz * 2. + .16, .07, "f28473")
		var front_p := cab.pad(x, 2.13, cz, .2, 4.46, .2, .08, "ff897f")
		var front_trim := cab.pad(x, 2.13, cz + .05, .075, 4.24, .075, .03, "fff2d4")
		# Side glass pane + diagonal highlight streak + corner chrome clips
		var s_glass := cab.pad(x, 2.16, 0, .035, 4.18, cz * 2. - .22, .005, "d9f5ff")
		s_glass.material_override = g_side
		var s_hi := cab.pad(x + sx * .022, 2.45, .15, .012, 2.75, .26, .002, "ffffff")
		s_hi.rotation.x = .34
		s_hi.material_override = g_sheen
		# Side longitudinal steel gantry track (Z-axis) inside top frame
		var z_rail := cab.rod(Vector3(x - sx * .14, top_y - .2, -cz + .18), Vector3(x - sx * .14, top_y - .2, cz - .18), .048, "bcc8d4")
		z_rail.material_override = metal_mat("cdd7e2", .25, .65)
		refs.front_only.append(front_p)
		refs.front_only.append(front_trim)
		if sx > 0:
			# Hide right-side occluders when camera rotates to right-side view!
			for node in [back_p, top_rail, bot_rail, s_glass, s_hi, z_rail]:
				refs.side_right.append(node)
	# Front subtle glass edge frame & corner specular reflections (never blocks dolls!)
	var f_glass := cab.pad(0, 2.16, cz, cx * 2. - .24, 4.18, .03, .005, "e3f8ff")
	f_glass.material_override = g_front
	var f_hi_l := cab.pad(-cx + .58, 2.85, cz + .02, .22, 2.4, .01, .002, "ffffff")
	f_hi_l.rotation.z = -.32
	f_hi_l.material_override = g_sheen
	var f_hi_r := cab.pad(cx - .44, 1.45, cz + .02, .14, 1.55, .01, .002, "ffffff")
	f_hi_r.rotation.z = -.32
	f_hi_r.material_override = sheen_mat(.16)
	var f_bot_edge := cab.pad(0, .06, cz, cx * 2. - .12, .055, .07, .02, "fff6e3")
	var f_top_edge := cab.pad(0, top_y - .04, cz, cx * 2. - .12, .055, .07, .02, "fff6e3")
	for n in [f_glass, f_hi_l, f_hi_r, f_bot_edge, f_top_edge]:
		refs.front_only.append(n)
	# 6. Dual-axis overhead gantry beam, end roller sleeves, trolley cart & cable drum
	var beam_x := cx * 2. - .28
	refs.beam = cab.pad(0, top_y - .2, 0, beam_x, .11, .14, .04, "f5c15d")
	refs.beam.material_override = metal_mat("f7c768", .3, .45)
	for sx in [-1, 1]:
		var sleeve := cab.pad(sx * (cx - .14), top_y - .2, 0, .24, .22, .38, .06, "ed6a75")
		refs.beam_cars.append([sleeve, sx * (cx - .14)])
	refs.cart = cab.pad(0, top_y - .22, 0, .62, .3, .46, .09, "e85b67")
	var drum := cab.rod(Vector3(-.18, top_y - .28, 0), Vector3(.18, top_y - .28, 0), .11, "525b6e")
	drum.material_override = metal_mat("687387", .35, .55)
	refs.drum = drum
	var led := cab.ball(0, top_y - .22, .25, .11, .11, .08, "fff29c")
	cab.glow(led, "ffe066", 1.2)
	refs.status_led = led
	refs.cable = cab.rod(Vector3.ZERO, Vector3.UP, .034, "4b5466")
	refs.cable.material_override = metal_mat("555f73", .32, .5)
	# 7. Detailed 3-joint mechanical claw head + upper/lower links + hinge knuckles + rubber pads
	var collar_top := head.rod(Vector3(0, .2, 0), Vector3(0, .34, 0), .13, "94a3b5")
	collar_top.material_override = metal_mat("b4c2d1", .26, .62)
	head.rod(Vector3(0, -.12, 0), Vector3(0, .2, 0), .33, "ee5b6b")
	head.rod(Vector3(0, -.07, 0), Vector3(0, .03, 0), .348, "fff1cd")
	head.ball(0, .16, 0, .66, .34, .66, "fd8e80")
	var hub := head.rod(Vector3(0, -.2, 0), Vector3(0, -.1, 0), .24, "8f9eb0")
	hub.material_override = metal_mat("aebcc9", .26, .65)
	head.label("♥", 0, .08, .345, .195, "fff8e2")
	var steel := metal_mat("8d9cad", .28, .62)
	var ivory_arm := cab.fresh_mat("fff5e6", .34)
	var rivet_gold := metal_mat("ffd066", .25, .6)
	for i in 3:
		var upper := cab.rod(Vector3.ZERO, Vector3.UP, .054, "8d9cad")
		upper.material_override = steel
		var sub := cab.rod(Vector3.ZERO, Vector3.UP, .028, "b7c4d1")
		sub.material_override = steel
		var lower := cab.rod(Vector3.ZERO, Vector3.UP, .048, "fff5e6")
		lower.material_override = ivory_arm
		var elbow := cab.ball(0, 0, 0, .165, .165, .165, "ee696f")
		var rivet := cab.ball(0, 0, 0, .082, .082, .185, "ffd066")
		rivet.material_override = rivet_gold
		var tip := cab.ball(0, 0, 0, .135, .148, .135, "f47165")
		refs.arms.append([upper, lower])
		refs.sublinks.append(sub)
		refs.elbows.append([elbow, rivet])
		refs.tips.append(tip)
	# 8. Ground target reticle & glowing drop-guide laser dots
	refs.focus = ring(cab, Vector3.ZERO, .68, "f65f7a", .82, .25)
	for j in 11:
		var dot := cab.ball(0, 0, 0, .052, .052, .052, "fff9cf")
		cab.glow(dot, "ffeb9c", 1.15)
		refs.dots.append(dot)
	# 9. Upgraded dual control consoles (left for Yier, right for Bubu)
	for sx in [-1, 1]:
		var deck := Toy.new()
		cab.add_child(deck)
		deck.position = Vector3(sx * 4.68, .66, 1.24)
		deck.pad(0, -.52, 0, 1.64, .98, .82, .15, "319691")
		deck.pad(0, -.52, .41, 1.38, .62, .06, .04, "4cb3ab")
		deck.pad(0, 0, 0, 1.78, .18, .92, .08, "fff2cf")
		deck.pad(0, -.06, .44, 1.68, .08, .08, .03, "ffd382")
		# Coin slot plate
		deck.pad(0, -.36, .45, .28, .3, .04, .015, "dfe8ef").material_override = metal_mat("cdd8e2", .3, .55)
		deck.pad(0, -.36, .475, .045, .16, .02, .005, "2e3540")
		# Recessed drop button bezel + depressible glowing pink button
		deck.rod(Vector3(.42, .08, 0), Vector3(.42, .12, 0), .24, "fff8e8")
		var btn := deck.ball(.42, .145, 0, .38, .16, .38, "fb726d")
		refs.drop_buttons.append(btn)
		# Rubber dust collar + tilting joystick pivot with chrome shaft & glossy red balltop
		deck.rod(Vector3(-.38, .08, 0), Vector3(-.38, .115, 0), .18, "4d4454")
		var stick_piv := Node3D.new()
		stick_piv.position = Vector3(-.38, .1, 0)
		deck.add_child(stick_piv)
		var stick_toy := Toy.new()
		stick_piv.add_child(stick_toy)
		var shaft := stick_toy.rod(Vector3.ZERO, Vector3(0, .28, 0), .046, "b8c4d1")
		shaft.material_override = metal_mat("ccd6e0", .22, .68)
		var balltop := stick_toy.ball(0, .31, 0, .31, .31, .31, "f45f5a")
		balltop.material_override = deck.fresh_mat("f45f5a", .22)
		refs.stick_pivots.append(stick_piv)
		refs.pads.append(deck)
	return refs

static func build_home_board(room: Toy, s) -> void:
	# Upgraded wooden boutique pegboard wall for home plush pendant gallery
	room.pad(0, 1.88, -.32, 5.2, 3.36, .24, .18, "cf8753")
	room.pad(0, 1.88, -.22, 4.92, 3.08, .16, .12, "f8dfb3")
	for i in 3:
		var x: float = (i - 1) * 1.56
		room.pad(x, 1.86, -.08, 1.44, 2.74, .22, .14, "fff6de")
		# Metal peg hook + wooden dowel cap aligned precisely through keyring loop
		var peg := room.rod(Vector3(x, 2.78, .02), Vector3(x, 2.78, .26), .068, "d98746")
		peg.material_override = metal_mat("f0ba59", .28, .55)
		room.ball(x, 2.78, .27, .17, .17, .14, "d98645")
		# Nameplate pill under each slot
		room.pad(x, .78, .06, 1.08, .32, .06, .08, "f6dca6")
		room.label(s.Chicks.NAMES[i], x, .78, .11, .195, "7f4a34")
		if not s.data.count[i]:
			room.label("？", x, 1.86, .08, .62, "c29570")
