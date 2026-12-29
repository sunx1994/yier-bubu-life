extends "res://scripts/morning/lunch/phone.gd"
## The coworker chat, calendar, photographs and back stack still belong to the original phone.
const OPTIONS := ["下班我来接你","先去店里避雨","我们在家见"]
const ANSWERS := ["rain_yes","rain_later","rain_home"]

func home(c) -> void:
	super.home(c)
	if not c.rain_contact(): return
	c.box(Rect2(668,186,170,156),18,Color("385471" if c.life.minutes>=1080 else "c7eadf"))
	var r := Rect2(671,194,164,141)
	c.box(r,20,Color("ffebbe") if c.hit(r,"rain_chat") else PAPER,RULE,2,2)
	c.flat.portrait(c,true,Vector2(753,239),33)
	c.text_at("布布",Vector2(739,295),20)
	c.text_at("雨天消息",Vector2(739,317),15,MUTED)
	keycap(c,Vector2(804,307),"4")
	if not c.life.flags.has("rain_read"): badge(c,Vector2(797,218))

func key(c,k:Key) -> void:
	if page=="home" and k==KEY_4 and c.rain_contact(): command(c,"rain_chat")
	elif page=="rain" and k in [KEY_1,KEY_2,KEY_3]: command(c,ANSWERS[k-KEY_1])
	else: super.key(c,k)

func command(c,id:String) -> void:
	if not id.begins_with("rain_"):
		super.command(c,id)
		return
	if not c.rain_contact(): return
	if page=="home" and id=="rain_chat":
		navigate("rain")
		c.life.flags.rain_read = true
	elif page=="rain" and id in ANSWERS and c.can_promise():
		c.life.flags.rain_answer = id
		if id=="rain_yes":
			c.shift.stop()
			if c.life.place=="street": c.stop_route()
	elif page=="rain" and id=="rain_cancel" and c.rain_waiting():
		c.cancel_rain()
	else: return
	c.play_cue("pop")
	c.buttons.clear()
	c.queue_redraw()

func draw(c) -> void:
	super.draw(c)
	if page!="rain": return
	var f = c.life.flags
	var reply:String = f.get("rain_answer","")
	c.box(Rect2(535,100,210,55),8,c.CREAM)
	c.text_at("布布",Vector2(640,127),26)
	bubble(c,209,"一二，雨越下越大了。")
	bubble(c,268,"我想去松果咖啡躲一躲。")
	if reply=="" or reply=="rain_later":
		if c.life.place=="night" or c.life.minutes>c.shift.end(c.life)+c.shift.GRACE or c.shift.meet in ["met","home"]:
			c.text_at("今天的雨天消息已结束。",Vector2(640,395),19,MUTED)
			return
		if reply=="rain_later": bubble(c,334,"先进去坐坐，别淋着。",true)
		else: c.text_at("下班后怎么走？",Vector2(640,337),19,MUTED)
		if c.can_promise():
			for i in 3:
				if i==1 and reply!="": continue
				c.cta(Rect2(467,381+i*72,346,54),OPTIONS[i],ANSWERS[i],str(i+1),i!=0,20)
		else:
			c.text_at("已经约好在公司门口见啦。" if c.shift.meet=="booked" else "等布布送完这一单再约吧。",Vector2(640,469),19,MUTED)
		return
	if reply=="missed":
		bubble(c,340,"下班我来接你。",true)
		bubble(c,406,"没等到你，我先回家啦。")
		return
	if reply in ["rain_home","cancelled"]:
		bubble(c,340,"雨天慢慢走，我们在家见。",true)
		bubble(c,406,"好，回家一起喝点热的。")
		return
	bubble(c,340,"下班我来接你。",true)
	bubble(c,406,"好呀，在咖啡店的屋檐下见。")
	if c.rain_waiting():
		c.text_at("松果咖啡  ·  等到 "+c.life.clock(c.shift.end(c.life)+c.shift.GRACE),Vector2(640,480),19,GREEN)
		c.cta(Rect2(488,521,304,55),"改成在家见","rain_cancel","",true,19)
	else: c.text_at("两只熊，一把伞",Vector2(640,494),21,GREEN)
