extends "res://scripts/morning/nightlife/venue.gd"
## Shared chick sculpt, animated blind-box carton and frosted inner pouch.
## All poses share the origin at the foot of the plinth.
const BODY := ["ffce47","ffe39d","ffeba2"]
const TRIM := ["218e87","e75962","548bb8"]
const TAIL_TINT := ["f3b72f","f5cd70","f4d87e"]

var wing_l:Node3D
var wing_r:Node3D
var tail_pivot:Node3D
var pom_pivot:Node3D
var lid_pivot:Node3D
var tear_left:MeshInstance3D
var tear_roll:Node3D
var pouch_top:Node3D

func _pivot(parent:Node3D,p:Vector3) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func _ball_on(parent:Node3D,p:Vector3,s:Vector3,col:String,rough:=.58) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = SphereMesh.new()
	node.position = p
	node.scale = s
	node.material_override = fresh_mat(col,rough)
	parent.add_child(node)
	return node

func _rod_on(parent:Node3D,a:Vector3,b:Vector3,r:float,col:String,rough:=.52) -> MeshInstance3D:
	var cyl := CylinderMesh.new()
	cyl.top_radius = r
	cyl.bottom_radius = r
	cyl.height = maxf(.01,a.distance_to(b))
	var node := MeshInstance3D.new()
	node.mesh = cyl
	node.position = (a+b)*.5
	var dir := (b-a).normalized()
	if absf(dir.dot(Vector3.UP)) < .999:
		node.quaternion = Quaternion(Vector3.UP,dir)
	node.material_override = fresh_mat(col,rough)
	parent.add_child(node)
	return node

func bird(i:int,plush:=false) -> void:
	# 精致陶瓷感双层底座 + 彩色铭环 + 背面小标点
	var base := rod(Vector3.ZERO,Vector3.UP*.112,.605,"fff3d1")
	base.material_override = fresh_mat("fff3d1",.32)
	var trim := rod(Vector3.UP*.026,Vector3.UP*.066,.614,TRIM[i])
	trim.material_override = fresh_mat(TRIM[i],.36)
	var dot := ball(0,.048,-.605,.12,.055,.04,"ffe8a8")
	if plush:
		base.hide()
		trim.hide()
		dot.hide()
	# 软萌蛋形绒毛身体 + 奶油浅黄小肚皮
	var body_m := ball(0,.77,0,1.16,1.24,1.06,BODY[i])
	body_m.material_override = fresh_mat(BODY[i],.76)
	var belly := ball(0,.46,.37,.66,.52,.28,"fff4cc")
	belly.material_override = fresh_mat("fff4cc",.8)
	# 背面三片蓬松微翘小尾羽（转到背面清晰可爱）
	tail_pivot = _pivot(self,Vector3(0,.56,-.48))
	_ball_on(tail_pivot,Vector3(0,.07,-.09),Vector3(.26,.22,.34),TAIL_TINT[i],.78).rotation.x = .38
	for d in [-1.,1.]:
		var feather := _ball_on(tail_pivot,Vector3(.11*d,.02,-.06),Vector3(.17,.16,.26),BODY[i],.78)
		feather.rotation = Vector3(.22,d*.36,-d*.28)
	# 小脚丫 + 可动双翅 + 腮红 + 双高光圆眼 / 弯弯笑眼
	for d in [-1.,1.]:
		var foot := ball(.22*d,.165,.17,.27,.132,.34,"fa862b")
		foot.material_override = fresh_mat("fa862b",.54)
		var wp := _pivot(self,Vector3(.51*d,.68,.12))
		var wing := _ball_on(wp,Vector3(.06*d,-.09,.07),Vector3(.23,.42,.29),BODY[i],.76)
		wing.rotation = Vector3(-.12,0.,.46*d)
		if d < 0: wing_l = wp
		else: wing_r = wp
		var blush := ball(.375*d,.73,.42,.18,.105,.05,"ff8870")
		blush.rotation.y = d*.34
		if i != 2:
			var eye := ball(.218*d,.88,.485,.102,.136,.082,"391d24")
			eye.material_override = fresh_mat("391d24",.2)
			ball(.218*d-.016,.912,.522,.034,.034,.024,"fffcf0")
			ball(.218*d+.016,.858,.522,.018,.018,.016,"fffcf0")
		else:
			# 睡帽鸡柔美弯弯月牙笑眼
			for k in 3:
				var u := (k-1)*.048
				var seg := ball(.22*d+u,.862-absf(u)*.42,.505,.058,.026,.028,"522f2f")
				seg.rotation.z = -u*8.5
	# 圆润双瓣橙色小嘴
	var beak_top := ball(0,.782,.53,.23,.116,.136,"fc8524")
	beak_top.material_override = fresh_mat("fc8524",.36)
	var beak_bot := ball(0,.742,.522,.15,.082,.118,"e76724")
	beak_bot.material_override = fresh_mat("e76724",.4)
	match i:
		0:
			# 0 麦霸鸡：头顶三撮翘呆毛 + 立体红领结 + 右翅稳稳握住迷你粉话筒
			var tuft := ball(0,1.41,0,.13,.3,.13,"f5aa2c")
			tuft.rotation.z = -.18
			for d in [-1.,1.]:
				ball(.09*d,1.38,-.01,.11,.23,.11,"f5aa2c").rotation.z = -.58*d
				var bow := ball(.105*d,.585,.49,.215,.14,.105,"e23b4b")
				bow.rotation.z = d*.26
				bow.material_override = fresh_mat("e23b4b",.46)
			ball(0,.586,.545,.118,.11,.075,"ffb052")
			# 调整右翅微微前举抱紧迷你话筒，使话筒真正握在翅膀上
			wing_r.rotation = Vector3(-.52,-.18,-.22)
			var mic_holder := _pivot(wing_r,Vector3(.08,-.05,.24))
			mic_holder.rotation = Vector3(.32,0.,-.26)
			_rod_on(mic_holder,Vector3(0,-.19,0),Vector3(0,.16,0),.054,"9a2b61",.38)
			_rod_on(mic_holder,Vector3(0,.08,0),Vector3(0,.135,0),.062,"ffd265",.25)
			var mhead := _ball_on(mic_holder,Vector3(0,.245,0),Vector3(.25,.26,.25),"ff6d94",.32)
			var mband := _rod_on(mic_holder,Vector3(0,.232,0),Vector3(0,.258,0),.132,"ffe7b8",.28)
			mband.rotation.z = -.18
			# 话筒顶微亮小反光点
			_ball_on(mhead,Vector3(-.18,.2,.32),Vector3(.22,.16,.12),"ffb8cc",.2)
		1:
			# 1 草莓鸡：饱满鲜红带两圈清晰黄籽的草莓帽 + 五瓣立体翠绿萼叶与小果蒂 + 双翅捧带籽小草莓
			var cap := ball(0,1.21,0,1.12,.64,1.04,"ee3f49")
			cap.material_override = fresh_mat("ee3f49",.36)
			var crown := ball(0,1.38,0,.64,.3,.6,"ee3f49")
			crown.material_override = fresh_mat("ee3f49",.36)
			# 两圈清晰可辨的鹅黄草莓籽粒
			for j in 12:
				var a := j*TAU/12.
				ball(.535*sin(a),1.19,.498*cos(a),.048,.076,.048,"ffeba8")
			for j in 8:
				var a := j*TAU/8. + .39
				ball(.38*sin(a),1.36,.355*cos(a),.044,.068,.044,"ffeba8")
			# 五瓣立体微卷绿萼叶 + 弯曲果蒂
			for j in 5:
				var a := j*TAU/5.
				var leaf := ball(.17*sin(a),1.49,.17*cos(a),.2,.075,.48,"5ea43d")
				leaf.rotation = Vector3(-.18,a,0.)
				leaf.material_override = fresh_mat("5ea43d",.58)
			var stem := rod(Vector3(0,1.49,0),Vector3(.05,1.65,-.03),.038,"4d8a32")
			stem.material_override = fresh_mat("4d8a32",.6)
			# 双翅向前微微合抱怀里的小草莓
			wing_l.rotation = Vector3(-.42,.22,.18)
			wing_r.rotation = Vector3(-.42,-.22,-.18)
			var berry := ball(0,.49,.535,.35,.38,.34,"f03c48")
			berry.material_override = fresh_mat("f03c48",.32)
			for j in 6:
				var a := j*TAU/6.
				ball(.14*sin(a),.47+.04*cos(j*2.),.535+.14*cos(a),.032,.048,.032,"ffeba8")
			for j in 4:
				var a := j*TAU/4. + .4
				ball(.07*sin(a),.665,.535+.07*cos(a),.11,.05,.18,"5aa13c").rotation.y = a
		2:
			# 2 睡帽鸡：蓝白条纹软垂尖睡帽 + 独立弹性毛球枢轴 + 一体光滑暖金月牙小抱枕
			var brim := ball(0,1.135,0,1.14,.22,1.04,"f3fbff")
			brim.material_override = fresh_mat("f3fbff",.82)
			var hat_main := ball(-.08,1.28,0,1.02,.64,.92,"72b4e5")
			hat_main.rotation.z = .26
			hat_main.material_override = fresh_mat("72b4e5",.72)
			# 贴合帽弧的柔和浅白条纹（收在帽弧表面内，绝不戳出帽檐）
			for s_i in 3:
				var sx := -.06 + (s_i-1)*.22
				var stripe := ball(sx,1.29,0,.1,.59,.91,"b9e1f9")
				stripe.rotation.z = .26
				stripe.material_override = fresh_mat("b9e1f9",.74)
			var hat_tail := ball(-.4,1.44,-.02,.64,.33,.39,"72b4e5")
			hat_tail.rotation.z = .3
			hat_tail.material_override = fresh_mat("72b4e5",.72)
			# 独立毛球枢轴，供 visit.gd 驱动柔和弹性回弹
			pom_pivot = _pivot(self,Vector3(-.66,1.35,-.02))
			_ball_on(pom_pivot,Vector3.ZERO,Vector3(.28,.28,.28),"fff9f0",.85)
			# 双翅温柔环抱一体光滑暖金月牙小抱枕（SurfaceTool 光滑弯月扫掠，彻底告别圆珠串）
			wing_l.rotation = Vector3(-.46,.24,.16)
			wing_r.rotation = Vector3(-.46,-.24,-.16)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var segs := 28
			var rings := 14
			var centers:Array[Vector3] = []
			var radii:Array[float] = []
			for m in segs + 1:
				var t := m/float(segs)
				var ang := lerpf(-1.32,1.32,t)
				centers.append(Vector3(.09 - .24*cos(ang),.49 + .23*sin(ang),.54 + .03*cos(ang)))
				radii.append(.018 + .096*pow(sin(t*PI),.7))
			var frames:Array = []
			for m in segs + 1:
				var tan_v := (centers[mini(segs,m+1)] - centers[maxi(0,m-1)]).normalized()
				var nrm := tan_v.cross(Vector3.BACK).normalized()
				var binrm := tan_v.cross(nrm).normalized()
				frames.append([nrm,binrm])
			for m in segs:
				for r in rings:
					var a0 := r*TAU/rings
					var a1 := (r+1)*TAU/rings
					var n0:Vector3 = frames[m][0]
					var b0:Vector3 = frames[m][1]
					var n1:Vector3 = frames[m+1][0]
					var b1:Vector3 = frames[m+1][1]
					var p00:Vector3 = centers[m] + (n0*cos(a0) + b0*sin(a0))*radii[m]
					var p01:Vector3 = centers[m] + (n0*cos(a1) + b0*sin(a1))*radii[m]
					var p10:Vector3 = centers[m+1] + (n1*cos(a0) + b1*sin(a0))*radii[m+1]
					var p11:Vector3 = centers[m+1] + (n1*cos(a1) + b1*sin(a1))*radii[m+1]
					st.add_vertex(p00); st.add_vertex(p10); st.add_vertex(p11)
					st.add_vertex(p00); st.add_vertex(p11); st.add_vertex(p01)
			st.generate_normals()
			var moon_mi := MeshInstance3D.new()
			moon_mi.mesh = st.commit()
			moon_mi.material_override = fresh_mat("ffd875",.68,"ffbe42",.08)
			add_child(moon_mi)
			# 抱枕上的小小白色刺绣星点
			ball(-.11,.49,.65,.055,.055,.025,"fff9e6")

func carton(font:Font,i:int) -> void:
	lettering = font
	# 盒身主箱（底部封实、顶部留空腔让盒盖弹开时能看到内部阴影）
	pad(0,.46,0,1.05,.92,1.,.052,TRIM[i])
	# 内部深色阴影腔顶，增强开盖立体感
	var inner := pad(0,.915,0,.92,.04,.88,.01,"3b2d36")
	inner.material_override = fresh_mat("3b2d36",.9)
	# 正面设计：圆润暖黄问号徽章 + 松果镇标志 + 顶部锯齿虚线
	for j in 11: pad(-.45+j*.09,.89,.504,.054,.02,.015,.005,"fff2cf")
	ball(0,.5,.503,.6,.6,.034,"ffedaf")
	ball(0,.5,.512,.51,.51,.026,"fff7dc")
	label("?",0,.505,.535,.45,TRIM[i])
	label("松 果 镇",0,.12,.512,.102,"fff9e5")
	# 盒盖挂在后上沿铰链上，撕完封条后可真实弹开
	lid_pivot = _pivot(self,Vector3(0,.93,-.5))
	var lid := pad(0,.075,.5,1.09,.15,1.035,.034,"fff2c7")
	lid.reparent(lid_pivot,false)
	var lid_stripe := pad(0,.008,.5,1.07,.032,1.02,.015,"f3d285")
	lid_stripe.reparent(lid_pivot,false)
	# 正面锯齿封条（随 progress 从左向右撕开并卷起纸卷）
	tear_left = pad(0,.91,.532,1.08,.092,.032,.014,"ffd063")
	tear_left.material_override = fresh_mat("ffd063",.42)
	tear_roll = _pivot(self,Vector3(-.54,.91,.56))
	var roll_core := _rod_on(tear_roll,Vector3(0,-.055,0),Vector3(0,.055,0),.058,"f7c14c",.45)
	roll_core.rotation.x = 0.
	var tab := _ball_on(tear_roll,Vector3(.05,0,.04),Vector3(.11,.085,.035),"ffe69e",.48)
	tab.rotation.y = .35
	tear_roll.visible = false

func set_carton_open(seal_progress:float,lid_angle:float,show_strip:bool) -> void:
	if lid_pivot:
		lid_pivot.rotation.x = -lid_angle
	if tear_left:
		var remain := maxf(0.,1. - seal_progress)
		tear_left.visible = show_strip and remain > .02
		tear_left.scale.x = maxf(.01,remain)
		tear_left.position.x = .54 * seal_progress
	if tear_roll:
		tear_roll.visible = show_strip and seal_progress > .01 and seal_progress < .99
		tear_roll.position = Vector3(-.54 + 1.08*seal_progress,.91 + .03*sin(seal_progress*PI),.55 + .06*seal_progress)
		var grow := .65 + .95*seal_progress
		tear_roll.scale = Vector3(grow,1.,grow)
		tear_roll.rotation.y = -seal_progress * TAU * 2.2

func pouch(font:Font) -> void:
	lettering = font
	# 柔和哑光磨砂内袋（足够厚实饱满，保证未揭晓前侧面/正面零穿模露馅）
	var body_p := pad(0,.58,0,1.38,1.16,1.12,.14,"fff0d8")
	body_p.material_override = fresh_mat("fff0d8",.78)
	var cuff := pad(0,1.15,0,1.42,.13,1.14,.04,"e68868")
	cuff.material_override = fresh_mat("e68868",.64)
	# 顶部轻巧软撕封膜（未打开时严密覆顶，拉开后向后平折收隐，绝不竖起遮挡双熊眼睛）
	pouch_top = _pivot(self,Vector3(0,1.2,-.55))
	var flap := pad(0,.03,.55,1.38,.06,1.1,.025,"f5c89e")
	flap.material_override = fresh_mat("f5c89e",.72)
	flap.reparent(pouch_top,false)
	label("松果小铺",0,.56,.58,.19,"a15040")
	for d in [-1.,1.]:
		ball(.48*d,.92,.565,.075,.075,.025,"e68868")
