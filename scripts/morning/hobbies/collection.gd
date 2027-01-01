extends RefCounted
## Only receipts, ownership and sealed contents persist, never the animation.
const NAMES := ["麦霸鸡","草莓鸡","睡帽鸡"]
const HINTS := ["叮叮！像有支小话筒。","沙沙沙，有好多小籽呢。","扑通，软软的，像个枕头。"]
const CUES := ["cup","paper","chop"]
const EMPTY := {"owned":[0,0,0],"gifts":[0,0,0],"wish":-1,"pending":-1,"guess":-1,
	"opened":0,"items":0,"center":-1,"lit":true}
var data:Dictionary
var stage := "live"
var focus := 0
var chosen := 1
var tray := []
var guess := -1
var turn := 0.
var angle := 0.
var age := 0.
var shake := 0.
var note := ""
var time_left := 0.
var progress := 0.
var holding := false
var dragging := false
var start := Vector2.ZERO
var initial := 0.
var error := false
var target := -1
var direct := false

static func read(l) -> Dictionary:
	var d := EMPTY.duplicate(true)
	var raw = l.souvenirs.get("studio")
	if not raw is Dictionary: return d
	for k in ["wish","pending","guess","center"]:
		if raw.get(k) is int and raw[k] in [0,1,2]: d[k] = raw[k]
	for k in ["owned","gifts"]:
		if raw.get(k) is Array and raw[k].size()==3:
			for i in 3:
				var count = raw[k][i]
				if count is int and count>=0 and count<=1000000: d[k][i] = count
	if raw.get("lit") is bool: d.lit = raw.lit
	if raw.get("items") is int: d.items = raw.items & 7
	for i in 3:
		d.gifts[i] = mini(d.gifts[i],d.owned[i])
		d.opened += d.owned[i]
		if d.owned[i]==0: d.items &= ~(1<<i)
	if raw.get("opened") is int: d.opened = maxi(d.opened,clampi(raw.opened,0,9999999))
	if d.center<0 or not (d.items & (1<<d.center)): d.center = -1
	if d.pending<0: d.guess = -1
	return d

func _init(l) -> void:
	data = read(l)
	focus = maxi(0,data.wish)
	if data.pending>=0:
		focus = data.pending
		change("seal")
		say("上次那盒还在，继续拆就好。")

func change(to:String) -> void:
	stage = to
	age = 0.
	progress = 0.
	turn = 0.
	angle = 0.
	holding = false
	dragging = false
	shake = 0.
	time_left = 0.

func say(words:String) -> void:
	note = words
	time_left = 4.

func price() -> int:
	return 0 if data.opened==0 else 4

func commit(c,coins:=0) -> bool:
	var l = c.life
	var old = l.souvenirs.get("studio")
	l.souvenirs.studio = data.duplicate(true)
	l.coins -= coins
	error = not c.studio_checkpoint()
	if error:
		l.coins += coins
		if old==null: l.souvenirs.erase("studio")
		else: l.souvenirs.studio = old
		data = read(l)
		say("保存失败，本次操作已撤回。请稍后重试。")
	return not error

func reveal(c) -> void:
	if data.pending<0: return
	focus = data.pending
	var guessed:bool = data.guess>=0
	var correct:bool = data.guess==focus
	data.owned[focus] += 1
	data.opened += 1
	data.pending = -1
	data.guess = -1
	if not commit(c):
		change("seal")
		return
	change("prize")
	c.play_cue("done")
	var text := "布布  ·  "+("猜对啦，击个掌！" if correct else "嘿嘿，猜错也好喜欢！")
	if not guessed: text = "布布  ·  让我也看看"+NAMES[focus]+"吧！"
	if data.wish==focus: text = "布布  ·  就是直播里你看了好久的那只！"
	elif data.owned[focus]>1: text = "棉棉  ·  这只我正好想要，跟我换吧！"
	say(text)

func extras(i:int) -> int:
	return maxi(0,data.owned[i]-maxi(1,data.gifts[i]))

func offer() -> void:
	target = data.owned.find(0)
	if target<0 or extras(focus)==0:
		say("要有未送出的重复款和缺款才能换哦。")
		return
	direct = false
	change("trade")

func second_copy() -> int:
	for i in 3:
		if extras(i)>int(i==focus): return i
	return -1

func trade(c) -> void:
	if target<0 or data.owned[target]!=0 or extras(focus)<1: return
	var second := -1
	if direct:
		second = second_copy()
		if second<0:
			say("自选需要两只重复款，也可以和棉棉换一只。")
			return
		data.owned[second] -= 1
	data.owned[focus] -= 1
	data.owned[target] += 1
	if not commit(c): return
	focus = target
	change("prize")
	c.play_cue("done")
	say("换到"+NAMES[focus]+"啦！原来的那只还在。")

func command(c,id:String) -> void:
	if id=="exit":
		c.end_studio()
		return
	if id=="back":
		match stage:
			"confirm": change("choose")
			"choose","prize","shelf": change("live")
			"trade": change("shelf")
			_: c.end_studio()
		return
	if id=="spin" and stage in ["live","prize","shelf"]:
		turn += PI
		if stage=="live": say("鹿鸣  ·  转过来看看，背后还藏了条小尾巴。")
		return
	if id=="shelf" and stage in ["live","prize"]:
		if data.owned[focus]==0: focus = maxi(0,data.owned.find(data.owned.max()))
		change("shelf")
		return
	if stage in ["live","shelf","choose"] and id in ["0","1","2","next"]:
		if stage=="choose":
			chosen = (chosen+1)%3 if id=="next" else id.to_int()
			guess = -1
			shake = 0.
		else:
			focus = (focus+1)%3 if id=="next" else id.to_int()
			angle = 0.
			turn = 0.
		time_left = 0.
		return
	match stage:
		"live":
			if id=="wish":
				data.wish = -1 if data.wish==focus else focus
				if commit(c):
					c.play_cue("pop")
					say("布布  ·  记住啦，你最喜欢"+NAMES[focus]+"。" if data.wish>=0 else "已取消心愿。")
			elif id=="go":
				if tray.is_empty():
					for i in 3: tray.append(randi_range(0,2))
				change("choose")
		"choose":
			if id=="shake":
				var n:int = tray[chosen]
				if guess<0: guess = n if randf()<.68 else (n+1)%3
				shake = .82
				say(HINTS[n]+"  布布猜是"+NAMES[guess]+"。")
				c.play_cue(CUES[n])
			elif id=="go": change("confirm")
		"confirm":
			if id!="buy" or data.pending!=-1: return
			var cost := price()
			if c.life.coins<cost:
				say("还差 %d 币。先看直播吧，不花钱。"%(cost-c.life.coins))
				return
			data.pending = tray[chosen]
			data.guess = guess
			if not commit(c,cost): return
			tray.clear()
			guess = -1
			change("seal")
			c.play_cue("stamp")
		"seal","bag","peek":
			if id=="skip": reveal(c)
		"prize","shelf":
			if id=="trade":
				offer()
				return
			if id=="light" and data.owned.min()>0:
				data.lit = not data.lit
				commit(c)
				return
			if data.owned[focus]<1:
				say("这款还没收集到哦。")
				return
			if id=="place":
				data.items |= 1<<focus
				data.center = focus
				if commit(c):
					change("shelf")
					say("摆好啦，回客厅看看吧！")
			elif id=="remove":
				data.items &= ~(1<<focus)
				if focus==data.center: data.center = -1
				if commit(c): say("已收回收藏册。")
			elif id=="give":
				if data.gifts[focus]>=data.owned[focus]:
					say("这只已经送给布布啦。")
					return
				data.gifts[focus] += 1
				if commit(c):
					c.play_cue("bell")
					say("布布  ·  谢谢一二！放在我们家一起看吧。")
		"trade":
			if id=="swap":
				direct = not direct
				target = data.owned.find(0)
			elif id=="next" and direct:
				for j in [1,2]:
					if data.owned[(target+j)%3]==0:
						target = (target+j)%3
						break
			elif id=="exchange": trade(c)

func pull(c,p:float) -> void:
	if stage not in ["seal","bag"]: return
	progress = clampf(p,0.,1.)
	if progress<1.: return
	if stage=="seal":
		change("bag")
		c.play_cue("paper")
	else:
		change("peek")
		c.play_cue("pop")

func tick(c,dt:float) -> void:
	age += dt
	time_left -= dt
	shake = maxf(0.,shake-dt)
	angle = lerpf(angle,turn,1.-exp(-9.*dt))
	if holding: pull(c,progress+dt*.94)
	if stage=="peek" and age>=.65: reveal(c)
