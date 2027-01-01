extends "res://scripts/morning/park/visit.gd"
## 3D swimming hall viewport, real breaststroke/treading/wall-rest skeletal animation,
## waterline bobbing, reusable splash/bubble emission, and dual follow cameras.

const Pool = preload("res://scripts/morning/swim/pool.gd")
const Hall = preload("res://scripts/morning/swim/hall.gd")
const BEAR_SCALE := 0.58

var hall := Hall.new()
var s
var cam_eye := Vector3(-3.5, 4.0, 9.0)
var cam_aim := Vector3(1.5, 0.4, 0.0)
var cam_ready := false
var bubble_accum := [0.0, 0.0]
var ripple_uniforms := [Vector4(-99.0, 0.0, 0.0, 0.0), Vector4(-99.0, 0.0, 0.0, 0.0)]

func build(c, event) -> void:
	s = event
	photo_kind = "swim"
	setup(c.life, hall, hall)
	hall.install_swimwear(actors, s.data.caps, s.data.goggles)
	for i in 2:
		actors[i].scale = Vector3.ONE * BEAR_SCALE
		contacts[i].visible = false
	camera.fov = 38.0
	camera.far = 95.0
	refresh(0.0)

func _pose_deck(i: int) -> void:
	var a := actors[i]
	var b := a.bear
	a.reset_joints()
	var side := -1.0 if i == 0 else 1.0
	# Stand side-by-side on the sunlit poolside deck clear of the x=1.35 ladder, framed by bench & towels!
	a.position = Vector3(3.35 + side * 0.88, 0.22, -5.15)
	a.rotation = Vector3(0.0, -side * 0.18, 0.0)
	var bob := sin(age * 3.0 + i * 1.1)
	b.rotate_joint("Spine", Vector3(2.0 + bob * 1.5, 0.0, 0.0))
	var head_yaw := -side * 10.0 + (8.0 * sin(age * 2.2) if s.stage == "intro" else 0.0)
	if s.stage == "gear" and i == s.gear_who:
		a.position.z = -4.92
		head_yaw = 14.0 * sin(age * 2.8)
	b.rotate_joint("Head", Vector3(3.0, head_yaw, side * 3.0))
	if s.stage == "intro" and i == 0:
		# Yier waves cheerfully inviting Bubu to swim
		b.rotate_joint("ArmR", Vector3(-62.0 + 14.0 * sin(age * 6.5), 24.0, 16.0))
		b.rotate_joint("ArmL", Vector3(-10.0, -8.0, 0.0))
	elif s.stage == "gear" and i == s.gear_who:
		# Selected bear proudly touches their new swim cap / goggles!
		b.rotate_joint("ArmR", Vector3(-86.0, 18.0, 26.0))
		b.rotate_joint("ArmL", Vector3(-18.0, -10.0, 0.0))
	else:
		b.rotate_joint("ArmL", Vector3(-14.0 + bob * 4.0, -8.0, 0.0))
		b.rotate_joint("ArmR", Vector3(-14.0 - bob * 4.0, 8.0, 0.0))

func _pose_wall(i: int, sw) -> void:
	var a := actors[i]
	var b := a.bear
	a.reset_joints()
	var facing := 1.0 if sw.wall_side < 0 else -1.0
	var bob := 0.025 * sin(age * 2.7 + i * 1.3)
	# Vertical relaxed float holding the pool coping edge (waterline right around chest/shoulders)
	var wall_x := 0.48 if sw.wall_side < 0 else 24.52
	a.position = Vector3(wall_x, -0.58 + bob, sw.z)
	var yaw := PI * 0.5 if facing > 0.0 else -PI * 0.5
	# Turn slightly toward partner for warm poolside chatting / photo / towel pass!
	var toward_other := -0.38 if i == 0 else 0.38
	a.rotation = Vector3(0.0, yaw + facing * toward_other, 0.0)
	b.rotate_joint("Spine", Vector3(-6.0 + 2.0 * sin(age * 2.5 + i), 0.0, 0.0))
	var head_yaw := (20.0 if i == 0 else -20.0) * facing
	b.rotate_joint("Head", Vector3(4.0, head_yaw, 3.0 * sin(age * 2.2 + i)))
	# Gentle dangling kicks underwater
	for side_s in ["L", "R"]:
		var k_sgn := 1.0 if side_s == "L" else -1.0
		var swing := 14.0 * sin(age * 3.2 + i + k_sgn * 1.4)
		b.bend_leg(side_s, 18.0 + swing * 0.5, 22.0 + absf(swing) * 0.4)
	# Hands resting on pool coping edge (or handing/receiving warm rolled towel!)
	if s.towel_timer > 0.0:
		var inner := "L" if (i == 0 and facing > 0.0) or (i == 1 and facing < 0.0) else "R"
		var outer := "R" if inner == "L" else "L"
		b.rotate_joint("Arm" + inner, Vector3(-68.0, 22.0 if inner == "L" else -22.0, 0.0))
		b.rotate_joint("Arm" + outer, Vector3(-34.0, 0.0, 0.0))
	else:
		# Rest paws on coping rim behind/beside while chatting
		b.rotate_joint("ArmL", Vector3(-36.0, -28.0, -14.0))
		b.rotate_joint("ArmR", Vector3(-36.0, 28.0, 14.0))

func _pose_water(i: int, sw, dt: float) -> void:
	var a := actors[i]
	var b := a.bear
	a.reset_joints()
	var dir := float(sw.dir)
	var yaw := PI * 0.5 if dir > 0.0 else -PI * 0.5
	var c: float = sw.cycle
	var speed_norm := clampf(absf(sw.vx) / 2.6, 0.0, 1.0)

	if sw.treading or sw.waiting:
		# Upright treading water: waterline cleanly at shoulders, face turns toward partner!
		var bob := 0.042 * sin(age * 4.4 + i * 1.4)
		var other = s.swimmers[1 - i]
		var to_other := Vector3(other.x - sw.x, 0.0, other.z - sw.z)
		var look_yaw := atan2(to_other.x, to_other.z) if to_other.length() > 0.1 else yaw
		a.position = Vector3(sw.x, -0.60 + bob, sw.z)
		a.rotation = Vector3(0.06, look_yaw, 0.0)
		b.rotate_joint("Spine", Vector3(6.0, 0.0, 0.0))
		b.rotate_joint("Head", Vector3(-6.0, 6.0 * sin(age * 2.5), 4.0 * sin(age * 3.0)))
		var tread_arm := 26.0 * sin(age * 5.2 + i)
		if sw.waiting:
			# Wave one paw high above waterline to call partner over!
			b.rotate_joint("ArmR", Vector3(-118.0 + 18.0 * sin(age * 8.5), 20.0, 24.0))
			b.rotate_joint("ArmL", Vector3(-32.0, -34.0 + tread_arm * 0.5, -24.0))
		else:
			b.rotate_joint("ArmL", Vector3(-30.0, -36.0 + tread_arm, -20.0))
			b.rotate_joint("ArmR", Vector3(-30.0,  36.0 - tread_arm,  20.0))
		for side_s in ["L", "R"]:
			var k_sgn := 1.0 if side_s == "L" else -1.0
			var k_wave := sin(age * 5.8 + i + k_sgn * 1.57)
			b.bend_leg(side_s, 32.0 + 18.0 * k_wave, 48.0 + 22.0 * maxf(0.0, -k_wave))
		return

	# Breaststroke & streamline glide skeletal articulation!
	var body_pitch := 1.16 # Horizontal prone swimming
	var head_lift := -62.0 # Counter-tilt head upward so cute face & goggles stay clearly visible at waterline
	var waterline_y := -0.24
	var arm_pitch := -145.0
	var arm_spread := 8.0
	var hip_bend := 8.0
	var knee_bend := 10.0
	var leg_splay := 4.0

	if sw.push_glide > 0.0:
		# Sleek wall push-off streamline glide (arms straight overhead, legs straight together)
		body_pitch = 1.24
		head_lift = -56.0
		waterline_y = -0.28
		arm_pitch = -164.0
		arm_spread = 5.0
		hip_bend = 6.0
		knee_bend = 8.0
	elif sw.stroking or speed_norm > 0.15:
		if c < 0.30:
			var u := c / 0.30
			var s_u := sin(u * PI)
			body_pitch = lerpf(1.16, 0.84, s_u)
			waterline_y = lerpf(-0.26, -0.10, s_u) # Head & shoulders lift cleanly out of waterline for breath!
			head_lift = lerpf(-58.0, -72.0, s_u)
			arm_pitch = lerpf(-155.0, -76.0, u)
			arm_spread = 14.0 + 70.0 * s_u
			hip_bend = 10.0
			knee_bend = 12.0
		elif c < 0.56:
			var u := (c - 0.30) / 0.26
			body_pitch = lerpf(0.94, 1.12, u)
			waterline_y = lerpf(-0.14, -0.25, u)
			head_lift = lerpf(-66.0, -58.0, u)
			arm_pitch = lerpf(-76.0, -112.0, u)
			arm_spread = lerpf(38.0, 10.0, u)
			hip_bend = lerpf(12.0, 76.0, u)
			knee_bend = lerpf(14.0, 98.0, u)
			leg_splay = lerpf(6.0, 36.0, u)
		elif c < 0.80:
			var u := (c - 0.56) / 0.24
			var snap := smoothstep(0.0, 1.0, u)
			body_pitch = lerpf(1.12, 1.22, snap)
			waterline_y = lerpf(-0.25, -0.28, snap)
			head_lift = -58.0
			arm_pitch = lerpf(-112.0, -162.0, snap)
			arm_spread = lerpf(10.0, 5.0, snap)
			hip_bend = lerpf(76.0, 6.0, snap)
			knee_bend = lerpf(98.0, 8.0, snap)
			leg_splay = lerpf(36.0, 4.0, snap)
			bubble_accum[i] += dt
			if bubble_accum[i] >= 0.045:
				bubble_accum[i] = 0.0
				var bx: float = float(sw.x) - dir * (0.58 + 0.14 * sin(age * 17.0))
				var bz: float = float(sw.z) + 0.16 * sin(age * 23.0 + i * 2.0)
				hall.spawn_bubble(Vector3(bx, -0.22, bz), Vector3(-dir * 0.9, 0.25, 0.12 * cos(age * 19.0)), 0.68)
		else:
			var u := (c - 0.80) / 0.20
			body_pitch = lerpf(1.22, 1.16, u)
			waterline_y = -0.26 + 0.02 * sin(u * PI)
			head_lift = -58.0
			arm_pitch = -160.0
			arm_spread = 6.0
			hip_bend = 6.0
			knee_bend = 8.0

	# Blend smoothly toward gentler upright float when coasting slowly
	var roll_lat := clampf(sw.vz * 0.16 * dir, -0.22, 0.22)
	a.position = Vector3(sw.x, waterline_y, sw.z)
	a.rotation = Vector3(0.0, yaw, 0.0)
	a.rotate_object_local(Vector3.RIGHT, body_pitch)
	a.rotate_object_local(Vector3.BACK, roll_lat)

	b.rotate_joint("Spine", Vector3(6.0, 0.0, 0.0))
	b.rotate_joint("Head", Vector3(head_lift, 0.0, 0.0))
	b.rotate_joint("ArmL", Vector3(arm_pitch, -arm_spread, -arm_spread * 0.35))
	b.rotate_joint("ArmR", Vector3(arm_pitch,  arm_spread,  arm_spread * 0.35))
	# Hip & knee independent frog-kick hinges + outward thigh splay
	b.rotate_joint("LegL", Vector3(-hip_bend, -leg_splay * 0.45, -leg_splay))
	b.rotate_joint("KneeL", Vector3(knee_bend, 0.0, 0.0))
	b.rotate_joint("LegR", Vector3(-hip_bend,  leg_splay * 0.45,  leg_splay))
	b.rotate_joint("KneeR", Vector3(knee_bend, 0.0, 0.0))

func _update_towel_and_heart() -> void:
	var show_towel: bool = s.towel_timer > 0.0
	hall.held_towel.visible = show_towel
	if show_towel:
		var g_idx: int = s.towel_giver
		var r_idx: int = 1 - g_idx
		var p_from := actors[g_idx].position + Vector3(0.32, 0.88, 0.0)
		var p_to := actors[r_idx].position + Vector3(0.32, 0.88, 0.0)
		var u := clampf(1.0 - (s.towel_timer / 2.6), 0.0, 1.0)
		var arc := smoothstep(0.0, 0.45, u)
		hall.held_towel.position = p_from.lerp(p_to, arc) + Vector3(0.0, 0.22 * sin(arc * PI), 0.0)
		var tmat: StandardMaterial3D = hall.held_towel.material_override
		if tmat:
			tmat.albedo_color = Color(Pool.CAP_HEX[s.data.caps[g_idx]])
		hall.heart_badge.visible = true
		hall.heart_badge.position = p_from.lerp(p_to, 0.5) + Vector3(0.0, 1.05 + 0.08 * sin(age * 6.0), 0.0)
	else:
		hall.heart_badge.visible = false

func _update_camera(dt: float) -> void:
	var target_eye: Vector3
	var target_aim: Vector3
	var lead = s.swimmers[s.active]
	var other = s.swimmers[1 - s.active]
	var mid_x: float = (float(lead.x) + float(other.x)) * 0.5
	var mid_z: float = (float(lead.z) + float(other.z)) * 0.5
	var spread: float = absf(float(lead.x) - float(other.x))

	match s.stage:
		"intro":
			# Bright wide panoramic shot: both bears smiling in swimwear by poolside bench + sunlit 25 m pool extending right!
			target_aim = Vector3(6.2, 0.72, -1.65)
			target_eye = Vector3(-0.6, 3.25, 6.3)
		"gear":
			# Front-facing full-body poolside portrait showing both bears head-to-toe (swim caps, ear holes, goggles & striped swimsuits!)
			target_aim = Vector3(3.35, 1.05, -5.10)
			target_eye = Vector3(3.35, 1.48, -0.75)
		"edge", "countdown", "race_result":
			var end_x := 0.55 if lead.wall_side < 0 else 24.45
			var sign_x := 1.0 if lead.wall_side < 0 else -1.0
			if s.view == 1:
				target_aim = Vector3(end_x, 0.32, 0.0)
				target_eye = Vector3(end_x + sign_x * 4.1, 1.45, 3.45)
			else:
				target_aim = Vector3(end_x + sign_x * 0.85, 0.25, 0.0)
				target_eye = Vector3(end_x + sign_x * 4.8, 3.05, 5.45)
		_:
			# Active swimming or 25 m race
			if s.view == 0:
				# Elevated dual-lane camera: frames both bears, T-lines, buoys & breaststroke kicks cleanly!
				var focus_x := clampf(lerpf(lead.x, mid_x, 0.45), 2.2, 22.8)
				var zoom_out := clampf(spread * 0.32, 0.0, 3.6)
				target_aim = Vector3(focus_x + float(lead.dir) * 0.7, -0.10, mid_z * 0.30)
				target_eye = Vector3(focus_x - float(lead.dir) * 1.4, 4.45 + zoom_out * 0.40, 7.05 + zoom_out * 0.68)
			else:
				# Waterline close-up front-side angle: sees goggles, ear-safe cap, breath lift & kicks without near-bear occlusion!
				var focus_x := clampf(lead.x + float(lead.dir) * 0.35, 1.6, 23.4)
				target_aim = Vector3(focus_x, 0.14, -0.05)
				target_eye = Vector3(focus_x + float(lead.dir) * 2.5, 1.32, 5.55)

	if not cam_ready or dt <= 0.0:
		cam_eye = target_eye
		cam_aim = target_aim
		cam_ready = true
	else:
		var blend := 1.0 - exp(-dt * 4.8)
		cam_eye = cam_eye.lerp(target_eye, blend)
		cam_aim = cam_aim.lerp(target_aim, blend)
	camera.look_at_from_position(cam_eye, cam_aim)

func refresh(dt: float) -> void:
	age += dt
	flash = maxf(0.0, flash - dt)
	hall.sync_swimwear(s.data.caps, s.data.goggles)

	# Drain ripple events spawned by physics strokes / wall push-offs / kick boosts
	while not s.ripple_events.is_empty():
		var ev: Array = s.ripple_events.pop_front()
		var w_idx: int = ev[0]
		hall.spawn_ripple(ev[1], ev[2], ev[3])
		ripple_uniforms[w_idx] = Vector4(ev[1], ev[2], 0.15, ev[3])

	for i in 2:
		var ru: Vector4 = ripple_uniforms[i]
		if ru.w > 0.001:
			ru.z += dt * 1.65
			ru.w = maxf(0.0, ru.w - dt * 1.15)
			ripple_uniforms[i] = ru

	# Update water shader parameters
	if hall.water_mat:
		hall.water_mat.set_shader_parameter("clock", age)
		var sw0 = s.swimmers[0]
		var sw1 = s.swimmers[1]
		hall.water_mat.set_shader_parameter("bear0", Vector4(sw0.x, sw0.z, sw0.activity if sw0.in_water else 0.0, sw0.cycle))
		hall.water_mat.set_shader_parameter("bear1", Vector4(sw1.x, sw1.z, sw1.activity if sw1.in_water else 0.0, sw1.cycle))
		hall.water_mat.set_shader_parameter("ripple0", ripple_uniforms[0])
		hall.water_mat.set_shader_parameter("ripple1", ripple_uniforms[1])

	# Update scoreboard text dynamically during race
	if hall.score_label:
		if s.stage == "race":
			hall.score_label.text = "25M 友谊赛  %05.2f\"" % s.race_clock
		elif s.stage == "countdown":
			hall.score_label.text = "准备出发  ·  %d" % maxi(1, ceili(s.race_countdown))
		elif s.stage == "race_result":
			hall.score_label.text = "一二 %.2f\"  ·  布布 %.2f\"" % [s.swimmers[0].finish_time, s.swimmers[1].finish_time]
		else:
			hall.score_label.text = "松果恒温游泳馆 · 25M"

	# Pose both bears
	for i in 2:
		var sw = s.swimmers[i]
		if not sw.in_water:
			_pose_deck(i)
		elif sw.at_wall:
			_pose_wall(i, sw)
		else:
			_pose_water(i, sw, dt)

	_update_towel_and_heart()
	hall.tick_fx(dt)
	_update_camera(dt)
