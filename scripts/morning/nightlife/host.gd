extends "res://scripts/morning/neighbors/resident.gd"
var is_otter := false
var prop := Node3D.new()
var tail:Node3D

func dress(otter:bool) -> void:
	is_otter = otter
	skin = "955639" if otter else "d98c53"
	shirt = "266f76" if otter else "7a4a8f"
	add_child(body)
	body.add_child(face)
	body.add_child(work)
	face.position.y = 1.9
	oval(body,Vector3(0,.84,0),Vector3(1.12,1.22,.96),shirt)
	if otter:
		# 烧烤摊米白围裙 + 口袋 + 领口与腰带
		oval(body,Vector3(0,.78,.34),Vector3(.82,.88,.34),"f7edd8")
		oval(body,Vector3(0,.58,.49),Vector3(.42,.26,.1),"e8d8ba")
		oval(body,Vector3(0,.98,.02),Vector3(1.15,.13,1.0),"c94b3b")
		oval(body,Vector3(0,1.32,.02),Vector3(1.06,.2,.92),"1d575d")
		# 水獭圆润小尾巴
		tail = Node3D.new()
		body.add_child(tail)
		tail.position = Vector3(0,.44,-.46)
		oval(tail,Vector3(0,-.04,-.24),Vector3(.42,.36,.78),skin)
		oval(tail,Vector3(0,-.05,-.58),Vector3(.26,.24,.44),"7b432b")
	else:
		# 鹿鸣演出小马甲 + 暖黄衬衫 + 金扣与红色立体领结
		oval(body,Vector3(0,.87,.31),Vector3(.78,.86,.38),"ffe8a3")
		for j in 3: bead(body,Vector3(0,.62+j*.18,.5),.065,GOLD)
		oval(body,Vector3(0,1.26,.02),Vector3(1.08,.2,.92),"5f3574")
		for d in [-1.,1.]:
			oval(body,Vector3(d*.16,1.22,.46),Vector3(.31,.22,.11),RED,d*.18)
		bead(body,Vector3(0,1.22,.51),.12,GOLD)
	for d in [-1.,1.]:
		var arm := pivot(body,Vector3(.47*d,1.14,.03))
		arms.append(arm)
		oval(arm,Vector3(0,-.22,0),Vector3(.35,.62,.37),shirt)
		oval(arm,Vector3(0,-.39,0),Vector3(.32,.12,.34),CREAM if not otter else "f3e5c8")
		bead(arm,Vector3(0,-.51,0),.32,skin)
		oval(body,Vector3(d*.27,.18,.04),Vector3(.43,.32,.54),DARK if not otter else "5c3525")
	# 柔和梨形毛绒头部（与双熊/街坊一致）
	var ball := SphereMesh.new()
	ball.radial_segments = 36
	ball.rings = 22
	var data := ball.get_mesh_arrays()
	var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	for j in v.size():
		var q := v[j]*2.
		var radius := 1. - .09*q.y
		v[j] = Vector3(q.x*radius*.9,signf(q.y)*pow(absf(q.y),.89)*.74,q.z*radius*.77)
		normals[j] = Vector3(q.x/.9,q.y/.74+.12,q.z/.77).normalized()
	data[Mesh.ARRAY_VERTEX] = v
	data[Mesh.ARRAY_NORMAL] = normals
	piece(face,_velour(data,skin),Vector3.ZERO,Vector3.ONE,skin).material_override = fabrics[skin]
	for d in [-1.,1.]:
		var ear := pivot(face,Vector3(d*(.72 if otter else .64),.44 if otter else .48,-.02))
		ears.append(ear)
		if otter:
			oval(ear,Vector3(0,.02,0),Vector3(.36,.36,.28),skin)
			oval(ear,Vector3(0,.02,.08),Vector3(.2,.2,.16),"c78562")
		else:
			oval(ear,Vector3(d*.1,.22,0),Vector3(.36,.64,.25),skin,-d*.72)
			oval(ear,Vector3(d*.1,.23,.06),Vector3(.2,.46,.18),PINK,-d*.72)
			# 柔和圆润分叉鹿角
			bar(face,Vector3(d*.25,.56,-.04),Vector3(d*.4,1.16,-.02),.11,"6d4634")
			bar(face,Vector3(d*.36,.88,-.02),Vector3(d*.6,1.06,.02),.085,"6d4634")
			bar(face,Vector3(d*.32,.76,-.03),Vector3(d*.19,.98,.04),.072,"6d4634")
			if d > 0: bead(face,Vector3(d*.42,1.18,.02),.11,GOLD)
		# 使用 pivot 包裹眼球，眨眼只缩 pivot 绝不拉长眼球
		var eye := pivot(face,Vector3(d*.335,-.045,.718))
		eye.rotation.y = d*.27
		oval(eye,Vector3.ZERO,Vector3(.156,.184,.086),DARK)
		bead(eye,Vector3(-.024,.036,.042),.048,"fffbe7")
		bead(eye,Vector3(.026,-.03,.04),.024,"fffbe7")
		eyes.append(eye)
		var blush := oval(face,Vector3(.525*d,-.215,.605),Vector3(.26,.13,.055),PINK if not otter else "f39a79")
		blush.rotation.y = d*.64
		blush.rotation.x = .22
		if otter:
			for j in 3:
				bar(face,Vector3(d*.28,-.19-j*.055,.78),Vector3(d*.74,-.14-j*.1,.7),.018,DARK)
		else:
			for j in 3:
				bead(face,Vector3(d*(.42+.095*j),.31+.07*(j%2),.54-.06*j),.082,CREAM)
	# 奶油嘴部吻部 + 鼻子 + 微笑小嘴
	oval(face,Vector3(0,-.21,.73),Vector3(.56,.3,.21) if otter else Vector3(.48,.28,.19),CREAM)
	oval(face,Vector3(0,-.135,.828),Vector3(.21,.135,.1) if otter else Vector3(.17,.115,.095),DARK)
	for d in [-1.,1.]:
		for j in 4:
			var a := (j-1.5)*PI*.24
			bar(face,Vector3(d*(.058+.058*sin(a)),-.2-.05*cos(a),.835),Vector3(d*(.058+.058*sin(a+.62)),-.2-.05*cos(a+.62),.835),.025,DARK)
	if otter:
		# 烧烤老板红白额头巾与斜结飘带
		oval(face,Vector3(0,.44,.01),Vector3(1.68,.18,1.38),RED)
		oval(face,Vector3(0,.44,.03),Vector3(1.7,.06,1.4),CREAM)
		bead(face,Vector3(.68,.5,.42),.24,RED)
		oval(face,Vector3(.82,.42,.36),Vector3(.16,.34,.09),RED,-.55)
		oval(face,Vector3(.64,.36,.46),Vector3(.14,.28,.09),RED,.35)
		# 手持小蒲扇
		arms[0].add_child(prop)
		prop.position = Vector3(-.04,-.56,.14)
		prop.rotation = Vector3(.45,0,-.3)
		bar(prop,Vector3(0,-.18,0),Vector3(0,.16,0),.055,"b67841")
		oval(prop,Vector3(0,.34,0),Vector3(.5,.46,.065),"f0c678")
		oval(prop,Vector3(0,.34,.02),Vector3(.38,.34,.05),"d9a04e")
	else:
		# 鹿鸣手持主持小金麦
		arms[0].add_child(prop)
		prop.position = Vector3(-.03,-.54,.15)
		prop.rotation = Vector3(.58,0,-.22)
		bar(prop,Vector3(0,-.14,0),Vector3(0,.22,0),.062,"3b2c4c")
		oval(prop,Vector3(0,.15,0),Vector3(.085,.06,.085),GOLD)
		bead(prop,Vector3(0,.29,0),.21,"f6cf6b")

func greet(t:float,energy:=0.,cooking:=false) -> void:
	var spd := 3.6 if energy > .1 else 2.6
	var sway := sin(t*spd)
	body.position.y = (.026+.024*energy)*absf(sway)
	face.rotation = Vector3(.04*sin(t*2.1)+(.05 if cooking else 0.),.07*sin(t*1.4),.055*sin(t*2.2))
	if is_otter:
		# 阿川：烤串时用小蒲扇轻扇炭火，平时热情招手
		arms[0].rotation = Vector3(-.88 if cooking else -.58,0,-.95+(.42*sin(t*9.2) if cooking else .26*sin(t*3.8)))
		arms[1].rotation = Vector3(-.32+.12*sway,0,.38+.18*sin(t*2.8))
		tail.rotation.y = .28*sin(t*3.4)
	else:
		# 鹿鸣：随节奏轻晃小主持麦并打拍子
		arms[0].rotation = Vector3(-.92-.16*energy,0,-.62+.22*sin(t*(4.8 if energy>.1 else 3.)))
		arms[1].rotation = Vector3(-.45-.35*energy,0,.85+.38*sin(t*(5.6 if energy>.1 else 3.2)))
	var blink := smoothstep(.0,.105,absf(fposmod(t+(1.1 if is_otter else .4),3.7)-1.4))
	for i in eyes.size():
		eyes[i].scale.y = .09+.91*blink
	for i in ears.size():
		var d := -1. if i == 0 else 1.
		ears[i].rotation.z = d*(.08+.06*sin(t*3.2+i)+.05*energy)
