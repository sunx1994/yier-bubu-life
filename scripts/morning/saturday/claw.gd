extends "res://scripts/mall_crane.gd"
## Only the controls and presentation change. The original claw still decides
## where it lands, how long it takes, and which toy drops into the hatch.
var misses := 0
var swapped := false

func start() -> void:
	super.start()
	misses = 0
	swapped = false

func handoff() -> void:
	start()
	swapped = true

func drop() -> void:
	var previous := misses
	super.drop()
	misses = previous
	swapped = false

func tick(c,dt:float) -> void:
	var before := result
	super.tick(c,dt)
	if before==0 and result<0: misses += 1

func miss_line(c) -> String:
	var peer := "一二" if c.bubu_first() else "布布"
	if misses<=1: return "差一点点，换"+peer+"试试？"
	return "还差一点，再对准一次？"

func cheer_line(c, left:bool) -> String:
	var brown:bool = c.bubu_first()
	var driver := "布布" if brown else "一二"
	var peer := "一二" if brown else "布布"
	if swapped: return driver+"我来" if left else peer+"看着"
	if result>0: return "抓到啦！" if left else "太好了！"
	if result<0:
		if misses>=2: return driver+"再对准" if left else peer+"别着急"
		return driver+"再试试" if left else peer+"没关系"
	if cycle>=0.: return driver+"对准了" if left else peer+"加油"
	return driver+"准备好" if left else peer+"看着呢"

func _controls(c) -> void:
	if not c.on_date():
		super._controls(c)
		return
	var brown:bool = c.bubu_first()
	var peer := "一二" if brown else "布布"
	for left in [true,false]:
		var p := Vector2(112 if left else 1168,438)
		var cheer := sin(PI*clampf((cycle-3.24)/.46,0.,1.))*17.
		c.shadow(p,163,39,.46)
		c.pair_bear(brown==left,p-Vector2(0,cheer+3.*sin(clock*4.+int(left))),223.,"front_blink" if c.blinking() else "front",left)
		c.box(Rect2(p.x-77,462,154,39),18,NAVY if left else MILK)
		c.text_at(cheer_line(c,left),Vector2(p.x,481),19,MILK if left else NAVY)
		if result==1:
			c.icon("heart",p-Vector2(0,247+4*sin(clock*4)),1.)
			c.icon("heart",p+Vector2(38,-228-3*sin(clock*3.2)),.62)
			_star(c,p+Vector2(-34,-236-2*sin(clock*3.6)),7.,Color("ffe7a0"))
	if result==0:
		super._controls(c)
		return
	var win := result>0
	c.box(Rect2(238,499,358,60),15,NAVY)
	c.text_at(("抓到"+prize+"啦！") if win else miss_line(c),Vector2(417,529),21,MILK)
	c.cta(Rect2(609,501,190,54),"送给"+peer if win else "换"+peer,"sat_give" if win else "sat_swap","" if win else "Tab",false,20)
	c.cta(Rect2(815,501,179,54),"自己留着" if win else "再试一次","sat_keep" if win else "claw_drop","E",true,19)
	if not win:
		c.disk(Vector2(1027,529),23.,MILK,c.INK,2.)
		c.icon("close",Vector2(1027,529),.84)
		c.hit(Rect2(1001,503,53,54),"claw_close")

func collection(c) -> void:
	super.collection(c)
	var owners = c.life.souvenirs.get("pair_owners",{})
	if not owners is Dictionary: return
	for i in TOYS.size():
		var detail = owners.get(TOYS[i])
		if detail is Dictionary and detail.get("owner") in ["布布","一二"]:
			c.text_at(detail.owner+"的",Vector2(304+i*168,413),15,c.TEAL)

func display_toy(c) -> void:
	var i := TOYS.find(c.life.souvenirs.get("display_toy",""))
	draw_prize(c,i,Vector2(729,331) if c.life.panel=="diary" else Vector2(701,335))

func draw_prize(c,i:int,at:Vector2,k:=.48) -> void:
	if i<0: return
	if velvet==null: velvet = _make_velvet()
	var previous:Transform2D = c.lens
	c.shadow(at+Vector2(0,54*k),120*k,25*k,.42)
	c.lens = previous*Transform2D(0.,Vector2.ONE*k,0.,at)
	_plush(c,i,Vector2.ZERO,.09)
	c.lens = previous
	c.local_frame()

func handover(c,t:float) -> void:
	c.dim()
	c.paper(Rect2(242,90,796,485),32)
	var entry:Dictionary = c.life.souvenirs.pair_owners[prize]
	var give:bool = entry.giver!=entry.owner
	var sign_x := 1. if entry.giver=="布布" else -1.
	var u := smoothstep(.18,1.52,t)
	var v := smoothstep(1.52,2.36,t)
	var line:String = entry.giver+"把"+prize+"送给了"+entry.owner if give else entry.giver+"把"+prize+"收好了"
	c.text_at(line,Vector2(640,144),27,NAVY)
	var idx := roundi(2.+9.*u-3.*v)
	var p := Vector2(640,479-3*sin(t*3.))
	c.shadow(p,600,50,.34)
	c.daily.frame(c,"morning/hug%02d"%idx,Rect2(p-Vector2(305,292),Vector2(610,305)))
	if velvet==null: velvet = _make_velvet()
	var toy := Vector2(640+sign_x*(-116+110*u+(78 if give else -82)*v),402-20*sin(PI*u)+4*sin(t*4))
	_plush(c,held,toy,.12*sin(t*4))
	if t>1.25:
		c.icon("heart",Vector2(640,214-12*v+sin(t*4)*3),1.15*v+.25)
		c.icon("heart",Vector2(598,228-8*v),.55*v)
		c.icon("heart",Vector2(682,228-8*v),.55*v)
	var words: String = entry.giver+"把"+prize+"抱紧了，去拍张照吧！"
	if give:
		if t<1.45: words = entry.giver+"：这个"+prize+"，送给你。"
		elif t<2.35: words = entry.owner+"：谢谢你，"+prize+"我收下了。"
		else: words = "那我们三个一起拍张照吧！"
	c.text_at(words,Vector2(640,531),22,c.TEAL)
