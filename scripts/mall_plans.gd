extends RefCounted
## Invitations don't pause browsing or act as purchases. Keep the current route
## transient, and remember accepted/declined ideas only for the current day.
var idea:=""
var destination:=""
var idle:=0.
var delay:=3.8
var day:=-1
var partner:=-1
var crossing:=false
var card_y:=173.
const MOVIE_LINES:=[
	"三楼有新片，边吃爆米花边看吧？",
	"听说这部片子的画面很美，去看看？",
	"我喜欢的乐队写了片尾曲，去看电影吗？",
	"想去影院坐一会儿，一起看场电影？",
	"听说结局很难猜，一起去影院揭晓？",
	"想看看大银幕上的远方，去看电影吗？"]
const FOOD_LINES:=[
	"闻到咖喱香了，去三楼吃个饭吧？",
	"先去三楼吃点东西，再一起拍张照？",
	"肚子咕咕叫了，一起去三楼吃饭？",
	"想吃点清爽的，去餐厅看看沙拉？",
	"刚才那家餐厅有番茄面，去尝尝？",
	"走饿了，一起去三楼找好吃的？"]

func restore(c,m) -> void:
	var who:int=c.store.pal.who(c.life)
	if day!=c.life.day or partner!=who:
		exit(c)
		day=c.life.day
		partner=who
	idea=""
	idle=0.
	if destination!="" and m.level==3: crossing=true

func exit(_c) -> void:
	idea=""
	destination=""
	partner=-1
	idle=0.
	delay=3.8
	crossing=false

func eligible(c,shop:String) -> bool:
	var l=c.life
	if l.flags.has("asked_"+shop): return false
	if shop=="cinema":
		return not l.flags.has("cinema") and (l.flags.has("ticket") or l.coins>=c.City.HIGHLIGHTS.cinema[4])
	if l.flags.has("paid_restaurant"): return true
	if l.flags.has("noodle") or l.flags.has("curry") or l.flags.has("salad"): return false
	for item in c.store.Catalog.ITEMS.restaurant:
		if l.coins>=c.store.cost(c,item): return true
	return false

func suggest(c) -> void:
	var l=c.life
	var hungry:bool=l.needs[0]<60 or (l.minutes>=660 and l.minutes<840) or (l.minutes>=1020 and l.minutes<1200)
	var first:="restaurant" if hungry or partner in [0,3] else "cinema"
	for shop in [first,"restaurant" if first=="cinema" else "cinema"]:
		if eligible(c,shop):
			idea=shop
			card_y=173. if c.mall.Plan.screen(c.room_pos).y>388. else 411.
			c.play_cue("pop")
			return
	delay=25.

func key(c,k:Key) -> bool:
	if c.life.panel!="" or idea=="": return false
	if k==KEY_Y: c.request("pal_yes")
	elif k in [KEY_N,KEY_ESCAPE]: c.request("pal_no")
	else: return false
	return true

func lead_goal(c,m) -> Vector2:
	if destination=="": return Vector2.INF
	if m.level!=3: return m.LIFT-Vector2(1.375,0)
	return m.spots["visit_"+destination]+Vector2(1.5,0)

func handle(c,m,id:String) -> bool:
	if id=="pal_card": return true
	if id in ["pal_yes","pal_no"]:
		if idea=="" or c.life.panel!="" or partner<0 or partner!=c.store.pal.who(c.life): return true
		var shop:=idea
		idea=""
		idle=0.
		delay=32.
		c.buttons.clear()
		if not eligible(c,shop): return true
		c.life.flags["asked_"+shop]=true
		c.save()
		if id=="pal_no":
			c.message(c.store.pal.title(c.life)+"：好呀，那我们再逛逛。")
			return true
		destination=shop
		m.command(c,"visit_"+shop if m.level==3 else "lift_to3")
		return true
	if id=="pal_stop":
		destination=""
		crossing=false
		c.stop_route()
		c.message("继续自由逛街。")
		return true
	idea=""
	idle=0.
	if destination!="" and id not in ["lift_to3","visit_"+destination]:
		destination=""
		crossing=false
	return false

func tick(c,m,dt:float) -> void:
	if partner<0 or c.life.panel!="" or c.timer>0 or c.life.place!="mall": return
	if crossing:
		crossing=false
		if destination!="":
			m.command(c,"visit_"+destination)
			return
	if destination!="":
		if c.room_action=="" and m.waiting=="": destination=""
		return
	if c.room_action!="" or m.waiting!="" or c.note_time>0:
		idle=0.
		idea=""
		return
	if idea!="":
		if c.walking:
			idea=""
			idle=0.
			delay=12.
		return
	idle+=dt
	if idle>=delay and not c.walking and c.room_dest.x<0:
		idle=0.
		suggest(c)

func draw(c,m) -> void:
	if partner<0 or c.life.panel!="" or c.timer>0 or c.paused or c.life.place!="mall": return
	var pal=c.store.pal
	var who:String=pal.title(c.life)
	var pos:Vector2=m.Plan.screen(pal.feet)-Vector2(0,116+sin(c.elapsed*4.)*3)
	if destination!="":
		if pos.y>90:
			c.box(Rect2(pos-Vector2(47,16),Vector2(94,32)),15,m.SEA,c.CREAM,1)
			c.text_at(who+" 带路",pos,15,c.CREAM)
		c.box(Rect2(505,537,270,46),23,m.NAVY,m.HONEY,1,3)
		c.text_at("和"+who+"去"+("吃饭" if destination=="restaurant" else "看电影"),Vector2(640,560),19,c.CREAM)
		return
	if idea=="": return
	if pos.y>90:
		c.disk(pos,16,m.HONEY,m.NAVY,2)
		c.text_at("!",pos,21,m.NAVY)
	var card:=Rect2(368,card_y,544,104)
	c.hit(card,"pal_card")
	c.paper(card,25)
	c.hq.portrait(c,partner,Vector2(415,card_y+49),31)
	var words:String=FOOD_LINES[partner] if idea=="restaurant" else MOVIE_LINES[partner]
	if idea=="restaurant" and c.life.flags.has("paid_restaurant"): words="刚才点的菜还没吃，回三楼坐坐？"
	c.text_at(who+"  ·  "+words,Vector2(459,card_y+27),17,m.NAVY,HORIZONTAL_ALIGNMENT_LEFT)
	c.cta(Rect2(465,card_y+51,186,38),"好呀，带路","pal_yes","Y",false,16)
	c.cta(Rect2(674,card_y+51,191,38),"再逛逛","pal_no","N",true,16)
