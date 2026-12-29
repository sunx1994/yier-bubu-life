extends Node3D
## Kitchen coordinates stay unchanged. Every addition uses the same metres
## for its visible mesh, navigation footprint and interaction side.
const Bounds := AABB(Vector3(-6.3,0,-4.2),Vector3(31.4,5,16.8))
const SPOTS := {
	"out":Vector3(9.25,0,-2.5), "visit":Vector3(13.8,0,-2.4),
	"relax":Vector3(11.7,0,5.95), "wash":Vector3(0.48,0,6.22),
	"bath":Vector3(-3.1,0,9.55), "sleep":Vector3(22,0,2.4),
	"read":Vector3(18.15,0,-1.9), "play":Vector3(21.35,0,7.35)
}
const TITLE := {"out":"玄关","visit":"电话","relax":"沙发","wash":"洗手台","bath":"浴缸","sleep":"床","read":"书架","play":"电脑"}
const C := "fff0d4"
const W := "b16c47"
const ROSE := "de8268"
const JADE := "6aaba3"
const BLUE := "77a6c1"
var kit
var screens := {}
var lamps: Array[OmniLight3D] = []

func trim(x,y,z,w,h,d,color,r:=0.06) -> MeshInstance3D:
	return kit.box(self,Vector3(x,y,z),Vector3(w,h,d),color,r)

func solid(x,z,w,d,h,color,r:=0.09) -> void:
	var center := Vector3(x,h/2,z)
	var size := Vector3(w,h,d)
	kit.block(center,size)
	kit.box(self,center,size,color,r)

func partition(x,z,w,d) -> void:
	# The low sill keeps the wall footprint readable from either side.
	solid(x,z,w,d,0.44,"daaa77")
	var panel: Node3D = kit.group(self,Vector3(x,0,z))
	kit.box(panel,Vector3(0,1.96,0),Vector3(w,3.82,d),"ffe1bc",0.08)
	kit.box(panel,Vector3(0,3.92,0),Vector3(w+0.04,0.13,d+0.04),C,0.05)
	screens[panel] = Vector3.AXIS_X if d>w else Vector3.AXIS_Z

func lamp(x,z) -> void:
	kit.pot(self,Vector3(x,1.79,z),0.45,0.73,"ffce81",1.42)
	kit.pot(self,Vector3(x,1.08,z),0.09,1.12,W)
	var light := OmniLight3D.new()
	add_child(light)
	light.position = Vector3(x,2.3,z+0.45)
	light.light_color = Color("ffd8a3")
	light.omni_range = 6.4
	lamps.append(light)

func build(h) -> void:
	kit=h
	# Replace the old east wall, leave the original chair indices intact.
	kit.walls[2].hide()
	trim(16,-0.23,4.2,18.8,0.4,16.8,W)
	trim(0,-0.23,8.4,13.2,0.4,8.4,W)
	for i in 24:
		trim(16,-0.05,-3.85+i*0.7,18.8,0.1,0.697,["efbe8d","f7ca99","eeb681"][i%3],0.012)
	for i in 12:
		trim(0,-0.05,4.55+i*0.7,13.2,0.1,0.697,"efbf89",0.01)
	for data in [[16,-4.21,18.8,0.22],[-6.63,8.4,0.24,8.4],[25.4,4.2,0.24,16.8],
			[-5.15,4.21,2.9,0.22],[1.26,4.21,1.9,0.22],[2.2,5.37,0.22,2.55],[2.2,11.84,0.22,1.52],
			[6.6,-3.18,0.24,2.04],[6.6,2.95,0.24,2.5],
			[16,-2.1,0.26,4.2],[16,6.9,0.26,2.6],[16,12.2,0.26,0.8]]:
		partition(data[0],data[1],data[2],data[3])
	_lounge()
	_bathroom()
	_bedroom()
	var dress := preload("res://scripts/bear3d_lab/home/decor.gd").new()
	add_child(dress)
	dress.dress(self)

func _lounge() -> void:
	trim(9.25,1.89,-3.96,2.96,3.8,0.24,W)
	trim(9.25,1.78,-3.79,2.62,3.58,0.16,JADE)
	trim(9.25,2.49,-3.68,1.95,1.27,0.10,"b4e4ed")
	kit.oval(self,Vector3(10.16,1.45,-3.55),Vector3.ONE*0.27,"fac25a")
	trim(9.25,0.014,-2.48,3.4,0.03,1.64,"dd9370")
	solid(13.63,-3.51,3.37,1.02,1.13,W)
	trim(13.7,1.38,-3.42,0.95,0.48,0.66,ROSE,0.18)
	trim(13.7,1.69,-3.38,1.18,0.22,0.46,"903f3d",0.1)
	lamp(12.4,-3.39)
	# Sofa, rug, low table and TV.
	trim(11.7,0.02,6.7,7.5,0.04,7.9,"e8a47d")
	trim(11.7,0.048,6.7,7.08,0.018,7.48,"f6d395")
	solid(11.7,3.64,5.75,2.12,0.74,ROSE,0.23)
	trim(11.7,1.26,2.94,5.63,1.83,0.71,"db7962",0.3)
	for x in [9.1,14.3]:
		trim(x,1.06,3.74,0.68,0.86,2.02,ROSE,0.31)
	for x in [10.54,12.86]:
		trim(x,0.85,3.94,2.27,0.39,1.46,"ffa280",0.18)
		trim(x,1.51,3.39,1.16,1.04,0.44,C if x<11 else JADE,0.21).rotation.z = 0.17
	solid(11.7,8.33,3.68,1.63,0.72,W,0.2)
	trim(11.7,0.78,8.33,3.84,0.18,1.71,C)
	kit._plant(self,Vector3(12.94,0.88,8.32))
	solid(11.7,11.86,5.4,1.0,0.76,W)
	trim(11.7,1.67,11.8,3.62,1.92,0.22,"38505a")
	trim(11.7,1.68,11.67,3.43,1.71,0.04,BLUE)

func _bathroom() -> void:
	trim(-2.19,0.02,8.45,8.7,0.036,8.17,"a9dcda")
	for i in 8:
		trim(-6.0+i*1.08,0.04,8.4,0.018,0.008,8.08,C)
		trim(-2.2,0.04,4.9+i*1.01,8.68,0.008,0.018,C)
	solid(0.61,5.07,2.48,1.39,1.17,JADE)
	trim(0.61,1.3,5.07,2.52,0.29,1.42,C,0.14)
	kit.oval(self,Vector3(0.6,1.46,5.15),Vector3(1.66,0.08,0.86),"86bbca")
	kit.pot(self,Vector3(0.6,1.72,4.58),0.085,0.63,W)
	trim(0.6,2.72,4.4,1.86,1.46,0.17,C)
	trim(0.6,2.72,4.51,1.65,1.25,0.07,"98cddc")
	solid(-5.02,9.62,2.78,4.82,1.17,C,0.54)
	trim(-5.02,1.17,9.62,2.23,0.11,4.17,"84cadc")
	for i in 7:
		kit.oval(self,Vector3(-5.65+0.52*(i%3),1.31,8.01+0.28*i),Vector3.ONE*(0.26+0.07*(i%4)),C)
	trim(-1.75,0.063,9.65,2.5,0.03,3.8,JADE)

func _bedroom() -> void:
	solid(22,-0.95,5.45,5.2,0.85,W)
	trim(22,0.96,-0.95,5.44,0.68,5.18,C,0.29)
	trim(22,1.51,-3.51,5.64,2.78,0.47,W,0.22)
	for x in [20.72,23.28]:
		trim(x,1.45,-2.36,2.15,0.55,1.2,C,0.26)
	trim(22,1.39,0.10,5.54,0.54,3.42,"aaa5d4",0.23)
	for i in 9:
		kit.oval(self,Vector3(20.39+1.61*(i%3),1.66,-0.94+1.0*(i/3)),Vector3(0.24,0.028,0.24),C)
	solid(17.72,-3.44,2.61,1.04,2.93,W)
	for i in 3:
		trim(17.72,0.44+0.94*i,-2.89,2.39,0.79,0.06,"75513c")
		for j in 5:
			trim(16.85+0.36*j,0.41+i*0.94,-2.78,0.28,0.68-j*0.043,0.25,[BLUE,C,ROSE,JADE][(i+j)%4])
	trim(21,0.02,4.8,6.8,0.04,3.95,"b6cadb")
	solid(21.55,9.82,6.06,1.94,1.26,W)
	trim(21.5,1.35,9.82,6.18,0.19,2.1,C)
	trim(21.6,2.32,10.29,2.53,1.64,0.17,"364551")
	trim(21.6,2.32,10.18,2.33,1.42,0.09,BLUE)
	trim(21.6,1.51,9.42,1.94,0.08,0.61,"56717c")
	lamp(19.25,9.9)

func cutaway(eye: Vector3, center: Vector3, overview: bool) -> void:
	for panel in screens:
		# Hide tall partitions on the camera side, preserving solid low walls.
		var pos: Vector3 = panel.position
		var axis: int = screens[panel]
		panel.visible = not overview and (eye[axis]-pos[axis])*(center[axis]-pos[axis])>0 and absf(center[axis]-pos[axis])>1.35
