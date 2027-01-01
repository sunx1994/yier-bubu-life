extends RefCounted
const GREEN := Color("236f67")
const DARK := Color("203f43")
const PAPER := Color("fff6df")
const GOLD := Color("ffcf76")
const ROSE := Color("bb4b44")
const COMMENTS := [
	["棉棉","粉色麦克风！我也要唱。"],["阿橘","转过来，看看小尾巴！"],
	["麦吉","猜猜草莓帽有几颗籽？"],["布布","睡帽鸡像赖床的一二。"],
	["鹿鸣","先点颗心，慢慢挑吧。"]]

static func btn(c,x:int,w:int,id:String,label:String,key:String,main:=false) -> void:
	c.cta(Rect2(x,623,w,54),label,"box_"+id,key,not main,19)

static func draw(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	var live:bool = s.stage=="live"
	var shelf:bool = s.stage=="shelf"
	var tear:bool = s.stage in ["seal","bag","peek"]
	var full:bool = s.data.owned.min()>0
	c.box(Rect2(26,24,330,50),25,DARK,PAPER,1)
	c.disk(Vector2(56,49),8,Color("ff8070") if live else GOLD)
	c.text_at("松果放映间   ·   鹿鸣直播中" if live else "小鸡的一天   /   "+("收藏架" if shelf else "双熊拆盒台"),Vector2(203,49),21,PAPER)
	c.box(Rect2(381,26,254,46),23,DARK)
	c.text_at("一二   %d 币      收集  %d / 3"%[c.life.coins,3-s.data.owned.count(0)],Vector2(508,49),19,GOLD)
	if not live: c.cta(Rect2(928,24,142,48),"返回","box_back","Esc",true,18)
	c.cta(Rect2(1085,24,164,48),"回家","box_exit","K",true,19)
	c.paper(Rect2(920,99,330,414),26)
	var x := 1085
	var n:int = s.focus
	var line := ""
	if live:
		c.text_at("小鸡的一天",Vector2(x,140),28,c.INK)
		c.text_at("三款等概率    ·    首盒免费",Vector2(x,181),18,GREEN)
		var count := int(v.age/3)
		for i in 3:
			var row = COMMENTS[(i+count)%COMMENTS.size()]
			var y := 222+i*73
			c.text_at(row[0],Vector2(945,y),17,GREEN,0)
			c.text_at(row[1],Vector2(945,y+28),18,c.INK,0)
		c.cta(Rect2(944,435,282,52),"取消心愿" if s.data.wish==n else "喜欢"+s.NAMES[n],"box_wish","F",s.data.wish!=n,19)
		line = "鹿鸣  ·  "+["麦霸鸡的粉色话筒，像不像上次唱歌的你们？","看看草莓鸡，怀里还偷偷藏了一颗草莓！","睡帽鸡一抱住月亮，眼睛就睁不开啦。"][n]
		btn(c,56,219,"spin","看看背面","R")
		btn(c,290,215,"next","下一只","M")
		btn(c,520,238,"shelf","我的收藏","Tab")
		btn(c,848,375,"go","和布布挑一盒","E",true)
	elif s.stage=="choose" or s.stage=="confirm" or tear:
		c.text_at("布布帮你听",Vector2(x,143),26,c.INK)
		for i in 3:
			var y := 205+65*i
			c.box(Rect2(940,y-24,288,49),16,Color(["ffe7b9","ffd9d0","d8edef"][i]))
			c.text_at(s.NAMES[i],Vector2(1009,y),20,c.INK)
			c.text_at(["叮叮当当","沙沙细响","软软闷响"][i],Vector2(1146,y),18,GREEN)
		c.text_at("已经领取" if tear else ("首盒免费" if s.price()==0 else "每盒 4 币  ·  一二付款"),Vector2(x,412),20,ROSE)
		c.text_at("退出后可继续拆" if tear else "每款概率均为 1/3",Vector2(x,462),17,c.INK)
		if s.stage=="choose":
			line = "布布  ·  贴近一点，摇一摇，听听哪盒像"+(s.NAMES[s.data.wish] if s.data.wish>=0 else "你想要的那只")+"？"
			for i in 3: btn(c,55+181*i,166,str(i),["左边","中间","右边"][i],str(i+1),s.chosen==i)
			btn(c,637,244,"shake","摇一摇","A")
			btn(c,896,326,"go","选这盒","E",true)
		elif s.stage=="confirm":
			line = "选"+["左边","中间","右边"][s.chosen]+"这盒，"+("第一次拆，免费领取。" if s.price()==0 else "确认后从一二的钱包扣 4 币。")
			btn(c,58,250,"back","再想想","Esc")
			btn(c,852 if s.price()==0 else 435,370,"buy","免费领取" if s.price()==0 else "确认支付 4 币","Enter",true)
		else:
			line = {"seal":"沿着封条向右拖动，撕开纸盒","bag":"往上拖动，抽出内袋","peek":"布布  ·  快看！帽子露出来了！"}[s.stage]
			c.box(Rect2(61,642,490,16),8,Color("dfcbae"))
			c.box(Rect2(61,642,maxf(15,490*s.progress),16),8,GREEN)
			if s.stage!="peek": btn(c,615,361,"hold","按住撕开" if s.stage=="seal" else "按住抽袋","E",true)
			btn(c,995,220,"skip","直接拆开","X")
	else:
		c.text_at("集齐啦  ·  小舞台" if full else "双熊收藏册",Vector2(x,141),25,c.INK)
		for i in 3:
			var r := Rect2(942,179+72*i,286,59)
			if shelf: c.hit(r,"box_"+str(i))
			c.box(r,16,Color("ffe1a2") if n==i else Color("f4e5c9"))
			c.text_at(str(i+1)+"   "+s.NAMES[i],r.get_center()-Vector2(75,0),19,c.INK)
			c.text_at("× %d"%s.data.owned[i],r.get_center()+Vector2(7,0),19,GREEN)
			if s.data.items & (1<<i): c.text_at("已摆",r.get_center()+Vector2(59,0),15,ROSE)
			if s.data.wish==i: c.icon("heart",r.get_center()+Vector2(111,0),.72)
		c.text_at("送给布布  %d    ·    可换  %d"%[s.data.gifts[n],s.extras(n)],Vector2(x,414),18,GREEN)
		if full: c.cta(Rect2(968,443,235,47),"关舞台灯" if s.data.lit else "开舞台灯","box_light","L",true,17)
		else: c.text_at("集齐三款，送发光小舞台",Vector2(x,465),17,c.INK)
		if s.stage=="trade":
			line = ("任选两只重复款，换一只"+s.NAMES[s.target] if s.direct else "棉棉  ·  我用"+s.NAMES[s.target]+"，换你多的"+s.NAMES[n]+"，好吗？")
			if s.direct:
				var other:int = s.second_copy()
				line = "还需要一只重复款，可改找棉棉交换。" if other<0 else "交出"+s.NAMES[n]+"和"+s.NAMES[other]+"，换一只"+s.NAMES[s.target]+"。"
			btn(c,56,280,"swap","找棉棉" if s.direct else "两只自选换","Q")
			if s.direct: btn(c,355,218,"next","换个款","M")
			btn(c,633,330,"exchange","确认交换","Enter",true)
		else:
			line = s.NAMES[n]+"   ·   "+("拖动转一圈看看吧。" if s.data.owned[n]>0 else "还没收集到，去直播间看看吧。")
			btn(c,54,188,"spin","转一转","R")
			btn(c,255,199,"give","送布布","G")
			btn(c,467,188,"trade","换款","T")
			if shelf: btn(c,668,201,"remove","收回","U")
			else: btn(c,668,201,"shelf","收藏册","Tab")
			btn(c,905,317,"place","摆到中间" if shelf else "摆上收藏架","B",true)
	c.paper(Rect2(30,538,1220,69),23)
	c.text_at("保存失败，操作已撤回。请稍后重试。" if s.error else (s.note if s.time_left>0 else line),Vector2(640,573),22,ROSE if s.error else c.INK)
