extends RefCounted
const Song = preload("res://scripts/morning/nightlife/song.gd")
const Book = preload("res://scripts/morning/diary/journal.gd")
const NAMES := ["一二","布布","棉棉","阿橘","麦吉"]
const FOOD := ["羊肉串","鸡翅","玉米"]
const MENU := ["卤鸭脚","卤豆干","毛豆","凉茶","汽水","白酒"]
const PRICE := [4,3,2,2,2,5]
const BASE := {"best":[0,0],"last":0,"songs":0,"duck":0,"wine":0,"grills":0,"friends":0}
var rec := BASE.duplicate(true)
var stage := "invite"
var guests := [false,false,false]
var song := 0
var lead := 1
var age := 0.
var hint := ""
var notice := 0.
var chat := 0
var photos := ["",""]
var chart := []
var next := 0
var holding := false
var score := 0
var streak := 0
var combo := 0
var verdict := ""
var blink := 0.
var grill := []
var selected := 0
var served := 0
var orders := [0,0,0,0,0,0]
var recipient := 1
var spice := false
var mate := false
var eat := -1
var bite := 0.
var scene := 0
var player:AudioStreamPlayer
var live := false
var music:AudioStreamWAV
var fee := 0
var last_clock := 0.
var ordered_from_stall := false
var last_press := -1.
var closing := false
var save_failed := false

func _init(l) -> void:
	var old = l.souvenirs.get("nightlife")
	if old is Dictionary:
		for key in ["last","songs","duck","wine","grills","friends"]:
			var value = old.get(key)
			if value is int and value>=0 and value<=999999: rec[key] = value
		if old.get("best") is Array and old.best.size()==2:
			for i in 2:
				if old.best[i] is int and old.best[i]>=0 and old.best[i]<=100: rec.best[i] = old.best[i]
	rec.last = clampi(rec.last,0,1)
	song = rec.last
	if rec.wine>l.day: rec.wine = 0

func group() -> Array:
	var a := [0,1]
	for i in 3:
		if guests[i]: a.append(i+2)
	return a

func change(to:String) -> void:
	stage = to
	age = 0.
	hint = ""
	notice = 0.
	if to in ["stall","cook","table","order"]: scene = 1
	else: scene = 0

func say(words:String) -> void:
	hint = words
	notice = 3.1

func save(c) -> void:
	c.life.souvenirs.nightlife = rec.duplicate(true)
	c.evening_checkpoint()

func remember(c) -> void:
	var data := [song,lead,score] if scene==0 else [served,orders[0],int(orders[5]>0)]
	if photos[scene]!="": data.append(photos[scene])
	Book.note(c.life,c.life.day,"karaoke" if scene==0 else "bbq",data)
	save(c)

func add_stats(c,delta:Array) -> void:
	c.life.change(0,0,delta)
	for j in 5: c.breakfast.needs[j] = clampi(c.breakfast.needs[j]+delta[j],0,100)

func pay(c,cost:int,minutes:int) -> bool:
	var l = c.life
	if l.coins<cost:
		say("还差 %d 币，这次先不点啦。"%(cost-l.coins))
		return false
	var duration := maxi(0,1080-l.minutes)+minutes
	if l.minutes+duration>=1440:
		say("太晚啦，今天先一起回家吧。")
		return false
	l.change(cost,duration,[0,0,0,0,0])
	fee += cost
	for i in 3:
		if guests[i]: rec.friends |= 1<<i
	return true

func start_song(c) -> void:
	if not pay(c,6,25): return
	save(c)
	change("sing")
	photos[0] = ""
	score = 0
	streak = 0
	combo = 0
	next = 0
	holding = false
	last_clock = 0.
	last_press = -1.
	blink = 0.
	chart.clear()
	for b in [4,5,6,8,9,10,12,13,14,16,17,18,20,21,22,24,25,26]:
		chart.append([float(b),1.25 if b%8==2 else 0.])
	if player:
		music = Song.render(song,lead)
		player.stream = music
		player.volume_db = -80. if c.life.muted else -3.
		player.play()

func beat() -> float:
	return age/Song.BEAT[song]

func judge(points:int) -> void:
	holding = false
	next += 1
	blink = .42
	verdict = ["搭档接住啦","不错","完美！"][points]
	if points==0: streak = 0
	else:
		streak += 1
		combo = maxi(combo,streak)
		score += points

func hit(down:bool) -> void:
	if next>=chart.size(): return
	var note:Array = chart[next]
	var diff:float = beat()-note[0]
	if not down:
		if holding: judge(2 if diff>=note[1]-.16 else 0)
		return
	if holding or age-last_press<.09: return
	last_press = age
	if absf(diff)>.37:
		if diff<-.37 and diff>-.85: judge(0)
		return
	if note[1]>0.: holding = true
	else: judge(2 if absf(diff)<.18 else 1)

func stop_audio() -> void:
	if player: player.stop()
	holding = false

func sing(c,dt:float) -> void:
	# Follow the audible playback clock, with a monotonic fallback for muted
	# devices and a deterministic timebase in movie capture.
	if player and live and player.playing:
		var t := player.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
		age = maxf(last_clock,t)
	last_clock = age
	blink = maxf(0.,blink-dt)
	while next<chart.size():
		var diff:float = beat()-chart[next][0]
		if holding and diff>=chart[next][1]: judge(2)
		elif not holding and diff>.37: judge(0)
		else: break
	if beat()>=Song.COUNT:
		stop_audio()
		score = roundi(100.*score/(chart.size()*2))
		rec.best[song] = maxi(score,rec.best[song])
		rec.last = song
		rec.songs += 1
		change("result")
		add_stats(c,[0,-2,0,4,6])
		remember(c)
		c.play_cue("bell")

func start_grill(c) -> void:
	if not pay(c,9,30): return
	save(c)
	change("cook")
	photos[1] = ""
	grill.clear()
	orders.fill(0)
	c.play_cue("toss")
	served = 0
	selected = 0
	spice = false
	for i in 3: grill.append({"heat":[0.,0.],"side":0,"warm":false,"ready":false,"seasoned":false})

func fire(c,dt:float) -> void:
	for i in 3:
		var g:Dictionary = grill[i]
		if g.ready or g.warm: continue
		var t:float = g.heat[g.side]+dt/[4.4,6.5,8.3][i]
		g.heat[g.side] = minf(1.6,t)
		if mate and t>=1.:
			g.warm = true
			say("布布帮你把"+FOOD[i]+"挪到保温区了。")

func serve(c) -> void:
	var g:Dictionary = grill[selected]
	if g.ready: return
	if g.heat.min()<.74:
		say("这面还没熟透，两面都烤到绿色再分吧。")
		return
	g.ready = true
	g.seasoned = spice
	served += 1
	add_stats(c,[3,0,0,1,1] if g.heat.max()>1.28 else [6,0,0,2,2])
	eat = recipient
	bite = 2.
	var line:String = NAMES[eat]+"接过"+("微辣" if spice else "原味")+FOOD[selected]
	line += "，下次早点翻面呀。" if g.heat.max()>1.28 else "，烤得刚刚好！"
	if served==3:
		rec.grills += 1
		change("table")
	else:
		while grill[selected].ready: selected = (selected+1)%3
	say(line)
	remember(c)
	c.play_cue("pop")

func return_from_order() -> void:
	change("stall" if ordered_from_stall else "table")

func order(c,i:int) -> void:
	if i==5 and rec.wine==c.life.day:
		say("一二今天已经喝过了，换杯凉茶吧。")
		return
	if not pay(c,PRICE[i],5): return
	ordered_from_stall = false
	orders[i] += 1
	if i==0: rec.duck += 1
	if i==5: rec.wine = c.life.day
	add_stats(c,[6 if i<3 else 0,0,0,1,0])
	eat = 0 if i==5 else recipient
	bite = 1.9
	say("一二小酌一杯，今晚不驾车、不骑车。" if i==5 else "阿川  ·  "+NAMES[eat]+"的"+MENU[i]+"来啦，还要加点吗？")
	remember(c)
	c.play_cue("pop")

func talk() -> void:
	var g := group()
	chat = (chat+1)%g.size()
	var id:int = g[chat]
	var text := ["好想吃阿川的卤鸭脚。","你烤串，我帮你盯火候。","撒点孜然，别太辣哦。","夜风真舒服，下回还来这儿吧。","带了几片面包，蘸着酱吃！"] if scene else ["这次我唱高音！","副歌一起唱，别忘了哦。","我给你们挥荧光棒！","我来打拍子，三、二、一！","唱完去河边吃烤串吧。"]
	say(NAMES[id]+"  ·  "+text[id])

func command(c,id:String) -> void:
	if id=="back":
		if stage=="sing":
			stop_audio()
			change("invite")
			say("已结束本曲，未记成绩。")
		elif stage=="order": return_from_order()
		elif stage=="cook" and not closing:
			closing = true
			say("再按一次返回将离开烤架，未烤完的食材不退费。")
		else: c.close_club()
		return
	closing = false
	if id=="photo" and stage in ["result","table"] and c.club_view and c.club_view.flash<=0.:
		if c.club_view.photo(c):
			c.club_view.flash = .26
			photos[scene] = c.club_view.saved_basename
			remember(c)
			say("照片已收进相册和今天的日记。")
		else: say("相册暂时无法保存。")
		return
	if id=="host" and stage in ["invite","stall"]:
		if scene:
			mate = true
			say("阿川  ·  卤鸭脚给一二留了！布布来帮忙看火吧。" if rec.duck else "阿川  ·  两面都烤到绿色就能吃，布布帮你看火。")
		else:
			song = rec.last if rec.songs else 1-song
			say("鹿鸣  ·  已帮你们把《"+Song.TITLE[song]+"》排在第一首了。")
		return
	if id=="talk" and stage!="sing":
		talk()
		return
	if id=="share" and scene==1:
		var group_ids := group()
		recipient = group_ids[(group_ids.find(recipient)+1)%group_ids.size()]
		return
	if stage in ["invite","stall"] and id in ["0","1","2"]:
		var i := id.to_int()
		guests[i] = not guests[i]
		recipient = 1
		chat = 0
		say(NAMES[i+2]+("  ·  又聚到一起啦！" if rec.friends & (1<<i) else "  ·  算我一个！") if guests[i] else "这次先不约"+NAMES[i+2]+"。")
		return
	match stage:
		"invite":
			if id=="go": start_song(c)
			elif id=="swap": lead = 1-lead
			elif id=="song": song = 1-song
			elif id=="food": change("stall")
		"result":
			if id=="go": change("invite")
			elif id=="food": change("stall")
		"stall":
			if id=="go": start_grill(c)
			elif id=="music": change("invite")
			elif id=="order":
				ordered_from_stall = true
				change("order")
		"cook":
			var g:Dictionary = grill[selected]
			if id in ["0","1","2"]: selected = id.to_int()
			elif id=="go" and not g.ready:
				g.side = 1-g.side
				g.warm = false
				c.play_cue("toss")
			elif id=="warm": g.warm = not g.warm
			elif id=="spice": spice = not spice
			elif id=="help": mate = not mate
			elif id=="serve": serve(c)
		"table":
			if id=="go": change("stall")
			elif id=="order": change("order")
			elif id=="music": change("invite")
		"order":
			if id in ["0","1","2","3","4","5"]: order(c,id.to_int())
			elif id=="go": return_from_order()

func tick(c,dt:float) -> void:
	age += dt
	notice = maxf(0.,notice-dt)
	if notice<=0.: closing = false
	bite = maxf(0.,bite-dt)
	if stage=="sing": sing(c,dt)
	elif stage=="cook": fire(c,dt)
