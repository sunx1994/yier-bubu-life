extends RefCounted
## Preview is detached from Life. Only the final yes can buy an upgrade.
const Photos = preload("res://scripts/morning/memory/album.gd")
const Crane = preload("res://scripts/mall_crane.gd")
const ITEMS := {"sofa":"软靠垫","shelf":"小书架","lamp":"落地灯","plant":"小绿植","kitchen":"调味罐"}
const LIKES := {
	"sofa":"一人一只软垫，下次挨着看日记吧。",
	"shelf":"给我们的故事留一层，最上面留给小家伙。",
	"lamp":"你晚回家的时候，我就留这盏灯。",
	"plant":"早上你浇水，我来给它转个面。",
	"kitchen":"下次煮汤，换我来放最后那一点盐。"}
const SPOTS := {"tv":"电视柜","window":"卧室窗边"}
const PERCH := {"sofa":"沙发","desk":"书桌","shelf":"书架"}
var page := ""
var basket := []
var swap := false
var toys := {}
var selected := ""
var spot := ""
var pair := ["",""]
var prints := [null,null]
var gallery := Photos.new()
var speaker := true
var line := ""
var focus := ""
var age := 0.
var zoom := 1.
var aim := Vector2(640,360)
var original := {}
var changed := false
const Editor = preload("res://scripts/morning/moving/editor.gd")
const Plan = preload("res://scripts/morning/moving/plan.gd")
var editor:Editor
var points := {}
var rooms := {}
var tones := {}
var palettes := {}
var room := ""

static func owned(l) -> Array:
	var result := []
	for toy in Crane.TOYS:
		if l.souvenirs.get(toy) is bool and l.souvenirs[toy]: result.append(toy)
	return result

static func details(l,toy:String) -> String:
	var owners = l.souvenirs.get("pair_owners")
	if owners is Dictionary and owners.get(toy) is Dictionary:
		var receipt:Dictionary = owners[toy]
		if receipt.get("giver") in ["布布","一二"] and receipt.get("owner") in ["布布","一二"]:
			if receipt.owner!=receipt.giver: return "%s送给%s的%s"%[receipt.giver,receipt.owner,toy]
			return "%s抓到的%s"%[receipt.owner,toy]
	return toy

func restore(c,edit:=false) -> void:
	var s:Dictionary = c.life.souvenirs
	var data:Dictionary = s.nest if s.get("nest") is Dictionary else {}
	swap = c.flat.swapped_spots(c.life)
	room = Plan.slot(c.flat.expanded)
	if data.get("rooms") is Dictionary:
		for large in [false,true]:
			var pos := Plan.new(large).restored(c.life)
			if pos.is_empty(): continue
			var floor_id := Plan.slot(large)
			rooms[floor_id] = pos
			var chosen := Plan.tones_for(data.get("palettes"),floor_id,pos)
			if not chosen.is_empty(): palettes[floor_id] = chosen
	points = rooms.get(room,{}).duplicate()
	tones = palettes.get(room,{}).duplicate()
	if edit: editor = Editor.new(c.flat.expanded)
	var stock := owned(c.life)
	if data.get("toys") is Dictionary:
		for place in PERCH:
			var toy = data.toys.get(place)
			if toy in stock and not toys.values().has(toy) and (place!="shelf" or c.life.shelf):
				toys[place] = toy
	elif s.get("display_toy") in stock: toys.sofa = s.display_toy
	if not stock.is_empty(): selected = s.display_toy if s.get("display_toy") in stock else stock[0]
	gallery.directory = c.album
	if edit: gallery.browse(c.album)
	if data.get("spot") in SPOTS and data.get("pair") is Array and data.pair.size()==2:
		spot = data.spot
		for i in 2:
			var name = data.pair[i]
			if not name is String or name=="" or name in pair or not gallery._valid(name): continue
			pair[i] = name
			if c.album!="": prints[i] = gallery._load_photo(name,not edit)
	if edit:
		original = arrangement(c)
		for i in 2:
			if pair[i]=="": cycle(i)
		change("items")
		say("我们一人挑一件，好不好？先试摆，喜欢了再买。")

func say(words:String,brown:=true) -> void:
	line = words
	speaker = brown
	age = 0.

func change(next:String) -> void:
	page = next
	focus = ""
	match next:
		"move": say("拖动家具试摆，绿色能放，红色会挡路。")
		"items": say("点一件放进屋里看看，再点一次就撤回。")
		"photos":
			if complete(): say("把两个舍不得忘的瞬间放在一起吧。")
			elif spot=="" or gallery.names.size()<2: say("还差合影，周末去商场或咖啡店拍吧。")
			else: say("照片不在原处了，点空白处再挑一张吧。")
		"toys": say("给"+selected+"找个家吧。" if selected!="" else "周六去松果商场，给家里抓个新朋友吧！")
		"review": say("这样摆，你喜欢吗？",false)
		"done": say("以后每次进门，都能看见我们一起挑的东西啦。")

func complete() -> bool:
	return prints[0]!=null and prints[1]!=null

func cycle(side:int) -> void:
	if gallery.names.is_empty(): return
	var start := gallery.names.find(pair[side])
	gallery.index = maxi(0,start)
	for step in 2:
		gallery.turn(0 if step==0 and start<0 else 1)
		if not gallery.picture: break
		if gallery.current()!=pair[1-side]:
			pair[side] = gallery.current()
			prints[side] = gallery.picture
			return

func placed(l,id:String) -> bool:
	return l.get(id) or id in basket

func total(c) -> int:
	var cost := 0
	for id in basket:
		if not c.life.get(id): cost += c.PRICES[id]
	return cost

func pick(c,id:String,brown:bool) -> void:
	focus = id
	if c.life.get(id):
		say("家里已经有"+ITEMS[id]+"啦。"+LIKES[id])
	elif id in basket:
		if id=="shelf" and toys.has("shelf"): toys.erase("shelf")
		points.erase(id)
		basket.erase(id)
		say("先不买"+ITEMS[id]+"了，看看别的吧。",false)
	else:
		basket.append(id)
		say(LIKES[id] if brown else "我选"+ITEMS[id]+"。"+LIKES[id],brown)

func arrange(c,id:String) -> void:
	match id:
		"nest_suggest":
			var choices := ITEMS.keys()
			if selected!="" and not c.life.shelf: choices.push_front("shelf")
			for item in choices:
				if not placed(c.life,item) and total(c)+c.PRICES[item]<=c.life.coins:
					pick(c,item,true)
					return
			say("先用家里的东西换个位置吧，不用花钱。")
		"nest_move":
			if not placed(c.life,"lamp") and not placed(c.life,"plant"): return
			points.erase("lamp")
			points.erase("plant")
			swap = not swap
			focus = "lamp" if placed(c.life,"lamp") else "plant"
			say("放在玄关，回来就能看见。" if (focus=="lamp")==swap else "那就搬到床边，陪你说晚安。")
		_:
			var item := id.trim_prefix("nest_buy_")
			if item in ITEMS: pick(c,item,false)

func photographs(id:String) -> void:
	match id:
		"nest_left","nest_right":
			cycle(int(id=="nest_right"))
			if complete(): say("这两张，放在一起刚刚好。" if spot!="" else "选个地方试摆一下吧。")
		"nest_reverse":
			pair.reverse()
			prints.reverse()
		"nest_take":
			spot = ""
			say("先收好相框，照片还在双熊相册里。")
		_:
			var target := id.trim_prefix("nest_put_")
			if target in SPOTS and complete():
				spot = target
				say("早上睁开眼，就能看到那天的我们。" if spot=="window" else "以后看电视，我可能会偷看照片。")

func display(c,id:String) -> void:
	var stock := owned(c.life)
	var chosen := id.trim_prefix("nest_toy_")
	if chosen in stock:
		selected = chosen
		say(details(c.life,selected)+"，摆在哪里好呢？")
		return
	if selected not in stock: return
	var perch := id.trim_prefix("nest_set_")
	if perch=="shelf" and not placed(c.life,"shelf"):
		say("先去家具那页挑个小书架吧。")
		return
	if perch not in PERCH and perch!="away": return
	var old = toys.find_key(selected)
	var other = toys.get(perch)
	if old!=null: toys.erase(old)
	if perch=="away":
		say("先让它回收藏里睡一会儿。")
		return
	if other!=null and other!=selected and old!=null: toys[old] = other
	toys[perch] = selected
	say((other+"先回收藏啦。" if other!=null and other!=selected and old==null else "")+selected+"坐在"+PERCH[perch]+"上，正好！")

func arrangement(c) -> Dictionary:
	var result := {"toys":toys.duplicate(),"spot":spot,"pair":pair.duplicate() if spot!="" else [],
		"swap":swap and (placed(c.life,"plant") or placed(c.life,"lamp"))}
	var saved := rooms.duplicate(true)
	if points.is_empty(): saved.erase(room)
	else: saved[room] = points.duplicate()
	if not saved.is_empty(): result.rooms = saved
	var finishes := palettes.duplicate(true)
	finishes[room] = tones
	var chosen := Plan.tones_for(finishes,room,points)
	if chosen.is_empty(): finishes.erase(room)
	else: finishes[room] = chosen
	if not finishes.is_empty(): result.palettes = finishes
	return result

func confirm(c) -> bool:
	if page!="review": return false
	if total(c)>c.life.coins:
		say("还差 %d 币，回去少选一件吧。"%(total(c)-c.life.coins))
		return false
	var layout := arrangement(c)
	var keys := Plan.bought(c.life,basket)
	for home in layout.get("rooms",{}):
		var reason := Plan.new(home=="terrace").check(keys,layout.rooms[home],swap)
		if reason!="":
			say(reason if home==room else "另一套户型会挡路，先调一下那边的家具吧。")
			return false
	if spot!="" and (spot!=original.spot or pair!=original.pair):
		for name in pair:
			if c.album=="" or gallery._load_photo(name,true)==null:
				say("合影找不到了，重新挑两张或收起相框吧。")
				return false
	for id in basket:
		if not c.life.get(id): c.life.execute(id)
	changed = not basket.is_empty() or layout!=original
	if changed:
		c.life.souvenirs.nest = layout
		c.flat.setup(c.life)
	change("done")
	if not changed: say("还是喜欢现在的样子，就让它们留在原处吧。")
	elif points.has("cart"): say("茶车上有两只杯子，给你留了小黄杯。")
	elif points.has("cloud"): say("晚上回来，就让小云朵给我们留盏灯。")
	elif toys.has("shelf"): say("喜欢！以后翻书，"+toys.shelf+"也能陪我们读啦。")
	elif spot!="": say("喜欢！两天的好天气，都被你留在家里了。")
	return true
