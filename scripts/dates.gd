extends RefCounted
## Weekend date catalogue. Lin Mo's live movie invite is also listed so
## meetup, waiting and Monday office lines share this table.

const Catalog = preload("res://scripts/shop_catalog.gd")
const Colleagues = preload("res://scripts/colleagues.gd")
const CONTACTS := [0, 1, 2, 3, 5]
const TALK_IDS := ["reply", "meet", "during", "after", "monday"]
const SCENES := ["cafe", "restaurant", "bakery", "flower", "books", "record", "gallery", "cinema", "ducks", "harbor", "photo"]
const STORIES := {
	0: {
		"invites": [
			{
				"shop": "bakery", "place": "北街烘焙坊", "activity": "挑蜂蜜蛋糕", "minute": 10 * 60,
				"text": "周六上午十点，烘焙坊见？我试了新配方的蜂蜜蛋糕。想让你第一个尝尝。",
			},
			{
				"shop": "cafe", "place": "松果咖啡", "activity": "吃草莓蛋糕", "minute": 14 * 60,
				"text": "周六下午两点，松果咖啡？店里上了草莓蛋糕。我们坐窗边慢慢吃。",
			},
			{
				"shop": "restaurant", "place": "街角餐厅", "activity": "一起吃午饭", "minute": 12 * 60,
				"text": "明天中午十二点，街角餐厅见？吃完我想再去买一只面包。口味你来选。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "太好了！我明天把新出炉的给你留一块。",
				"decline": "嗯，那我先自己试烤。下次再喊你。",
				"later": "好，你想好了再回我。蛋糕可以等。",
			},
			{"id": "meet", "line": "你来啦！闻见蜂蜜味了吗？"},
			{"id": "during", "line": "这一口要再甜一点，还是淡一点？"},
			{"id": "after", "line": "口味我记住了，明天给你带一份早餐。"},
			{
				"id": "monday",
				"kept": "早！按你选的口味，我带了蜂蜜蛋糕。",
				"missed": "昨天没看成你，蛋糕我先收好了。改天再约？",
			},
		],
	},
	1: {
		"invites": [
			{
				"shop": "ducks", "place": "滨河公园", "activity": "拍小鸭", "minute": 16 * 60 + 30,
				"text": "周六下午四点半，河边见？小鸭会排队过河。我想给你拍一张。",
			},
			{
				"shop": "harbor", "place": "滨河河堤", "activity": "拍日落", "minute": 17 * 60 + 30,
				"text": "明天傍晚五点半，去河堤等日落？今天的云像一只小熊。别忘了围巾。",
			},
			{
				"shop": "photo", "place": "松果商场三楼拍照屋", "activity": "拍纪念照", "minute": 15 * 60,
				"text": "周六下午三点，商场三楼拍照屋？我想洗一张双人照。你选背景就好。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "好。我先去占靠河的位置。",
				"decline": "也行，日落还会再来。",
				"later": "那我先把相机充满电，等你回信。",
			},
			{"id": "meet", "line": "这边光线刚好。你站过去一点。"},
			{"id": "during", "line": "别动，云正在经过那栋楼。"},
			{"id": "after", "line": "这张我洗出来，以后能挂在墙上。"},
			{
				"id": "monday",
				"kept": "昨天那张日落，我给你留了打印的。",
				"missed": "河边风有点大，照片没拍成。要不要改约傍晚？",
			},
		],
	},
	2: {
		"invites": [
			{
				"shop": "record", "place": "北街唱片店", "activity": "试听唱片", "minute": 14 * 60,
				"text": "周六下午两点，唱片店见？有张老唱片副歌里有打字机。想一起听。",
			},
			{
				"shop": "cinema", "place": "松果商场三楼影院", "activity": "听片尾曲", "minute": 14 * 60,
				"text": "明天两点，商场三楼影院？片尾曲是我喜欢的乐队。求你别提前搜。",
			},
			{
				"shop": "cafe", "place": "松果咖啡", "activity": "听通勤歌单", "minute": 11 * 60,
				"text": "周六上午十一点，松果咖啡？我做好了通勤歌单。你负责点一杯拿铁。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "耶！我把歌单置顶了。",
				"decline": "好吧，那我自己先听两遍。",
				"later": "行，副歌我先不剧透。",
			},
			{"id": "meet", "line": "听，就是这句！有打字机！"},
			{"id": "during", "line": "这首当通勤刚刚好，要不要进你的早上？"},
			{"id": "after", "line": "歌单发给你了，路上可以循环。"},
			{
				"id": "monday",
				"kept": "今早我循环了咱们听的那首，超适合打卡。",
				"missed": "唱片还在柜上。这周换个晚上也行。",
			},
		],
	},
	3: {
		"invites": [
			{
				"shop": "flower", "place": "街边花店", "activity": "挑盆栽", "minute": 10 * 60 + 30,
				"text": "周六上午十点半，花店见？想一起挑一盆好养的绿植。薄荷很适合窗边。",
			},
			{
				"shop": "gallery", "place": "小画室", "activity": "看植物画", "minute": 15 * 60,
				"text": "明天下午三点去小画室？有幅画里的叶子，很像你窗台上的那盆。",
			},
			{
				"shop": "harbor", "place": "滨河河堤", "activity": "看河边的花", "minute": 16 * 60,
				"text": "周六下午四点，去河边走走？听说堤上的花开了。我们可以慢慢逛。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "好呀，我给店员留了那盆薄荷。",
				"decline": "没关系，叶子还小，等你有空。",
				"later": "我先帮它遮好太阳，你再决定。",
			},
			{"id": "meet", "line": "你看，新叶子又冒了两片。"},
			{"id": "during", "line": "这盆放窗边就行，不用每天浇很多。"},
			{"id": "after", "line": "带回家记得晒晒早晨的光。"},
			{
				"id": "monday",
				"kept": "你挑的那盆今天又冒新芽了。开花了给我看。",
				"missed": "花店那盆还在。要不要改到下班一起去？",
			},
		],
	},
	5: {
		"invites": [
			{
				"shop": "books", "place": "北街书店", "activity": "读旅行书", "minute": 14 * 60,
				"text": "周六下午两点，书店见？我想找一本去海边的书。你帮我看封面。",
			},
			{
				"shop": "harbor", "place": "滨河河堤", "activity": "坐地铁去郊外", "minute": 15 * 60,
				"text": "明天三点去河堤？坐地铁到滨河公园就行。权当一次说走就走的旅行。",
			},
			{
				"shop": "cinema", "place": "松果商场三楼影院", "activity": "看月亮的海湾", "minute": 14 * 60,
				"text": "周六两点，商场影院看《月亮的海湾》？看完我们再计划下次真的去海边。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "出发！我去查一班不太挤的地铁。",
				"decline": "好，那把票夹回书里，下次再用。",
				"later": "路线我先收藏着，你点头咱们就走。",
			},
			{"id": "meet", "line": "慢车也能到。今天先去河边假装旅行。"},
			{"id": "during", "line": "如果这是去海边的车，你会坐靠窗吗？"},
			{"id": "after", "line": "车票我留着，下次真去海边把它贴上。"},
			{
				"id": "monday",
				"kept": "昨天那趟假旅行我还想着。下次真的去海边？",
				"missed": "地铁票还没买。这周末要不要重新出发？",
			},
		],
	},
	4: {
		"invites": [
			{
				"shop": "cinema", "place": "松果商场一楼", "activity": "看电影", "minute": 14 * 60,
				"text": "周六下午两点，松果商场一楼见？我想看《云上的邮差》。这次我保证不提前猜结局。",
			},
		],
		"talks": [
			{
				"id": "reply",
				"accept": "好。那我先在一楼等你。",
				"decline": "也行，这周我自己去看。",
				"later": "你想好了再回我，票先不买。",
			},
			{"id": "meet", "line": "你来了，我们去三楼吧。"},
			{"id": "during", "line": "别提前告诉我结局。"},
			{"id": "after", "line": "片尾曲还在脑子里转。"},
			{
				"id": "monday",
				"kept": "昨天那部片子，你猜到结局了吗？",
				"missed": "周六没看成。要不要改天再约？",
			},
		],
	},
}

static func story(contact: int) -> Dictionary:
	return STORIES.get(contact, {})

static func invites(contact: int) -> Array:
	return story(contact).get("invites", [])

static func talks(contact: int) -> Array:
	return story(contact).get("talks", [])

static func talk(contact: int, id: String) -> Dictionary:
	for entry in talks(contact):
		if entry.get("id", "") == id:
			return entry
	return {}

static func ending(contact: int, went: bool) -> String:
	return str(talk(contact, "monday").get("kept" if went else "missed", ""))

static func compose(contact: int, index: int, sent_day: int, sent_minute: int) -> Dictionary:
	var choices: Array = invites(contact)
	if index < 0 or index >= choices.size():
		return {}
	var invite: Dictionary = choices[index]
	return {
		"contact": contact, "text": invite.text, "sent_day": sent_day, "sent_minute": sent_minute,
		"read": false, "day": sent_day + 1, "minute": invite.minute, "place": invite.place,
		"activity": invite.activity, "status": "pending", "reply": "", "reply_day": 0, "reply_minute": 0,
	}

static func offer(l, contact: int, index: int) -> bool:
	if not l.phone_preview or not l.phone.is_empty():
		return false
	if Colleagues.score(l, contact) < Colleagues.FRIEND:
		return false
	var record := compose(contact, index, l.day, l.minutes)
	if record.is_empty():
		return false
	l.phone = record
	return true

static func owns(record: Dictionary) -> bool:
	if not (record.contact in CONTACTS):
		return false
	for invite in invites(record.contact):
		if invite.activity == record.activity and invite.place == record.place and invite.text == record.text:
			return true
	return false

static func scene(record: Dictionary) -> String:
	if str(record.get("activity", "")) == "看电影":
		return "cinema"
	for invite in invites(int(record.get("contact", -1))):
		if invite.activity == record.activity and invite.place == record.place:
			return invite.shop
	return ""

static func busy(l) -> bool:
	if l.phone.is_empty():
		return false
	match scene(l.phone):
		"cinema":
			return l.flags.has("ticket") or l.flags.has("cinema")
		"cafe":
			return l.flags.has("coffee") or l.flags.has("cake") or l.flags.has("bread")
		"restaurant":
			return l.flags.has("noodle") or l.flags.has("curry") or l.flags.has("salad")
		"bakery":
			return l.flags.has("bakery") or l.flags.has("croissant") or l.flags.has("donut")
		"flower":
			return l.flags.has("bouquet") or l.flags.has("sunflower") or l.flags.has("plant")
		"photo":
			return l.flags.has("mall_photo")
		"books", "record", "gallery", "ducks", "harbor":
			return l.flags.has(scene(l.phone))
	return false

static func due(l, i: int) -> bool:
	return followup(l) != "" and int(l.phone.get("contact", -1)) == i

static func followup(l) -> String:
	if l.phone.is_empty() or l.phone.get("followup", false):
		return ""
	if l.phone.get("status", "") != "accepted":
		return ""
	if l.day <= int(l.phone.day):
		return ""
	var who := int(l.phone.contact)
	if talk(who, "monday").is_empty():
		return ""
	return ending(who, bool(l.phone.get("kept", false)))

static func expire(l) -> bool:
	if l.phone.is_empty() or l.phone.get("status", "") != "accepted":
		return false
	if l.phone.get("met", false) or l.phone.get("left", false):
		return false
	if l.day > int(l.phone.day):
		l.phone.left = true
		return false
	if l.day == int(l.phone.day) and l.minutes > int(l.phone.minute) + 30:
		l.phone.left = true
		l.flags.date_left = true
		return true
	return false

static func finish(l, shop: String) -> bool:
	if l.phone.is_empty() or l.phone.get("status", "") != "accepted":
		return false
	if not l.phone.get("met", false) or l.phone.get("kept", false):
		return false
	if int(l.flags.get("partner", -1)) != int(l.phone.contact):
		return false
	if scene(l.phone) != shop:
		return false
	l.phone.kept = true
	return true

static func known_shop(shop: String) -> bool:
	return shop in Catalog.TITLES or shop in SCENES
