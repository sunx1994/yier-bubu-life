extends "res://scripts/bear3d_lab/kitchen/interior.gd"
## A wide photo set. In fitting mode we see the centre, in prints also the two cabinets.
const LightRig = preload("res://scripts/bear3d_lab/lighting.gd")
const WOOD := "c0845f"
const IVORY := "fff1d8"
const LINEN := "8fc6b8"

func rail(x:float) -> void:
	box(self,Vector3(x,1.63,-1.89),Vector3(2.1,3.9,.24),"c88658",.09)
	box(self,Vector3(x,1.63,-1.74),Vector3(1.95,3.72,.11),"a76d4b",.05)
	for side in [-1,1]:
		box(self,Vector3(x+side,1.63,-1.56),Vector3(.106,3.87,.74),"e7aa77",.035)
	for h in [.04,.85,3.5]:
		box(self,Vector3(x,h,-1.51),Vector3(2.11,.122,.87),"ecb888",.045)
	var bar := pot(self,Vector3(x,2.987,-1.47),.037,2.04,BRASS)
	bar.rotation.z = PI*.5
	for i in 4:
		var holder := group(self,Vector3(x-.669+.435*i,2.942,-1.435))
		holder.rotation.y = -.91 if x<0. else .91
		var color:String = ["f5a6a0","fff0c9","599e9a","ebad57"][i if x<0. else 3-i]
		pot(holder,Vector3.ZERO,.018,.22,HONEY)
		for s in [-1,1]:
			box(holder,Vector3(s*.216,-.162,0),Vector3(.49,.052,.062),WOOD,.024).rotation.z = -.35*s
			box(holder,Vector3(s*.421,-.438,0),Vector3(.25,.469,.23),color,.098).rotation.z = s*.431
		box(holder,Vector3(0,-.799,0),Vector3(.754,1.165,.24),color,.115)
		box(holder,Vector3(0,-1.25,0),Vector3(.748,.044,.248),IVORY,.021)
	for i in 2:
		var p := Vector3(x+.885*i-.443,.41,-1.326)
		box(self,p,Vector3(.839,.531,.59),LINEN if i else IVORY,.048)
		box(self,p+Vector3(0,.21,0),Vector3(.873,.13,.64),"6fac9e" if i else "f7cb98",.037)
		box(self,p+Vector3(0,0,.3),Vector3(.33,.145,.023),WOOD,.011)
		box(self,p+Vector3(0,0,.317),Vector3(.263,.081,.016),IVORY,.007)

var boutique := false

func build() -> void:
	# Interior allocates these kitchen fixtures before build. Use only the studio lights.
	for unused in [sun,fill,pendant,stars]: unused.free()
	var lights := LightRig.new()
	add_child(lights)
	lights.build(self)
	lights.apply("studio")
	lights.key.shadow_enabled = true
	lights.key.shadow_opacity = .28
	lights.key.directional_shadow_max_distance = 14.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	lights.env.ambient_light_energy = .295
	lights.key.light_energy = .317
	lights.fill.light_energy = .166
	lights.rim.light_energy = .18
	box(self,Vector3(0,2.,-2.08),Vector3(11,6,.18),"f9d5b1")
	for i in 12:
		box(self,Vector3(0,-.263,-1.85+i*.52),Vector3(11,.144,.517),["efc193","f5cb9e","fbce9f"][i%3],.011)
	box(self,Vector3(0,.042,-1.91),Vector3(10,.48,.18),WOOD,.04)
	for s in [-1.,1.]: rail(3.246*s)
	if boutique:
		salon()
		return
	# Sunlit window, painted hills and scalloped fabric valance.
	box(self,Vector3(0,2.28,-1.89),Vector3(3.91,2.578,.189),IVORY,.09)
	box(self,Vector3(0,2.28,-1.78),Vector3(3.73,2.387,.053),"92c6d0",.019)
	for i in 7:
		var x := -1.53+.48*i
		oval(self,Vector3(x,1.5+.214*sin(i*2.),-1.71),Vector3(.69,.678,.08),"82bca2")
	for i in 3:
		oval(self,Vector3(-.975+.241*i,2.94+.09*(i%2),-1.7),Vector3(.47,.322,.068),IVORY)
	oval(self,Vector3(1.256,2.919,-1.709),Vector3(.496,.496,.067),"ffda7d")
	for x in [-1.84,0.,1.84]:
		box(self,Vector3(x,2.29,-1.601),Vector3(.086,2.42,.127),IVORY,.016)
	box(self,Vector3(0,2.219,-1.606),Vector3(3.75,.076,.148),IVORY,.018)
	box(self,Vector3(0,1.017,-1.655),Vector3(4.25,.183,.539),"e6a975",.06)
	for side in [-1,1]:
		for i in 4:
			var p := Vector3(side*(1.61+i*.14),2.4,-1.464-.08*(i%2))
			box(self,p,Vector3(.244,2.719,.223),"ffa987" if i%2 else "ffd0b1",.105).rotation.z = side*.107
		for i in 3:
			var h := .28+i*.157
			var x:float = side*(1.7+.151*i)
			oval(self,Vector3(x,1.19+h*.45,-1.275),Vector3(.163,h,.119),"619675").rotation.z = -side*.41
		pot(self,Vector3(side*1.905,1.255,-1.257),.23,.332,"ffbb6a",.75)
		pot(self,Vector3(side*1.905,1.387,-1.257),.244,.079,"ffe6bd")
	for i in 12:
		var x := -2.012+i*.366
		box(self,Vector3(x,3.708,-1.229),Vector3(.376,.74,.183),LINEN if i%2 else IVORY,.087)
		oval(self,Vector3(x,3.442,-1.219),Vector3(.377,.297,.191),LINEN if i%2 else IVORY)
	for layer in [[-.116,2.54,.15,WOOD],[-.044,2.498,.058,"ffe4ab"],[-.02,2.46,.04,"9ccbc2"],[-.009,2.299,.022,"c8e3d7"]]:
		pot(self,Vector3(0,layer[0],0),layer[1],layer[2],layer[3]).scale.z = .632


# The shop has pink velvet curtains, a brass arch and a pale inlaid podium.
func salon() -> void:
	box(self,Vector3(0,2.28,-1.78),Vector3(4.27,4.6,.12),"326665",.06)
	for i in 19:
		box(self,Vector3((i-9)*.229,1.96,-1.63),Vector3(.213,4.2,.095),"407d76" if i%2 else "44867d",.045)
	for i in 25:
		var a := PI*i/24
		var p := Vector3(cos(a)*1.79,1.93+sin(a)*1.79,-1.47)
		box(self,p,Vector3(.057,.25,.087),"ffcf85",.023).rotation.z = a
		if i%3==0: oval(self,p+Vector3(0,0,.083),Vector3.ONE*.105,"fff4bd")
	for s in [-1,1]:
		for i in 5:
			var p := Vector3(s*(1.61+i*.226),2.167,-1.26+(i%2)*.102)
			box(self,p,Vector3(.329,4.35,.301),"df8275" if i%2 else "f7a094",.137).rotation.z = s*.14
		box(self,Vector3(s*2.149,1.18,-1.044),Vector3(1.27,.131,.21),"ffce82",.064).rotation.z = s*.093
		for i in 3:
			var x:float = s*(1.25+i*.369)
			var y:float = 3.76-.334*(i%2)
			pot(self,Vector3(x,4.54,-.92),.016,2*(4.54-y),BRASS)
			pot(self,Vector3(x,y,-.92),.076,.106,HONEY)
			oval(self,Vector3(x,y-.129,-.92),Vector3.ONE*.235,"fff6bf")
	for i in 3:
		box(self,Vector3(0,2.63+i*.29,-1.421),Vector3(1.14,.04,.056),"6fa194",.018)
	for layer in [[-.116,2.74,.15,WOOD],[-.044,2.72,.058,BRASS],[-.02,2.64,.04,"fbe6c6"],[-.009,2.48,.022,"f6b7aa"]]:
		pot(self,Vector3(0,layer[0],0),layer[1],layer[2],layer[3]).scale.z = .64

func parcel() -> Node3D:
	var gift := group(self,Vector3.ZERO)
	box(gift,Vector3.ZERO,Vector3(.68,.46,.54),"ffe0be",.059)
	box(gift,Vector3(0,.18,0),Vector3(.731,.128,.592),"ed7974",.041)
	box(gift,Vector3(0,.01,0),Vector3(.111,.479,.599),"bd4257",.02)
	box(gift,Vector3(0,.242,0),Vector3(.721,.022,.109),"bd4257",.01)
	for s in [-1,1]:
		oval(gift,Vector3(s*.102,.326,0),Vector3(.224,.142,.107),"ee4f63").rotation.z = s*.44
	oval(gift,Vector3(0,.305,.044),Vector3.ONE*.13,"ffb344")
	return gift
