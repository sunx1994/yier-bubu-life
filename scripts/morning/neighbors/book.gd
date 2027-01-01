extends RefCounted
## The story is shared by both bears. Store only bounded, language-independent
## facts in the existing pair save, never a scene, Node or conversation log.
const NAMES := ["棉棉","阿橘","麦吉"]
const JOBS := ["花店老板","邮递员","面包师"]
const IDS := ["florist","post","baker"]
const LIKES := [["向日葵","粉雏菊"],["寄明信片","写长信"],["蜂蜜卷","盐面包"]]
const ASK := ["窗台上要是只能放一盆花，你想种什么？","旅行的时候，你会怎么给家里报平安？","下一炉烤点什么好呢？"]
const ANSWER := [
	["向日葵呀！明早把最朝阳的那盆留给你。","粉雏菊配奶白的花瓶，摆窗边正好。"],
	["我也爱收明信片，尤其是画着海的！","长信要慢慢读，像坐下来聊了一下午。"],
	["趁热掰开，蜂蜜会从面包里流出来哦。","盐面包刚出炉的脆边，我也最喜欢了。"]]
const RECALL := [
	["你喜欢的向日葵开啦，来挑一朵？","你喜欢的粉雏菊，今天又多开了两朵。"],
	["还记得你爱寄明信片，帮你留了张湖景的。","你说喜欢写长信，我留了些有花香的信纸。"],
	["闻到了吗？是你喜欢的蜂蜜卷。","今天的盐面包，特意给你多烤了会儿。"]]
const ROUTINES := [
	["给花苗浇水","在河边歇脚","扎一束鲜花","收拾花摊"],
	["分拣信件","沿河送信","收取回信","写明信片"],
	["摆好新面包","分午餐","试吃新口味","打包最后一炉"]]
const GIFTS := [["向日葵","粉雏菊"],["湖景明信片","香味信纸"],["蜂蜜卷","盐面包"]]
const WHO := [0,1,0,2]
const ACTION := ["帮忙找找","接过铃铛","还给棉棉","送上花束"]
const STORY := ["风把花车上的铃铛吹掉了。能帮我问问阿橘吗？","在邮筒边捡到的！快把它带回棉棉的花车吧。","叮铃！谢谢你。请把这束花送给麦吉吧。","正好配刚出炉的面包！快叫大家一起来合影。"]
const NEXT := ["棉棉的花车好像少了什么","找邮筒旁的阿橘问问铃铛","带着小铃铛去找棉棉","把棉棉的花束送给麦吉","大家都到了，按 4 拍张街坊合影吧"]
var life
var entries := {}
var step := 0
var period := 0

func _init(l) -> void:
	life = l
	period = 0 if l.minutes<660 else 1 if l.minutes<840 else 2 if l.minutes<990 else 3
	var old = l.souvenirs.get("neighbors")
	if not old is Dictionary: return
	if old.get("step") is int and old.step>=0 and old.step<=WHO.size(): step = old.step
	for id in IDS:
		var e = old.get(id)
		if e is Dictionary and e.get("last") is int and e.last>=1 and e.last<=l.day \
				and e.get("days") is int and e.days>=1 and e.days<=e.last \
				and e.get("taste") is int and e.taste in [-1,0,1]:
			entries[id] = {"last":e.last,"days":e.days,"taste":e.taste}

func entry(i:int) -> Dictionary:
	return entries.get(IDS[i],{"last":0,"days":0,"taste":-1})

func save_visit(i:int,taste:=-1) -> void:
	var e := entry(i)
	if e.last!=life.day: e.days += 1
	e.last = life.day
	if taste>=0: e.taste = taste
	entries[IDS[i]] = e
	var data := entries.duplicate(true)
	data.step = step
	life.souvenirs.neighbors = data

func greeting(i:int) -> String:
	var visit := preload("res://scripts/morning/party/keepsake.gd").recall(life,i)
	if visit!="" and entry(i).last<=life.souvenirs.house_guests[i].day: return visit
	var e := entry(i)
	if e.taste>=0:
		if e.last==life.day: return "又见面啦！你说的「%s」，我记着呢。"%LIKES[i][e.taste]
		return RECALL[i][e.taste]
	if step>0 and i==0 and step<3: return "要是找到了铃铛，记得来花车找我。"
	if e.days>0: return ["多亏你，花车又会唱歌了。","上次捡到的那枚铃铛，声音真好听。","上次送来的花，我还留了一朵做书签呢。"][i]
	return ["你好呀，我叫棉棉。听，今天花车好安静。","我是阿橘，帮大家送信，也帮大家找东西。","叫我麦吉吧。来，闻闻刚出炉的面包！"][i]

func has_gift(i:int) -> bool:
	var e := entry(i)
	return e.taste>=0 and e.last<life.day

func can_help(i:int) -> bool:
	return step<WHO.size() and WHO[step]==i

func help(i:int) -> String:
	if not can_help(i): return ""
	var text:String = STORY[step]
	step += 1
	save_visit(i)
	return text

func routine(i:int) -> String:
	return ROUTINES[i][period]
