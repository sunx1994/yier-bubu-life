extends "res://scripts/morning/park/visit.gd"
const Toy = preload("res://scripts/morning/hobbies/toy.gd")
const Host = preload("res://scripts/morning/nightlife/host.gd")
var room := Toy.new()
var host := Host.new()
var live_props := Node3D.new()
var birds := []
var boxes := []
var lamps := []
var sparkles := []
var bag := Toy.new()
var podium := Toy.new()
var heart:Label3D
var s
var last_angle := 0.
var pom_angle := 0.
var pom_vel := 0.

func build(c,event) -> void:
	s = event
	setup(c.life,room,room)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.52
	camera.look_at_from_position(Vector3(1.44,5.13,11.1),Vector3(1.44,1.93,1.1))
	room.lettering = c.face
	heart = room.label("♥",0,3.4,.8,.48,"ff6472")
	# 背景壁板、暖色遮棚与柔和珠灯
	room.pad(0,2,-3,24,12,.4,.12,"71b7ae")
	for i in range(-5,10):
		room.pad(i*.91,2,-2.72,.886,9,.16,.065,"87c7b9")
		room.pad(i*.91,3.65,-2.19,.91,1.5,1.25,.26,"fff3cf" if i%2==0 else "ff926d")
		room.ball(i*.91,2.91,-1.54,.112,.112,.112,"fff4bb")
	room.pad(0,1.36,-1.55,14,1.7,.7,.32,"ef9768")
	for i in range(-4,8):
		room.pad(i*1.21,1.52,-1.19,1.2,1.,.42,.21,"ffb680")
	# 暖木桌面与薄荷桌垫
	room.pad(0,.81,2.55,18,.46,3.74,.15,"b77249")
	room.pad(0,1.,2.55,18,.158,3.8,.075,"ffe1aa")
	room.pad(0,1.086,2.11,6.2,.043,2.42,.02,"82c5b6")
	# 鹿鸣（复用 KTV host.gd 不改动共享源码，在本地外挂直播耳麦与直播桌陈设）
	room.add_child(host)
	host.dress(false)
	host.position = Vector3(-1.38,.34,-.1)
	host.scale = Vector3.ONE*1.08
	host.rotation.y = .26
	_attach_live_props(c.face)
	# 三款小鸡手办 + 三只可开盖卷封条盲盒
	for i in 3:
		var bird := Toy.new()
		room.add_child(bird)
		bird.bird(i)
		birds.append(bird)
		var box := Toy.new()
		room.add_child(box)
		box.carton(c.face,i)
		boxes.append(box)
	# 发光展示转盘 / 集齐小舞台（低配 Mac 仅用自发光灯珠，不额外新增 Light3D）
	room.add_child(podium)
	podium.rod(Vector3.ZERO,Vector3.UP*.175,1.04,"bb5e42")
	podium.rod(Vector3.UP*.175,Vector3.UP*.255,1.08,"ffdf9e")
	podium.rod(Vector3.UP*.255,Vector3.UP*.27,.86,"fff3d4")
	for j in 13:
		var a := (j-6)*.24
		var bulb := podium.ball(sin(a)*1.04,.096,cos(a)*1.04,.076,.076,.076,"fff2a9")
		podium.glow(bulb,"ffd25f",1.25)
		lamps.append(bulb)
	# 磨砂内袋
	room.add_child(bag)
	bag.pouch(c.face)
	# 揭晓/击掌庆祝微星粒子（轻量复用球体，不增光源）
	var smat := room.fresh_mat("ffe37a",.25,"ffcf55",1.2)
	for j in 6:
		var sp := room.ball(0,0,0,.1,.1,.1,"ffe37a")
		sp.material_override = smat
		sp.visible = false
		sparkles.append(sp)
	refresh(0.)

func _attach_live_props(font:Font) -> void:
	# 鹿鸣外挂主播小耳麦（挂在 host.face，不改共享 host.gd）
	var headset := Toy.new()
	host.face.add_child(headset)
	headset.rod(Vector3(-.88,.1,.02),Vector3(-.88,-.18,.26),.036,"3d3452")
	headset.ball(-.9,.04,.04,.16,.24,.18,"52466e")
	headset.rod(Vector3(-.84,-.15,.22),Vector3(-.22,-.26,.78),.026,"4d4366")
	headset.ball(-.2,-.26,.8,.09,.07,.08,"ff7998")
	# 直播桌专属陈设（环形补光小灯 + 迷你展示小盒 + 台签），仅在 live 阶段可见
	room.add_child(live_props)
	var kit := Toy.new()
	live_props.add_child(kit)
	kit.lettering = font
	# 左侧桌面迷你环形补光灯（用光滑 TorusMesh 圆环，替代离散圆珠）
	kit.rod(Vector3(-2.65,1.08,1.55),Vector3(-2.65,1.98,1.55),.03,"48435a")
	kit.rod(Vector3(-2.65,1.08,1.55),Vector3(-2.65,1.14,1.55),.22,"5d5672")
	var torus := TorusMesh.new()
	torus.inner_radius = .21
	torus.outer_radius = .28
	torus.rings = 24
	torus.ring_segments = 12
	var ring_mi := MeshInstance3D.new()
	ring_mi.mesh = torus
	ring_mi.position = Vector3(-2.65,2.24,1.58)
	ring_mi.rotation.x = PI*.5
	ring_mi.material_override = kit.fresh_mat("fff7df",.18,"ffe6a8",1.15)
	kit.add_child(ring_mi)
	# 桌面左前「小鸡的一天」立牌
	kit.pad(-1.42,1.26,2.38,1.24,.34,.08,.03,"fff3d4")
	kit.pad(-1.42,1.1,2.38,1.28,.07,.18,.02,"c9704c")
	kit.label("小鸡的一天",-1.42,1.26,2.44,.145,"9e4b3c")
	# 右后角落两只带奶油盖与问号标的小装饰盲盒，营造真实直播间氛围
	for m in 2:
		var mb := Toy.new()
		kit.add_child(mb)
		mb.lettering = font
		mb.position = Vector3(2.58+m*.42,1.09,1.18+m*.36)
		mb.rotation.y = -.35 + m*.48
		mb.scale = Vector3.ONE*.46
		mb.carton(font,m)
		mb.set_carton_open(0.,0.,false)

func refresh(dt:float) -> void:
	age += dt
	var live:bool = s.stage=="live"
	var shelf:bool = s.stage=="shelf"
	var loose:bool = s.stage in ["bag","peek"]
	var choosing:bool = s.stage=="choose"
	var shaking:bool = choosing and s.shake > .02
	var tearing:bool = s.stage=="seal"
	var pulling:bool = s.stage=="bag"
	var peeking:bool = s.stage=="peek"
	var prized:bool = s.stage=="prize"
	# 识别揭晓后的 4 种情感反应（完全依赖既有公开字段，不改动 collection.gd）
	var note_s:String = s.note if s.time_left > 0. else ""
	var react_correct:bool = prized and note_s.contains("猜对")
	var react_wrong:bool = prized and note_s.contains("猜错")
	var react_wish:bool = prized and note_s.contains("看了好久")
	var react_gift:bool = (prized or shelf) and note_s.contains("谢谢一二") and s.time_left > .4
	var gift_t:float = clampf((4. - s.time_left)/1.4,0.,1.) if react_gift else 0.
	# 飘浮爱心（心愿标记 / 心愿开出 / 送礼给布布）
	var show_heart:bool = (s.time_left > 1.8 and live and s.focus == s.data.wish) or (react_wish and s.time_left > 1.2) or (react_gift and s.time_left > 1.4)
	heart.visible = show_heart
	if show_heart:
		var float_t := clampf((4. - s.time_left)/2.2,0.,1.)
		heart.position = Vector3(-.2 if live else (.18 if react_gift else 0.),2.85 + .45*float_t,.95)
		heart.scale = Vector3.ONE*(.85 + .25*sin(float_t*PI))
	# 直播间鹿鸣与陈设
	host.visible = live
	live_props.visible = live
	if live:
		host.greet(age,.75 if absf(s.turn - s.angle) > .05 else .45)
		host.face.rotation.y += .18 if s.focus == s.data.wish else .08*sin(age*1.4)
	# 双熊动作精修（摇盒贴耳倾听、手撕封条、提拉内袋、猜对击掌、猜错挠头、拆中心愿、递接礼物）
	var box_pos_shake := Vector3(-.08,1.46,1.72)
	var shake_wave:float = sin(age*26.)*s.shake if shaking else 0.
	if shaking:
		box_pos_shake.x += shake_wave*.18
		box_pos_shake.y += absf(shake_wave)*.06
	for i in 2:
		var a := actors[i]
		a.visible = not live
		contacts[i].visible = false
		if live: continue
		var side := 2*i-1 # i=0 一二(-1), i=1 布布(+1)
		a.reset_joints()
		var base_x := side*(1.52 if shelf else 1.38)
		var base_y := (.4 if shelf else .26) + .022*sin(age*3.+i)
		var base_z := -.18 if shelf else -.16
		var body_yaw := -side*.2
		var head_pitch := 5.
		var head_yaw := -side*7.
		var head_roll := side*2.*sin(age*2.)
		var spine_rot := Vector3(3.,0.,0.)
		var reach_l := Vector3(base_x+.42,1.22+.03*sin(age*3.5+i),.96)
		var reach_r := Vector3(base_x-.42,1.22+.03*sin(age*3.5+i),.96)
		if shaking:
			if i == 0:
				# 一二双手捧着盲盒举到中间偏布布侧摇晃
				base_x = -1.18
				body_yaw = .34
				head_yaw = 14. + shake_wave*10.
				head_pitch = 2.
				reach_l = box_pos_shake + Vector3(.38,-.06,-.04)
				reach_r = box_pos_shake + Vector3(-.42,-.1,.02)
			else:
				# 布布身体明显向左倾斜、侧耳紧贴盲盒认真听声、眼神跟着盒子晃动
				base_x = 1.06
				body_yaw = -.52
				spine_rot = Vector3(7.,0.,12.*s.shake)
				head_pitch = 8.
				head_yaw = -28. + shake_wave*8.
				head_roll = 18.*s.shake
				reach_r = Vector3(base_x-.52,1.38+.08*s.shake,1.1)
				reach_l = Vector3(base_x+.36,1.18,.88)
		elif tearing:
			if i == 0:
				# 一二左手按盒、右手跟着封条卷向右拉动
				body_yaw = .26
				head_pitch = 10.
				head_yaw = 10. + s.progress*12.
				reach_r = Vector3(-.56,1.62,1.58)
				reach_l = Vector3(-.54 + 1.12*s.progress,1.98,2.1)
			else:
				# 布布前倾好奇盯着封条撕开
				body_yaw = -.34
				spine_rot = Vector3(7.,0.,5.)
				head_pitch = 11.
				head_yaw = -20. + s.progress*10.
				reach_r = Vector3(base_x-.44,1.3,.98)
		elif pulling:
			if i == 0:
				# 一二双手随 progress 向上轻提内袋
				body_yaw = .24
				head_pitch = 6. - s.progress*8.
				head_yaw = 12.
				var lift_y:float = 1.5 + s.progress*.56
				reach_l = Vector3(.42,lift_y,1.62)
				reach_r = Vector3(-.42,lift_y,1.62)
			else:
				# 布布双手捧在胸前期待，视线随露出的帽顶上抬
				body_yaw = -.32
				head_pitch = 7. - s.progress*10.
				head_yaw = -18.
				reach_r = Vector3(base_x-.36,1.42+.18*s.progress,1.02)
				reach_l = Vector3(base_x+.24,1.38+.14*s.progress,1.0)
		elif peeking:
			# 露一角瞬间：双熊惊喜轻弹、视线聚焦袋口
			base_y += .06*absf(sin(age*10.+i))
			body_yaw = -side*.3
			head_pitch = -4.
			head_yaw = -side*18.
			reach_l = Vector3(base_x+.44,1.52,.98)
			reach_r = Vector3(base_x-.44,1.52,.98)
		elif react_gift:
			# 赠送给布布：一二双手前递，布布惊喜迎上接过礼物
			var pass_curve := sin(gift_t*PI)
			if i == 0:
				base_x = -1.24 + .12*pass_curve
				body_yaw = .38
				head_yaw = 24.
				head_pitch = 3.
				reach_l = Vector3(.28*pass_curve,1.48+.14*pass_curve,1.32)
				reach_r = Vector3(-.36+.35*pass_curve,1.45+.12*pass_curve,1.32)
			else:
				base_x = 1.24 - .12*pass_curve
				body_yaw = -.4
				head_yaw = -26.
				head_pitch = 4. + 6.*sin(gift_t*TAU)
				reach_r = Vector3(.18 + .35*(1.-pass_curve),1.48+.16*pass_curve,1.32)
				reach_l = Vector3(.76 - .18*pass_curve,1.42+.14*pass_curve,1.25)
		elif react_correct and s.age < 2.2:
			# 猜对击掌庆祝：双熊开心跃起对视，内侧手抬至头间可见高度击掌并外侧手欢呼挥起
			var clap := sin(minf(1.,s.age/1.25)*PI)
			base_x = side*(1.56 - .08*clap)
			base_y += .22*clap
			body_yaw = -side*(.22 + .34*clap)
			head_yaw = -side*(10. + 24.*clap)
			head_pitch = -8.*clap
			if i == 0:
				reach_l = Vector3(-.18*clap + (1.-clap)*(base_x+.42),1.72 + .82*clap,1.38)
				reach_r = Vector3(base_x-.52,1.65+.42*clap,.95)
			else:
				reach_r = Vector3(.18*clap + (1.-clap)*(base_x-.42),1.72 + .82*clap,1.38)
				reach_l = Vector3(base_x+.52,1.65+.42*clap,.95)
		elif react_wrong and s.age < 2.4:
			# 猜错害羞：布布挠头害羞笑，一二转头挥手安慰
			if i == 1:
				body_yaw = -.32
				head_yaw = -20.
				head_roll = -14. - 4.*sin(age*5.)
				head_pitch = 6.
				reach_l = Vector3(base_x+.32,2.08+.06*sin(age*9.),.62)
			else:
				body_yaw = .34
				head_yaw = 24.
				head_pitch = -2.
				reach_l = Vector3(base_x+.56,1.65+.14*sin(age*8.),1.04)
		elif react_wish and s.age < 2.2:
			# 拆中心愿款：双熊激动欢呼挥手
			var joy := absf(sin(age*7.5+i*.5))
			base_y += .09*joy
			body_yaw = -side*.26
			head_yaw = -side*14.
			head_pitch = -6.*joy
			reach_l = Vector3(base_x+.48,1.72+.22*joy,.96)
			reach_r = Vector3(base_x-.48,1.72+.22*joy,.96)
		elif prized and s.age < 1.1:
			# 普通拆出惊喜抬头欢呼
			var pop_t := sin(s.age*PI/1.1)
			base_y += .06*pop_t
			if i == 0: reach_l += Vector3(.45,.58,0.)*pop_t
			else: reach_r += Vector3(-.45,.58,0.)*pop_t
		a.position = Vector3(base_x,base_y,base_z)
		a.rotation.y = body_yaw
		a.bear.rotate_joint("Spine",spine_rot)
		a.bear.rotate_joint("Head",Vector3(head_pitch,head_yaw,head_roll))
		hands._reach(a,"ArmL","GripL",reach_l,.88)
		hands._reach(a,"ArmR","GripR",reach_r,.88)
	# 展示转盘 / 集齐小舞台灯珠
	var pedestal:bool = live or (shelf and s.data.owned.min()>0)
	podium.visible = pedestal
	podium.position = Vector3(1.25 if live else 0.,1.11,1.55)
	for j in lamps.size():
		if live:
			lamps[j].visible = true
		elif s.data.lit:
			lamps[j].visible = sin(age*5. + j*.55) > -.38
		else:
			lamps[j].visible = false
	# 计算睡帽鸡毛球柔和回弹物理（弹簧阻尼跟随转盘转动与摇摆）
	var d_ang:float = s.angle - last_angle
	last_angle = s.angle
	var safe_dt := maxf(.001,dt)
	if dt > 0.:
		var ang_vel := clampf(d_ang/safe_dt,-12.,12.)
		var force := -pom_angle*42. - pom_vel*6.5 - ang_vel*1.8 + sin(age*3.2)*.35
		pom_vel += force*minf(dt,.05)
		pom_angle = clampf(pom_angle + pom_vel*minf(dt,.05),-.42,.42)
	# 更新 3 只小鸡手办位置、揭晓弹跳、背面展示与微动画
	var bag_open := clampf((s.progress - .36)/.64,0.,1.) if pulling else (1. if peeking else 0.)
	for i in 3:
		var toy:Toy = birds[i]
		var on_shelf:bool = shelf and (s.data.items & (1<<i))!=0
		var is_pending_peek:bool = loose and i == s.data.pending and (peeking or s.progress > .38)
		toy.visible = on_shelf or (i == s.focus and (s.stage in ["live","prize"] or (shelf and s.data.owned[i]>0))) or is_pending_peek
		var slot:int = i - 1
		if shelf and s.data.center >= 0:
			if i == s.data.center: slot = 0
			elif i == 1: slot = s.data.center - 1
		var size_factor := 1.28 if live else ((.96 if slot == 0 else .84) if shelf else 1.06)
		var sx := size_factor
		var sy := size_factor
		var px:float = 1.25 if live else (slot*1.92 if shelf else 0.)
		var py := 1.115 + (.26 if pedestal and (live or slot == 0) else 0.)
		var pz := 1.55 if live else (2.14 if (shelf and slot != 0) else (2.06 if (prized and react_correct) else 1.78))
		if prized and i == s.focus:
			# 揭晓瞬间弹性跳上底座（squash & stretch）
			var hop_t := clampf(s.age/.68,0.,1.)
			var hop := absf(sin(hop_t*PI))
			py += .48*hop + .12*absf(sin(clampf((s.age-.68)/.35,0.,1.)*PI))
			var stretch := .14*sin(hop_t*TAU)
			sy *= 1. + stretch
			sx *= 1. - stretch*.5
			if react_gift:
				px += .55*sin(gift_t*PI)
				py += .22*sin(gift_t*PI)
		elif is_pending_peek:
			# 抽袋先露标志一角（麦霸鸡露粉话筒+呆毛 / 草莓鸡露绿萼叶+草莓帽 / 睡帽鸡露蓝睡帽+毛球），未揭晓前藏在袋内绝不露馅
			var emerge := (.48 + .42*bag_open) if pulling else (.94 + .06*sin(age*14.))
			var extra_y := .18 if i == 0 else (.04 if i == 2 else 0.)
			py = .66 + .52*emerge + extra_y
			pz = 1.92
			sx *= .96
			sy *= .96
		toy.scale = Vector3(sx,sy,sx)
		toy.position = Vector3(px,py,pz)
		var rot_y:float = (s.angle if i == s.focus else 0.) + .06*sin(age*2.2+i)
		if is_pending_peek and i == 0:
			# 麦霸鸡露一角时微侧让粉色话筒在正面清晰探出袋口
			rot_y = -.28
		elif is_pending_peek and i == 2:
			# 睡帽鸡露一角时微侧让蓝睡帽与白毛球清晰探出
			rot_y = .22
		toy.rotation.y = rot_y
		var stage_dance:bool = shelf and pedestal and s.data.lit and i == 0
		toy.rotation.z = .075*sin(age*6.2) if stage_dance else 0.
		# 细节部位生机动画（小尾巴微翘、翅膀轻扇、睡帽毛球柔和回弹）
		if toy.tail_pivot:
			toy.tail_pivot.rotation.y = .16*sin(age*(6.5 if stage_dance else 3.2)+i)
		if toy.wing_l and i == 0:
			toy.wing_l.rotation.z = .12*sin(age*(7. if stage_dance else 3.6))
		if toy.pom_pivot:
			toy.pom_pivot.rotation.z = pom_angle
			toy.pom_pivot.position.y = 1.35 + .035*sin(age*4. + pom_angle*3.)
	# 更新 3 只盲盒（选盒时不遮双熊眼睛、摇盒跟手举到耳边、撕封条卷起纸卷并弹开纸盖）
	for i in 3:
		var box:Toy = boxes[i]
		var show_in_bag:bool = pulling and i == s.chosen and s.progress < .42
		box.visible = choosing or (s.stage in ["confirm","seal"] and i == s.chosen) or show_in_bag
		var chosen:bool = i == s.chosen
		if not box.visible: continue
		if choosing:
			box.set_carton_open(0.,0.,false)
			if chosen and shaking:
				box.position = box_pos_shake
				box.scale = Vector3.ONE*.92
				box.rotation = Vector3(.08,shake_wave*.18,shake_wave*.34)
			else:
				# 盒子置于桌前较低适中位置，确保双熊眼睛完全不被遮挡
				box.position = Vector3((i-1)*1.78,1.09 + (.08 if chosen else 0.),2.14)
				box.scale = Vector3.ONE*(.92 if chosen else .82)
				box.rotation = Vector3.ZERO
		elif s.stage == "confirm":
			box.set_carton_open(0.,0.,true)
			box.position = Vector3(0.,1.1,2.04)
			box.scale = Vector3.ONE*1.08
			box.rotation = Vector3(0.,.06*sin(age*2.2),0.)
		elif tearing:
			# 封条自左向右拉动卷起，progress > 0.76 时纸盖弹性弹开
			var lid_t := clampf((s.progress - .76)/.24,0.,1.)
			var lid_ang := lid_t*1.58 + .1*sin(lid_t*PI)
			box.set_carton_open(s.progress,lid_ang,true)
			box.position = Vector3(0.,1.1,2.04)
			box.scale = Vector3.ONE*1.12
			box.rotation = Vector3(0.,0.,sin(s.progress*PI*6.)*.025)
		else:
			# 抽袋前段：弹开盖的空盒优雅后退下沉让出前景
			var fade_t := clampf(s.progress/.42,0.,1.)
			box.set_carton_open(1.,1.78,false)
			box.position = Vector3(0.,1.1 - .45*fade_t,2.04 + .2*fade_t)
			box.scale = Vector3.ONE*(1.12*(1. - .15*fade_t))
			box.rotation = Vector3.ZERO
	# 更新磨砂内袋（随手上移、掀开袋口、精准包裹未揭晓部分绝不露馅）
	bag.visible = loose
	if loose:
		var lift_bag := sin(minf(1.,s.progress/.45)*PI*.5)*.28 if pulling else .28
		var drop_bag := bag_open*.38 if pulling else .44
		bag.position = Vector3(0.,1.12 + lift_bag - drop_bag,2.24)
		bag.scale = Vector3(1.16,1.12,1.02)
		bag.rotation.z = sin(age*18.)*.03 if peeking else 0.
		if bag.pouch_top:
			# 袋口软膜打开后向后平折并顺滑缩隐，彻底杜绝大纸板竖起遮挡双熊眼睛
			bag.pouch_top.rotation.x = -bag_open*PI
			bag.pouch_top.scale = Vector3(1.,maxf(.02,1. - bag_open*1.35),maxf(.02,1. - bag_open*1.35))
			bag.pouch_top.visible = bag_open < .65
	# 揭晓/击掌小金星粒子
	var burst_active:bool = prized and s.age < 1.35
	for j in sparkles.size():
		var sp = sparkles[j]
		sp.visible = burst_active
		if burst_active:
			var t_b:float = s.age/1.35
			var a := j*TAU/sparkles.size() + .35
			sp.position = Vector3(cos(a)*(.55 + t_b*1.15),1.75 + sin(t_b*PI)*.85 + .18*sin(a*2.),1.8)
			var sc:float = (1. - t_b)*(.11 + .04*sin(j*2.))
			sp.scale = Vector3.ONE*maxf(.005,sc)
