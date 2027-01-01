extends RefCounted
## Distances, velocities and heights in metres. Scene geometry samples the same profile.
const Journal = preload("res://scripts/morning/diary/journal.gd")
const TITLES := ["小熊练习场","雪松森林道","白杉峰挑战赛"]
const DIST := [132.,222.,306.]
const GRADE := [.094,.162,.235]
const WIDTH := [8.8,7.9,7.4]
const COLOR := ["258572","226ab0","c54542"]
const NAMES := ["一二","布布","赤豆"]
const CREW := ["雪梨","赤豆","泡泡","北北"]
const ROLES := ["学转弯","约比赛","捡松果","打板蜡"]
const KEYS := {KEY_R:"race",KEY_1:"0",KEY_2:"1",KEY_3:"2",KEY_V:"view",KEY_TAB:"swap",
	KEY_ESCAPE:"back",KEY_K:"back",KEY_E:"go",KEY_ENTER:"go",KEY_SPACE:"jump",KEY_C:"snap",KEY_N:"talk"}
const STEP := 1./120.
const DEFAULT := {"best":[0,0,0,0,0,0],"wins":[0,0,0],"met":[0,0,0,0],"helped":0}
class Skier:
	var d := 0.
	var x := 0.
	var speed := 0.
	var vx := 0.
	var y := 0.
	var vy := 0.
	var air := false
	var down := 0.
	var safe := 0.
	var boost := 0.
	var lean := 0.
	var brake := false
	var gates := 0
	var falls := 0
	var time := 0.
	var launches := 0
	var landing := 0.
var riders:Array[Skier] = []
var mode := "lobby"
var course := 0
var lead := 0
var race := false
var view := 0
var clock := 0.
var countdown := 0.
var bank := 0.
var age := 0.
var guest := -1
var wax := false
var guide := false
var quest := false
var collected := {}
var records:Dictionary
var hint := ""
var shout := ""
var notice := 0.
var rank := 1
var improved := false
var last_photo := ""
var held := {}
var jump := false
var ramps := []
var gates := []
var nuts := []
var rocks := []

func _init(l) -> void:
	records = DEFAULT.duplicate(true)
	var old = l.souvenirs.get("ski")
	if old is Dictionary:
		for k in ["best","wins","met"]:
			var row = old.get(k)
			if row is Array and row.size()==records[k].size():
				for i in row.size():
					if row[i] is int and row[i]>=0 and row[i]<=99999999: records[k][i] = row[i]
		if old.get("helped")==1: records.helped = 1
	select_course(0)

func select_course(i:int) -> void:
	course = i
	ramps = [[],[112.],[62.,151.,241.]][i]
	rocks = [[],[Vector2(-4.4,53),Vector2(4.4,148),Vector2(-3.9,185)],
		[Vector2(4.,38),Vector2(-4.5,100),Vector2(3.7,128),Vector2(-4.,203),Vector2(4.,279)]][i]
	gates.clear()
	nuts.clear()
	for j in [4,7,10][i]:
		var d:float = 21.+j*28.
		gates.append(Vector2(center(d)+(-1. if j%2 else 1.)*(.75+i*.61),d))
		for k in 2:
			var at:float = d-5.+k*10.
			nuts.append(Vector2(center(at)+(1.27 if k else -1.27),at))

func center(d:float) -> float:
	return [1.3,4.8,5.4][course]*sin(d/[24.,18.,15.][course])+.92*course*sin(d/9.)

func height(d:float) -> float:
	var y:float = -GRADE[course]*d+.36*sin(d*.105)
	for end in ramps:
		var u:float = d-end
		if u>=-5. and u<=0.: y += 1.26*pow(1.+u/5.,2)
	return y

func pitch(d:float) -> float:
	return atan((height(d+.13)-height(d-.13))/.26) if not at_lip(d) else .19

func at_lip(d:float) -> bool:
	for end in ramps:
		if absf(d-end)<.16: return true
	return false

func save(c) -> void:
	c.life.souvenirs.ski = records.duplicate(true)
	c.route_checkpoint()

func stop_keys() -> void:
	held.clear()
	jump = false

func talk(c,i:int) -> void:
	guest = i
	var known:bool = records.met[i]>0
	match i:
		0:
			guide = not guide
			hint = "沿着薄荷绿标记转弯，按住 S 刹车，过旗门有加速。" if guide else "标记收好啦，试着自己找一条线吧。"
		1:
			race = true
			hint = "上次的冠军，这次我可要追上你！" if records.wins.max()>0 else "我也参赛！选好雪道，咱们三个比一场。"
		2:
			quest = true
			hint = "上次的松果还在我口袋里！陪我再捡三颗吧。" if records.helped else "帮我在一趟里捡三颗松果，滑到终点好吗？"
		3:
			wax = true
			hint = "雪板打好蜡啦。自由滑阻力更小，比赛统一用标准板。"
	if known and i in [0,3]: hint = "又见面啦！"+hint
	if records.met[i]!=c.life.day:
		records.met[i] = c.life.day
		save(c)
	c.play_cue("pop")

func begin() -> void:
	stop_keys()
	mode = "ski"
	last_photo = ""
	age = 0.
	countdown = 3. if race else 1.
	clock = 0.
	bank = 0.
	notice = 0.
	hint = ""
	view = 0
	rank = 1
	improved = false
	collected.clear()
	riders.clear()
	for j in (3 if race else 2):
		var r := Skier.new()
		r.x = [-2.45,0.,2.45][j] if race else (j*2-1)*1.3
		riders.append(r)

func command(c,id:String) -> void:
	if id=="back":
		stop_keys()
		if mode=="lobby": c.close_ski()
		else:
			mode = "lobby"
			age = 0.
			hint = ""
			guest = -1
		return
	if mode=="lobby":
		if id in ["0","1","2"]: select_course(id.to_int())
		elif id=="race":
			race = not race
			hint = ""
		elif id=="talk": talk(c,(guest+1)%4)
		elif id in ["npc0","npc1","npc2","npc3"]: talk(c,id.right(1).to_int())
		elif id=="swap": lead = 1-lead
		elif id=="go":
			begin()
			c.play_cue("start")
	elif id=="snap" and c.vista and c.vista.flash<=0. and age>.5 and not c.testing:
		if c.vista.photo(c):
			c.vista.flash = .28
			last_photo = c.vista.saved_basename
			if mode=="result":
				diary(c)
				save(c)
			say("滑雪合影已收进相册")
			c.play_cue("bell")
		else: say("照片保存失败")
	elif mode=="result":
		if id=="go": begin()
	elif id=="view": view = (view+1)%3
	elif id=="jump" and countdown<=0.: jump = true
	elif id=="swap" and not race:
		lead = 1-lead
		jump = false
		say("换"+NAMES[lead]+"领滑")

func say(words:String) -> void:
	notice = 1.18
	shout = words

func ahead(a:Skier,b:Skier) -> bool:
	if a.time>0.: return b.time==0. or a.time<b.time
	return a.d>b.d

func place() -> int:
	var n := 1
	for r in riders:
		if ahead(r,riders[lead]): n += 1
	return n

func diary(c) -> void:
	var row := [course,lead,rank if race else 0]
	if last_photo!="": row.append(last_photo)
	Journal.note(c.life,c.life.day,"ski",row)

func finish(c) -> void:
	mode = "result"
	age = 0.
	notice = 0.
	stop_keys()
	rank = place()
	if race:
		var ms := maxi(1,roundi(riders[lead].time*1000.))
		var slot := course*2+lead
		improved = records.best[slot]==0 or ms<records.best[slot]
		if improved: records.best[slot] = ms
		if rank==1: records.wins[course] = mini(99999999,records.wins[course]+1)
	if quest and collected.size()>=3: records.helped = 1
	diary(c)
	save(c)
	c.play_cue("bell")

func tick(c,dt:float) -> void:
	age += dt
	notice = maxf(0.,notice-dt)
	if mode!="ski": return
	bank += dt
	while bank+1.e-9>=STEP and mode=="ski":
		bank -= STEP
		if countdown>0.:
			countdown = maxf(0.,countdown-STEP)
			continue
		clock += STEP
		for i in riders.size():
			if riders[i].time==0.: move(i)
		avoid_overlap()
		jump = false
		if riders[lead].time>0.: finish(c)

# Give the player right of way. Only the computer skiers yield.
func avoid_overlap() -> void:
	for i in riders.size():
		if i==lead: continue
		var r := riders[i]
		for j in riders.size():
			if j!=lead and j>=i: continue
			var other := riders[j]
			var d := r.d-other.d
			if absf(d)>=2.1 or absf(r.y-other.y)>1.9: continue
			var side := signf(r.x-other.x)
			if side==0.: side = 1. if i>j else -1.
			var separation := sqrt(maxf(0.,4.41-d*d))
			if absf(r.x-other.x)<separation:
				var edge:float = WIDTH[course]-.85
				var mid := center(r.d)
				var target := other.x+side*separation
				r.x = clampf(target,mid-edge,mid+edge)
				if r.x!=target and d<=0.: r.speed = minf(r.speed,other.speed*.84)
				r.vx = side*maxf(0.,side*r.vx)

func pressed(a:int,b:int) -> bool:
	return held.has(a) or held.has(b)

func move(i:int) -> void:
	var r := riders[i]
	var pilot := riders[lead]
	var manual := i==lead
	var steer := float(int(pressed(KEY_D,KEY_RIGHT))-int(pressed(KEY_A,KEY_LEFT)))
	var push := float(pressed(KEY_W,KEY_UP))
	var brake := pressed(KEY_S,KEY_DOWN)
	var tuck := held.has(KEY_SHIFT)
	var hop := manual and jump
	if not manual:
		var side := 1. if i==1 else -1.
		var lane:float = [-2.25,0.,2.25][i] if race else side*1.3
		var goal := center(r.d+r.speed*.37)+lane
		var speed:float = [10.,13.8,16.6][course]+(.67 if i==2 else 0.)
		if not race:
			var bend := center(r.d+r.speed*.34)
			var offset := clampf(pilot.x-center(pilot.d),-2.7,2.7)
			goal = bend+offset+side*2.57
			if absf(goal-bend)>4.6: goal = bend+offset-side*2.57
			for rock in rocks:
				var remaining:float = rock.y-r.d
				if remaining>-.5 and remaining<r.speed*.7+1.5:
					if rock.x<0.: goal = maxf(goal,bend+rock.x+2.1)
					else: goal = minf(goal,bend+rock.x-2.1)
					# A partner alongside the player may have no room to carve around a rock.
					if remaining>1. and remaining<r.speed*.36:
						var landing_x := r.x+r.vx*remaining/r.speed
						if absf(landing_x-center(rock.y)-rock.x)<1.95: hop = true
			speed = clampf(pilot.speed+(pilot.d-r.d+.7)*1.96,0.,24.)
		steer = clampf((goal-r.x)*.62-r.vx*.15,-1.,1.)
		push = clampf((speed-r.speed)*.63,0.,1.)
		brake = r.speed>speed+.61
		tuck = not race and r.speed<speed-1.
	r.safe = maxf(0.,r.safe-STEP)
	r.boost = maxf(0.,r.boost-STEP)
	r.landing = maxf(0.,r.landing-STEP)
	if r.down>0.:
		r.down = maxf(0.,r.down-STEP)
		steer = clampf((center(r.d)-r.x)*.25,-1.,1.)
		push = 0.
		tuck = false
	r.brake = brake and not r.air
	r.lean = move_toward(r.lean,steer,STEP*4.6)
	var prev := r.d
	if not r.air:
		var slope := pitch(r.d)
		var drag := .017 if not (tuck or (wax and not race)) else .011
		var accel := -9.81*sin(slope)-.24+push*3.6+.72*float(tuck)+3.7*float(r.boost>0.)-drag*r.speed*r.speed
		if not race and not manual and not r.brake and r.down<=0.:
			accel += clampf((pilot.d-r.d)*1.5,0.,5.)
		if r.brake: accel -= 11.5
		elif r.speed<3.: accel = maxf(1.65,accel)
		r.speed = clampf(r.speed+STEP*(accel-absf(r.lean)*.48),0.,23.)
		var grip := minf(9.,r.speed*.83)
		r.vx = move_toward(r.vx,r.lean*grip,STEP*(14.+grip))
		if hop and r.down<=0.:
			r.air = true
			r.vy = 5.2+sin(slope)*r.speed
			r.launches += 1
	r.d += r.speed*STEP
	r.x += r.vx*STEP
	if not r.air:
		for end in ramps:
			if prev<=end and r.d>end:
				r.air = true
				r.y = height(end)
				r.vy = maxf(1.2,r.speed*.22)
				r.launches += 1
				if manual: say("腾空！")
	if r.air:
		r.vy -= STEP*9.81
		r.y += STEP*r.vy
		if r.y<=height(r.d):
			r.air = false
			r.landing = .24
			r.vy = 0.
	if not r.air: r.y = height(r.d)
	var mid := center(r.d)
	var edge:float = WIDTH[course]-.85
	var hit := absf(r.x-mid)>edge
	if hit:
		r.x = mid+signf(r.x-mid)*edge
		r.vx = signf(mid-r.x)*2.3
	if r.safe<=0. and not r.air:
		for rock in rocks:
			if absf(r.d-rock.y)<.88 and absf(r.x-mid-rock.x)<1.22: hit = true
		if hit:
			r.speed *= .38
			r.down = .81
			r.safe = 1.53
			r.falls += 1
			if manual: say("摔了一跤，往雪道中间转")
	for gate in gates:
		if prev<gate.y and r.d>=gate.y and absf(gate.x-r.x)<2.62 and r.down<=0.:
			r.gates += 1
			r.boost = .82
	if manual:
		for j in nuts.size():
			var nut:Vector2 = nuts[j]
			if not collected.has(j) and absf(r.d-nut.y)<1. and absf(r.x-nut.x)<1.22 and r.y-height(r.d)<1.5:
				collected[j] = true
				say("松果  ×  %d"%collected.size())
	if not race and not manual and r.d>=DIST[course]-1.:
		r.d = DIST[course]-1.
		r.y = height(r.d)
		r.speed = 0.
	elif r.d>=DIST[course]:
		r.time = clock-(r.d-DIST[course])/maxf(.01,r.speed)
		r.d = DIST[course]
