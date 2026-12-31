extends RefCounted
const JADE := Color("217969")
const LINES := {
	"pitch":["一二扶住左边，我来把另一根杆子支起来。","一起撑帐篷"],
	"lift":["再高一点……好！先别松手。",""],
	"peg":["我拉紧风绳，你把地钉敲进去吧。","固定地钉"],
	"lights":["啪嗒。今晚的小屋，亮灯啦！",""],
	"grill":["刚好带了两份，想先烤什么？","放上烤架"],
	"cook":["指针到绿色时按 E，我们轮流翻面。","翻个面"],
	"share":["这串给你。小心烫，我帮你吹一吹。",""],
	"fire":["火星飞得好高。你说，天上那颗是不是也在看我们？","靠近看星星"],
	"wish":["快看！流星划过来了。一起许个愿吧。",""],
	"stars":["下次出发，副驾驶还是我的。","一起入睡"],
	"sleep":["火灭啦，被子往你那边再挪一点。晚安，一二。",""],
	"dawn":["早安。你看，湖面上有两个太阳。","收拾回镇"]
}
static func draw(c,t) -> void:
	var n = t.camp
	var k:String = n.phase
	var live:bool = n.stable()
	c.box(Rect2(27,23,400,53),25,Color("214f50"),c.CREAM,2,4)
	c.icon("heart",Vector2(61,50),.83)
	c.text_at("星松营地     第 %d 天     %s"%[c.life.day,c.life.clock()],Vector2(246,50),21,c.CREAM)
	if live:
		if k in ["stars","dawn"]: c.house_button(Rect2(827,27,132,43),"motor_photo","合影","C")
		c.house_button(Rect2(973,27,131,43),"motor_view","换镜头","V")
		c.house_button(Rect2(1117,27,137,43),"motor_back","回镇","K")
	c.paper(Rect2(48,574,1184,123),26)
	c.flat.portrait(c,true,Vector2(110,632),34)
	c.text_at("布布",Vector2(110,677),16,JADE)
	var line:String = LINES[k][0]
	if k=="stars" and n.wish==1: line = "那就约好，以后再忙也留一个晚上给我们。"
	if k=="share" and n.score==2: line = "两面都烤得金黄！第一口你先吃。"
	c.text_at(t.note if t.ttl>0. else line,Vector2(164,607),21,c.INK,0)
	if k=="cook":
		c.box(Rect2(166,645,570,16),8,Color("dec6a8"))
		c.box(Rect2(451,645,194,16),8,JADE)
		c.draw_circle(Vector2(166+570*n.heat(),653),12,c.INK)
		c.draw_circle(Vector2(166+570*n.heat(),653),8,c.GOLD)
		c.cta(Rect2(942,613,254,56),"分给布布" if n.flipped else "翻个面","motor_go","E")
	elif live:
		if k in ["grill","wish"]:
			c.cta(Rect2(166,632,270,43),"甜玉米" if k=="grill" else "去更远的地方","motor_one","1",not n.corn or k=="wish",18)
			c.cta(Rect2(460,632,270,43),"彩椒串" if k=="grill" else "常有这样的夜晚","motor_two","2",n.corn or k=="wish",18)
		else:
			c.text_at("F2 保存    ·    F3 读档" if k!="dawn" else "回程 45 分钟    ·    记得带上合影",Vector2(166,656),18,JADE,0)
		if k!="wish": c.cta(Rect2(925,611,272,57),LINES[k][1],"motor_go","E",false,20)
	else:
		c.text_at("日出就在眼前……" if k=="dawn" else "一二  和  布布",Vector2(166,655),18,JADE,0)
