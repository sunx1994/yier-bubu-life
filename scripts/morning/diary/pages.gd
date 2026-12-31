extends RefCounted
const Log = preload("res://scripts/morning/diary/journal.gd")
const WEEK := ["周一","周二","周三","周四","周五","周六","周日"]
var j:Dictionary
var day := 0
var kinds := []
var kind := ""
var data := []
var words := []
var photo:ImageTexture
var scene := ""
var age := 0.
var turn := 0.
var picked := false
var link_day := 0
var prints := []
var from_home := false

# Title, Yier's entry, Bubu's entry, Bubu's prompt at the sofa.
static func story(k:String,a:Array) -> Array:
	match k:
		"camp":
			if a[0]==2: return ["湖上的第一缕光","从帐篷里醒来，太阳刚好爬过山头。","我悄悄数了三下，才舍得叫醒你。","明年还来这里吧。"]
			return ["今晚住在星空下","我们分了最后一串"+("玉米" if a[1] else "彩椒")+"，一起等到流星。","你说想再去旅行，我已经开始挑路线了。" if a[0]==0 else "你说想常常这样，一起坐到火光变小。","上回许的愿，还记得吗？"]
		"drive":
			var model:String = ["薄荷小圆","蜜糖跑跑","山野伙伴"][a[0]]
			if a[1]==0: return ["我们的第一辆车","今天拿到了「"+model+"」的钥匙。","我把两边的后视镜都擦亮了。","第一次兜风，去哪儿呢？"]
			return ["开车去风车湖","第 %d 次开着「%s」来到湖边。"%[a[1],model],"过桥的时候，两只耳朵都被风吹起来了。","下次换我开，你看花。"]
		"farm":
			match a[0]:
				"photo": return ["阳台上的合影","一二按下快门的时候，我还在看你。","以后每次丰收，都来这里拍一张吧。","下回换我来拍。"]
				"water": return ["第一片叶子","一二扶着小苗，我来浇水。","明天醒了，先去阳台看看。","你猜谁先长大？"]
				"pick": return ["丰收的小阳台","今天的菜篮子，沉甸甸的。","刚摘的，闻起来还有太阳的味道。","一起做顿饭吧？"]
				"soup": return ["从花盆到餐桌","小番茄和胡萝卜，煮成了两碗汤。","我把最甜的那一块留给你了。","明天再种两盆吧。"]
				"berry": return ["小店的新原料","我们把自家种的草莓送到了两颗豆子。","明天的草莓牛乳，应该会很甜吧。","下次你来拉花？"]
				"both": return ["一半给你，一半给小店","蔬菜煮成两碗汤，草莓留给了小店。","这么小的阳台，够我们忙好一阵呢。","再种一茬吧？"]
		"pet":
			var pet_name:String = a[1]
			match a[2]:
				"adopt": return [pet_name+"到家啦","今天，和布布领养了一只"+("小橘猫。" if a[0]=="cat" else "小狗。"),"一叫它的名字，两只耳朵就竖了起来。","家里多了一串小脚印呢。"]
				"eat": return [pet_name+"开饭啦","刚放下小碗，它就凑过来了。","胡子上还挂着一粒呢。","明天换我来喂吧。"]
				"play": return ["谁接住了球","和布布传球，"+pet_name+"跳得比球高。","我俩都没舍得把球收起来。","还要再来一局吗？"]
				"pet": return ["毛茸茸的手心",pet_name+"把脑袋靠在手心里。","它眯起眼睛的时候，好像你呀。","再去摸摸它吧？"]
				"photo": return ["一家三口",pet_name+"坐在我们中间，拍了一张合照。","刚才它看镜头了！","要不要把这张摆在家里？"]
				"sleep": return [pet_name+"的小梦","我们陪它安安静静地睡着了。","爪子动了一下，在梦里跑步呢。","你猜它梦见了什么？"]
		"free_day":
			match a[0]:
				"park": return ["草地上的风","和布布在草地上玩，玩得忘了时间。","风一吹，草尖挠得脚心好痒。","下次还去那片草地，好不好？"]
				"shop": return ["两颗豆子打烊啦","和布布一起开店，也一起结了账。","打烊了，爪子上还有咖啡香。","下回开店，咱俩换个班吧？"]
				"trip": return ["坐火车去看海","和布布坐上海风号，一路到了海边。","刚下火车，耳朵就被海风吹歪了。","下次坐火车，你想坐靠窗那边吗？"]
				"delivery": return ["布布送咖啡","今天的咖啡，布布自己全送完了。","最后一杯送到，脚步都轻了。","想听听我在路上碰见了谁吗？"]
				"garden": return ["窗台上的薄荷","布布把窗台上的薄荷照料得真好。","轻轻碰一下叶子，爪子就香了。","明早一起数数，长新叶子了吗？"]
				"early": return ["提早下班啦","今天早早收工，和布布一起出了公司。","忽然多出一段时间，想跟你慢慢走。","要是明天也能早走，你想去哪儿？"]
		"nest":
			var mine:String = {"tv":"两张合影并排摆在了电视柜上。","window":"醒来就能看见窗边的两张合影。","":"和布布窝在沙发里，把家重新布置了一遍。"}[a[0]]
			return ["小家的新角落",mine,"给%s也留了个位置。"%a[1] if a[1]!="" else "一点一点，家里都是我们喜欢的样子。","以后慢慢挑，不急着把家填满。"]
		"bento":
			return [Log.Box.MENU[a[0]],"午休打开盒子，小熊也来上班了。","你发来的照片，我看了好几遍。" if a[1] else "那张小纸条，差点忘了放进去。","下次，换你给我装一盒好不好？"]
		"rain":
			return ["小黄伞下","去接布布的路上，雨一直没停。","借来的伞，刚好够我们两个。" if a[0]=="borrowed" else "你把伞往我这边挪了又挪。","下次下雨，换我去接你。"]
		"soup":
			return [Log.Basket.recipe(a),"我挑了%s，布布挑了%s。"%[Log.Basket.NAMES[a[0]],Log.Basket.NAMES[a[1]]],"两样一起煮，连汤都想喝光。","还记得这锅汤吗？我想再添一碗。"]
		"care":
			return ["借你肩膀" if a[2] else "安静的沙发","给布布递了杯温水，慢慢坐了一会儿。" if a[1] else "关掉外面的声音，陪布布坐一会儿。","靠在你肩上，心里就安静了。" if a[2] else ("谢谢你，听我慢慢说完。" if a[0] else "不说话也很舒服。"),"你累的时候，我也会陪着你。"]
		"film":
			var line := "和布布坐在第二排，看完了整部电影。"
			if a[2]=="us": line = "我最喜欢你在旁边偷偷笑的那一幕。"
			if a[2]=="story": line = "最喜欢"+("信封变成爱心" if a[0]==0 else "鲸鱼跃出海面")+"那一幕。"
			return ["《"+Log.Films.TITLES[a[0]]+"》",line,{"both":"我们一人一颗，刚好一样甜。","give":"你挑的那颗爆米花好甜。","take":"那颗焦糖最多的，留给你了。","":"以后也要坐你旁边。"}[a[1]],"下次也坐第二排，给你留个位置。"]
		"gift":
			var mine:bool = a[1]=="一二"
			if a[1]==a[2]: return [a[0]+"回家啦",("我" if mine else "布布")+"抓到了%s。"%a[0],"把它带回家，沙发上又多了一位。","我们给它留个靠窗的位置吧。"]
			return [a[0]+"回家啦","我把%s送给了布布。"%a[0] if mine else "收到布布亲手抓的%s。"%a[0],"收到礼物，比自己抓到还开心。" if mine else "看到你笑，就想再抓一只。","下次还想和你去抓娃娃。"]
		"cafe":
			var dish:String = Log.Menu.DISPLAYS.cafe[Log.Menu.ITEMS.cafe.find(a[0])]
			return ["分一块草莓蛋糕" if a[1] else "松果咖啡","我点了%s，布布坐在我对面。"%dish,"分着吃的蛋糕，比一整块还甜。" if a[1] else "喜欢和你面对面坐着。","下次去，还是坐那张圆桌吧。"]
		"mall": return ["商场里的合影","倒计时结束，快门响了。","照片里，我们靠得好近。","这一张，要不要摆到窗台上？"]
		"river": return ["河边的晚霞","在河边拍下了我们两个。","晚霞留在了照片里。","再走一次那条路，慢一点。"]
		"bridge": return ["一起骑车","两只熊，一辆小车。","风从耳朵旁边跑过去了。","下次骑慢一点，多吹一会儿风吧。"]
		"breakfast": return ["早安，两份早餐","早饭有两份，桌边有我们。","不用催你，我也会等你一起吃。","下次还要一起吃早饭。"]
		"dinner": return ["两副碗筷","我们坐下来，一起吃了晚饭。","对面的椅子上有你，真好。","下回吃什么？我陪你去挑。"]
		"hug": return ["一个拥抱","没说完的话，抱一下就懂了。","刚好，我也想抱抱你。","这页可以再抱一次吗？"]
		"bed": return ["同一床被子","一起道过晚安，盖好了被子。","明早醒来，第一眼就能看见你。","今晚也给你留一半被子。"]
	return []

func week() -> int:
	return Log.monday(day)

func count_week() -> int:
	var n := 0
	for i in 7:
		if j.days.has(week()+i): n += 1
	return n

func mark() -> String:
	return j.marks.get(day,{}).get(kind,"")

func choose(c,d:int,index:=0) -> void:
	day = d
	var entries:Dictionary = j.days.get(day,{})
	kinds = Log.ORDER.filter(func(k): return entries.has(k))
	kind = "" if kinds.is_empty() else kinds[posmod(index,kinds.size())]
	data = entries.get(kind,[])
	words = story(kind,data)
	photo = picture(c,kind,data)
	link_day = 0
	if j.links.get(day,{}).get("kind")==kind:
		link_day = day
	elif mark()=="star":
		for d2 in j.links:
			if j.links[d2].origin==day and j.links[d2].kind==kind:
				link_day = d2
				break
	picked = false
	turn = .28
	c.buttons.clear()

static func picture(c,k:String,a:Array) -> ImageTexture:
	if k not in ["mall","river","cafe"] and not (k=="pet" and a.size()==4) and not (k=="farm" and a.size()==2) and not (k in ["drive","camp"] and a.size()==3): return null
	if a[-1]=="" or c.album=="": return null
	if c.memories.directory!=c.album: c.memories.restore(c.album)
	return c.memories._load_photo(a[-1],false)

static func print_of(c,d:int,k:String) -> Dictionary:
	var a:Array = Log.book(c.life).days[d][k]
	return {"kind":k,"data":a,"photo":picture(c,k,a),"day":d}

static func post_kind(l) -> String:
	var book := Log.book(l)
	if book.links.has(l.day) and book.links[l.day].reply=="": return "card"
	if l.place!="home": return ""
	var p := Log.Stars.offer(l)
	if p.is_empty() or p.accepted or p.kind not in Log.Stars.HOME: return ""
	if p.kind=="breakfast" and l.flags.has("breakfast"): return ""
	return "invite"

func post(c) -> void:
	var mode := post_kind(c.life)
	from_home = true
	if mode=="invite":
		var p := Log.Stars.offer(c.life)
		prints = [print_of(c,p.origin,p.kind)]
		change(c,"invitation")
	elif mode=="card":
		link_day = c.life.day
		show_pair(c)

func show_pair(c) -> void:
	var link:Dictionary = j.links[link_day]
	prints = [print_of(c,link.origin,link.kind),print_of(c,link_day,link.kind)]
	change(c,"postcard")

func change(c,next:String) -> void:
	scene = next
	c.life.panel = "" if next=="" else "diary"
	age = 0.
	c.buttons.clear()
	if next in ["","pages"]:
		prints.clear()
		from_home = false
	if next=="": photo = null

func open(c) -> void:
	j = Log.collect(c.life)
	change(c,"pages")
	choose(c,c.life.day)
	if kinds.is_empty() and not j.days.is_empty(): choose(c,j.days.keys().max())
	c.play_cue("pop")

func can_plan(l) -> bool:
	return week()==Log.monday(l.day) and count_week()>=3 and Log.level(j)>=2 \
		and not j.plans.has(week()) and Log.pending(j,l.day).is_empty()

func bubu_choice(c) -> void:
	# Prefer unmarked moments, then favourite pages, walking back from today.
	var keys:Array = j.days.keys()
	keys.sort()
	keys.reverse()
	for fresh in [true,false]:
		for d in keys:
			if d==day or (fresh and j.marks.has(d)): continue
			choose(c,d)
			picked = true
			return

func command(c,id:String) -> void:
	var l = c.life
	if id=="log_close":
		if scene in ["talk","signed","letter","promise"] or (scene=="postcard" and not from_home):
			change(c,"pages")
			choose(c,day,kinds.find(kind))
		else: change(c,"")
		c.play_cue("tap")
		return
	match scene:
		"pages":
			if id.begins_with("log_day") and id in ["log_day0","log_day1","log_day2","log_day3","log_day4","log_day5","log_day6"]:
				var d := week()+id.right(1).to_int()
				if d<=l.day: choose(c,d)
			elif id=="log_prev" and week()>maxi(1,Log.monday(l.day)-7*(Log.ARCHIVE-1)): choose(c,day-7)
			elif id=="log_next" and week()<Log.monday(l.day): choose(c,mini(l.day,day+7))
			elif id=="log_other" and kinds.size()>1: choose(c,day,kinds.find(kind)+1)
			elif id=="log_choose" and j.marks.size()>0 and j.days.size()>1: bubu_choice(c)
			elif id=="log_link" and link_day>0: show_pair(c)
			elif id=="log_letter": change(c,"letter")
			elif id=="log_read" and kind!="":
				change(c,"")
				c.walk_to_book()
			else: return
		"invitation":
			var p := Log.Stars.offer(l)
			if p.is_empty() or id not in ["log_yes","log_no"]: return
			change(c,"")
			if id=="log_no":
				l.flags.erase("star_offer")
				c.message("布布：没关系，今天听你的。",3.)
			else:
				Log.Stars.accept(l,p.kind)
				match p.kind:
					"hug": c.ask()
					"breakfast":
						if l.flags.has("wash"): c.request("breakfast")
						else: c.message("布布：洗漱好就来餐桌吧，我等你一起吃。",5.)
					_: c.message("布布：一起出门吧，去松果商场。",5.)
			return
		"postcard":
			var link:Dictionary = j.links[link_day]
			if age<.55 or link.reply!="" or id not in ["log_then","log_now"]: return
			link.reply = id.trim_prefix("log_")
			age = 0.
			c.buttons.clear()
			c.play_cue("bell")
			return
		"talk":
			if age<2.48 or id not in ["log_heart","log_star"] or not mark().is_empty(): return
			if not j.marks.has(day): j.marks[day] = {}
			j.marks[day][kind] = id.trim_prefix("log_")
			change(c,"signed")
			c.play_cue("bell")
			return
		"letter":
			if not can_plan(l) or id not in ["log_breakfast","log_hug"]: return
			j.plans[week()] = {"goal":id.trim_prefix("log_"),"made":l.day,"done":0}
			change(c,"promise")
			c.play_cue("done")
			return
		_: return
	c.play_cue("tap")
