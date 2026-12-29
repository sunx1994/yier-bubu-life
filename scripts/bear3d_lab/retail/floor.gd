extends "res://scripts/bear3d_lab/kitchen/interior.gd"
## Only a visual kit. The original shops and mall retain their own walkable grids.
const SCALE := 2.6
const Atrium = preload("res://scripts/bear3d_lab/atrium/hall.gd")
var atrium: Atrium
const OAK := "c68b62"
const LINEN := "fff3db"
const COCOA := "754a3e"
const ROSE := "df7368"
const AQUA := "498e89"
const LEVEL := [AQUA,"ad85b6","c17748"]
const SHOPS := {"cloth":ROSE,"flower":"7ca468","mart":"59a6ab","books":"a7694a",
	"record":"5a6989","gallery":"ba87ac","cinema":"905385","restaurant":"ce7055","cafe":COCOA}
var chair: Node3D
var order: Node3D

static func world(at: Vector2,height:=0.) -> Vector3:
	return Vector3(at.x*SCALE,height,at.y*SCALE)

func tile(x,z,w,d,h,color,y:=0.,r:=0.05) -> MeshInstance3D:
	return box(self,world(Vector2(x,z),y+h/2.),Vector3(w*SCALE,h,d*SCALE),color,r)

func sign_at(x,z,y,title) -> void:
	var sign := Label3D.new()
	add_child(sign)
	sign.position = world(Vector2(x,z),y)
	sign.text = title
	sign.font_size = 64
	sign.pixel_size = 0.013
	sign.modulate = Color(LINEN)
	sign.outline_size = 3

func build_venue(c,id: String) -> void:
	# Reuse the rounded mesh palette without spawning a kitchen.
	for light in [sun,fill,pendant,stars]: light.free()
	if id=="mall1":
		atrium = Atrium.new()
		add_child(atrium)
		atrium.build(SCALE)
		return
	var hall := id.begins_with("mall")
	var accent: String = LEVEL[c.mall.level-1] if hall else SHOPS[id]
	tile(10,5,20,10,0.52,COCOA,-0.55,0.15)
	for i in 16:
		tile(10,(i+0.5)*0.625,19.99,0.622,0.12,["f3dfbf","f7e6c9"][i%2],-0.12,0.012)
	tile(10,0.08,20,0.16,4.8,LINEN)
	tile(10,0.19,20,0.1,0.24,accent,4.45)
	tile(10,9.12,3.96,1.16,0.04,accent)
	for side in [-1,1]:
		tile(10+side*0.3,9.1,0.75,0.1,0.04,LINEN,0.05).rotation.y = side*0.5
	if hall: _gallery(c.mall,accent)
	else: _boutique(c.store,accent)

func _gallery(m,accent: String) -> void:
	for i in 3:
		var key: String = m.LEVELS[m.level-1][i]
		var x: float = m.DOORS[i].x
		tile(x,1.21,5.24,1.96,4.1,SHOPS[key])
		tile(x,2.21,1.45,0.07,3.05,"43616a")
		for side in [-1.,1.]:
			tile(x+side*0.36,2.26,0.66,0.04,2.24,"b3dada",0.64)
			tile(x+side*1.62,2.22,1.27,0.08,1.85,"ffe3a4",0.82)
			_plant(self,world(Vector2(x+side*2.36,2.22)))
		for j in 12:
			tile(x+(j-5.5)*0.42,2.33,0.42,0.48,0.26,LINEN if j%2 else SHOPS[key],3.)
		sign_at(x,2.24,3.7,m.Catalog.TITLES[key])
	tile(m.LIFT.x,1.2,2.62,1.98,4.4,DARK)
	for side in [-1.,1.]: tile(m.LIFT.x+side*0.51,2.22,1.,0.08,3.32,"b6cfd4")
	sign_at(m.LIFT.x,2.24,3.86,str(m.level)+"F")
	# The atrium, kiosk and two escalators sit inside the original blocked rectangles.
	tile(10,6,6.97,1.94,0.68,accent)
	tile(10,6,6.8,1.8,0.12,"70b4bc",0.68)
	for i in 3:
		pot(self,world(Vector2(10,6),0.95+0.34*i),1.7-i*0.45,0.33,LINEN)
	for x in [7.45,12.55]:
		var plant := group(self,world(Vector2(x,6),0.81))
		plant.scale = Vector3.ONE*1.65
		_plant(plant,Vector3.ZERO)
	tile(2.5,6.25,2.24,1.68,1.24,accent)
	tile(2.5,6.25,2.3,1.71,0.2,LINEN,1.24)
	tile(2.5,5.86,1.75,0.16,1.26,accent,1.44)
	sign_at(2.5,5.96,2.08,["服务台","抓娃娃","纪念照"][m.level-1])
	for lane in [m.UP.y,m.DOWN.y]:
		for j in 12:
			tile(15.51+0.312*j,lane,0.312,0.92,0.22+0.225*j,"9ab2b1" if j%2 else "d8e2da")
		for side in [-1.,1.]:
			tile(17.23,lane+side*0.46,3.96,0.07,0.16,DARK,2.14).rotation.z = 0.27
	for x in [0.62,19.38]: _plant(self,world(Vector2(x,9.36)))

func _boutique(s,accent: String) -> void:
	var cafe: bool = s.kind=="cafe"
	for i in 3:
		var x: float = s.spots[s.RACKS[i]].x
		tile(x,0.92,5.3,1.42,4.32,accent)
		tile(x,1.63,4.97,0.13,3.04,"ead3af",0.26)
		tile(x,1.1,5.26,1.34,0.85,OAK)
		tile(x,1.41,5.32,0.78,0.16,LINEN,0.85)
		sign_at(x,1.66,3.82,s.Catalog.DISPLAYS[s.kind][i])
		for j in 3: display_item(self,world(Vector2(x+(j-1)*1.42,1.71),1.03),cafe,i)
	tile(3.12,7.87,5.36,3.3,1.34,accent)
	tile(3.12,7.87,5.42,3.36,0.17,LINEN,1.34)
	for i in 8: tile(0.9+i*0.64,9.55,0.12,0.04,1.15,OAK,0.08)
	tile(5.13,7.43,0.64,0.42,0.84,DARK,1.51)
	tile(5.14,7.66,0.54,0.03,0.56,"98d4c6",1.73)
	_plant(self,world(Vector2(4.81,8.64),1.51))
	if cafe:
		tile(2.68,7.37,1.45,0.95,1.54,COCOA,1.51)
		tile(2.68,7.82,1.35,0.1,0.33,BRASS,2.48)
		display_item(self,world(Vector2(2.7,8.17),1.51),true,0)
		_cafe_table(s.Dining.GUEST_Y)
	_cafe_table(s.spots.seat.y)
	chair = group(self,world(s.spots.seat)+Vector3.RIGHT*1.41)
	box(chair,Vector3(0,0.7,0),Vector3(1.55,0.26,1.45),accent,0.11)
	pot(chair,Vector3(0,0.29,0),0.28,0.58,COCOA)
	order = group(self,world(s.spots.seat,1.38)+Vector3.RIGHT*2.95)
	if cafe:
		for i in 3:
			var sample := group(order,Vector3.ZERO)
			display_item(sample,Vector3.ZERO,true,i)
	order.hide()

func _cafe_table(z: float) -> void:
	pot(self,world(Vector2(16.38,z),0.63),0.51,1.26,OAK)
	pot(self,world(Vector2(16.38,z),1.27),2.08,0.21,LINEN)
	_plant(self,world(Vector2(16.65,z-0.25),1.38))

func display_item(parent: Node3D,p: Vector3,cafe: bool,i: int) -> void:
	var color: String = [AQUA,ROSE,BRASS][i]
	if cafe:
		if i==0:
			pot(parent,p+Vector3.UP*0.38,0.45,0.76,LINEN,0.78)
			pot(parent,p+Vector3.UP*0.77,0.4,0.02,COCOA)
			box(parent,p+Vector3(0,0.38,0.38),Vector3(0.28,0.23,0.1),AQUA,0.05)
		elif i==1:
			for j in 3: pot(parent,p+Vector3.UP*(0.12+j*0.24),0.66,0.24,LINEN if j!=1 else ROSE)
			oval(parent,p+Vector3.UP*0.78,Vector3.ONE*0.35,ROSE)
		else:
			for j in 3: box(parent,p+Vector3.UP*(0.13+j*0.26),Vector3(1.23,0.26,1.04),OAK if j<2 else BRASS,0.12)
	elif i==0:
		box(parent,p+Vector3.UP*0.96,Vector3(1.41,1.74,0.61),color,0.21)
		for side in [-1,1]:
			box(parent,p+Vector3(side*0.87,1.1,0),Vector3(0.43,1.22,0.53),color,0.18).rotation.z = side*0.27
		for j in 3: oval(parent,p+Vector3(0,0.55+j*0.42,0.31),Vector3.ONE*0.14,LINEN)
	elif i==1:
		oval(parent,p+Vector3.UP*0.43,Vector3(1.68,1.24,1.68),color)
		pot(parent,p+Vector3.UP*0.22,1.01,0.22,color)
		oval(parent,p+Vector3.UP*1.11,Vector3.ONE*0.4,LINEN)
	else:
		for j in 4: box(parent,p+Vector3.UP*(0.18+j*0.36),Vector3(1.69,0.36,0.84),color if j%2 else LINEN,0.16)
