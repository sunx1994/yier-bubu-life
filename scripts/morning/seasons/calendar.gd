extends RefCounted
## The existing game day is the only clock. No migration or wall-clock dependence.
const NAMES := ["春","夏","秋","冬"]
const FESTS := ["花信节","流萤夜","丰收节","初雪节"]
const GAMES := ["一起插花","点亮萤灯","接红苹果","堆小雪熊"]
const COLORS := ["d45471","167575","b65524","386ca0"]
const Logbook = preload("res://scripts/morning/diary/journal.gd")

static func season(day:int) -> int:
	return ((day-1)%28)/7

static func festive(day:int) -> bool:
	return day%7 in [6,0]

static func sky(l) -> int:
	if l.flags.has("rain_day") or l.day%7==2: return 2
	if season(l.day)==3: return 3
	return 1 if l.day%7==4 else 0

static func stamps(l) -> Array:
	var value = l.souvenirs.get("festivals")
	var good := [0,0,0,0]
	if value is Array and value.size()==4:
		for i in 4:
			var d = value[i]
			if d is int and d>0 and d<=l.day and season(d)==i and festive(d): good[i] = d
	return good

static func finish(c) -> bool:
	var l = c.life
	if l.flags.has("season_done"): return false
	l.flags.season_done = true
	var i := season(l.day)
	if festive(l.day):
		var marks := stamps(l)
		if not marks[i]: marks[i] = l.day
		l.souvenirs.festivals = marks
	Logbook.note(l,l.day,"season",[i,festive(l.day)])
	l.change(0,15,[0,0,0,4,8])
	for k in [3,4]: c.breakfast.needs[k] = mini(100,c.breakfast.needs[k]+(4 if k==3 else 8))
	return true

static func drift(c,indoor:bool) -> void:
	var i := season(c.life.day)
	if sky(c.life)==2: return
	var t:float = c.elapsed
	var snow := i==3
	if not indoor:
		c.draw_rect(c.SCREEN,Color(["ffbabb0b","ffe05c0a","ff974719","afdcff25"][i]))
	for n in (16 if indoor else (126 if snow else 36)):
		var scale := .55+fmod(n*2.37,.95)
		var span := 46. if indoor else 760.
		var y := fposmod(n*83.21+t*scale*(51. if snow else 40.),span)
		var x := fposmod(n*113.41+t*scale*18.+sin(t*1.6+n)*12.-(0. if indoor else c.camera_x*.64),82. if indoor else 1340.)
		var p := Vector2(x-30,y-20)
		if indoor:
			if n%2 and c.memories.print_image: continue
			var corner := Vector2(738,139) if n%2 else Vector2(986,159)
			p = c.flat.camera*(corner+Vector2(x,y+x*.065))
			scale *= .55
		if snow: c.draw_circle(p,2.4*scale,Color("fffffff0"),true,-1,true)
		elif i==1:
			c.draw_circle(p,2.2*scale,Color(1.,.97,.61,.4+.34*sin(n+t*2.)),true,-1,true)
		else:
			var v := Vector2.from_angle(t*1.7+n)*scale*3.
			c.draw_line(p-v,p+v,Color("ffb5c9e6" if i==0 else "e88332df"),3.6*scale,true)
