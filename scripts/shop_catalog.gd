extends RefCounted
## Keys correspond to the left, centre and right displays in art_src/retail.py
const TITLES := {"cafe":"松果咖啡","restaurant":"街角餐厅","mart":"便利店","cloth":"服装店","snackbar":"小吃店","flower":"花店","bakery":"烘焙坊","books":"北街书店","record":"唱片店","gallery":"小画室","cinema":"北街影院"}
const DOORS := {"shop0":"restaurant","shop1":"cafe","mart":"mart","cloth":"cloth","snackbar":"snackbar","flower":"flower","books":"books","record":"record","gallery":"gallery","cinema":"cinema","bakery":"bakery"}
const MAIN := {"restaurant":900,"cafe":1670,"mart":150,"cloth":-1660,"snackbar":-890,"flower":-2190}
const DISPLAYS := {
	"books":["悬疑推理","旅行随笔","童话故事"],
	"gallery":["月光小镇","山野来信","兔子先生"],
	"record":["夜色爵士","晴天流行","森林轻音"],
	"cafe":["拿铁","草莓蛋糕","蜂蜜吐司"],
	"restaurant":["番茄面","咖喱饭","鲜蔬沙拉"],
	"mart":["饭团","香皂","家居用品"],
	"cloth":["外套","帽子","围巾"],
	"snackbar":["煎饼","奶茶","烤串"],
	"flower":["向日葵","玫瑰","绿植"],
	"bakery":["黄油面包","可颂","草莓甜甜圈"]
}
const ITEMS := {
	"cafe":["coffee","cake","bread"],"restaurant":["noodle","curry","salad"],
	"mart":["snack","soap","lamp"],"cloth":["coat","hat","scarf"],
	"snackbar":["jianbing","milktea","skewer"],"flower":["sunflower","bouquet","plant"],
	"bakery":["bakery","croissant","donut"]
}
const HOME := ["lamp","sofa","shelf","kitchen","plant","scarf"]
const HOME_NAMES := ["落地灯","沙发软垫","书架","调味罐","绿植","围巾"]
const PERMANENT := ["lamp","sofa","shelf","kitchen","plant","scarf","coat","hat"]
const FOOD := ["cafe","restaurant","snackbar","bakery"]
# Only products introduced here have new economics. Existing purchases go via Life.
const EXTRA := {
	"cake":[10,12,[22,6,0,3,11]],"noodle":[13,22,[44,8,0,3,7]],"curry":[16,25,[52,10,0,3,6]],
	"salad":[10,16,[30,10,2,2,4]],"skewer":[8,10,[25,4,0,4,6]],"sunflower":[8,5,[0,0,0,6,10]],
	"croissant":[7,9,[28,7,0,0,6]],"donut":[8,10,[22,6,0,1,12]],"popcorn":[5,0,[12,0,0,0,4]]
}
const FILMS := ["云上的邮差","月亮的海湾"]
const BOOK_COST := 9
const BOOKS := [
	["末班车的钥匙","一把钥匙，三个失主。","b95546","末班车靠站时，座位上多了一把钥匙。","三个人都说是自己的。小熊翻过吊牌，","上面只刻着一行字，『明天的第一班』。","清晨，三个人一起守在了车站。","钥匙刚好能打开候车厅的旧钢琴。","他们一个翻谱，一个弹琴，一个唱。"],
	["消失的脚印","雪停之前，谁来过？","47577d","清晨，面包房门口的脚印只有一串。","它们从路口一直走到店门口，","却没有往回走的痕迹。","小熊推开门，看见雪地里两道细线。","原来送牛奶的爷爷换了双冰鞋，","正沿着冻住的小河滑向下一家。"],
	["慢车去海边","沿着铁轨，收集蓝色。","347f92","我买了离海最远的那班慢车票。","窗外的蓝色从屋顶走到湖面，","又从湖面爬上了远山。","到站时，天色已经完全暗了。","旅店老板递给我一只贝壳。","那一晚，大海就住在我的枕边。"],
	["山里的早餐","一封写在清晨的明信片。","9b723a","山里没有闹钟，只有一只爱敲窗的鸟。","我跟着它穿过晨雾，看见木屋前","有人在一块烧热的石板上摊饼。","饼里裹着新鲜的野葱和一个荷包蛋。","我把最后几粒面包屑留在窗台，","预付了明天早晨的叫醒费。"],
	["替星星值班","一盏不愿熄灭的小灯。","665697","星星请了三天假，路灯替它值班。","第一晚，它照亮一只迷路的猫。","第二晚，它陪着卖花的女孩等车。","第三晚，天上飘来一颗小小的光点。","『假期过得怎么样？』路灯问。","『很暖和。』那只猫在它脚边说。"],
	["睡不着的云","今晚下的是棉花糖。","378675","一朵云翻来覆去，总也睡不着。","它跑去请教绵羊，绵羊教它数云。","数着数着，它发现天上少了一朵。","『你忘了算上自己呀。』绵羊说。","云笑得滚下了山坡，落进羊群。","从此牧羊人每天都会多出一只羊。"]
]
