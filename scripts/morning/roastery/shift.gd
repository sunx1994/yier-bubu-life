extends RefCounted
const Ledger = preload("res://scripts/morning/roastery/ledger.gd")
const People = preload("res://scripts/morning/neighbors/book.gd")
const SHAPES := ["爱心","小花"]
const ORDERS := ["忙完花摊，想喝一杯蜂蜜拿铁。","信都送完啦，来杯冰美式吧！","给我来杯草莓牛乳，配刚烤好的面包！"]
const THANKS := ["喝一口，像晒过太阳的花蜜。","这杯带去河边喝，刚刚好！","甜甜的，明早给你们带面包！"]
const NUM := ["one","two","three"]
const TRANSITIONS := {"arrive":[1.35,"order"],"pass":[1.52,"art"],"milk":[2.36,"serve"],"deliver":[1.62,"thanks"]}
var ledger:Ledger
var people:People
var phase := "ready"
var previous := "ready"
var t := 0.
var guest := -1
var style := 0
var precise := false
var flipped := false
var swapping := 0.
var pointer := 0.
var notice := ""
var timeout := 0.
var paid_now := Vector2i.ZERO
var closed := false

func _init(l) -> void:
	ledger = Ledger.new(l)
	people = People.new(l)
	if ledger.scores.size()==3 or l.minutes>Ledger.LAST: phase = "receipt"

func first() -> String:
	return "布布" if flipped else "一二"

func second() -> String:
	return "一二" if flipped else "布布"

func wish() -> int:
	return (guest+ledger.visits[guest]+1)%2

func preference() -> String:
	var entry := people.entry(guest)
	if entry.taste>=0: return "还记得你爱的%s。"%People.LIKES[guest][entry.taste]
	return "欢迎回来！" if ledger.visits[guest]>0 else ""

func tell(words:String) -> void:
	notice = words
	timeout = 2.8

func enter(next:String) -> void:
	phase = next
	t = 0.
	timeout = 0.

func locked() -> bool:
	return swapping>0. or phase in TRANSITIONS

func exact() -> bool:
	return absf(pointer-.5)<=.155

func advance(dt:float) -> void:
	t += dt
	timeout = maxf(0.,timeout-dt)
	swapping = maxf(0.,swapping-dt)
	if phase=="pour": pointer = pingpong(t*.64,1.)
	if phase in TRANSITIONS and t>=TRANSITIONS[phase][0]:
		enter(TRANSITIONS[phase][1])

func supply() -> void:
	previous = phase
	ledger.basket = [0,0,0]
	enter("stock")

func closing() -> void:
	if ledger.paid==ledger.scores.size(): closed = true
	else:
		previous = phase
		enter("close")

func command(id:String,c) -> void:
	if closed or locked(): return
	var l = c.life
	var n := NUM.find(id)
	if phase=="receipt":
		if id in ["go","back"]: closed = true
		elif id=="group" and ledger.paid==3: enter("group")
		return
	if phase=="group":
		if id in ["go","back"]:
			guest = -1
			enter("receipt")
		return
	if phase=="close":
		if id=="back": enter(previous)
		elif id=="go":
			paid_now = ledger.payout()
			if ledger.settle(c):
				enter("receipt")
				c.play_cue("done")
		return
	if phase=="stock":
		if id=="back": enter(previous)
		elif id=="reset": ledger.basket = [0,0,0]
		elif id=="fill": ledger.basket = ledger.need()
		elif n>=0:
			if ledger.basket[n]+ledger.stock[n]>=Ledger.CAP:
				tell("这种原料最多存 9 份，按 V 可以清空。")
				return
			ledger.basket[n] += 1
		elif id=="go":
			var amount := ledger.cost(ledger.basket)
			var error := ledger.buy(l)
			if error!="": tell(error)
			else:
				enter(previous)
				tell("一二付了 %d 币，原料已经摆好。"%amount)
				c.play_cue("bell")
			return
		timeout = 0.
		return
	if id=="back":
		if phase in ["pour","art","serve"]: enter("order")
		else: closing()
		return
	if phase in ["ready","order"] and id=="swap":
		flipped = not flipped
		swapping = 1.4
		tell(first()+"来调底，"+second()+"负责装饰和递杯。")
		return
	if phase in ["ready","order"] and id=="shop":
		supply()
		return
	if phase in ["ready","thanks"] and id=="go":
		if ledger.scores.size()>=3 or l.minutes>Ledger.LAST:
			closing()
			return
		guest = ledger.guest(ledger.scores.size())
		precise = false
		style = 0
		enter("arrive")
		c.play_cue("bell")
	elif phase=="order" and n>=0:
		if n!=guest:
			tell(People.NAMES[guest]+"想喝的是"+Ledger.DRINKS[guest]+"，再看一眼订单吧。")
			return
		var short := ledger.missing(guest)
		if short!="":
			supply()
			tell("缺了"+short+"，按 R 可以补齐。")
			return
		pointer = 0.
		enter("pour")
	elif phase=="pour" and id=="go":
		precise = exact()
		enter("pass")
	elif phase=="art" and n in [0,1]:
		style = n
		enter("milk")
	elif phase=="serve" and id=="go":
		var tip := int(precise)+int(style==wish())
		if not ledger.serve(l,guest,tip):
			enter("order")
			return
		enter("deliver")
		c.play_cue("bell")
