extends "res://scripts/morning/view.gd"
const Meal = preload("res://scripts/morning/breakfast.gd")
const ART := "morning/breakfast/"
const PHOTO_RECT := Rect2(669,153,90,58)
var drawing_sideboard := false

func options(l) -> Array:
	var ids := super.options(l)
	# Only replace the painted badge. Approach, eligibility and execution
	# keep using the original day-three event and the original floor spot.
	if drawing_sideboard: ids.erase("event")
	return ids

func actions(c) -> void:
	if not c.memories.print_image or not c.available() or "event" not in options(c.life):
		super.actions(c)
		return
	drawing_sideboard = true
	super.actions(c)
	drawing_sideboard = false
	var at := marker(c,"event")
	var hot:bool = c.hit(PICKS.event[0],"event") and not PHOTO_RECT.has_point(c.mouse)
	hot = c.hit(Rect2(at-Vector2(21,21),Vector2(42,42)),"event") or hot
	c.hit(PHOTO_RECT,"frame_album")
	c.disk(at,18 if hot else 14,Color("ffca69") if hot else c.CREAM,c.INK,1.8)
	c.icon("social",at,.75 if hot else .61)
	if hot:
		c.box(Rect2(at-Vector2(53,58),Vector2(106,34)),16,c.CREAM,c.INK,1.8,2)
		c.text_at(c.LABEL.event,at-Vector2(0,41),17)

func caption(id: String,l) -> String:
	if id in Meal.TEXT: return Meal.TEXT[id]
	return super.caption(id,l)

func holder(c) -> String:
	match ingredient(c.life):
		"bubu": return "bubu"
		"hand": return "yier"
	return ""

func cooked_meal(c) -> bool:
	return ingredient(c.life)=="plate"

func fridge_busy(c) -> bool:
	return c.breakfast.active and c.lead_bubu and c.life.place=="home" \
		and ingredient(c.life)=="fridge" and c.flat.hungry(c.life) \
		and c.room_pos.distance_to(SPOTS.fridge)<c.CLEARANCE

func hint(c) -> String:
	if fridge_busy(c): return "先让一二离开冰箱"
	match holder(c):
		"bubu": return "点一二递蛋 · 冰箱放回"
		"yier": return "点砧板备菜 · 可递回布布"
	if c.phase==c.Phase.WALK: return "走近中 · Esc 取消"
	if c.life.flags.has("breakfast"): return "点玄关 · 选同行或独行"
	return "Tab 换人 · 点同伴"

func decorate(c,night:bool,front:bool) -> void:
	super.decorate(c,night,front)
	if front or not c.memories.print_image: return
	# Keep the original sideboard, wall, and Y-sorted actors intact.
	var at := Vector2(714,182)
	var hot:bool = c.available() and c.phase==c.Phase.FREE and c.hit(PHOTO_RECT,"frame_album")
	c.shadow(at+Vector2(2,30),110,14,.46)
	c.local_frame(at,.062)
	c.box(Rect2(-44,-28,90,60),4,Color("874d31"),Color("633827"),1,2)
	c.box(Rect2(-45,-29,90,59),4,Color("f8ba71") if hot else Color("d98e54"),Color("945331"),1)
	c.box(Rect2(-41,-25,82,51),1,Color("fff3d9"))
	c.draw_texture_rect(c.memories.print_image,Rect2(-38,-22,76,43),false,Color("ffe5cf") if night else Color.WHITE)
	c.local_frame()
	if hot:
		c.box(Rect2(658,111,112,32),16,Color("193842ef"))
		c.text_at("回看合影",Vector2(714,127),16,c.CREAM)

func draw(c) -> void:
	var passing: bool = c.phase==c.Phase.PASS
	var eating: bool = c.breakfast.sharing and c.animation in Meal.MEALS
	if passing or eating:
		var night:bool = night_light(c.life)
		var midpoint := (screen(c.bubu)+screen(c.room_pos))*.5 if passing else Vector2(290,319)
		var t: float = c.gesture if passing else c.duration-c.timer
		var left: float = Meal.PASS_SECONDS-t if passing else c.timer
		var ease := smoothstep(0,.55,minf(t,left))
		var zoom := 1.+ease*(.93 if passing else 1.32)
		var offset := (Vector2(640,414)-midpoint)*ease+midpoint*(1.-zoom)
		c.lens = Transform2D(0,Vector2.ONE*zoom,0,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
		c.local_frame()
		backdrop(c,night)
		decorate(c,night,false)
		kitchen(c,night)
		if passing: pass_egg(c,midpoint,t)
		else: meal(c,t)
		c.lens = Transform2D.IDENTITY
		c.local_frame()
		return
	super.draw(c)
	if not c.available(): return
	if fridge_busy(c):
		var at := screen(SPOTS.fridge)+Vector2(54,-168)
		c.box(Rect2(at,Vector2(118,28)),14,Color("173847ea"))
		c.text_at("冰箱被占着",at+Vector2(59,14),14,c.CREAM)
	var menu: Array = []
	match c.phase:
		c.Phase.OFFER: menu = ["accept_egg","decline_egg"]
		c.Phase.MEAL: menu = ["share_meal","eat_alone"]
		c.Phase.EXIT: menu = ["leave_pair","leave_alone"]
	if not menu.is_empty():
		c.chip(Vector2(564,553),menu[0],Meal.TEXT[menu[0]],"heart",true,false)
		c.chip(Vector2(719,553),menu[1],Meal.TEXT[menu[1]],"close" if c.phase==c.Phase.OFFER else "clock",false,false)
		c.box(Rect2(797,538,92,31),15,Color("173847ea"))
		c.text_at("Esc 取消",Vector2(843,553),15,c.CREAM)

func avatar(c, night: bool) -> void:
	super.avatar(c,night)
	if ingredient(c.life)=="hand" and c.animation=="":
		var bob := 1.16*sin(c.elapsed*3.2)
		var p := screen(c.room_pos)+Vector2(25 if c.facing_right else -25,-30+bob)
		egg(c,p+Vector2(0,sin(c.elapsed*5)),1.08)

func partner(c, night: bool) -> void:
	super.partner(c,night)
	if ingredient(c.life)=="bubu":
		var anchor := screen(c.bubu)+Vector2(25 if not c.stepping or c.right else -25,-31)
		egg(c,anchor+Vector2(0,sin(c.elapsed*5)),1.12)

func egg(c,p: Vector2,s: float) -> void:
	c.local_frame(p,-.18,Vector2(.87,1.12)*s)
	c.disk(Vector2.ZERO,8,Color("ffe8c6"),Color("ae6434"),1.2)
	c.draw_circle(Vector2(-1,-1),6.8,Color("fff6df"),true,-1,true)
	c.draw_circle(Vector2(-3,-3),2.5,Color.WHITE,true,-1,true)
	c.local_frame()

func pass_egg(c,p: Vector2,t: float) -> void:
	var reach := smoothstep(0,.61,minf(t,Meal.PASS_SECONDS-t))
	var mirrored: bool = c.bubu.x>c.room_pos.x
	for side in [-1,1]: c.shadow(p+Vector2(side*(49.-reach*9.),-2),84,20,.45)
	c.local_frame(p,0,Vector2(-1 if mirrored else 1,1))
	c.daily.frame(c,ART+"pass%02d"%roundi(11*reach),Rect2(-FRAME,-FRAME*FOOT,2*FRAME,FRAME))
	c.local_frame()
	var from_left: bool = (ingredient(c.life)=="bubu")!=mirrored
	var u := smoothstep(.22,1.51,t)
	egg(c,p+Vector2(lerpf(-26,26,u)*(1 if from_left else -1),-31-12*sin(PI*u)),1.18)
	occlude(c,"flat/day",false,(c.bubu+c.room_pos)*.5)

func meal(c,t: float) -> void:
	var sit := smoothstep(0,.51,minf(t,c.timer))
	var cooked := cooked_meal(c)
	var night:bool = night_light(c.life)
	var base := "flat/night" if night else "flat/day"
	var tone := Color("f7d6bf") if night else Color.WHITE
	for brown in [true,false]:
		var from := screen(c.bubu if brown else c.room_pos)
		var seat := Vector2(209,304) if brown else Vector2(371,312)
		var feet := from.lerp(seat,sit)-Vector2(0,16*sin(sit*PI))
		var bite := pow(.5-.5*cos(maxf(0.,t-.53-(.34 if brown else 0.))*4.65),1.35)
		var who := "bubu" if brown else "yier"
		c.shadow(feet,75,18,.34)
		if sit<.38:
			c.image_at("morning/front" if brown else "bear/front",feet,FRAME if brown else SIZE,FOOT,false,0,tone)
		else:
			c.image_at(ART+who+str(roundi(bite*9)),feet+Vector2(0,bite*1.7),FRAME,FOOT,false,0,tone)
	# The original dining mask includes both chairs. Restore just the table
	# between the two seated bears, keeping the seat backs behind their heads.
	var table: Array = Mask.ITEMS[0]
	var crop := Rect2(239,254,103,70)
	c.draw_texture_rect_region(c.tex(base+"_front"),crop,
		Rect2(table[1]+crop.position*ATLAS_SCALE-table[0].position,crop.size*ATLAS_SCALE))
	occlude(c,base,night,Vector2(2.8,3.4))
	for p in [Vector2(263,282),Vector2(321,287)]:
		if cooked: noodles(c,p,t,sit)
		elif c.life.place=="night": supper(c,p,t,sit)
		else: simple_meal(c,p,t,sit)
	if sit>.99: c.icon("heart",Vector2(290,210+3*sin(t*4)),.76+.09*sin(t*6))

func steam(c,p: Vector2,t: float,size: float,count: int,lift: float) -> void:
	for j in count:
		var u := fmod(t*(1.05+.08*j)+j*.41,1.)
		var at := p+Vector2(6*j-3,-lift-18*u)
		c.draw_arc(at,3.4+j*.3,-2.1,.7,10,Color(1,1,.99,.68*size*sin(u*PI)),1.5,true)

func noodles(c,p: Vector2,t: float,size: float) -> void:
	if size<.01: return
	c.local_frame(p,0,Vector2.ONE*size)
	c.shadow(Vector2(1,3),50,17,.47)
	c.disk(Vector2(0,-4),14,Color("7fb5ab"),Color("42756c"),1)
	c.local_frame(p-Vector2(0,6*size),0,Vector2(1,.54)*size)
	c.disk(Vector2.ZERO,17,Color("fff6df"),Color("5b8f84"),1)
	c.disk(Vector2.ZERO,14,Color("f8c069"),Color("bb7137"),1)
	for j in 4:
		c.draw_arc(Vector2(2*j-7,j-3),8,.3,4.9,16,Color("ffe69f"),1.5,true)
	c.local_frame(p-Vector2(0,8*size),0,Vector2(1,.71)*size)
	fried_egg(c,Vector2(2,0),8.)
	for offset in [Vector2(-8,-4),Vector2(-3,6),Vector2(9,4)]:
		c.draw_circle(offset,1.65,Color("508957"),true,-1,true)
	c.draw_line(Vector2(11,-2),Vector2(18,-16),Color("d7b07a"),1.6,true)
	c.draw_line(Vector2(14,-1),Vector2(21,-15),Color("c49a62"),1.6,true)
	c.local_frame()
	steam(c,p,t,size,3,16)

func supper(c,p:Vector2,t:float,size:float) -> void:
	if size<.01: return
	c.local_frame(p,0,Vector2.ONE*size)
	c.shadow(Vector2(0,2),46,15,.4)
	c.disk(Vector2(0,-4),13,Color("cd684d"),Color("9c4935"),1)
	c.local_frame(p-Vector2(0,6*size),0,Vector2(1,.6)*size)
	c.disk(Vector2.ZERO,17,Color("ffe8bd"),Color("b45136"),1)
	c.disk(Vector2.ZERO,14,Color("bb633e"),Color("dfab69"),1)
	c.disk(Vector2(-4,-2),9,Color("fff1d5"),Color("f6d3a8"),1)
	for offset in [Vector2(7,-6),Vector2(10,0),Vector2(5,5)]:
		c.disk(offset,3.5,Color("85ad5b"),Color("527442"),.8)
	for offset in [Vector2(-6,8),Vector2(1,8),Vector2(5,-1)]:
		c.box(Rect2(offset-Vector2(2,2),Vector2(5,5)),1,Color("ff993c"))
	c.local_frame()
	c.local_frame(p+Vector2(16,-1)*size,0,Vector2.ONE*size)
	c.disk(Vector2.ZERO,4.6,Color("f4ead8"),Color("b08968"),1)
	c.disk(Vector2(0,-1),2.8,Color("f0d7a4"),Color("d7b07a"),.8)
	c.local_frame()
	steam(c,p,t,size,3,13)
	steam(c,p+Vector2(4,0),t+.18,size*.72,2,18)

func simple_meal(c,p: Vector2,t: float,size: float) -> void:
	if size<.01: return
	c.local_frame(p,0,Vector2.ONE*size)
	c.shadow(Vector2(1,3),46,15,.4)
	c.disk(Vector2(0,-2),16,Color("f3e2c4"),Color("c4a078"),1.2)
	c.disk(Vector2(0,-4),13,Color("fff6e4"),Color("d8b48a"),1)
	c.local_frame(p-Vector2(0,5*size),0,Vector2(1,.72)*size)
	c.box(Rect2(-9,-6,12,9),3,Color("e8c27a"),Color("b78445"),1)
	c.box(Rect2(1,-8,11,10),3,Color("f0d08a"),Color("b78445"),1)
	c.draw_circle(Vector2(-3,-2),1.4,Color("c9844a"),true,-1,true)
	c.local_frame(p+Vector2(11,-2)*size,0,Vector2.ONE*size)
	c.disk(Vector2.ZERO,5.2,Color("f7efe0"),Color("b08968"),1)
	c.disk(Vector2(0,-1),3.4,Color("f4d7a2"),Color("d7b07a"),.8)
	c.local_frame()
	steam(c,p,t,size,1,12)

func controls(c) -> void:
	super.controls(c)
	if not c.breakfast.active: return
	c.paper(Rect2(668,536,196,42),18)
	c.text_at(hint(c),Vector2(766,557),15,c.FAINT)
	var hold := holder(c)
	if hold=="yier": egg(c,Vector2(444,524),.8)
	elif hold=="bubu": egg(c,Vector2(558,524),.8)

func header(c) -> void:
	if c.breakfast.dining(c):
		if c.breakfast.sharing:
			var pair := dinner_pair(c)
			if c.timer>2.1: banner(c,"布布",pair[0],"heart")
			else: banner(c,"一二",pair[1],"heart")
			return
		if c.available() and c.phase==c.Phase.MEAL:
			banner(c,"晚餐","两只熊一起吃，还是一二自己吃？","food")
			return
		if c.available() and c.breakfast.arrival=="table":
			banner(c,"晚餐","去餐桌两边坐好  ·  Esc 取消","food")
			return
	if c.breakfast.sharing and c.animation=="breakfast":
		var tip := "一起吃煎蛋面，慢慢吹一吹" if cooked_meal(c) else "一起吃简餐，热乎乎的"
		banner(c,"餐厅",tip,"food")
		return
	if not c.breakfast.active or not c.available() or c.phase in [c.Phase.ASK,c.Phase.HUG]:
		super.header(c)
		return
	var tip: String = c.breakfast.tip(c)
	if fridge_busy(c) and c.note_time<=0:
		tip = "一二在冰箱前，先让她挪一步"
	elif c.phase==c.Phase.EXIT:
		tip = "布布说，今天去松果商场抓娃娃吧！" if c.life.weekend() else "一起出门会并肩走，独自出门布布留在家"
		if c.cafe_invited(): tip = "布布在等你，一起去松果咖啡坐坐吧！"
	elif c.phase==c.Phase.OFFER:
		tip = ("布布把鸡蛋递给一二" if ingredient(c.life)=="bubu" else "一二把鸡蛋递给布布")+"，接过或先不递"
	elif c.phase==c.Phase.WALK:
		tip = c.breakfast.tip(c)
		if tip.is_empty(): tip = "走近一点，Esc 可以取消"
		else: tip += "  Esc 取消"
	if tip.is_empty():
		super.header(c)
		return
	banner(c,"布布" if c.lead_bubu else "一二",tip,"food")

func dinner_pair(c) -> Array:
	var cooked := cooked_meal(c)
	var photo: bool = c.memories.print_image != null
	var bubu: bool = c.breakfast.invited_by_bubu
	if cooked and photo and bubu:
		return ["面好了，窗边那张也在。","先吹一吹，明天还一起吃。"]
	if cooked and photo:
		return ["窗边那张照片，拍得真好。","面还热着，慢慢吃。"]
	if cooked and bubu:
		return ["今晚这碗面，是你做的呀。","趁热吃，不够再添。"]
	if cooked:
		return ["煎蛋面好香，吹一吹再吃。","明天也一起吃饭吧。"]
	if photo and c.memories.framed.begins_with("style-"):
		return ["看窗边，我们穿得好配呀。","下次换你来挑一套。"]
	if photo and c.memories.framed.begins_with("swing-"):
		return ["荡到最高时，你看见小船了吗？","没呀，那时我在看你。"]
	if photo and c.memories.framed.begins_with("kite-"):
		return ["窗边的小熊风筝，还记得吗？","等风来了，再一起跑吧。"]
	if photo and c.memories.framed.begins_with("disc-"):
		return ["光看照片，就想再丢一次飞盘。","那我负责接！"]
	if photo and c.memories.framed.begins_with("lake-"):
		return ["那天划船，谁先喊累的？","是我。可我还想再陪你划一圈。"]
	if photo and c.memories.framed.begins_with("picnic-"):
		return ["下次去草地还带草莓吗？","嗯，最大那颗给你。"]
	if photo and c.memories.framed.begins_with("cafe-"):
		return ["看，咖啡店靠窗的那一桌。","下回还坐那儿吧。"]
	if photo and c.memories.framed.begins_with("mall-"):
		return ["还记得拍照时那颗小爱心吗？","嗯，就在我们两个中间。"]
	if photo and bubu:
		return ["我把晚霞带回家了。","看见相框，就想起河边。"]
	if photo:
		return ["窗边那张照片，拍得真好。","吃完饭再一起看看。"]
	if bubu:
		return ["终于坐下来啦，今天辛苦了。","你先吃，我陪着你。"]
	return ["忙了一天，终于开饭啦。","明天也一起吃饭吧。"]

func banner(c, who: String, tip: String, symbol: String) -> void:
	var width := clampf(c.face.get_string_size(tip,0,-1,17).x+150,318,640)
	c.box(Rect2(640-width*.5,20,width,47),23,Color("142d40ed"),Color("f5d8a774"),1.5)
	c.icon(symbol,Vector2(669-width*.5,43),.82)
	c.text_at(who,Vector2(715-width*.5,43),18,Color("ffdb94"))
	c.stroke([Vector2(751-width*.5,31),Vector2(751-width*.5,56)],Color("fff1d770"),1)
	c.text_at(tip,Vector2(696,43),17,c.CREAM)
