extends RefCounted
## Portrait indices are also the permanent employee IDs. Jobs and daily seats never key the save.
const PEOPLE := [
	["小满","热心 · 爱烘焙","聊烘焙","我多烤了块蜂蜜蛋糕，尝尝？","这回面包膨起来啦！","蛋糕上画了你的耳朵！"],
	["阿哲","细心 · 爱摄影","聊摄影","今天的云像一只小熊。","我拍到了窗边那只蓝鸟。","给你留了张日落的照片。"],
	["栗子","活泼 · 爱音乐","聊歌单","听，副歌有打字机的声音！","最近迷上了老唱片。","专门给你做了通勤歌单。"],
	["南乔","随和 · 爱种花","聊绿植","今天冒了两片新叶子。","薄荷放窗边就长得好。","给你剪了枝迷迭香。"],
	["林墨","安静 · 爱推理","聊小说","凶手竟然是送信的猫！","结尾藏在扉页里，猜到了吗？","这本先借你，看完再聊。"],
	["小羽","开朗 · 爱旅行","聊旅行","海边有趟开往花田的车。","下雨天坐火车最舒服。","下次一起去海边吧！"]
]
const PANELS := ["roster","pal"]
const CHOICES := ["topic","smalltalk","invite"]
const FRIEND := 25
const CLOSE := 60

static func who(l) -> int:
	return clampi(int(l.flags.get("seat",l.job_index()*2)),0,5)

static func score(l,i:int) -> int:
	return clampi(int(l.bonds.get(str(i),0)),0,100)

static func level(n:int) -> String:
	if n>=CLOSE: return "挚友"
	if n>=FRIEND: return "朋友"
	return "同事"

static func award(l,i:int,points:int) -> String:
	var n:=score(l,i)
	var raised:=mini(100,n+points)
	l.bonds[str(i)]=raised
	var name:String=PEOPLE[i][0]
	if level(n)!=level(raised): return "和%s成为%s啦！"%[name,level(raised)]
	return "%s好感 +%d"%[name,raised-n] if raised>n else name+"好感已满"

static func talked(l,i:int) -> bool:
	return l.flags.has("talk%d"%i) or (i==l.job_index()*2 and l.flags.has("chat"))

# Each department has one optional seat. The opposite two departments
# always supply the caller, the partner and both meeting delegates.
static func absent(l,i:int) -> bool:
	return l.day%4==0 and i==l.job_index()*2+1

static func attending(l,i:int) -> bool:
	return l.office_task()=="meeting" and i in [l.help_dept()*2,l.partner_dept()*2+1]

static func allowed(l,i:int,action:String) -> bool:
	if l.place!="office" or l.work==3 or absent(l,i) or attending(l,i): return false
	if action=="invite": return l.work>0 and not l.flags.has("lunch")
	return action in ["topic","smalltalk"] and not talked(l,i)

static func response(l,i:int) -> String:
	var Dates=load("res://scripts/dates.gd")
	if Dates.due(l,i): return Dates.followup(l)
	var entry:Array=PEOPLE[i]
	if score(l,i)>=CLOSE: return entry[5]
	return entry[3+(l.day+i)%2]

static func apply(l,id:String) -> String:
	var i:=who(l)
	if l.panel!="" or not allowed(l,i,id): return ""
	var n:=score(l,i)
	if id=="invite":
		l.flags.lunch=true
		l.flags.lunch_pal=i
		var perk:=8 if n>=FRIEND else 0
		l.change(0,45,[49,12+perk,-4,17,12])
		var extra:="，朋友加餐，精力多回 8" if perk else "，一起吃了午饭"
		return award(l,i,15)+extra
	var deep:=id=="topic"
	var Dates=load("res://scripts/dates.gd")
	var date_line: String = Dates.followup(l) if Dates.due(l,i) else ""
	l.flags["talk%d"%i]=true
	if i==l.job_index()*2: l.flags.chat=true
	if date_line!="": l.phone.followup=true
	if deep: l.change(0,20,[-2,4,0,29,10])
	else: l.change(0,5,[0,0,0,8,2])
	return award(l,i,12 if deep else 5)+"，社交 +"+("29" if deep else "8")

static func close_friend(l) -> int:
	var top:=-1
	for i in 6:
		if score(l,i)>=CLOSE and (top<0 or score(l,i)>score(l,top)): top=i
	return top
