extends RefCounted
## One table for two. Per-bear receipts, one shared interval, one real memory.
const Stars = preload("res://scripts/morning/diary/stars.gd")
const Catalog = preload("res://scripts/shop_catalog.gd")
const Scene = preload("res://scripts/morning/sunday/table.gd")
const Life = preload("res://scripts/life.gd")
const PEER := Vector2(15.125,6.875)
const ITEMS := Catalog.ITEMS.cafe
const NAMES := Catalog.DISPLAYS.cafe
const PAY := ["sun_treat","sun_split","sun_bubu"]
var stage := ""
var age := 0.
var orders := [0,1]
var notice := ""
var camera:SubViewport

func set_stage(next:String) -> void:
	stage = next
	age = 0.
	notice = ""

func recall(c) -> String:
	var l = c.life
	var old := Stars.previous(l,"cafe")
	if not old.is_empty(): return Stars.invite("cafe",old)
	var toy = l.souvenirs.get("display_toy","")
	var owners = l.souvenirs.get("pair_owners")
	if toy is String and toy!="" and owners is Dictionary:
		var gift = owners.get(toy)
		if gift is Dictionary and gift.get("day")==l.day-1:
			if gift.get("giver")=="一二" and gift.get("owner")=="布布": return "昨天你送我的%s，我好喜欢。"%toy
			if gift.get("giver")=="布布" and gift.get("owner")=="一二": return "昨天送你的%s，睡得好吗？"%toy
			if gift.get("owner")=="布布": return "昨天抓的%s，我自己留着啦。"%toy
			return "昨天抓到的%s，你自己留着，也在晒太阳呢。"%toy
	var last = l.souvenirs.get("coffee_date")
	if last is Dictionary and last.get("shared")==true and last.get("day") is int and last.day>0 and last.day<l.day:
		var i := ITEMS.find(last.get("yier"))
		if i>=0: return "记得你上次点了%s，还和我分了蛋糕。今天还想吃吗？"%NAMES[i]
	if c.memories.print_image:
		if c.memories.framed.begins_with("mall-"): return "看，窗边那张商场合影里，我们笑得好像。"
		if c.memories.framed.begins_with("river-"): return "窗台上那张晚霞，今天也好看。"
		if c.memories.framed.begins_with("cafe-"): return "窗台上那张咖啡店合影，看着就想再去坐坐。"
	if l.flags.get("shared_morning",false): return "昨晚睡在一起，今天也想和你一起出门。"
	return "今天不用赶时间，换我约你呀。"

func prompt(c) -> void:
	var later:bool = c.life.flags.get("sunday_invite")=="later"
	c.paper(Rect2(175,448,930,242),34)
	c.flat.portrait(c,true,Vector2(258,516),46.)
	c.text_at("布布",Vector2(258,578),20,c.TEAL)
	c.text_at("早饭吃好啦，现在可以一起出发了吗？" if later else recall(c),Vector2(669,496),24,c.INK)
	var again := not Stars.previous(c.life,"cafe").is_empty()
	c.text_at("再去松果咖啡，坐上次那张小圆桌吧？" if again else "一二，陪我去松果咖啡，分一块草莓蛋糕吧？",Vector2(669,548),27,c.TEAL)
	c.cta(Rect2(218 if not later else 342,603,264,56),"好呀，一起去","sun_yes","E",false,21)
	if not later: c.cta(Rect2(502,603,270,56),"等我吃完早餐","sun_later","",true,21)
	c.cta(Rect2(792 if not later else 663,603,268,56),"今天在家休息","sun_stay","",true,21)

func primary(c) -> String:
	match stage:
		"menu": return "sun_pick0"
		"table":
			if not c.life.flags.has("shared_cake"): return "sun_share"
			return "sun_leave" if c.life.flags.has("cafe_print") else "sun_snap"
	return ""

func tick(c,dt:float) -> void:
	age += dt
	if stage=="gather":
		if not c.cafe_ready() or c.life.panel!="" or age>4.:
			set_stage("")
			return
		if c.store.pal.feet.distance_to(PEER)<.15:
			c.life.panel = "sunday"
			c.buttons.clear()
			set_stage("menu")
	elif stage=="sharing" and age>=3.7:
		c.life.souvenirs.coffee_date.shared = true
		c.life.flags.shared_cake = true
		set_stage("table")
		notice = ("布布" if orders[0]==1 else "一二")+"：下次，第一口换我留给你。"
	elif stage=="snap" and age>=1.22:
		var name := develop(c)
		set_stage("table")
		if name!="":
			c.life.flags.cafe_print = name
			c.life.souvenirs.coffee_date.photo = name
			notice = "合影收进双熊相册啦，回家摆在窗台上吧。"
		else: notice = "照片没存好，可以再拍一次。"

func command(c,id:String) -> void:
	if stage=="gather":
		if id=="sun_back": set_stage("")
		return
	if c.life.panel!="sunday" or c.life.place!="store" or c.store.kind!="cafe": return
	if stage=="menu" and id in ["sun_pick0","sun_pick1","sun_pick2"]:
		orders[0] = int(id.right(1))
		orders[1] = 0 if orders[0]==1 else 1
		set_stage("bill")
	elif stage=="bill" and id in PAY:
		pay(c,id)
	elif id=="sun_back" and stage=="bill":
		set_stage("menu")
		age = .66
	elif stage in ["menu","table"] and id in ["sun_back","sun_leave"]:
		var leaving := stage=="table" or id=="sun_leave"
		set_stage("")
		c.life.panel = ""
		c.buttons.clear()
		if leaving:
			if c.cafe_invited(): c.life.flags.sunday_invite = "home"
			c.life.flags.date_visited = true
			c.store.leave(c)
	elif stage=="table":
		if id=="sun_share" and not c.life.flags.has("shared_cake"):
			set_stage("sharing")
			c.play_cue("pop")
		elif id=="sun_snap" and not c.life.flags.has("cafe_print"):
			expose(c)
		elif id=="sun_chat":
			set_stage("table")
			var old := Stars.previous(c.life,"cafe")
			if not old.is_empty():
				notice = "布布：被我猜中啦！你还是最喜欢%s。"%Stars.dish(old) if old[0]==ITEMS[orders[0]] else "布布：咦，上回是%s。今天的%s也让我尝一口吧！"%[Stars.dish(old),NAMES[orders[0]]]
			elif c.life.flags.has("shared_cake"):
				notice = "布布：下次还坐这儿。你点%s，我点%s，好不好？"%[NAMES[orders[0]],NAMES[orders[1]]]
			else:
				notice = "布布：你的蛋糕，我能尝一口吗？" if orders[0]==1 else "布布：今天的第一口草莓，我一直给你留着。"

func cost(c,i:int) -> int:
	return c.store.cost(c,ITEMS[i])

func nutrition(i:int) -> Array:
	if i==1: return Catalog.EXTRA.cake
	# Read the existing item's duration and effects without advancing either clock.
	var sample := Life.new()
	sample.minutes = 0
	sample.needs = [0,0,0,0,0]
	sample.serve(ITEMS[i])
	return [0,sample.minutes,sample.needs]

func pay(c,id:String) -> void:
	if stage!="bill" or not c.cafe_ready() or id not in PAY: return
	var l = c.life
	var a := cost(c,orders[0])
	var b := cost(c,orders[1])
	if id=="sun_treat":
		a += b
		b = 0
	elif id=="sun_bubu":
		b += a
		a = 0
	if l.coins<a or c.shift.money<b:
		notice = "一二还差 %d 币，换个付法或重新选吧。"%(a-l.coins) if l.coins<a else "布布还差 %d 币，换个付法或重新选吧。"%(b-c.shift.money)
		return
	var first := nutrition(orders[0])
	var second := nutrition(orders[1])
	l.change(a,maxi(first[1],second[1]),first[2])
	c.shift.money -= b
	for i in 5: c.breakfast.needs[i] = clampi(c.breakfast.needs[i]+second[2][i],0,100)
	l.flags[ITEMS[orders[0]]] = true
	l.flags.erase("selection")
	l.flags.sunday_invite = "done"
	l.souvenirs.coffee_date = {"day":l.day,"yier":ITEMS[orders[0]],"bubu":ITEMS[orders[1]],"paid":[a,b],"shared":false}
	set_stage("table")
	c.buttons.clear()
	c.play_cue("bell")

func expose(c) -> void:
	set_stage("snap")
	if DisplayServer.get_name()=="headless" or c.album=="": return
	camera = SubViewport.new()
	camera.disable_3d = true
	camera.size = Vector2i(1280,720)
	camera.render_target_update_mode = SubViewport.UPDATE_ONCE
	var card := Scene.new()
	card.shop = c.store
	card.items = orders.duplicate()
	card.daily.copy_looks(c)
	card.shared = c.life.flags.has("shared_cake")
	camera.add_child(card)
	c.add_child(camera)

func develop(c) -> String:
	if not is_instance_valid(camera): return ""
	var shot := camera.get_texture().get_image()
	camera.queue_free()
	camera = null
	if not shot or shot.is_empty() or c.album.is_empty(): return ""
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(c.album))!=OK: return ""
	var stamp := Time.get_datetime_string_from_system().replace(":","-")
	var name := "%s-%s-%d-d%d-m%d.png"%[c.store.kind,stamp,Time.get_ticks_usec(),c.life.day,c.life.minutes]
	return name if shot.save_png(c.album.path_join(name))==OK else ""

func scene(c) -> void:
	Scene.paint(c,c.store,orders,stage,age,c.elapsed,c.life.flags.has("shared_cake"))

func controls(c) -> void:
	Scene.controls(c,self)
