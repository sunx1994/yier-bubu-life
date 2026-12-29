extends "res://scripts/morning/closet/looks.gd"
## One shopping session. Nothing in the day or home record changes while fitting.
const COST := [0,6,4,4,4]
const HANDOFF := 3.35
var saved := []
var picks := [4,5]
var phase := "browse"
var bill := {}
var elapsed := 0.
var notice := ""
var first_hat := false
var confirm_after := 0.

static func eligible(c) -> bool:
	return c.on_date() and c.life.place=="store" and c.store.kind=="cloth" and c.life.flags.get("shop")=="cloth" \
		and not c.paused and c.phone.page=="" and c.timer<=0 and c.pending=="" and c.room_dest.x<0 \
		and not c.has_route and not c.store.waiting and not c.store.crowd.line.has(c.store.Crowd.YOU)

func _init(c) -> void:
	super(c.life)
	saved = pair.duplicate(true)
	var preferred := recommendation()
	picks = [preferred,9-preferred]
	first_hat = not c.life.souvenirs.has("bubu_first_hat")
	if first_hat and c.shift.money<COST[4] and not has(0,4,preferred): tab = 4
	if count_owned(1,picks[1])==4: picks[1] = 9-picks[1]
	try_on()
	line = "一二，试试这顶%s吧！"%title() if tab==4 else "一二，我给你挑了这身%s！"%title()

func recommendation() -> int:
	var rabbit := count_owned(0,4)
	var deer := count_owned(0,5)
	if rabbit!=deer: return 5 if rabbit>deer else 4
	return 5 if saved[0][0]==3 else 4

func title() -> String:
	return LABELS[tab][picks[who]]

func missing(index:int) -> Array:
	var due := []
	for t in range(1,5):
		if (tab==0 or tab==t) and not has(who,t,index): due.append(t)
	return due

func price(index:int) -> int:
	var total := 0
	for t in missing(index): total += COST[t]
	return total

func coupon() -> bool:
	return first_hat and who==0 and tab==4 and price(picks[who])>0

func try_on() -> void:
	var n:int = picks[who]
	pair[who] = saved[who].duplicate()
	if tab==0: pair[who] = PRESETS[n].duplicate()
	else: pair[who][tab-1] = n
	pose = 1 if tab==3 else 0
	goal = 0.
	notice = ""
	line = ["这对兔耳朵会陪你一起走。","你穿松绿色，像从森林里来的。"][n-4]
	if tab==1: line = "袖口刚好，抬手试试？"
	if tab==2: line = "转过身，让我看看后面。"
	if tab==3: line = "走两步，鞋子挤不挤脚呀？"
	if tab==4: line = "两顶都戴给我看看，好不好？"

func quote(gift:bool) -> Dictionary:
	var n:int = picks[who]
	var parts := missing(n)
	var free := gift and coupon()
	return {"bear":who,"payer":1-who if gift else who,"index":n,"tab":tab,"parts":parts,
		"free":free,"cost":0 if free else price(n),"title":title(),"gift":gift}

func prepare(gift:bool) -> void:
	if phase!="browse": return
	var q := quote(gift)
	if q.parts.is_empty():
		notice = "已经在衣柜里啦，不用再买。"
		return
	bill = q
	phase = "bill"
	confirm_after = age+.32
	notice = ""
	pose = 0
	goal = 0.
	drag = false
	line = "想送给你。愿意收下吗？" if gift else "选好啦？回家我帮你挂起来。"

func balance(c) -> int:
	return c.life.coins if bill.payer==0 else c.shift.money

func pay(c) -> bool:
	if phase!="bill" or not eligible(c) or c.life.panel!="closet" or c.closet!=self: return false
	var l = c.life
	# Revalidate the payer, price, ownership and once-only offer before committing.
	purchases = owned(l)
	first_hat = not l.souvenirs.has("bubu_first_hat")
	if bill!=quote(bill.gift) or bill.parts.is_empty() or read(l)!=saved:
		notice = "衣柜有变化，请退出后重新试穿。"
		return false
	if balance(c)<bill.cost:
		notice = "%s还差 %d 币，先看看别的吧。"%[NAMES[bill.payer],bill.cost-balance(c)]
		return false
	var n:int = bill.index
	var record := purchases.duplicate(true)
	for t in bill.parts:
		record[piece(who,t,n)] = {"day":l.day,"from":bill.payer,"paid":0 if bill.free else COST[t]}
	if bill.payer==0: l.coins -= bill.cost
	else: c.shift.money -= bill.cost
	if bill.free:
		l.souvenirs.bubu_first_hat = true
		first_hat = false
	l.souvenirs.boutique = record
	l.flags.boutique_purchase = true
	purchases = record
	# Only the confirmed selection goes home, never the other bear's preview.
	saved[who] = pair[who].duplicate()
	l.souvenirs.closet = {"yier":saved[0].duplicate(),"bubu":saved[1].duplicate()}
	phase = "present"
	notice = ""
	elapsed = 0.
	angle = 0.
	line = ("一二，这份小惊喜送给你。" if who==0 else "布布，这次换我送你啦。") if bill.gift else "新衣服包好啦。"
	return true

func spin(delta:float) -> void:
	super.spin(delta)
	if phase!="present": return
	elapsed += delta
	if elapsed>=HANDOFF:
		phase = "receipt"
		pose = 2
		line = "下次出门，就穿这件给我看吧。" if bill.gift else "我们再挑一件搭配吧！"

func more(other:bool) -> void:
	phase = "browse"
	if other:
		who = 1-who
		tab = 0
	elif bill.get("tab")==4: tab = 0
	bill = {}
	try_on()
	if other: line = "轮到你试穿了，试试这身吧。"


# Return true for preview controls shared with the home wardrobe.
func handle(c,id:String) -> bool:
	var i := id.get_slice("_",2).to_int()
	match phase:
		"bill":
			if id in ["style_cancel","style_back"]:
				bill = {}
				phase = "browse"
				notice = ""
				line = "没关系，陪我再逛一会儿。"
			elif id in ["style_pay","style_save"]:
				if pay(c): c.play_cue("done")
		"present": return false
		"receipt":
			if id=="style_cancel": return true
			if id in ["style_other","style_more"]:
				more(id=="style_other")
				c.studio.dress(self)
		"browse":
			if id in ["style_cancel","style_left","style_right","style_walk","style_front","style_hi","style_snap"]: return true
			if id in ["style_gift","style_self"]:
				prepare(id=="style_gift")
			elif id.begins_with("style_pick_") and i in [4,5]:
				picks[who] = i
				try_on()
			elif id.begins_with("style_who_") and i in [0,1]:
				who = i
				tab = 0
				try_on()
				line = "布布，让我给你挑一件。" if who==1 else "一二，你穿哪一件都好看。"
			elif id.begins_with("style_tab_") and i>=0 and i<5:
				tab = i
				try_on()
			else: return false
			c.studio.dress(self)
	c.buttons.clear()
	c.play_cue("tap")
	c.queue_redraw()
	return false
