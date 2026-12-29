extends RefCounted
## Only Monday's bag is live. The last finished lunch belongs to the household.
const ART := "morning/lunch/"
const MENU := {"egg":"煎蛋饭团","toast":"草莓吐司"}
const REPLIES := ["好，午休就打开。","小熊也藏进去了吗？"]

static func today(l) -> Dictionary:
	var bag = l.flags.get("bento")
	if not bag is Dictionary or bag.get("day")!=l.day or l.day%7!=1: return {}
	if not MENU.has(bag.get("dish")) or not bag.get("reply") is int or bag.reply not in [-1,0,1]: return {}
	for k in ["together","cake","arrived","read","photo","eaten"]:
		if not bag.get(k) is bool: return {}
	return bag

static func pack(l,dish:String,together:bool) -> void:
	var visit = l.souvenirs.get("coffee_date")
	var shared:bool = l.day>1 and visit is Dictionary and visit.get("day")==l.day-1 and visit.get("shared")==true
	var gave:bool = shared and visit.get("yier")=="cake" and visit.get("bubu")=="coffee"
	var received:bool = shared and visit.get("bubu")=="cake" and visit.get("yier") in ["coffee","bread"]
	l.flags.bento = {"day":l.day,"dish":dish,"together":together,"cake":gave,"received":received,
		"arrived":false,"read":false,"reply":-1,"photo":false,"eaten":false}
	l.change(0,10,[0,0,0,0,0])

static func remember(l) -> void:
	var b := today(l)
	if b.is_empty() or b.eaten or not l.flags.has("lunch"): return
	b.eaten = true
	l.souvenirs.last_bento = b.duplicate(true)

static func letter(b:Dictionary) -> Array:
	if b.cake:
		return ["昨天，第一口蛋糕给了我。","今天，最大的草莓留给你。" if b.dish=="toast" else "今天，圆圆的太阳留给你。"]
	if b.get("received")==true:
		return ["昨天那颗草莓甜吗？","今天又给你留了一颗。" if b.dish=="toast" else "今天换颗小太阳，给你。"]
	if b.together: return ["早上你在旁边帮忙时，","我偷偷多放了一颗心。"]
	return ["忙了一上午，辛苦啦。","今天也有一只熊陪你吃饭。"]

static func evening(b:Dictionary) -> Array:
	if not b.eaten: return ["今天没吃上便当吧？","嗯，今晚一起好好吃饭。"]
	if b.photo: return ["你发来的照片，我看了好几遍。","连小熊的耳朵，我都留到最后才吃。"]
	if b.cake or b.get("received")==true: return ["昨天的蛋糕和今天的便当，哪个更甜？","藏在盒子里的那张纸条。"]
	return ["今天的%s，合口味吗？"%MENU[b.dish],"好吃。下次换我给你装一盒。"]

static func yesterday(l) -> String:
	var last = l.souvenirs.get("last_bento")
	if not last is Dictionary or last.get("day")!=l.day-1 or last.get("eaten")!=true or not MENU.has(last.get("dish")): return ""
	return "昨天那盒%s，拍得真可爱。"%MENU[last.dish] if last.get("photo")==true else "昨天的%s真好吃。今天换我做早饭吧。"%MENU[last.dish]

static func picture(c,key:String,center:Vector2,width:float,angle:=0.,opacity:=1.) -> void:
	c.local_frame(center,angle,Vector2.ONE*width/900.)
	c.draw_texture_rect(c.tex(ART+key),Rect2(-450,-345,900,690),false,Color(1,1,1,opacity))
	c.local_frame()
