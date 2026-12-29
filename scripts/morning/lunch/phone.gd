extends "res://scripts/morning/memory/phone.gd"
## A separate conversation on the existing phone, leaving coworker invitations intact.
const Box = preload("res://scripts/morning/lunch/box.gd")

func enabled(c) -> bool:
	return not c.shift.brown and Box.today(c.life).get("arrived",false)

func home(c) -> void:
	super.home(c)
	if not enabled(c): return
	c.box(Rect2(668,186,170,156),18,Color("385471" if c.life.minutes>=1080 else "c7eadf"))
	var r := Rect2(672,194,162,140)
	var hot:bool = c.hit(r,"bento_chat")
	c.box(r,20,Color("ffebbe") if hot else PAPER,RULE,2,2)
	c.flat.portrait(c,true,Vector2(753,238),32)
	c.text_at("布布",Vector2(736,298),19)
	c.text_at("便当消息" if not Box.today(c.life).read else "午休便当",Vector2(736,318),14,MUTED)
	keycap(c,Vector2(804,306),"4")
	if not Box.today(c.life).read: badge(c,Vector2(798,220))

func key(c,k:Key) -> void:
	if page=="home" and k==KEY_4: command(c,"bento_chat")
	elif page=="bubu" and k in [KEY_1,KEY_2]: command(c,"bento_reply"+str(k-KEY_1))
	else: super.key(c,k)

func command(c,id:String) -> void:
	if not id.begins_with("bento_"):
		super.command(c,id)
		return
	if not enabled(c): return
	var b := Box.today(c.life)
	if page=="home" and id=="bento_chat":
		navigate("bubu")
		b.read = true
	elif page=="bubu" and id in ["bento_reply0","bento_reply1"] and can_reply(c,b):
		b.reply = int(id.right(1))
	else: return
	c.buttons.clear()
	c.play_cue("pop")
	c.queue_redraw()

func can_reply(c,b:Dictionary) -> bool:
	return b.reply==-1 and not b.photo and not c.life.flags.has("lunch") and c.life.work<3 and c.life.place=="office"

func bubble(c,y:int,line:String,me:=false) -> void:
	c.flat.portrait(c,not me,Vector2(813 if me else 466,y),25)
	var size := 17 if line.length()>14 else 18
	var w := minf(312.,c.face.get_string_size(line,0,-1,size).x+32.)
	var x := 778.-w if me else 503.
	c.box(Rect2(x,y-23,w,46),17,MINT if me else PAPER,RULE,1,2)
	c.text_at(line,Vector2(x+w*.5,y),size)

func draw(c) -> void:
	super.draw(c)
	if page!="bubu": return
	var b := Box.today(c.life)
	c.box(Rect2(533,98,214,60),6,c.CREAM)
	c.text_at("布布",Vector2(640,127),26)
	bubble(c,213,"一二，便当在包包里哦。")
	if b.reply>=0:
		bubble(c,278,Box.REPLIES[b.reply],true)
		bubble(c,343,"那就等你开饭啦。" if b.reply==0 else "嘘，打开就知道啦。")
	if b.photo:
		var y := 430 if b.reply>=0 else 333
		c.flat.portrait(c,false,Vector2(813,y-42),25)
		c.box(Rect2(576,y-67,202,134),14,PAPER,RULE,2,3)
		c.box(Rect2(584,y-59,186,118),9,Color("f3d4aa"))
		Box.picture(c,b.dish,Vector2(677,y-2),158.)
		bubble(c,mini(y+104,548),"被你发现啦，小熊也去上班了！")
	elif can_reply(c,b):
		c.cta(Rect2(468,452,344,52),Box.REPLIES[0],"bento_reply0","1",false,19)
		c.cta(Rect2(468,522,344,52),Box.REPLIES[1],"bento_reply1","2",true,19)
	elif b.eaten: c.text_at("已吃完  ·  "+Box.MENU[b.dish]+"，纸条收好了",Vector2(640,512),18,MUTED)
	elif c.life.flags.has("lunch") or c.life.work>=3: c.text_at("便当还在包里，回家再聊吧。",Vector2(640,512),18,MUTED)
	else: c.text_at("带着便当的周一，午休再打开",Vector2(640,512),18,MUTED)
