extends "res://scripts/bear3d_lab/kitchen/interior.gd"
## Coordinates are in the original HQ grid. No second collision map.
const HQ = preload("res://scripts/hq.gd")
const SCALE := 2.6
const TEAMS := ["519688","de8263","628fbd"]
const OAK := "ce9062"
var partitions: Array[Node3D] = []
var colleagues: Array[Node3D] = []
var chair := Node3D.new()

static func world(at: Vector2, y := 0.) -> Vector3:
	return Vector3(at.x*SCALE,y,at.y*SCALE)

func block_at(x,z,w,d,h,color,base:=0.,r:=0.06) -> MeshInstance3D:
	return box(self,world(Vector2(x,z),base+h/2),Vector3(w*SCALE,h,d*SCALE),color,r)

func furnish() -> void:
	# The shared furniture kit also allocates its two kitchen-only nodes.
	pendant.free()
	stars.free()
	add_child(sun)
	sun.rotation_degrees = Vector3(-56,-32,0)
	sun.light_color = Color("fff1d9")
	sun.light_energy = 0.275
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(fill)
	fill.rotation_degrees = Vector3(-27,140,0)
	fill.light_energy = 0.14
	block_at(10,5,20,10,0.34,OAK,-0.36)
	for j in 20:
		block_at(10,j*0.5+0.25,20,0.499,0.09,["edc797","f4d3a9","f6d8b2"][j%3],-0.09,0.012)
	block_at(10,0,20,0.15,4.3,"f8e6c7")
	for x in [5.75,9.8,14.25]:
		# Low rails remain when a partition lies between the lens and the bear.
		block_at(x,2.25,0.13,4.5,0.38,OAK)
		partitions.append(block_at(x,2.25,0.13,4.5,3.52,"f5dfbf",0.38))
	for x in [1.55,4.01,12.1,16.4,18.45]:
		block_at(x,0.1,1.8,0.09,2.18,"a4dae0",1.55)
		block_at(x,0.17,1.92,0.13,0.12,CREAM,1.5)
		block_at(x,0.17,0.05,0.04,2.21,CREAM,1.55)
	# Elevator, meeting table, break room and manager's desk.
	block_at(7.625,0.1,2.12,0.19,3.95,DARK)
	for x in [7.16,8.09]: block_at(x,0.22,0.91,0.13,3.54,"91b9b7")
	block_at(7.625,0.32,0.45,0.09,0.16,BRASS,3.61)
	block_at(2.27,2.76,3.55,1.66,1.12,TEAMS[0])
	block_at(2.27,2.76,3.88,1.89,0.2,CREAM,1.12,0.15)
	_plant(self,world(Vector2(2.27,2.76),1.32))
	block_at(12.87,3.28,2.09,1.99,1.33,TEAMS[1])
	block_at(12.87,3.28,2.19,2.08,0.18,CREAM,1.33)
	block_at(12.35,2.97,0.55,0.59,1.18,DARK,1.51)
	pot(self,world(Vector2(12.04,3.55),1.72),0.25,0.42,BRASS)
	block_at(17.75,2.58,3.8,0.98,1.24,OAK)
	block_at(17.75,2.58,3.96,1.1,0.16,CREAM,1.24)
	_plant(self,world(Vector2(19.12,2.58),1.4))
	for i in 3:
		var x: float = HQ.DESKS[i]
		block_at(x,7.85,6.26,3.9,0.04,["b5d7c4","f1b999","b5cede"][i])
		block_at(x,8.13,5.39,1.22,1.18,TEAMS[i])
		block_at(x,8.13,5.48,1.26,0.17,CREAM,1.18)
		for offset in [-1.83,0.,1.83]:
			var px: float = x+offset
			block_at(px,8.28,0.09,0.09,0.43,DARK,1.35)
			block_at(px,8.28,0.92,0.09,1.32,DARK,1.67)
			block_at(px,8.22,0.83,0.04,1.10,"8dc9cd",1.78)
			block_at(px,7.75,0.65,0.2,0.09,TEAMS[i],1.35)
		_plant(self,world(Vector2(x+0.91,8.32),1.35))
	add_child(chair)
	box(chair,Vector3(0,0.69,0),Vector3(1.43,0.28,1.2),MINT,0.13)
	pot(chair,Vector3(0,0.28,0),0.24,0.56,DARK)
	chair.hide()
	for i in 7:
		var pal := group(self,Vector3.ZERO)
		colleagues.append(pal)
		var fur: String = ["d79d68","eed3ad","b77d5f","ead2b6","c89072","e8b681","996856"][i]
		oval(pal,Vector3(0,0.84,0),Vector3(1.34,1.55,1.16),TEAMS[i/2] if i<6 else DARK)
		box(pal,Vector3(0,1.86,0),Vector3(1.66,1.36,1.36),fur,0.61)
		for side in [-1.,1.]:
			oval(pal,Vector3(0.55*side,2.46,0),Vector3.ONE*0.44,fur)
			oval(pal,Vector3(0.31*side,1.8,0.67),Vector3.ONE*0.14,"312939")
		oval(pal,Vector3(0,1.64,0.67),Vector3(0.24,0.14,0.11),"51322e")
	var dress := preload("res://scripts/bear3d_lab/office/decor.gd").new()
	add_child(dress)
	dress.dress(self)

# Follow the same clocks and paths as the 2D coworkers, including lunch.
func sync_staff(c) -> void:
	var h = c.hq
	for i in 6:
		var pal := colleagues[i]
		pal.visible = not HQ.Social.absent(c.life,i)
		if not pal.visible: continue
		var p := Vector2(HQ.DESKS[i/2]+(-1.83 if i%2==0 else 1.83),7.28)
		if h.meal_seat==i and h.meal_at>0.:
			p = h.meal_path.sample_baked(h.meal_at)
		elif h.delegate_routes.has(i):
			var path: Curve2D = h.delegate_routes[i]
			var length := path.get_baked_length()
			var at := clampf((h.elapsed_move-0.18*(i%2))*maxf(h.STEP_SPEED,length/4.25),0.,length)
			p = path.sample_baked(at if h.gathering else length-at)
		pal.position = world(p)
		pal.rotation.y = 0. if p.y>6 or p.y<2 else PI/2
	var t: float = h.round_time-h.ROUND_START
	var fraction := clampf(minf(t,2*h.LEG+h.HELLO-t)/h.LEG,0.,1.)
	colleagues[6].position = world(h.rounds.sample_baked(fraction*h.rounds.get_baked_length()))
