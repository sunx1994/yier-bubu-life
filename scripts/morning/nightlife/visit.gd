extends "res://scripts/morning/park/visit.gd"
const Venue = preload("res://scripts/morning/nightlife/venue.gd")
const Host = preload("res://scripts/morning/nightlife/host.gd")
const Guest = preload("res://scripts/morning/neighbors/resident.gd")
const Props = preload("res://scripts/morning/transit/kit.gd")
var base := Venue.new()
var rooms := [null,null]
var hosts := [null,null]
var guests := []
var mics := []
var mic_rings := []
var notes := []
var bites := []
var guest_bites := []
var s
var faces := []
var stick_mats := []
var last_scene := -1
var active_room
var font:Font
var flip_side := [0,0,0]
var flip_pop := [0.,0.,0.]
var skewer_z := [1.607,1.607,1.607]

func build(c,event) -> void:
	s = event
	font = c.face
	setup(c.life,base,base)
	camera.fov = 33.
	for i in 3:
		var guest := Guest.new()
		base.add_child(guest)
		guest.shadow = RideStage.contact(Vector2(1.2,.7))
		base.add_child(guest.shadow)
		guest.shadow.visible = false
		guest.build(i,0)
		guest.scale = Vector3.ONE*.735
		# 精修荧光棒：短手柄 + 发光棒身（收短避免横捅邻居或遮大屏）
		var stick := Node3D.new()
		guest.arms[1].add_child(stick)
		stick.position = Vector3(0,-.52,.08)
		guest.oval(stick,Vector3(0,-.08,0),Vector3(.11,.22,.11),"3b2d4a")
		var tube := guest.oval(stick,Vector3(0,-.36,0),Vector3(.095,.46,.095),["68ffef","ff7991","ffdd65"][i])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(["68ffef","ff7991","ffdd65"][i])
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = .75
		tube.material_override = mat
		stick_mats.append(mat)
		faces.append(stick)
		# 街坊河滩接串/进食用迷你烤串（仅在分餐到该街坊时显现）
		var gb := Props.new()
		guest.arms[0].add_child(gb)
		gb.position = Vector3(0,-.54,.12)
		gb.rotation = Vector3(.35,0,.35)
		gb.rod(Vector3(-.22,0,0),Vector3(.26,0,0),.02,"f6d497")
		for k in 3: gb.pad((k-1)*.11,0,0,.11,.12,.12,.04,"d36830" if k!=1 else "7ab346")
		gb.visible = false
		guest_bites.append(gb)
		guests.append(guest)
	for i in 2:
		# 精修 KTV 麦克风（握柄+金属腰环+圆球麦头+发光指示环）
		var mic := Props.new()
		base.add_child(mic)
		mic.rod(Vector3(0,-.2,0),Vector3(0,.18,0),.068,"2f233b")
		mic.rod(Vector3(0,.08,0),Vector3(0,.135,0),.076,"f5b244")
		var ring := mic.rod(Vector3(0,.15,0),Vector3(0,.185,0),.08,"ff6088" if i==0 else "25cfcd")
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color("ff6088" if i==0 else "25cfcd")
		rmat.emission_enabled = true
		rmat.emission = rmat.albedo_color
		rmat.emission_energy_multiplier = .75
		ring.material_override = rmat
		mic_rings.append(rmat)
		var top := mic.surface(SphereMesh.new(),Vector3.UP*.265,"e5e3f2")
		top.scale = Vector3(.29,.32,.29)
		var band := mic.rod(Vector3(0,.252,0),Vector3(0,.278,0),.152,"ff6088" if i==0 else "25cfcd")
		band.material_override = rmat
		mics.append(mic)
		# 主唱/合唱发声时麦旁飘出的轻盈发光小音符
		var note := Props.new()
		base.add_child(note)
		var nmat := StandardMaterial3D.new()
		nmat.albedo_color = Color("ff7ca8" if i==0 else "5beee6")
		nmat.emission_enabled = true
		nmat.emission = nmat.albedo_color
		nmat.emission_energy_multiplier = 1.15
		var head_n := note.surface(SphereMesh.new(),Vector3.ZERO,"fff2d6")
		head_n.scale = Vector3(.13,.1,.1)
		head_n.material_override = nmat
		var stem := note.rod(Vector3(.05,.02,0),Vector3(.05,.24,0),.022,"fff2d6")
		stem.material_override = nmat
		var flag := note.rod(Vector3(.05,.23,0),Vector3(.15,.18,0),.022,"fff2d6")
		flag.material_override = nmat
		note.visible = false
		notes.append(note)
		# 双熊手持进食烤串（重心对齐掌心，防悬空与穿桌）
		var bite := Props.new()
		base.add_child(bite)
		bite.rod(Vector3(-.28,0,0),Vector3(.32,0,0),.02,"f9d29d")
		for k in 3: bite.pad((k-1)*.135,0,0,.135,.15,.155,.055,"d36b30" if k!=1 else "87b344")
		bites.append(bite)
	refresh(0.)

func switch_room() -> void:
	last_scene = s.scene
	photo_kind = "bbq" if s.scene else "karaoke"
	if rooms[s.scene] == null:
		var room := Venue.new()
		base.add_child(room)
		room.furnish(s.scene==1,font)
		rooms[s.scene] = room
		var host := Host.new()
		room.add_child(host)
		host.dress(s.scene==1)
		host.scale = Vector3.ONE*.76
		host.position = Vector3(-4.35,.16,-1.18)
		host.rotation.y = .46
		hosts[s.scene] = host
	for i in 2:
		if rooms[i]: rooms[i].visible = i==s.scene
	active_room = rooms[s.scene]

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	if s.scene!=last_scene: switch_room()
	var river:bool = s.scene==1
	var singing:bool = s.stage=="sing"
	var cooking:bool = s.stage=="cook"
	var beat:float = s.beat() if singing else age*1.8
	var who:int = s.Song.singer(beat,s.lead) if singing else -1
	var next_who:int = s.Song.singer(beat+.65,s.lead) if singing else -1
	var bar_pos:float = fposmod(beat,4.)
	var chorus:bool = singing and who == 2
	hosts[s.scene].greet(age,1. if chorus else (.65 if singing else .15),cooking)
	var eat_prog:float = clampf(1. - s.bite/1.9,0.,1.) if s.bite > 0. else 0.
	var handing:bool = river and s.bite > 0. and eat_prog < .36
	var chewing:bool = river and s.bite > 0. and eat_prog >= .36
	# 街坊互动：副歌高举安全挥荧光棒、主歌轻摆看主唱、河滩接串与点头进食
	for i in 3:
		var g = guests[i]
		g.visible = s.guests[i]
		if not g.visible: continue
		var x:float = [-2.98,2.98,4.28][i]
		var is_eater:bool = river and s.bite > 0. and s.eat == i+2
		var wave:float = 1. if chorus or (s.chat==i+2 and s.notice>0) else (.35 if singing else 0.)
		var p := Vector3(x,.258,-.36 if river else -1.04)
		var facing := -.12*x
		if singing and who in [0,1]:
			var singer_x:float = (who*2-1)*1.22
			facing = clampf((singer_x - x)*.14,-.48,.48)
		elif is_eater:
			facing = clampf(-x*.16,-.55,.55)
		g.animate(age,0.,p,facing,1.,wave,false)
		for foot in g.shoes: foot.rotation.x = -1.08
		faces[i].visible = not river
		guest_bites[i].visible = is_eater and chewing
		if not river:
			if chorus:
				# 副歌：高举荧光棒向自身斜外上方节奏挥舞，绝不穿脸、不戳邻居、不遮大屏歌词
				g.arms[1].rotation = Vector3(-.32,.06,2.36+.24*sin(beat*TAU+i*1.1))
				g.arms[0].rotation = Vector3(-.55,0,-.52-.18*sin(beat*TAU+i))
				g.body.position.y += .045*maxf(0.,sin(beat*TAU+i*.6))
				stick_mats[i].emission_energy_multiplier = 1.5
			elif singing:
				# 主歌：斜前方轻摆打拍子
				g.arms[1].rotation = Vector3(-.52,.08,1.52+.18*sin(beat*PI+i))
				g.arms[0].rotation = Vector3(-.28,0,-.34)
				stick_mats[i].emission_energy_multiplier = .9
			else:
				# 准备/结算：收在身侧低亮
				g.arms[1].rotation = Vector3(-.26,0,.58+.08*sin(age*2.2+i))
				stick_mats[i].emission_energy_multiplier = .35
		else:
			# 河滩坐姿与接过/进食动作
			g.arms[1].rotation = Vector3(-.46,0,.34)
			if is_eater:
				if handing:
					# 伸手接串
					g.arms[0].rotation = Vector3(-1.12,.15,-.18)
					g.face.rotation.x = .08
				else:
					# 举串至嘴边开心咀嚼
					var chew := sin((eat_prog-.36)*TAU*3.5)
					g.arms[0].rotation = Vector3(-1.42-.14*chew,-.35,-.28)
					g.face.rotation.x = .14+.14*absf(chew)
			else:
				g.arms[0].rotation = Vector3(-.48,0,-.32)
	# 双熊动作精修（KTV 握麦/交接/主唱口型律动/视线；河滩烤串/看火保温/递串/进食）
	for i in 2:
		var a := actors[i]
		var b := a.bear
		var side := i*2-1
		var solo:bool = who==i or who==2
		var passing_out:bool = singing and who==i and next_who>=0 and next_who!=i and bar_pos>3.35
		var taking_in:bool = singing and who>=0 and who!=i and who!=2 and next_who==i and bar_pos>3.35
		var listening:bool = singing and who>=0 and who!=i and who!=2 and not taking_in
		var bop := sin(beat*TAU)
		a.reset_joints()
		for joint in ["ArmR","ArmL"]: b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
		var bx:float = side*(1.22 if river else (1.16 if chorus else (1.22 if solo else 1.28)))
		var by:float = .27 if river else (.225+.082*maxf(0.,bop) if solo else .225+.025*maxf(0.,bop))
		var bz:float = .04 if river else (.58 if solo else .44)
		a.position = Vector3(bx,by,bz)
		if river:
			var yaw_r := -side*.2
			if cooking and i == 0:
				yaw_r = clampf(((s.selected-1)*.85 - bx)*.2,-.36,.36)
			elif cooking and i == 1 and s.mate:
				yaw_r = -.28
			elif handing and i == 0 and s.eat != 0:
				yaw_r = .38 if s.eat != 2 else -.45
			elif river and s.bite > 0. and s.eat == i and handing:
				yaw_r = -side*.36
			a.rotation.y = yaw_r
		else:
			var yaw_k := -side*(.14 if chorus else (.08 if solo else .32))
			if passing_out or taking_in: yaw_k = -side*.36
			a.rotation.y = yaw_k + .05*sin(beat*PI)
		contacts[i].position = Vector3(a.position.x,.225,a.position.z)
		contacts[i].visible = not river
		if river:
			for leg in ["L","R"]: b.bend_leg(leg,82.,56.)
		# 脊柱与头部视线、歌唱呼吸/进食咀嚼表达
		var spine_x := 5. if (river and cooking and (i==0 or s.mate)) else (4. if river else (3. if solo else 1.))
		var spine_z := (1.4 if river else (4. if chorus else (3. if solo else 1.6)))*sin(PI*beat+i)
		b.rotate_joint("Spine",Vector3(spine_x,0.,spine_z))
		var head_yaw := -side*(8.+4.*sin(beat*1.4))
		var head_pitch := 0.
		if not river:
			if solo:
				# 主唱/合唱：微仰首配合节拍换气开口感，临近交接转头看向搭档
				head_yaw = -side*24. if passing_out else (-side*12. if chorus else -side*4.*sin(beat*PI))
				head_pitch = -4.5 - 3.8*absf(sin(beat*PI))
			elif taking_in:
				head_yaw = -side*22.
				head_pitch = -2.5
			elif listening:
				# 聆听者明显转向主唱，视线互动清晰
				head_yaw = -side*30.
				head_pitch = 2. + 2.5*sin(beat*PI)
		else:
			if cooking:
				if i == 0:
					head_yaw = clampf(((s.selected-1)*1.05 - bx)*12.,-24.,24.)
					head_pitch = 10.
				else:
					head_yaw = -18. if s.mate else -12.
					head_pitch = 9. if s.mate else 6.
			elif handing and i == 0 and s.eat != 0:
				head_yaw = -24. if s.eat == 2 else 26.
				head_pitch = 5.
			elif s.bite > 0. and s.eat == i and chewing:
				# 接过食物后小口点头咀嚼
				head_pitch = 8. + 8.*absf(sin((eat_prog-.36)*TAU*3.2))
				head_yaw = -side*8.
		b.rotate_joint("Head",Vector3(head_pitch,head_yaw,0.))
		# 手部目标与动作
		var hand := "L" if i==0 else "R"
		var other := "R" if i==0 else "L"
		var has_food:bool = river and s.stage in ["table","order"] and (s.served>0 or s.orders.max()>0)
		var nibble := 0.
		if river:
			if s.bite > 0. and s.eat == i:
				nibble = smoothstep(.3,.52,eat_prog)*(1.-smoothstep(.88,1.,eat_prog))
			elif has_food and s.bite <= 0.:
				nibble = pow(maxf(0.,sin(age*1.95+i*2.3)),3.)*.78
		var target := Vector3.ZERO
		var other_target := Vector3.ZERO
		if not river:
			if solo:
				# 主唱：清晰举麦至嘴前偏前侧（不被下巴遮挡），临近交接向搭档侧递出
				var mic_x := bx - side*(.3 if passing_out else .22)
				var mic_y := 1.48 + .05*bop - (.08 if passing_out else 0.)
				var mic_z := bz + (.92 if passing_out else .88)
				target = Vector3(mic_x,mic_y,mic_z)
				# 副手打拍子 / 副歌高举欢呼
				other_target = Vector3(bx+side*.64,1.48+(.26 if chorus else .08)+.14*sin(beat*TAU+i),bz+.42)
			elif taking_in:
				# 准备接唱：顺滑抬麦迎上
				target = Vector3(bx-side*.24,1.34,bz+.84)
				other_target = Vector3(bx+side*.52,1.22,bz+.35)
			else:
				# 聆听：麦放低在胸侧前方清晰可见，副手轻拍节奏
				target = Vector3(bx-side*.26,1.12+.03*bop,bz+.82)
				other_target = Vector3(bx+side*.48,1.16+.1*absf(sin(beat*PI)),bz+.4)
		else:
			if cooking:
				if i == 0:
					# 一二：伸手照看并翻动当前选中的烤串
					var sx:float = (s.selected-1)*1.15
					var pop:float = flip_pop[s.selected]
					target = Vector3(clampf(sx,-.95,.95),1.4+.18*pop,1.08)
					other_target = Vector3(bx-.42,1.22,bz+.52)
				else:
					# 布布：开启看火保温时伸手照看保温架与炉边
					if s.mate:
						target = Vector3(.5+.22*sin(age*2.6),1.42+.06*sin(age*5.2),.98)
						other_target = Vector3(bx+.36,1.28,bz+.52)
					else:
						target = Vector3(bx-.32,1.24+.04*sin(age*2.2),.76)
						other_target = Vector3(bx+.38,1.18,bz+.48)
			else:
				# 用餐/点单/分餐：严格高于桌面（y >= 1.18），前探清晰不穿桌
				if handing and i == 0 and s.eat != 0:
					var to_x:float = 1.05 if s.eat == 1 else ([-2.2,2.2,2.8][s.eat-2])
					target = Vector3(clampf(bx + (to_x-bx)*.35,-1.65,.65),1.42,1.08)
				elif handing and s.eat == i:
					target = Vector3(bx-side*.42,1.38,1.04)
				else:
					target = Vector3(bx-side*.3,1.26+.3*nibble,1.04-.08*nibble)
				other_target = Vector3(bx+side*.44,1.18+.04*sin(age*2.+i),.72)
		hands._reach(a,"Arm"+hand,"Grip"+hand,target,.98)
		hands._reach(a,"Arm"+other,"Grip"+other,other_target,.85)
		var grip := b.anchor("Grip"+hand).origin
		# 麦克风稳稳贴合掌心且麦头清晰可见（不藏在下巴后）
		mics[i].visible = not river
		mics[i].position = grip + Vector3(-side*.03,.05,.14)
		mics[i].rotation = Vector3(-.36 if solo else -.18,0.,-side*(.42 if solo else .26))
		mic_rings[i].emission_energy_multiplier = 1.5 if solo else .5
		# 主唱/合唱发声小音符（在熊耳朵外侧上方轻浮，不被大脑袋遮挡）
		notes[i].visible = singing and solo
		if notes[i].visible:
			var np := fposmod(beat*.5+i*.35,1.)
			notes[i].position = Vector3(bx + side*(.92+.1*sin(np*PI)),2.58+.32*np,bz+.26)
			notes[i].scale = Vector3.ONE*(.9+.32*sin(np*PI))
			notes[i].rotation.y = sin(age*3.+i)*.4
		# 双熊手持烤串：紧贴掌心且限制最低高度高于桌面，彻底防悬空穿桌
		var show_bite:bool = river and (has_food or (s.bite > 0. and (s.eat == i or (handing and i == 0))))
		bites[i].visible = show_bite
		if show_bite:
			var bpos := grip + Vector3(-side*.03,.04,.07)
			bpos.y = maxf(bpos.y,1.12)
			bites[i].position = bpos
			bites[i].rotation = Vector3(.1,0.,side*(.42 + .18*nibble))
	# 场景动态更新
	if not river:
		active_room.screen.text = s.Song.TITLE[s.song] if not singing or who<0 else s.Song.TEXT[s.song][int(beat/4.)-1]
		for i in active_room.bars.size():
			var bar = active_room.bars[i]
			bar.scale.y = .39+(.98 if chorus else .76)*absf(sin(i*.46+beat*PI))+.32*sin(i*2.3+beat)
			bar.position.y = 1.5+bar.scale.y*.31
		for i in 2:
			active_room.frills[i].light_energy = (1.68 if chorus else 1.42)+.55*sin(beat*PI+i*PI)
	else:
		for part in active_room.coals: part.visible = s.stage in ["cook","stall"]
		# 炭火呼吸明暗
		for m in active_room.ember_mats.size():
			var pulse := .52 + .46*sin(age*(3.4+m*.85)+m*2.1)
			active_room.ember_mats[m].emission_energy_multiplier = (pulse*1.15 if cooking else pulse*.72)
		# 河面波光轻柔流动
		for i in active_room.water_glints.size():
			var wg = active_room.water_glints[i]
			wg.scale.x = (.5+.28*sin(age*1.8+i*1.3))
		# 3 串烤串：翻面抛弧、保温架滑移、火候熟度着色与微辣撒料
		for i in 3:
			var stick = active_room.skewers[i]
			var g = s.grill[i] if cooking else null
			stick.visible = not g or not g.ready
			if g != null:
				if g.side != flip_side[i]:
					flip_side[i] = g.side
					flip_pop[i] = 1.
				flip_pop[i] = maxf(0.,flip_pop[i] - dt*3.6)
				# 按火候动态变色（生 -> 金黄焦香 -> 过火炭黑）
				var h:float = maxf(g.heat[0],g.heat[1])
				var base_col := Color(["df5b32","e58f40","ffd043"][i])
				var cooked_col := Color(["b84118","c9621c","eab026"][i])
				var burnt_col := Color("2e201b")
				var col := base_col.lerp(cooked_col,clampf(h/.85,0.,1.))
				if h > 1.1: col = col.lerp(burnt_col,clampf((h-1.1)/.45,0.,1.))
				active_room.skewer_mats[i].albedo_color = col
				active_room.skewer_mats[i].roughness = .32 if h >= .55 and h <= 1.1 else .62
				active_room.skewer_spices[i].visible = s.spice or g.seasoned
			else:
				flip_side[i] = 0
				flip_pop[i] = 0.
				active_room.skewer_mats[i].albedo_color = Color(["b84118","c9621c","eab026"][i])
				active_room.skewer_mats[i].roughness = .34
				active_room.skewer_spices[i].visible = s.spice
			if s.stage in ["table","order"]:
				stick.visible = s.served>0 and s.orders.max()==0
				stick.position = Vector3((i-1)*1.04,.995,1.52)
				stick.rotation.z = 0.
				continue
			var target_z := 1.07 if g and g.warm else 1.607
			skewer_z[i] = target_z if dt == 0. else lerpf(skewer_z[i],target_z,minf(1.,dt*10.))
			var base_y := 1.46 if g and g.warm else 1.36
			var lift := (.08 if cooking and s.selected==i else 0.) + .22*sin(flip_pop[i]*PI)
			stick.position = Vector3((i-1)*1.27,base_y+lift,skewer_z[i])
			stick.rotation.z = lerp_angle(stick.rotation.z,PI if g and g.side else 0.,1. if dt==0. else minf(1.,dt*12.))
		# 桌上已点菜品均匀排布（0 卤鸭脚 .. 5 白酒）
		var pos := 0
		var shown:int = 6 - s.orders.count(0)
		for i in 6:
			var dish = active_room.dishes[i]
			dish.visible = s.stage in ["table","order"] and s.orders[i]>0
			if dish.visible:
				dish.position.x = (pos-(shown-1)*.5)*minf(1.14,5.1/maxf(1.,float(shown)))
				pos += 1
		# 火星与轻烟
		for i in active_room.sparks.size():
			var emb = active_room.sparks[i]
			var is_smoke:bool = i >= 11
			var v:float = fmod(age*(.58 if is_smoke else 1.12)+i*.37,1.)
			emb.visible = cooking
			if is_smoke:
				emb.position = Vector3(1.5*sin(i*1.9)+sin(age*1.4+i)*.18,1.38+v*1.15,1.55+.16*cos(i))
				emb.scale = Vector3.ONE*(.11+.14*v)*(1.-v*.65)
			else:
				emb.position = Vector3(1.82*sin(i*2.15)+v*.14,1.25+v*.76,1.52+.22*cos(i))
				emb.scale = Vector3.ONE*.052*(1.-v)
	# 镜头：确保合影、满员、招牌、大屏和桌上食物都不被裁切
	var eye := Vector3(.42*sin(age*.45),4.18 if river else 3.06,12.05)
	var aim := Vector3(0,1.38 if river else 1.54,0.)
	if singing: eye.z = 11.1+.36*cos(beat*PI*.25)
	if cooking:
		eye = Vector3(.42,5.68,9.85)
		aim = Vector3(0,1.32,.66)
	camera.look_at_from_position(eye if dt==0 else camera.position.lerp(eye,1.-exp(-dt*4.)),aim)
