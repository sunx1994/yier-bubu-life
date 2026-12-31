extends "res://scripts/morning/park/parts.gd"
const Kit = preload("res://scripts/morning/transit/kit.gd")
var kitchen := Kit.new()
var pan := Kit.new()
var board := Kit.new()
var knife := Kit.new()
var spoon := Kit.new()
var can := Kit.new()
var handle:MeshInstance3D
var crate := Kit.new()
var steam := Node3D.new()
var soup := Node3D.new()
var bowls:Array[Node3D] = []
var drops:Array[Node3D] = []
var chopped:Array[Node3D] = []
var fresh:Array[Node3D] = []
var produce:Array[Node3D] = []

func build(plants) -> void:
	add_child(can)
	cylinder(can,0,.39,.345,"28a8ac")
	cylinder(can,.16,.406,.043,"8ee5cb")
	cylinder(can,.176,.33,.022,"286372")
	cylinder(can,-.158,.412,.046,"ffdc77")
	can.rod(Vector3(-.12,-.09,0),Vector3(-.48,.135,0),.047,"2cbeb2")
	can.rod(Vector3(-.451,.114,0),Vector3(-.495,.143,0),.097,"ffcf55")
	can.rod(Vector3(.15,.115,0),Vector3(.296,.115,0),.035,"1c9297")
	can.rod(Vector3(.296,.115,0),Vector3(.296,-.10,0),.035,"1c9297")
	can.rod(Vector3(.15,-.10,0),Vector3(.296,-.10,0),.035,"1c9297")
	handle = can.rod(Vector3.ZERO,Vector3.UP,.045,"197f83")
	handle.rotation = Vector3.ZERO
	round_part(can,Vector3(0,0,.191),Vector3(.126,.13,.029),"fff6bf")
	for i in 24:
		drops.append(round_part(self,Vector3.ZERO,Vector3(.033,.061,.032),"8defff" if i%2 else "e1ffff"))
	add_child(crate)
	crate.pad(0,.125,0,.76,.25,.44,.05,"ca7843")
	for j in 2: crate.pad(0,.073+j*.157,0,.798,.067,.48,.023,"ffbf6e")
	crate.pad(0,.15,.241,.29,.16,.033,.02,"fff2cf")
	for i in 3:
		var fruit:Node3D = plants.fruit(i)
		add_child(fruit)
		produce.append(fruit)
		var berry:Node3D = plants.fruit(2)
		crate.add_child(berry)
		berry.position = Vector3((i-1)*.211,.31-.024*cos(i*3.),.04*cos(i*3.))
		berry.rotation.z = .36*(i-1)
	add_child(kitchen)
	kitchen.pad(0,.405,.86,4.26,.81,.98,.045,"bd7751")
	kitchen.pad(0,.804,.86,4.43,.129,1.13,.054,"ffca83")
	for i in 23:
		kitchen.pad((i-11)*.178,.662,1.363,.178,.153,.029,.009,"fff4d2" if i%2 else "ee8358")
	kitchen.add_child(board)
	board.position = Vector3(-1.25,.887,.92)
	board.pad(0,0,0,1.15,.069,.74,.055,"e59a56")
	for i in 2:
		var fruit:Node3D = plants.fruit(i)
		board.add_child(fruit)
		fruit.position = Vector3(-.31+i*.55,.137,.045)
		fruit.rotation.z = 1.45*i
		fresh.append(fruit)
	board.add_child(knife)
	knife.pad(0,-.09,0,.059,.184,.4,.025,"d6e6e8")
	knife.rod(Vector3(0,0,-.14),Vector3(0,.045,-.45),.047,"884d37")
	kitchen.add_child(pan)
	pan.position = Vector3(0,.885,.91)
	cylinder(pan,.016,.98,.09,"475f6a")
	cylinder(pan,.102,.82,.11,"df6242")
	cylinder(pan,.222,.93,.274,"fa7951")
	cylinder(pan,.339,.974,.064,"ffdfad")
	for side in [-1,1]:
		pan.pad(side*.537,.276,0,.253,.098,.189,.044,"8c4733")
		var bowl := Node3D.new()
		kitchen.add_child(bowl)
		bowls.append(bowl)
		cylinder(bowl,.026,.29,.052,"f6ebcb")
		round_part(bowl,Vector3(0,.117,0),Vector3(.495,.242,.495),"ffeed7")
		cylinder(bowl,.169,.505,.046,"54ac9e" if side>0 else "5898c9")
		cylinder(bowl,.20,.46,.023,"ffaf40")
		for i in 4:
			round_part(bowl,Vector3(.106*cos(i*1.57),.21,.103*sin(i*1.57)),Vector3(.094,.035,.065),"68ad43" if i%2 else "f15b36")
	pan.add_child(soup)
	cylinder(soup,.355,.899,.046,"ffac3e")
	for i in 21:
		var p := Vector3((i%5-2)*.15,.089,.13*(floorf(i/5.)-2.))
		chopped.append(round_part(kitchen,p,Vector3(.126,.097,.105),["f84624","ff8028","82c456"][i%3]))
	pan.add_child(spoon)
	spoon.rod(Vector3.ZERO,Vector3(0,.72,0),.036,"bb7642")
	round_part(spoon,Vector3.ZERO,Vector3(.158,.224,.084),"d99052")
	pan.add_child(steam)
	for i in 12:
		round_part(steam,Vector3.ZERO,Vector3.ONE,"fff7d9")

func prepare(g,u:float,clock:float) -> void:
	var chopping:bool = g.action=="chop"
	var stir:bool = g.action=="stir"
	var served:bool = g.kitchen=="served"
	var fill := smoothstep(.03,.42,u) if stir else 0. if g.kitchen=="cut" else 1.
	var slices := smoothstep(.14,.81,u) if chopping else 1.
	knife.visible = chopping
	knife.position = Vector3(.42-u*.87,.332-.089*cos(10.*PI*u),.07)
	for n in fresh:
		n.scale = Vector3.ONE*maxf(.01,1.-slices)
		n.visible = slices<1.
	soup.position.y = -.045*(1.-fill)
	soup.visible = fill>0.
	for i in chopped.size():
		var n := chopped[i]
		var a := i*2.4+u*TAU*1.6
		var r := .076*sqrt(i)
		var mix := smoothstep(.016*i,.016*i+.25,u) if stir else fill
		var from := board.position+Vector3((i%5-2)*.146,.08,.118*(floorf(i/5.)-2.))
		n.position = from.lerp(pan.position+Vector3(r*cos(a),.389,r*sin(a)),mix)+Vector3.UP*mix*(1.-mix)*2.6
		n.visible = slices>i/23.
	spoon.visible = stir
	spoon.position = Vector3(.22*cos(u*TAU*2.),.41,.2*sin(u*TAU*2.))
	spoon.rotation.z = -.58-.235*cos(u*TAU*2.)
	steam.visible = fill>.86
	for i in steam.get_child_count():
		var puff := steam.get_child(i)
		var t := fposmod(clock*.74+i*.24,1.)
		puff.position = Vector3(.203*(i%3-1)+.034*sin(5.*t+i),.37+.48*t,.1*sin(i))
		puff.scale = Vector3(.05,.086,.048)*maxf(.001,sin(t*PI))
	for i in 2:
		bowls[i].visible = served
		bowls[i].position = Vector3((2*i-1)*1.06,.916,1.04)
