extends RefCounted
const DARK := Color("28213f")
const WHITE := Color("fff8e5")
const PINK := Color("ff798e")
const BLUE := Color("73e1dd")
const GOLD := Color("ffcc5c")

static func btn(c,x,y,w,id,title,key:="",main:=false) -> void:
	c.cta(Rect2(x,y,w,45),title,"club_"+id,key,not main,18)

static func draw(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	c.box(Rect2(23,23,354,52),25,DARK,WHITE,1)
	c.text_at("松果 KTV    /    "+s.Song.TITLE[s.song] if not s.scene else "阿川烧烤    /    河滩夜市",Vector2(200,49),21,WHITE)
	c.box(Rect2(394,24,262,50),24,DARK)
	c.text_at("%02d:%02d     一二  %d 币"%[c.life.minutes/60,c.life.minutes%60,c.life.coins],Vector2(525,49),19,GOLD)
	btn(c,1076,24,174,"back","返回" if s.stage in ["sing","order","cook"] else "回街道","K")
	if s.stage in ["result","table"]: btn(c,949,24,118,"photo","合影","C")
	if s.stage!="sing": btn(c,823,24,118,"talk","聊天","T")
	if s.stage in ["invite","stall"]: btn(c,949,24,118,"host","阿川" if s.scene else "鹿鸣","N")
	if s.stage=="sing":
		rhythm(c,s)
	elif s.stage=="cook":
		fire(c,s)
	else:
		c.paper(Rect2(28,510,1224,190),26)
		var line:String = ""
		match s.stage:
			"invite","stall":
				for i in 3: btn(c,51+i*171,572,160,str(i),("已约" if s.guests[i] else "约")+s.NAMES[i+2],str(i+1),s.guests[i])
				if c.life.minutes<1080: c.text_at("消费后快进至 18:00",Vector2(1080,544),16,c.TEAL)
				if s.stage=="invite":
					line = "布布  ·  先唱上回的《"+s.Song.TITLE[s.rec.last]+"》吧！" if s.rec.songs else "布布  ·  一二，今晚陪我唱首歌吧？唱完去河边吃卤鸭脚！"
					btn(c,581,572,295,"song","换歌 · "+s.Song.TITLE[s.song],"M")
					btn(c,890,572,215,"swap",s.NAMES[s.lead]+"先唱","Tab")
					c.text_at("最高 %d"%s.rec.best[s.song],Vector2(1169,595),17,c.TEAL)
					btn(c,51,633,240,"food","直接去吃夜宵","B")
					c.text_at("空格跟拍  ·  长条按住  ·  副歌一起唱",Vector2(560,655),19,c.TEAL)
					btn(c,846,633,381,"go","开唱   6 币  ·  25 分钟","E",true)
				else:
					line = "阿川  ·  老样子？一二爱吃的卤鸭脚刚出锅！" if s.rec.duck else "阿川  ·  来啦！有羊肉串、鸡翅和玉米，也可以单点卤味。"
					btn(c,580,572,231,"music","回去唱歌","R")
					btn(c,51,633,240,"order","单点夜宵","O")
					btn(c,846,633,381,"go","三串上炉   9 币  ·  30 分钟","E",true)
					c.text_at("两面都烤熟，再撒料分给朋友。",Vector2(560,655),19,c.TEAL)
			"result":
				line = "鹿鸣  ·  这首副歌，全场都在跟着你们唱！" if s.score>=70 else "布布  ·  跑调也没关系，下一首还和你唱。"
				c.text_at("合唱  %d 分      最长连击  %d      本曲最佳  %d 分"%[s.score,s.combo,s.rec.best[s.song]],Vector2(640,593),26,c.TEAL)
				btn(c,51,634,259,"go","再点一首","E")
				btn(c,912,634,312,"food","去河滩吃夜宵","B",true)
			"order":
				line = "阿川  ·  每份用时 5 分钟，点单即付款。白酒只给一二，今晚不能开车骑车。"
				for i in 6: btn(c,50+i*198,574,186,str(i),"%s %d · %d份"%[s.MENU[i],s.PRICE[i],s.orders[i]],str(i+1))
				btn(c,51,634,230,"share","给"+s.NAMES[s.recipient],"Tab")
				btn(c,923,634,300,"go","回桌上","E",true)
			"table":
				line = "布布  ·  吃饱啦，今晚一起散步回家吧。" if s.orders[5] else "布布  ·  坐下吹吹风，还想吃点什么？"
				c.text_at("分了 %d 串    ·    卤鸭脚 %d 份    ·    今晚已付 %d 币"%[s.served,s.orders[0],s.fee],Vector2(640,593),23,c.TEAL)
				btn(c,51,634,235,"go","再烤一轮","E")
				btn(c,302,634,210,"music","去唱歌","R")
				btn(c,953,634,270,"order","加点卤味饮料","O",true)
		c.text_at(s.hint if s.notice>0. else line,Vector2(56,544),20,c.INK,0)
	if s.save_failed:
		c.box(Rect2(420,86,440,42),20,DARK)
		c.text_at("自动保存失败，回街道后请按 F2 手动存档",Vector2(640,107),19,GOLD)
	if v.flash>0.: c.draw_rect(c.SCREEN,Color(1.,1.,1.,v.flash*3.))

static func rhythm(c,s) -> void:
	var beat:float = s.beat()
	var singer:int = s.Song.singer(beat,s.lead)
	var who:String = s.NAMES[singer] if singer in [0,1] else "合唱"
	var lyric:String = s.Song.TEXT[s.song][clampi(int(beat/4.)-1,0,5)]
	var words:String = who+"   ·   "+lyric
	if beat<4.: words = "准备   ·   "+str(ceili(4.-beat))
	if beat>=28.: words = "合唱结束   ·   掌声在哪里？"
	c.box(Rect2(30,515,1220,179),27,DARK,Color("8273a0"),2)
	c.text_at(words,Vector2(635,550),27,WHITE)
	c.text_at("连击  × %d"%s.streak,Vector2(152,550),20,GOLD)
	if s.blink>0.: c.text_at(s.verdict,Vector2(1080,550),21,BLUE)
	c.box(Rect2(76,599,849,14),7,Color("615475"))
	c.disk(Vector2(209,606),29,DARK,WHITE,3.)
	for i in range(s.next,s.chart.size()):
		var a:Array = s.chart[i]
		var x:float = 209.+(a[0]-beat)*117.
		if x>911: break
		var col := GOLD if a[0]>=20 else (PINK if s.Song.singer(a[0],s.lead)==1 else BLUE)
		if a[1]>0.:
			var end:float = minf(918.,x+a[1]*117.)
			x = maxf(209.,x) if s.holding else x
			c.box(Rect2(x-9,595,maxf(19,end-x+19.),22),11,col)
		c.disk(Vector2(x,606),18,col,WHITE,2.)
	c.text_at("音符到白圈时点按，长条按住到末尾",Vector2(512,661),17,WHITE)
	btn(c,962,590,243,"hit","长按不松手" if s.holding else "空格跟唱","",true)

static func fire(c,s) -> void:
	c.paper(Rect2(24,494,1232,205),24)
	c.text_at(s.hint if s.notice>0 else "选一串，烤到绿区按 E 翻面，两面都熟按 D 分餐。",Vector2(53,523),19,c.INK,0)
	btn(c,1000,505,230,"help","布布看火中" if s.mate else "请布布看火","H",s.mate)
	for i in 3:
		var x := 48+i*390
		var g:Dictionary = s.grill[i]
		var suffix := "已分" if g.ready else ("保温" if g.warm else "正面" if not g.side else "反面")
		btn(c,x,565,190,str(i),s.FOOD[i]+" · "+suffix,str(i+1),s.selected==i)
		for j in 2:
			var y := 569+j*22
			c.box(Rect2(x+207,y,158,14),7,Color("dac8ae"))
			c.box(Rect2(x+280,y,53,14),4,Color("62bd87"))
			c.disk(Vector2(x+207+98*g.heat[j],y+7),7,GOLD if g.side==j else WHITE,c.INK,1.5)
	btn(c,48,634,192,"go","翻面","E",true)
	btn(c,252,634,184,"warm","回火" if s.grill[s.selected].warm else "保温","W")
	btn(c,448,634,200,"spice","微辣" if s.spice else "原味","S")
	btn(c,660,634,230,"share","给"+s.NAMES[s.recipient],"Tab")
	btn(c,902,634,327,"serve","分给"+s.NAMES[s.recipient],"D",true)
