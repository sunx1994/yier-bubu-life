extends RefCounted
## Optional gifts. Coordinates in the atlas are double the room's pixel density.
const Plan = preload("res://scripts/morning/moving/plan.gd")
const TEXTURE := "morning/moving/corners"
const CUT := {"cart":Rect2(52,38,198,196),"cloud":Rect2(87,30,144,198),
	"tulip":Rect2(90,0,142,232),"rug":Rect2(13,58,294,140)}
const TINTS := [Color("6dbfa9"),Color("ffbf62"),Color("ef889a")]
const PAPER := Color("fff9e9")
const PINE := Color("205d55")

static func source(id:String,tones:Dictionary) -> Rect2:
	var r:Rect2 = CUT[id]
	r.position += Vector2(Plan.GIFTS.find(id)*320,tones.get(id,Plan.DEFAULTS[id])*256)
	return r

static func bounds(id:String,at:Vector2) -> Rect2:
	var r:Rect2 = CUT[id]
	return Rect2(at+(r.position-Vector2(160,128 if id=="rug" else 200))*.5,r.size*.5)

static func draw(c,id:String,at:Vector2,night:bool,tones:Dictionary) -> void:
	var target := bounds(id,at)
	var tint := Color("cfb6ae") if night else Color.WHITE
	if id!="rug": c.shadow(at+Vector2(0,3),95 if id=="cart" else 62,26,.46)
	if night and id=="cloud":
		c.draw_texture_rect(c.shade_tex,Rect2(at-Vector2(101,145),Vector2(202,191)),false,Color("ffbd536c"))
		tint = Color("ffe7b6")
	c.draw_texture_rect_region(c.tex(TEXTURE),target,source(id,tones),tint)
	if night and id=="cloud":
		c.draw_texture_rect(c.shade_tex,Rect2(at-Vector2(55,100),Vector2(110,86)),false,Color("ffda7454"))

static func card(c,s,i:int) -> void:
	var id:String = Plan.GIFTS[i]
	var placed:bool = s.points.has(id)
	var r := Rect2(32+i*210,597,201,92)
	var p := r.position
	var hot:bool = c.hit(r,"nest_tray_"+id)
	var tint := Color("e4f3e5") if placed else PAPER
	if hot or s.editor.held==id: tint = Color("ffe8b9")
	c.box(r,16,tint,PINE if placed else Color("dab790"),2)
	var src := source(id,s.tones)
	var size := src.size*minf(84./src.size.x,82./src.size.y)
	c.draw_texture_rect_region(c.tex(TEXTURE),Rect2(p+Vector2(45,46)-size*.5,size),src)
	c.text_at(Plan.NAMES[id],p+Vector2(139,18),18)
	var selected:int = s.tones.get(id,Plan.DEFAULTS[id])
	for n in 3:
		var at := p+Vector2(107+32*n,46)
		var over:bool = c.hit(Rect2(at-Vector2(15,14),Vector2(30,28)),"nest_color_"+id+"_"+str(n))
		if n==selected or over: c.disk(at,12.5,PAPER,PINE if n==selected else c.FAINT,1.7)
		c.draw_circle(at,9,TINTS[n],true,-1,true)
		if n==selected:
			c.draw_polyline(PackedVector2Array([at+Vector2(-5,0),at+Vector2(-1,4),at+Vector2(5,-4)]),PINE,2.4,true)
	if placed:
		var remove := Rect2(p+Vector2(92,62),Vector2(94,25))
		c.box(remove,12,Color("ffda9d") if c.hit(remove,"nest_store_"+id) else Color("c3e4ce"))
		c.text_at("收起",remove.get_center(),15,PINE)
	else: c.text_at("拖进房间",p+Vector2(139,74),15,c.FAINT)

static func tray(c,s) -> void:
	for i in 4: card(c,s,i)
	c.draw_line(Vector2(877,602),Vector2(877,684),Color("dab790"),1.6)
	c.cta(Rect2(897,599,148,39),"恢复预设","nest_reset","",true,16)
	c.cta(Rect2(897,648,148,39),"放弃试摆","nest_back","",true,16)
	c.cta(Rect2(1060,599,179,53),"一起看看","nest_review","E",false,19)
	var total:int = s.total(c)
	var text := "布布的礼物 · 免费" if total==0 else "待付 %d 币"%total
	c.text_at(text,Vector2(1149,675),16,PINE if total<=c.life.coins else Color("a74744"))
