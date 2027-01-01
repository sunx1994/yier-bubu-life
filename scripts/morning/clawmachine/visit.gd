extends "res://scripts/morning/park/visit.gd"
const Toy = preload("res://scripts/morning/hobbies/toy.gd")
const Rig = preload("res://scripts/morning/clawmachine/rig.gd")
const Cabinet = preload("res://scripts/morning/clawmachine/cabinet.gd")

var room := Toy.new()
var cab := Toy.new()
var head := Toy.new()
var chicks := []
var shadows := []
var refs := {}
var heart: Label3D
var s
var angle := 0.
var pass_pos := 0.
var pose := ""
var last_phase := ""

func build(c, event) -> void:
	s = event
	photo_kind = "claw"
	setup(c.life, room, room)
	room.lettering = c.face
	cab.lettering = c.face
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# 背景商城游戏角（保持温馨奶油薄荷色系与柔和光照，延伸至侧视左侧墙彻底无空白露底，不新增额外 Light3D）
	room.pad(0, -1.16, 0, 44, .3, 38, .1, "e0a785")
	room.pad(-2, 2.2, -4.3, 38, 15.0, .3, .1, "65b6bf")
	room.pad(-12.5, 2.2, 3.8, .3, 15.0, 22, .1, "7cc7c4")
	room.pad(-12.2, .11, 3.8, .66, 1.94, 21, .22, "f5ae78")
	for j in range(-12, 11):
		room.pad(j * .95, 2.08, -4.08, .92, 11.2, .15, .05, "8ed0ca" if j % 2 else "80c6c5")
		room.pad(j * .95, 4.5, -3.45, .95, 1.4, 1.3, .23, "fff1c9" if j % 2 else "fa8e85")
		room.glow(room.ball(j * .95, 3.68, -2.96, .145, .145, .145, "ffefa9"), "ffe392", 1.1)
		room.pad(j * .95, .11, -3.6, .944, 1.94, .66, .22, "f5ae78")
		if j % 2:
			room.label("✦", j * .95, 2.05 + .38 * cos(j * 1.9), -3.8, .48, "fff1a4")
	room.pad(0, -.56, 0, 17.5, .96, 6.4, .24, "f9dbaf")
	heart = room.label("♥", 0, 3., .1, .56, "ff657a")
	room.add_child(cab)
	cab.add_child(head)
	if not s.home:
		refs = Cabinet.build_cabinet(cab, head, c.face)
	else:
		Cabinet.build_home_board(room, s)
	# 三款毛绒挂件（保留原三款小鸡辨识特征，本地添加绒面质感、侧边布标与织带钥匙扣挂绳）
	for i in 3:
		var pivot := Node3D.new()
		room.add_child(pivot)
		var toy := Toy.new()
		pivot.add_child(toy)
		toy.bird(i, true)
		toy.position.y = -.77
		Cabinet.decorate_plush(toy)
		chicks.append(pivot)
		var sh := cab.ball(0, .014, 0, .96, .022, .82, "c9855f")
		sh.material_override = cab.fresh_mat("c9855f", .95)
		shadows.append(sh)
	refresh(0.)

func span(node: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var diff := b - a
	var dist := maxf(.005, diff.length())
	node.position = (a + b) * .5
	node.basis = Basis(Quaternion(Vector3.UP, diff / dist)).scaled_local(Vector3(1., dist, 1.))

func track() -> void:
	if refs.is_empty(): return
	var r = s.rig
	var a: Vector2 = r.axis()
	var p := Rig.world(a, r.height + .96)
	var rail_y := 4.18
	# 爪头本体：严格随 rig 实际位置及真实摆幅微倾
	head.position = p
	head.rotation = Vector3(-r.swing.y * .92, 0., r.swing.x * .92)
	# 双轴天车：横梁随 rail.y 移动，两侧粉色滑套包裹纵轨，中心小车随 rail.x 滑动
	refs.beam.position = Vector3(0., rail_y, r.rail.y)
	for entry in refs.beam_cars:
		entry[0].position = Vector3(entry[1], rail_y, r.rail.y)
	var cart_pos := Rig.world(r.rail, rail_y - .02)
	refs.cart.position = cart_pos
	refs.drum.position = cart_pos + Vector3(0., -.08, 0.)
	refs.drum.rotation.x = (Rig.TOP - r.height) * 5.
	refs.status_led.position = cart_pos + Vector3(0., 0., .25)
	var led_col := "82f0a8" if r.phase == "carry" else ("ffdf6e" if r.phase in ["lower", "close", "lift"] else "fff6c4")
	var led_mat: StandardMaterial3D = refs.status_led.material_override
	if led_mat:
		led_mat.albedo_color = Color(led_col)
		led_mat.emission = Color(led_col)
	# 钢丝绳连接中心小车卷轴与爪头顶接环
	span(refs.cable, p + Vector3(0., .32, 0.), cart_pos + Vector3(0., -.1, 0.))
	# 三爪多关节机械结构（实时读取 r.radius 与 r.finger(i)，且外展几何严控在机框内宽内零穿框）
	var elbow_r: float = minf(float(r.radius) * .9 + .1, .72)
	var tip_r: float = float(r.radius) * .9
	for i in 3:
		var dir: Vector2 = r.finger(i)
		var sh := p + Vector3(dir.x * .2, -.14, dir.y * .2)
		var sub_anchor := p + Vector3(dir.x * .14, .03, dir.y * .14)
		var elbow := Rig.world(a + dir * elbow_r, r.height + .5)
		var tip := Rig.world(a + dir * tip_r, r.height)
		var upper: MeshInstance3D = refs.arms[i][0]
		var lower: MeshInstance3D = refs.arms[i][1]
		span(upper, sh, elbow)
		span(lower, elbow, tip)
		span(refs.sublinks[i], sub_anchor, sh.lerp(elbow, .62))
		refs.elbows[i][0].position = elbow
		refs.elbows[i][1].position = elbow
		refs.elbows[i][1].rotation.y = atan2(dir.x, dir.y)
		refs.tips[i].position = tip
	# 三只毛绒玩偶姿态 + 随离地高度自适应柔和阴影
	for i in 3:
		var pivot: Node3D = chicks[i]
		pivot.visible = true
		pivot.position = r.pos[i]
		pivot.scale = Vector3.ONE * .82
		pivot.rotation = r.roll[i] + Vector3(0., (1 - i) * .31, 0.)
		var h_norm := clampf((pivot.position.y - Rig.R) / 1.8, 0., 1.)
		shadows[i].position = Vector3(pivot.position.x, .014, pivot.position.z)
		var sh_scale := lerpf(1., .42, h_norm)
		shadows[i].scale = Vector3(.96 * sh_scale, .022, .82 * sh_scale)
		shadows[i].visible = pivot.position.y > -.05 and pivot.position.y < 2.2
	# 出奖翻门在有玩偶落入洞口瞬间微微向外弹摆
	if refs.chute_flap:
		var fallen := false
		for i in 3:
			if r.pos[i].y < .05:
				fallen = true
				break
		refs.chute_flap.rotation.x = -.32 * absf(sin(age * 10.)) if fallen else 0.
	# 目标光圈（对齐时柔和呼吸放大提示）与下落激光引导点
	refs.focus.visible = s.target >= 0 and r.phase == "aim"
	if refs.focus.visible:
		var t_pos := Rig.flat(r.pos[s.target])
		var aligned: bool = t_pos.distance_to(a) < .11
		refs.focus.position = Rig.world(t_pos, .042)
		var pulse := 1. + (.09 if aligned else .03) * sin(age * (8. if aligned else 3.5))
		refs.focus.scale = Vector3(pulse, 1., pulse)
	for j in refs.dots.size():
		var dot: MeshInstance3D = refs.dots[j]
		dot.visible = r.phase == "aim"
		dot.position = Rig.world(a, .052 + .245 * j)
	# 双侧操控台：摇杆随方向真实倾斜、大拍键在下爪时真实下陷
	var d_in: Vector2 = s.direction()
	var pressing_drop: bool = r.phase in ["lower", "close"]
	for j in 2:
		var show_deck: bool = (s.player == j) and not (j == 1 and angle >= .45)
		refs.pads[j].visible = show_deck
		var sp: Node3D = refs.stick_pivots[j]
		sp.rotation = Vector3(d_in.y * .42, 0., -d_in.x * .42)
		refs.drop_buttons[j].position.y = .1 if pressing_drop else .145

func refresh(dt: float) -> void:
	age += dt
	var play: bool = s.mode == "play"
	cab.visible = play
	angle = move_toward(angle, 1.34 if play and s.side else 0., dt * 2.2) if play else 0.
	var mid := Vector3(0, 1.36, 0) if play else Vector3(0, 1.54, 0)
	camera.size = (8.18 + angle * .18) if play else (5.68 if s.home else 4.72)
	camera.look_at_from_position(mid + Vector3(sin(angle) * 11.4, 4.72 if play else 1.73, cos(angle) * 11.4), mid)
	heart.visible = not play and not s.home
	if heart.visible:
		heart.position = Vector3(0., 3.06 + .08 * sin(age * 3.4), .15)
		heart.scale = Vector3.ONE * (.95 + .1 * sin(age * 4.2))
	if play:
		track()
		# 智能遮挡管理：正面看隐藏近侧透明大玻璃以免偏色过重，保留高光边与立柱；
		# 侧视（angle >= .45）时自动隐藏右侧近景立柱、侧玻璃与纵轨，确保深度对准清晰无遮挡！
		var side_view := angle >= .45
		for n in refs.front_only:
			n.visible = not side_view
		for n in refs.side_right:
			n.visible = not side_view
	else:
		# 获奖展示 & 递到对方怀里的柔和抛物线过渡（稳贴胸口不遮双熊笑脸）
		var giver: int = s.data.player
		var receiver: int = 1 - giver
		var holder: int = receiver if s.data.gift else giver
		var dest: float = (holder * 2 - 1) * .68
		pass_pos = dest if pose != s.mode else move_toward(pass_pos, dest, dt * 2.3)
		var travel_arc := sin(clampf(absf(pass_pos) / .68, 0., 1.) * PI)
		for i in 3:
			var pivot: Node3D = chicks[i]
			pivot.visible = s.data.count[i] > 0 if s.home else s.show == i
			if s.home:
				pivot.position = Vector3((i - 1) * 1.56, 1.9, .46)
				pivot.rotation = Vector3(0., .24 * sin(age * 2. + i), .04 * cos(age * 2.6 + i))
				pivot.scale = Vector3.ONE * (.92 if i == s.show else .74)
			else:
				var held_y := .9 + .16 * (1. - absf(pass_pos) / .68) + .022 * sin(age * 4.)
				pivot.position = Vector3(pass_pos, held_y, .94)
				var face_turn := -.18 * signf(pass_pos) + .14 * sin(age * 2.2)
				pivot.rotation = Vector3(.05 * travel_arc, face_turn, .05 * cos(age * 3.))
				pivot.scale = Vector3.ONE * .84
	pose = s.mode
	# 双熊动作精修（紧握摇杆/拍下按钮、搭档明确方向指路、获奖递到对方怀里的真实手爪接触）
	for i in 2:
		var a := actors[i]
		var dir := i * 2 - 1 # i=0 一二(-1 左侧), i=1 布布(+1 右侧)
		# 侧视时隐藏近侧（右侧 i=1）角色避免遮挡机台侧视图，左侧角色在背面也能自然退出
		a.visible = angle < .48 if play else true
		contacts[i].visible = false
		if not a.visible: continue
		a.reset_joints()
		var x: float = dir * (4.7 if play else (3.65 if s.home else 1.32))
		var z: float = .46 if play else 0.
		var base_y := -.05 + .018 * sin(age * 3. + i)
		var body_yaw := -dir * (.24 if play and s.player == i else .44)
		var head_rot := Vector3(5., -dir * 8., dir * 3. + 2. * sin(age * 2.8))
		var spine_rot := Vector3(2., 0., 0.)
		if play:
			var r = s.rig
			if i == s.player:
				# 操控熊：视线跟随爪头移动、右手真实紧握倾斜的摇杆红球、左手搭在拍键上随下爪按下
				var aim_look: float = clampf((r.axis().x - x) * 4.5, -24., 24.)
				var aim_pitch: float = clampf((2.2 - r.height) * 5., -8., 14.)
				head_rot = Vector3(aim_pitch, aim_look, -dir * 3.)
				spine_rot = Vector3(6., 0., 0.)
				a.position = Vector3(x, base_y, z)
				a.rotation.y = body_yaw
				a.bear.rotate_joint("Spine", spine_rot)
				a.bear.rotate_joint("Head", head_rot)
				var deck_pos: Vector3 = refs.pads[i].position
				var sp: Node3D = refs.stick_pivots[i]
				var ball_world: Vector3 = deck_pos + sp.position + sp.basis * Vector3(0., .31, 0.)
				var btn_world: Vector3 = deck_pos + refs.drop_buttons[i].position + Vector3(0., .07, 0.)
				hands._reach(a, "ArmR", "GripR", ball_world, .96)
				hands._reach(a, "ArmL", "GripL", btn_world, .95)
			else:
				# 搭档指路熊：瞄准期清晰指向偏左/偏右/往里/往外；对齐时举双手欢呼示意下爪；抓起运送时捧手紧张加油！
				var target_i: int = r.nearest(s.target)
				var delta: Vector2 = Rig.flat(r.pos[target_i]) - r.axis()
				var aligned: bool = delta.length() < .11 and r.phase == "aim"
				var active_lift: bool = r.phase in ["lower", "close", "lift", "carry"]
				if aligned:
					base_y += .06 * absf(sin(age * 9.))
					body_yaw = -dir * .52
					head_rot = Vector3(-4., -dir * 16., dir * 6. * sin(age * 7.))
				elif active_lift:
					spine_rot = Vector3(8., 0., 0.)
					head_rot = Vector3(-6. + clampf(2. - r.height, -1., 1.) * 8., -dir * 18., 0.)
				else:
					body_yaw = -dir * .56
					spine_rot = Vector3(5., 0., dir * 4.)
					head_rot = Vector3(4., -dir * 14. + clampf(delta.x * 12., -12., 12.), dir * 4.)
				a.position = Vector3(x, base_y, z)
				a.rotation.y = body_yaw
				a.bear.rotate_joint("Spine", spine_rot)
				a.bear.rotate_joint("Head", head_rot)
				var inner_arm := "ArmL" if i == 0 else "ArmR"
				var inner_grip := "GripL" if i == 0 else "GripR"
				var outer_arm := "ArmR" if i == 0 else "ArmL"
				var outer_grip := "GripR" if i == 0 else "GripL"
				if aligned:
					# 对齐：双手欢快抬起示意“就是这儿！快下爪！”
					var wave := .12 * sin(age * 10.)
					hands._reach(a, inner_arm, inner_grip, a.position + Vector3(-dir * .82, 1.66 + wave, .72), .94)
					hands._reach(a, outer_arm, outer_grip, a.position + Vector3(dir * .72, 1.62 - wave, .62), .94)
				elif active_lift:
					# 抓起提起与运送：双手捧在胸前仰望加油（不贴脸颊）
					var cheer := .06 * sin(age * 8.)
					hands._reach(a, inner_arm, inner_grip, a.position + Vector3(-dir * .46, 1.18 + cheer, .74), .92)
					hands._reach(a, outer_arm, outer_grip, a.position + Vector3(dir * .32, 1.16 + cheer, .72), .92)
				else:
					# 清晰按方向指路（伸向机台方向+结合点指节奏）
					var d3 := Vector3(delta.x, 0., delta.y).normalized() if delta.length() > .02 else Vector3(-dir, 0., 0.)
					var nudge := .15 * sin(age * 6.5)
					var guide_pt := Vector3(x - dir * .96, 1.38, z + .74) + d3 * (.48 + nudge)
					hands._reach(a, inner_arm, inner_grip, guide_pt, .94)
					hands._reach(a, outer_arm, outer_grip, a.position + Vector3(dir * .46, 1.02, .42), .85)
		elif s.home:
			# 家里毛绒挂件册：双熊微笑站立在展示墙两侧并微微抬手展示
			a.position = Vector3(x, base_y, z)
			a.rotation.y = -dir * .42
			a.bear.rotate_joint("Spine", spine_rot)
			a.bear.rotate_joint("Head", Vector3(3., -dir * 14., dir * 3. * sin(age * 2.2)))
			var inner_arm := "ArmL" if i == 0 else "ArmR"
			var inner_grip := "GripL" if i == 0 else "GripR"
			hands._reach(a, inner_arm, inner_grip, Vector3(x - dir * .78, 1.58 + .08 * sin(age * 3.2 + i), .56), .9)
		else:
			# 获奖 & 赠送模式：真实递到对方怀里的手爪接触与亲密对视！
			var giver: int = s.data.player
			var receiver: int = 1 - giver
			var is_giver := i == giver
			var plush_pos := Vector3(pass_pos, .9 + .16 * (1. - absf(pass_pos) / .68), .94)
			var gifted: bool = s.data.gift
			var arrived: bool = gifted and absf(pass_pos - ((receiver * 2 - 1) * .68)) < .18
			if gifted:
				if not is_giver:
					# 接收熊：身体微向对方前倾，双爪真正抱住挂件左右两侧紧贴怀里！
					x -= dir * .1
					base_y += .04 * absf(sin(age * 4.5)) if arrived else .02
					body_yaw = -dir * .52
					spine_rot = Vector3(6., 0., 0.)
					head_rot = Vector3(4., -dir * 22., -dir * 6. + 3. * sin(age * 3.))
					a.position = Vector3(x, base_y, z)
					a.rotation.y = body_yaw
					a.bear.rotate_joint("Spine", spine_rot)
					a.bear.rotate_joint("Head", head_rot)
					hands._reach(a, "ArmL", "GripL", plush_pos + Vector3(.32, -.02, -.06), .96)
					hands._reach(a, "ArmR", "GripR", plush_pos + Vector3(-.32, -.02, -.06), .96)
				else:
					# 赠送熊：前半段双手将挂件向前送至对方胸口，送达后微笑侧头挥手祝福
					x -= dir * (.08 if not arrived else .03)
					body_yaw = -dir * .56
					spine_rot = Vector3(8. if not arrived else 4., 0., 0.)
					head_rot = Vector3(2., -dir * 24., dir * 4. * sin(age * 2.5))
					a.position = Vector3(x, base_y, z)
					a.rotation.y = body_yaw
					a.bear.rotate_joint("Spine", spine_rot)
					a.bear.rotate_joint("Head", head_rot)
					if not arrived:
						hands._reach(a, "ArmL", "GripL", plush_pos + Vector3(.28, -.04, -.08), .95)
						hands._reach(a, "ArmR", "GripR", plush_pos + Vector3(-.28, -.04, -.08), .95)
					else:
						var inner_arm := "ArmL" if i == 0 else "ArmR"
						var inner_grip := "GripL" if i == 0 else "GripR"
						hands._reach(a, inner_arm, inner_grip, a.position + Vector3(-dir * .64, 1.46 + .1 * sin(age * 5.), .64), .9)
			else:
				# 刚抓到未送出：抓到者双手捧着挂件开心展示，搭档侧头欣喜凑近看
				if is_giver:
					body_yaw = -dir * .38
					head_rot = Vector3(3., -dir * 16., dir * 3.)
					a.position = Vector3(x, base_y, z)
					a.rotation.y = body_yaw
					a.bear.rotate_joint("Spine", Vector3(4., 0., 0.))
					a.bear.rotate_joint("Head", head_rot)
					hands._reach(a, "ArmL", "GripL", plush_pos + Vector3(.32, -.03, -.06), .95)
					hands._reach(a, "ArmR", "GripR", plush_pos + Vector3(-.32, -.03, -.06), .95)
				else:
					body_yaw = -dir * .52
					head_rot = Vector3(4., -dir * 22., -dir * 5. * sin(age * 3.))
					a.position = Vector3(x, base_y, z)
					a.rotation.y = body_yaw
					a.bear.rotate_joint("Spine", Vector3(5., 0., 0.))
					a.bear.rotate_joint("Head", head_rot)
					var inner_arm := "ArmL" if i == 0 else "ArmR"
					var inner_grip := "GripL" if i == 0 else "GripR"
					hands._reach(a, inner_arm, inner_grip, a.position + Vector3(-dir * .68, 1.44 + .09 * sin(age * 5.), .64), .92)
