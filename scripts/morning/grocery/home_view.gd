extends "res://scripts/morning/night/view.gd"
## Override the noodle props only when the pair actually made soup.
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const Counter = preload("res://scripts/morning/grocery/counter.gd")

func soup(l) -> bool:
	return l.flags.get("groceries",{}).get("state")=="pot"

func caption(id:String,l) -> String:
	if id=="cook" and soup(l): return "喝热汤"
	return super.caption(id,l)

func kitchen(c,night:bool) -> void:
	if soup(c.life):
		if c.animation!="cook":
			noodles(c,screen(Vector2(2.89,3.37),.92),c.elapsed,1.)
		return
	super.kitchen(c,night)
	if c.life.place=="night" and c.life.flags.get("groceries",{}).get("state")=="bag" and hungry(c.life) and ingredient(c.life)=="fridge":
		Counter.layer(c,"bag",screen(Vector2(3.1,.7),1.45),46)

func noodles(c,p:Vector2,t:float,size:float) -> void:
	if not soup(c.life):
		super.noodles(c,p,t,size)
		return
	if size<.01: return
	c.shadow(p+Vector2(0,4),48,16,.36)
	Counter.layer(c,"bowl%d%d"%c.life.flags.groceries.items,p-Vector2(0,7*size),42*size)
	steam(c,p,t,size,3,14)

func header(c) -> void:
	if c.breakfast.arrival=="soup":
		banner(c,"厨房","一起去灶台  ·  Esc 取消","food")
	elif soup(c.life) and not c.breakfast.sharing and c.phase==c.Phase.FREE and c.animation in ["","cook"] and c.note_time<=0:
		banner(c,"厨房",Basket.recipe(c.life.flags.groceries.items)+"做好啦，趁热喝吧。","food")
	else: super.header(c)

func dinner_pair(c) -> Array:
	if not soup(c.life): return super.dinner_pair(c)
	var items:Array = c.life.flags.groceries.items
	return ["我挑的%s，给你多盛了一点。"%Basket.NAMES[items[1]],"难怪我这碗特别香。明天换我给你盛。"]

func sofa_open(c) -> String:
	var meal:Dictionary = c.life.flags.get("groceries",{})
	if meal.get("state")=="solo": return "咱们做的汤，味道怎么样？"
	if meal.get("state")=="shared": return "今天的%s，你给几分？"%Basket.recipe(meal.items)
	return super.sofa_open(c)

func sofa_mid(c) -> String:
	if c.life.flags.get("groceries",{}).get("state")=="shared": return "十分。还有一分，给帮我提袋子的小熊。"
	return super.sofa_mid(c)
