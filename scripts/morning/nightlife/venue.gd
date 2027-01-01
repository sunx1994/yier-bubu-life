extends "res://scripts/morning/roastery/room.gd"
const Kit = preload("res://scripts/morning/transit/kit.gd")
var bars := []
var screen:Label3D
var skewers := []
var skewer_mats := []
var skewer_spices := []
var dishes := []
var coals := []
var embers := []
var ember_mats := []
var water_glints := []
var sparks := []
var frills := []
var stage_lamps := []

func build(_dark:bool) -> void:
	var rig := Lighting.new()
	add_child(rig)
	rig.build(self)
	rig.env.background_color = Color("1f2246")
	rig.env.ambient_light_color = Color("e8dbff")
	rig.env.ambient_light_energy = .35
	rig.env.tonemap_exposure = .85
	rig.key.light_color = Color("ffdab4")
	rig.key.light_energy = .38
	rig.key.shadow_opacity = .44
	rig.key.look_at_from_position(Vector3(-3,7,4),Vector3.ZERO)
	rig.rim.light_color = Color("ffc1cb")
	rig.rim.light_energy = .18

func glow(node:MeshInstance3D,col:String,power:=1.) -> void:
	var mat = node.material_override
	mat.emission_enabled = true
	mat.emission = Color(col)
	mat.emission_energy_multiplier = power

func fresh_mat(col:String,rough:=.58,emit:="",power:=0.,metallic:=0.) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col)
	mat.roughness = rough
	mat.metallic = metallic
	if emit != "":
		mat.emission_enabled = true
		mat.emission = Color(emit)
		mat.emission_energy_multiplier = power
	return mat

func ball(x,y,z,w,h,d,col:String) -> MeshInstance3D:
	var node := surface(SphereMesh.new(),Vector3(x,y,z),col)
	node.scale = Vector3(w,h,d)
	return node

func furnish(outside:bool,font:Font) -> void:
	lettering = font
	if outside: river()
	else: studio()
	_batch()
	_finish_rounds()

func studio() -> void:
	_box(0,2.8,-4.6,22,8,.22,"362550")
	for i in range(-17,18):
		pad(i*.5,2.73,-4.46,.45,7.,.25,.11,"583967" if i%2 else "48305e")
	for j in range(-8,13):
		_box(0,-.07,j*.61,21,.14,.593,"72516c" if j%2 else "775571")
	for side in SIDE:
		# 落地主音箱 + 高低音振膜 + 金色饰环 + 指示灯
		pad(side*5.57,1.6,-3.93,1.52,3.3,.86,.184,"231d40")
		for y in [.84,2.3]:
			for i in 3: _dial(side*5.57,y,-3.5+.04*i,1.25-.34*i,.08,["ffb460","3a3156","915091"][i])
			_dial(side*5.57,y,-3.38,.28,.05,"d8d5e8")
		glow(pad(side*5.57,3.04,-3.48,.46,.05,.04,.02,"75f3ea"),"6ef2e8",.9)
		glow(pad(side*6.56,2.35,-3.83,.065,5.1,.15,.028,"fd63b2"),"ff4f98")
		# 丝绒卡座沙发 + 暖色抱枕（外侧装饰不挡人）
		for i in 4:
			var x:float = side*(2.02+i*1.33)
			pad(x,.66,-1.94,1.33,1.45,1.12,.28,"b44571")
			pad(x,.43,-1.16,1.36,.48,1.34,.18,"ed8192")
			pad(x,.17,-1.22,1.36,.31,1.24,.1,"652f59")
		var pillow := pad(side*5.55,.84,-1.32,.66,.54,.26,.14,"ffd27d" if side<0 else "8ce6f2")
		pillow.rotation = Vector3(-.18,-side*.22,side*.12)
		# 复古吊灯 + 金属顶帽
		for j in 4:
			var x:float = side*(3.82+j*.62)
			var y:float = 4.49-.46*(j%2)
			rod(Vector3(x,6.,-2.4),Vector3(x,y+.18,-2.4),.014,"2f2041")
			_tin(x,y+.2,-2.4,.28,.1,"4b3963")
			glow(ball(x,y,-2.4,.31,.45,.31,"ffdb81"),"ffbe45",.88)
	# 歌词大屏与霓虹边框
	for i in 3:
		pad(0,2.82,-4.16+.11*i,8.87-.22*i,3.63-.22*i,.19,.09,["211f44","70ede5","29244e"][i])
	glow(pad(0,4.46,-3.87,8.21,.045,.05,.02,"7ffada"),"77ffdd",1.1)
	glow(pad(0,1.18,-3.87,8.21,.038,.05,.02,"ff72b8"),"ff65b0",.9)
	for i in 31:
		var x := (i-15)*.244
		var col:String = ["ee5bad","ff896c","ffd865","72dfd0"][int(i/4)%4]
		var bar := pad(x,1.73,-3.824,.142,.62,.052,.025,col)
		glow(bar,col,.48)
		bars.append(bar)
	label("♪",-3.48,3.38,-3.76,.66,"ffca7e")
	label("♪",3.48,3.38,-3.76,.66,"ffca7e")
	screen = label("",0,3.79,-3.76,.456,"fff2d6")
	# 圆形小舞台 + 霓虹地台灯珠
	_tin(0,.07,.49,6.28,.14,"352550")
	_tin(0,.15,.49,6.2,.06,"f597bf")
	_tin(0,.195,.49,6.09,.049,"825385")
	_tin(0,.216,.49,4.5,.018,"9c6da2")
	var bulb_mat := fresh_mat("ffe79a",.3,"ffcf62",.95)
	for i in 36:
		var a := TAU*i/36.
		var lamp := ball(sin(a)*2.9,.225,.49+cos(a)*2.9,.1,.068,.1,"ffe087")
		lamp.material_override = bulb_mat
		stage_lamps.append(lamp)
	# 两盏柔和气氛灯（不增加额外光源数量）
	for sign in SIDE:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = Vector3(sign*3.21,3.,-1.14)
		lamp.omni_range = 5.9
		lamp.light_energy = 1.72
		lamp.light_color = Color("f77dbd" if sign<0 else "72d9f9")
		frills.append(lamp)

func river() -> void:
	# 夜间河面与远岸城市剪影灯火
	_box(0,-.3,-16,60,.18,25,"1f3f66")
	for i in 42:
		var x := i*.84-18.
		var y := 2.6+1.44*sin(i*7.5)+.54*cos(i*.8)
		_box(x,y*.5,-16,y*.15+.54,y,.85,"333c66" if i%2 else "463c67")
		for j in range(1,int(y*3.)):
			if (j+i)%3: _box(x,j*.31,-15.55,.34,.124,.09,"f2c37a" if j%2 else "76b4cb")
		for j in 6:
			_box(x+sin(j*8.+i)*.29,-.19,-5.2-j*1.45+sin(i*4.),.36+.26*cos(i+j),.018,.085,"d39d67" if j%3==0 else "4f85a6")
	# 动态河面波光灯影（轻量自发光条，无额外光源）
	var warm_glint := fresh_mat("ffd187",.25,"ffbe59",.75)
	var cool_glint := fresh_mat("7fd8e8",.25,"5cc6dc",.55)
	for i in 18:
		var gx := -8.2 + i*.96
		var gz := -4.9 - fmod(i*2.37,6.2)
		var glint := surface(BoxMesh.new(),Vector3(gx,-.175,gz),"ffd187")
		glint.scale = Vector3(.58+.22*sin(i*1.9),.016,.11)
		glint.material_override = warm_glint if i%3!=0 else cool_glint
		water_glints.append(glint)
	# 河岸木栈道与护栏
	for i in range(-6,13):
		_box(0,-.09,i*.57,21,.18,.555,"986248" if i%2 else "ad7253")
	for i in range(-4,5): _box(i*2.,.64,-3.51,.16,1.38,.16,WOOD)
	for y in [.43,1.27]: _box(0,y,-3.51,20,.136,.143,HONEY)
	for side in SIDE:
		_box(side*5.58,2.57,-2.6,.132,5.34,.133,WOOD)
		for j in 3:
			_tin(side*(5.08+j*.34),.42,-1.86,.42,.8,"426c56")
			for i in 5:
				_part(1,Vector3(side*(5.08+j*.34)+sin(i)*.21,1.,-1.86+cos(i)*.21),Vector3(.31,1.,.19),"65a776",sin(i)*.38)
	# 串灯与大红夜市灯笼（带金边帽和红穗）
	for i in range(-12,13):
		var x := i*.648
		var p := Vector3(x,3.98+x*x*.032,-2.56)
		rod(p,Vector3(x+.648,3.98+pow(x+.648,2)*.032,-2.56),.025,"333452")
		if i%4==0:
			_tin(x,p.y-.04,p.z,.24,.08,"e8b959")
			_tin(x,p.y-.56,p.z,.24,.08,"e8b959")
			rod(Vector3(x,p.y-.6,p.z),Vector3(x,p.y-.84,p.z),.022,"e24833")
			glow(ball(x,p.y-.3,p.z,.58,.66,.58,"ff6642"),"f2542e",.56)
		else:
			glow(ball(x,p.y-.11,p.z,.17,.22,.17,"ffed95"),"ffcf66",1.55)
	# 招牌放在阿川正上方，避开棉棉耳朵与顶部 HUD
	rod(Vector3(-5.05,3.45,-2.18),Vector3(-5.05,3.02,-2.18),.035,WOOD)
	rod(Vector3(-3.35,3.45,-2.18),Vector3(-3.35,3.02,-2.18),.035,WOOD)
	pad(-4.2,2.74,-2.18,2.52,.78,.22,.1,"a34131")
	pad(-4.2,2.74,-2.12,2.34,.64,.08,.06,"c85a3f")
	label("阿 川 烧 烤",-4.2,2.74,-2.02,.334,"fff5c6")
	# 长木凳与餐桌
	for side in SIDE:
		pad(side*2.39,.184,-.249,4.54,.38,1.28,.118,"824026")
		pad(side*2.39,.427,-.249,4.58,.18,1.29,.087,HONEY)
	pad(0,.718,1.39,7.72,.25,1.73,.12,"c48350")
	for x in [-3.36,3.36]: _box(x,.32,1.42,.23,.72,.26,WOOD)
	# 桌角外侧小巧调料碟与茶杯（不与主菜混淆）
	for x in [-3.42,3.42]:
		_tin(x,.88,1.74,.52,.075,MILK)
		_tin(x-.08,.92,1.74,.2,.028,"c74d2c")
		_tin(x+.1,.92,1.74,.2,.028,"d99f42")
		_cup(x*.93,.85,1.02,.52,TEAL,true)
	# 精修烧烤炭炉（炉体+两侧把手+深色炭底+错落呼吸红炭+银灰烤网+后侧金属保温架）
	coals.append(pad(0,.98,1.62,4.42,.38,1.12,.11,"363544"))
	coals.append(pad(0,1.16,1.62,4.52,.06,1.18,.03,"545264"))
	coals.append(pad(0,1.13,1.62,4.16,.07,.92,.02,"251c1d"))
	for side in SIDE:
		coals.append(pad(side*2.34,1.04,1.62,.16,.07,.44,.03,"7f7d8f"))
		# 后侧金属保温架立柱
		coals.append(pad(side*2.02,1.24,1.06,.06,.24,.06,.02,"8b8a9c"))
	# 后侧金属保温架横栏（z=1.06，y=1.34，清楚标示保温区）
	for z_bar in [.96,1.06,1.16]:
		coals.append(pad(0,1.33,z_bar,4.14,.035,.035,.012,"a3a2b4"))
	# 3 组独立可呼吸的炽红木炭材质
	for m in 3:
		ember_mats.append(fresh_mat(["e84f26","ff7232","d63d1f"][m],.68,["ff521c","ff7d30","e83e18"][m],.68))
	# 错落木炭块（自然角度与明暗）
	for i in 22:
		var cx := (i - 10.5) * .186 + sin(i*2.7)*.03
		var cz := 1.62 + cos(i*3.4)*.24
		var emb := ball(cx,1.165+fmod(i*.013,.03),cz,.22+fmod(i*.05,.12),.12+fmod(i*.03,.05),.26+fmod(i*.07,.16),"fb773a")
		emb.rotation = Vector3(sin(i*1.9)*.22,i*.7,cos(i*2.3)*.25)
		emb.material_override = ember_mats[i%3]
		coals.append(emb)
		embers.append(emb)
	# 烤网纵横细条
	for i in 19:
		var x := (i-9)*.215
		coals.append(pad(x,1.225,1.62,.028,.028,.98,.01,"7a7680"))
	for z_off in [-.32,0.,.32]:
		coals.append(pad(0,1.228,1.62+z_off,4.12,.026,.026,.01,"6c6873"))
	# 3 种烤串（严格保持索引 0 羊肉串、1 鸡翅、2 玉米 与 UI 顺序一致！）
	_build_skewers()
	# 6 道菜品（严格保持索引 0 卤鸭脚、1 卤豆干、2 毛豆、3 凉茶、4 汽水、5 白酒）
	_build_dishes()
	# 火星与袅袅轻烟
	var spark_mat := fresh_mat("ffc956",.25,"ff9824",1.35)
	var smoke_mat := fresh_mat("d9d4e2",.95)
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_mat.albedo_color.a = .36
	for i in 18:
		var p := ball(0,0,0,.08,.1,.085,"ffb842")
		p.material_override = spark_mat if i < 11 else smoke_mat
		sparks.append(p)

func _build_skewers() -> void:
	for j in 3:
		var item := Kit.new()
		add_child(item)
		skewers.append(item)
		var meat_mat := fresh_mat(["df5b32","e58f40","ffd043"][j],.48)
		skewer_mats.append(meat_mat)
		var spice_group := Node3D.new()
		item.add_child(spice_group)
		skewer_spices.append(spice_group)
		if j == 0:
			# 0 羊肉串：竹签 + 肥瘦相间肉块 + 脆绿青椒块
			item.rod(Vector3(0,0,-.62),Vector3(0,0,.86),.026,"f5d293")
			var meat_cols := ["d9542d","f5d9b5","72b346","d9542d","c94825"]
			for i in 5:
				var piece := item.pad(0,0,(i-2)*.2,.34 if i!=1 else .27,.22,.19,.075,meat_cols[i])
				piece.rotation = Vector3(sin(i*1.7)*.12,cos(i*2.1)*.18,sin(i*2.6)*.26)
				if i in [0,3,4]: piece.material_override = meat_mat
		elif j == 1:
			# 1 烤鸡翅：经典双平行细竹签 + 饱满弧形鸡翅 + 焦香斜刀烤痕
			for sx in [-.11,.11]:
				item.rod(Vector3(sx,0,-.58),Vector3(sx,0,.84),.021,"f5d293")
			var wing_main := item.surface(SphereMesh.new(),Vector3(-.02,.01,.04),"e58f40")
			wing_main.scale = Vector3(.58,.24,.82)
			wing_main.material_override = meat_mat
			var wing_tip := item.surface(SphereMesh.new(),Vector3(.16,.02,-.24),"e58f40")
			wing_tip.scale = Vector3(.34,.18,.44)
			wing_tip.rotation.y = -.45
			wing_tip.material_override = meat_mat
			var wing_joint := item.surface(SphereMesh.new(),Vector3(-.13,.01,.32),"e58f40")
			wing_joint.scale = Vector3(.32,.2,.34)
			wing_joint.material_override = meat_mat
			# 两道焦香烤痕
			for k in 2:
				var mark := item.pad(-.01,.115,-.06+k*.24,.36,.025,.055,.01,"7a3619")
				mark.rotation.y = .32
		else:
			# 2 烤玉米：竹签 + 饱满金黄甜玉米棒 + 环绕玉米粒凸起
			item.rod(Vector3(0,0,-.54),Vector3(0,0,.86),.03,"f5d293")
			var cob := item.rod(Vector3(0,0,-.42),Vector3(0,0,.44),.215,"ffd043")
			cob.material_override = meat_mat
			for row in 6:
				var rz := -.34 + row*.136
				for col_i in 6:
					var a := col_i * TAU / 6. + (row%2)*.52
					var kernel := item.surface(SphereMesh.new(),Vector3(cos(a)*.185,sin(a)*.185,rz),"ffe066")
					kernel.scale = Vector3(.1,.1,.115)
					kernel.material_override = meat_mat
		# 撒料（微辣红椒碎 + 孜然粒，受 s.spice 控制显隐）
		for k in 14:
			var sp := item.pad(sin(k*2.1)*.14,.125,.38*cos(k*1.7),.046,.026,.042,.012,"e83b24" if k%2==0 else "ffd86e")
			sp.reparent(spice_group,false)

func _build_dishes() -> void:
	for i in 6:
		var dish := Kit.new()
		add_child(dish)
		dishes.append(dish)
		dish.position = Vector3(-2.17+i*.86,.855,1.5)
		if i < 3:
			# 宽口浅瓷盘（不同盘边微调让菜色更跳跃）
			dish.rod(Vector3.ZERO,Vector3.UP*.055,.46,MILK)
			dish.rod(Vector3.UP*.048,Vector3.UP*.082,.41,"f4ead7" if i!=2 else "e6efe3")
		if i == 0:
			# 0 卤鸭脚（重点辨识度）：红亮酱汁底 + 香菜叶 + 3 只完整油亮鸭掌（胫骨小腿+扇形蹼掌+三根张开鸭趾）
			dish.rod(Vector3.UP*.076,Vector3.UP*.092,.34,"7f2b16")
			var glaze := fresh_mat("9c3818",.22)
			var claw_tip := fresh_mat("70240f",.3)
			for j in 3:
				var foot := Node3D.new()
				dish.add_child(foot)
				var ang := j * 2.08 + .35
				foot.position = Vector3(sin(ang)*.12,.115+j*.028,cos(ang)*.11)
				foot.rotation = Vector3(.12,ang + .45,(j-1)*.14)
				# 鸭胫骨小腿 + 顶部圆关节
				var shin := dish.rod(Vector3(0,.02,-.24),Vector3(0,.01,.02),.044,"9c3818")
				shin.material_override = glaze
				shin.reparent(foot,false)
				var knob := dish.surface(SphereMesh.new(),Vector3(0,.025,-.25),"b84b26")
				knob.scale = Vector3(.11,.095,.11)
				knob.material_override = glaze
				knob.reparent(foot,false)
				# 扇形宽掌心（蹼掌主体）
				var palm := dish.surface(SphereMesh.new(),Vector3(0,0,.09),"9c3818")
				palm.scale = Vector3(.23,.068,.2)
				palm.material_override = glaze
				palm.reparent(foot,false)
				# 三根清晰张开的鸭趾 + 微弯趾尖 + 趾间蹼片
				for t_i in [-1.,0.,1.]:
					var toe_end := Vector3(t_i*.125,.018,.28 - absf(t_i)*.035)
					var toe := dish.rod(Vector3(t_i*.03,0,.05),toe_end,.031,"9c3818")
					toe.material_override = glaze
					toe.reparent(foot,false)
					var tip := dish.surface(SphereMesh.new(),toe_end+Vector3(t_i*.015,-.012,.028),"70240f")
					tip.scale = Vector3(.05,.045,.065)
					tip.material_override = claw_tip
					tip.reparent(foot,false)
				for w_i in [-.5,.5]:
					var web := dish.pad(w_i*.11,.003,.16,.11,.022,.14,.01,"b64e27")
					web.rotation.y = w_i*.38
					web.material_override = glaze
					web.reparent(foot,false)
			# 点缀香菜绿叶与白芝麻
			for c in 4:
				var ca := c*1.6+.5
				dish.pad(sin(ca)*.24,.105,cos(ca)*.22,.09,.022,.06,.01,"54a348")
		elif i == 1:
			# 1 卤豆干：整齐叠放的厚实菱形切块深棕豆干片 + 葱花红椒圈
			var tofu_mat := fresh_mat("9f562b",.46)
			for j in 6:
				var a := j*TAU/6.
				var sl := dish.pad(sin(a)*.17,.125+j*.018,cos(a)*.15,.22,.062,.16,.018,"9f562b")
				sl.rotation = Vector3(.18,a+.78,.12)
				sl.material_override = tofu_mat
			var top_sl := dish.pad(0,.225,0,.22,.062,.16,.018,"b56734")
			top_sl.rotation = Vector3(.08,.78,0)
			top_sl.material_override = tofu_mat
			for c in 5:
				dish.pad(sin(c*2.1)*.11,.265,cos(c*2.1)*.11,.048,.024,.048,.01,"55ad4a" if c%2==0 else "e04233")
		elif i == 2:
			# 2 毛豆：翠绿饱满弯豆荚（每根豆荚由 2-3 颗鼓鼓豆粒连成）+ 红椒丝
			var pod_mat := fresh_mat("68a83e",.52)
			for j in 7:
				var ang := j*2.15+.2
				var r := .19 if j < 5 else .06
				var py := .12 + (j/5)*.065
				var pod := Node3D.new()
				dish.add_child(pod)
				pod.position = Vector3(sin(ang)*r,py,cos(ang)*r)
				pod.rotation = Vector3(.15*sin(j),ang+1.1,.22*cos(j))
				for b in [-1.,0.,1.]:
					var bean := dish.surface(SphereMesh.new(),Vector3(b*.085,absf(b)*.014,absf(b)*.02),"68a83e")
					bean.scale = Vector3(.115,.085,.095)
					bean.material_override = pod_mat
					bean.reparent(pod,false)
			for c in 3:
				dish.pad(sin(c*2.4)*.12,.22,cos(c*2.4)*.12,.09,.022,.028,.01,"e64834")
		elif i == 3:
			# 3 凉茶：琥珀茶色玻璃扎杯 + 把手 + 柠檬片 + 吸管
			dish.rod(Vector3.ZERO,Vector3.UP*.03,.28,"e6decb")
			var tea_mat := fresh_mat("cc6c22",.18)
			var glass := dish.rod(Vector3.UP*.03,Vector3.UP*.52,.175,"cc6c22")
			glass.material_override = tea_mat
			dish.rod(Vector3.UP*.5,Vector3.UP*.55,.168,"f5dfb3")
			# 杯把
			dish.rod(Vector3(.17,.42,0),Vector3(.28,.42,0),.026,"e8e3d5")
			dish.rod(Vector3(.28,.42,0),Vector3(.28,.16,0),.026,"e8e3d5")
			dish.rod(Vector3(.28,.16,0),Vector3(.17,.16,0),.026,"e8e3d5")
			# 圆润鲜黄柠檬片与斜插吸管
			var lemon := dish.surface(SphereMesh.new(),Vector3(-.13,.54,.03),"ffe04d")
			lemon.scale = Vector3(.18,.18,.045)
			lemon.rotation = Vector3(.12,.25,.42)
			dish.rod(Vector3(.04,.46,0),Vector3(.11,.74,.03),.022,"f45a47")
		elif i == 4:
			# 4 汽水：清爽透亮冰蓝玻璃汽水瓶 + 白色瓶贴 + 银色瓶盖
			dish.rod(Vector3.ZERO,Vector3.UP*.03,.24,"e6decb")
			var soda_mat := fresh_mat("67d0df",.15)
			var body_b := dish.rod(Vector3.UP*.03,Vector3.UP*.42,.145,"67d0df")
			body_b.material_override = soda_mat
			var shoulder := dish.surface(SphereMesh.new(),Vector3.UP*.42,"67d0df")
			shoulder.scale = Vector3(.285,.22,.285)
			shoulder.material_override = soda_mat
			var neck := dish.rod(Vector3.UP*.48,Vector3.UP*.68,.062,"89e2ee")
			neck.material_override = soda_mat
			dish.rod(Vector3.UP*.67,Vector3.UP*.72,.072,"d9dce6")
			dish.rod(Vector3.UP*.18,Vector3.UP*.34,.152,"fffdf7")
			dish.pad(0,.26,.148,.13,.09,.02,.008,"2e90b8")
		else:
			# 5 白酒：经典白瓷红标小酒瓶 + 配套白瓷小酒盅（清亮酒面）
			dish.rod(Vector3.ZERO,Vector3.UP*.035,.32,"d4b896")
			var porcelain := fresh_mat("fff7ea",.2)
			var bottle := dish.rod(Vector3(-.09,.035,0),Vector3(-.09,.48,0),.135,"fff7ea")
			bottle.material_override = porcelain
			var b_top := dish.surface(SphereMesh.new(),Vector3(-.09,.48,0),"fff7ea")
			b_top.scale = Vector3(.265,.18,.265)
			b_top.material_override = porcelain
			var b_neck := dish.rod(Vector3(-.09,.53,0),Vector3(-.09,.65,0),.058,"fff7ea")
			b_neck.material_override = porcelain
			dish.rod(Vector3(-.09,.64,0),Vector3(-.09,.71,0),.068,"dc392c")
			dish.pad(-.09,.28,.132,.14,.21,.025,.01,"d93a2b")
			dish.pad(-.09,.28,.145,.07,.12,.015,.006,"ffe8b8")
			# 配套白瓷小酒盅
			var shot := dish.rod(Vector3(.17,.035,.06),Vector3(.17,.19,.06),.088,"fff7ea")
			shot.material_override = porcelain
			dish.rod(Vector3(.17,.175,.06),Vector3(.17,.195,.06),.072,"d9eef7")
