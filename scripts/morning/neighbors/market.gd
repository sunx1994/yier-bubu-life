extends "res://scripts/morning/park/bank.gd"
## Everything fixed on the square is batched with the bank in two MultiMeshes.
const SHOPS := [-6.4,0.,6.4]
const CREAM := "fff0cd"
const WOOD := "ac6240"
const GREEN := "387e6d"
const GOLD := "ffb237"
const RED := "dc5945"

func _ground() -> void:
	for j in 12:
		for i in range(-12,13):
			var tint:String = ["eebf91","f1c697","efbd8b","f2c997"][(i*7+j*j)%4]
			_box(i*1.18+(j%2)*.59,-.054,j*.795-3.34,1.166,.106,.783,tint)

func _furniture() -> void:
	for i in [-13.,-10.,-3.85,3.85,10.,13.]:
		_bloom(i,-4.05,.99 if absf(i)>9. else .766,int(i)%2!=0)
	for i in 3:
		var x:float = SHOPS[i]
		if i!=1: _stall(x,i==0)
		else: _mail()
		for d in [-1,1]:
			_planter(x+d*2.61,-2.16,i)
			_lamp(x+d*2.67,-3.4)
	for j in 36:
		var x := (j-17.5)*.75
		var h := 4.87-.64*cos(x*.98)
		var angle := -.547*sin(x*.98)
		_part(0,Vector3(x,h,-3.27),Vector3(.93,.045,.046),WOOD,angle)
		_box(x,h-.083,-3.27,.08,.201,.083,WOOD)
		_part(1,Vector3(x,h-.21,-3.27),Vector3(.184,.238,.184),"fff8a8" if evening else "ffbf45")
	for x in [-11.,-8.,-5.,-2.,1.,4.,7.,10.]:
		_planter(x,6.43,1)

func _lamp(x:float,z:float) -> void:
	_box(x,1.95,z,.129,3.91,.129,GREEN)
	_box(x,.26,z,.26,.55,.251,GREEN)
	_box(x,3.47,z,.57,.118,.54,GREEN)
	_box(x,3.74,z,.42,.49,.42,"fff5a0" if evening else "fff0be")
	_box(x,4.04,z,.661,.12,.61,GREEN)
	_box(x,4.154,z,.414,.12,.39,GREEN)
	_part(1,Vector3(x,4.276,z),Vector3.ONE*.166,GOLD)

func _planter(x:float,z:float,style:int) -> void:
	_box(x,.189,z,1.13,.38,.78,WOOD)
	_box(x,.371,z,1.226,.127,.89,"e69a64")
	for j in 10:
		var p := Vector3(x+sin(j*2.4)*.486,.551+.14*sin(j*8.7),z+cos(j*2.4)*.301)
		_part(1,p,Vector3(.447,.492,.366),"5ba252" if j%2 else "99c347",j*.679)
		_part(1,p+Vector3.UP*.212,Vector3(.205,.245,.209),["ff7887","fff6e2","ffbe3b"][(j+style)%3])

func _stall(x:float,flowers:bool) -> void:
	var color := GREEN if flowers else RED
	_box(x,.834,-2.936,3.618,1.164,1.337,WOOD)
	for j in 12:
		_box(x+(j-5.5)*.298,.869,-2.259,.277,1.044,.08,"e19760")
	for d in [-1.,1.]:
		var post:float = x+d*1.77
		_box(post,2.52,-2.79,.119,2.58,.146,WOOD)
		_box(post,1.87,-2.79,.145,.169,.167,GOLD)
		for j in 12:
			_part(0,Vector3(post-d*.297,.574,-2.143),Vector3(.073,1.059,.132),WOOD,PI*j/12.)
		_part(1,Vector3(post-d*.297,.574,-2.08),Vector3(.218,.218,.217),GOLD)
	for j in 11:
		var stripe:String = CREAM if j%2 else color
		var cx := x+(j-5)*.392
		_box(cx,3.77,-2.83,.397,.24,2.005,stripe)
		_box(cx,3.532,-1.882,.397,.424,.17,stripe)
		_part(1,Vector3(cx,3.326,-1.887),Vector3(.392,.365,.18),stripe)
	_box(x,1.44,-2.88,3.93,.163,1.564,CREAM)
	_box(x,1.96,-3.39,3.335,.983,.15,"995333")
	_box(x,1.978,-3.11,3.396,.112,.519,"ffc080")
	for j in 7:
		var cx := x+(j-3)*.494
		if flowers:
			_box(cx,1.73,-2.539,.373,.443,.404,"ef8852" if j%2 else "a4d9c8")
			for k in 5:
				var p := Vector3(cx+.165*sin(k*3.9),1.949+.092*cos(k*6.8+j),-2.53+.16*cos(k*3.9))
				_part(1,p,Vector3(.259,.49,.213),"69af5e",k*.67)
				_part(1,p+Vector3.UP*.249,Vector3(.238,.312,.213),["ff8c99","ffca30",CREAM][(k+j)%3])
		else:
			_part(1,Vector3(cx,2.218,-3.06),Vector3(.491,.359,.504),"ffc35d")
			_part(1,Vector3(cx,1.777,-2.57),Vector3(.413,.803,.456),"cc7136",-.256)
			for k in 3:
				_part(1,Vector3(cx+.034*(k-1),1.819+.113*(k-1),-2.355),Vector3(.21,.054,.048),"ffcb73",-.28)

func _mail() -> void:
	var x := 1.29
	_box(x,1.368,-2.659,1.139,2.398,1.081,RED)
	_part(1,Vector3(x,2.569,-2.66),Vector3(1.143,.741,1.077),RED)
	_box(x,2.296,-2.067,.917,.188,.076,"592d2e")
	_box(x,2.448,-2.026,.988,.103,.265,"fa955e")
	_box(x,.122,-2.622,1.31,.244,1.231,GREEN)
	_box(x,1.64,-2.082,.7,.453,.075,CREAM)
	for d in [-1,1]:
		_part(0,Vector3(x+d*.17,1.728,-2.032),Vector3(.413,.038,.03),RED,-d*.567)
		_box(-1.023+d*.997,.436,-2.669,.148,.878,.853,GREEN)
		_box(-1.023+d*.997,.967,-2.982,.119,1.534,.142,GREEN)
	for i in 3:
		_box(-1.023,.753,-2.925+.282*i,2.476,.119,.258,"cc744c")
		_box(-1.023,1.139+.28*i,-2.921,2.476,.246,.134,"df8854")
