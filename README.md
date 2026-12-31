# 熊熊的模拟人生

**一款可以轮流扮演两只小熊的单人生活模拟游戏。** 在「早安，布布」里，早上让布布递过鸡蛋，换一二煮两碗面。白天一二去八楼开会，你可以切到布布，接一单热拿铁送到公司。下班后，牵着手去河边拍张合影。回家把它摆进相框，明早睁眼还能看见。

角色「一二」「布布」由抖音作者 @pandayier（黄小B）原创。本项目是非官方同人作品。代码使用 MIT 协议，角色形象与原作设定不随 MIT 授权，详见 [NOTICE](NOTICE)。

双熊版从 **2D 日常** 进入 **3D 骑行、散步、公园、集市、郊外自驾、湖边露营、火车与海岛旅行**，还能**请假去旅行，或者一起开咖啡店**。想继续原来一二和同事的故事，在选择页按 **3** 进入[经典 2D](#经典-2d)。

| [双熊早餐 · 38 秒](docs/morning/breakfast/breakfast.mp4) | [湖上划船 · 41 秒](docs/morning/lake/lake.mp4) | [经典 2D 逛商场 · 71 秒](docs/mall-tour.mp4) |
| :---: | :---: | :---: |
| ![一二和布布在家对坐吃面](docs/morning/breakfast/meal.png) | ![两只熊和小鸭在湖上合影](docs/morning/lake/photo.png) | ![小熊和同事在商场拍照屋留影](docs/mall-photo.png) |

**AD.1 · [双熊存档](#存档与相册)**　第一天 07:30 还没起床就能存。按 **Esc → 保存并退出**，下次选 **1 → 继续游戏**。三个档位各有自动档和手动档。

**最新玩法 · [今晚住在星空下](#今晚住在星空下)**　从风车湖开到星松营地，一起搭帐篷、烤彩椒，围着篝火许愿。睡醒再和布布拍一张日出合影。[看 58 秒实机](docs/morning/camp/camp.mp4)

**郊外自驾 · [布布，我们买辆车吧](#布布我们买辆车吧)**　和布布挑一辆小车，穿过向日葵花田，在风车湖边停好车，拍下第一张自驾合影。回程换布布开。[看完整往返实机](docs/morning/motor/motor.mp4)

[开始游戏](#开始游戏) · [双熊的一天](#双熊的一天) · [一周故事](#一周故事) · [日记与布置](#日记与布置) · [衣柜与服装店](#衣柜与服装店) · [滨河公园](#滨河公园) · [松果集市](#松果集市) · [公交和地铁](#一起坐公交和地铁) · [火车旅行](#第一次和布布坐火车) · [晴海沙滩](#布布我们去海边吧) · [海景酒店](#今晚住在海边吧) · [晴海收藏盒](#从海边带回来的小礼物) · [坐飞机](#第一次和布布坐飞机) · [云朵岛](#云朵岛等一场双心烟花) · [双熊开店](#开一家属于我们的小店) · [自由日程](#今天由我们自己安排) · [养猫狗](#家里来了一个小家伙) · [阳台种菜](#阳台上的小农场) · [郊外自驾](#布布我们买辆车吧) · [湖边露营](#今晚住在星空下) · [经典 2D](#经典-2d) · [存档与相册](#存档与相册) · [更多录像](#更多实机录像) · [开发资料](#开发资料)

## 开始游戏

当前版本 **0.1.0**。用 **Godot 4.8** 导入 [project.godot](project.godot)，等资源导入完成，按 **F5** 打开[版本选择页](docs/morning/主入口.png)。在 Mac 上也可以双击 [打工熊的一天.app](打工熊的一天.app/)。它会调用本机的 Godot，需和项目放在一起。

| 选择页按键 | 从哪里开始 | 可以玩什么 |
| --- | --- | --- |
| **1** 或回车 | [早安，布布 · 双熊 2D](morning.tscn) | 一个人轮流控制两只熊，能一起行动，也能各忙各的。骑车、河边散步、公园、集市、市内乘车和海风号旅行都能在这局里进入 3D。 |
| **2** | [独立 3D · 自由探索](bear3d_phase11.tscn) | 按 E 起床，走出住宅探索街区。在商场一楼用 V 切镜头。住宅、办公室、商场、服装店和咖啡店里可以按 K 切换视图。[看商场实机](docs/bear3d_lab/proof/mall1/mall1.mp4) |
| **3** | [经典 2D · 原版存档](main.tscn) | 继续一二的生活。选职业、交朋友，约同事吃饭看电影，周末坐地铁去逛商场。 |

**第一次玩，试试这八条路线**

- **想去兜风**　选 1 →「直达周六约会」→ 洗漱 →「一起出门」→ 人行道按 **J**。初始的 50 币够一二买下 42 币的薄荷小圆。

- **想种菜做饭**　选 1 →「一起起床」→ 按 **H**。选一盆，按 **E** 播种，再按 **E** 浇水。第二天回阳台采摘。

- **想和布布养只小动物**　选 1 →「一起起床」→ 按 **B**，在家挑选小猫或小狗。

- **想自己安排一天**　选 1 →「一起起床」→ 按 **Q**。跟布布一起排好想去的地方，或选「各忙各的」看看她想做什么。洗漱后从玄关选「一起出门」。
- **想当一天店长**　选 1 →「直达周六约会」→ 洗漱 →「一起出门」→ 街上按 **N**。按 **P → R → E** 买好原料，按 **E** 迎接第一位客人。

- **想去看海**　选 1 →「直达周六约会」→ 洗漱 →「一起出门」。在街上按 **X → M → 6 → E** 去坐地铁，按提示上下车，到松果广场后按 **Y** 进火车站。
- **想马上出去玩**　选 1 → 第一天床边点「直达周六约会」→ 洗漱 → 玄关选「一起出门」。在人行道停稳，按 **X** 和布布坐公交去「滨河公园」。下车回到街上，按 **L** 去划船，或按 **U** 去找街坊。
- **想慢慢过一天**　选 1 →「一起起床」→ 洗漱 → **Tab** 换布布拿鸡蛋。吃完一起出门，工作日按 **R** 骑车过桥。一二开工后，按 **Tab** 切到布布，接下第一单热拿铁。

点地面或用 **WASD / 方向键** 走路，点气泡选动作，**E** 执行右下角的提示。**P** 打开手机，**F1** 暂停当前版本并回选择页，**F4** 在最近玩的 2D 和独立 3D 之间切换。[退出前请先看保存方法](#存档与相册)。

## 双熊的一天

**A 到 AD** 按开发顺序排列，游玩时可以挑自己喜欢的路线。点击表格左栏看实机截图，右栏看录像。部分早期录像保留了当时的界面，床铺和起床动作见[新版清晨](docs/morning/night/bed/together.mp4)。

| 场景 · 点名称看图 | 怎么玩 | 实机录像 |
| --- | --- | --- |
| [A · 同屋互动](docs/morning/hug.png) | 在家按 Tab 换人。点另一只熊，选「抱一下」，两只熊会自己绕过家具走到一起。 | [换人和拥抱](docs/morning/morning.mp4) |
| [B · 共度早晨](docs/morning/breakfast/pass.png) | 布布打开冰箱拿蛋，点一二，选「接过鸡蛋」。接手后依次点砧板、灶台和餐桌，选「一起吃」。赶时间也能吃简餐。 | [一起做早餐](docs/morning/breakfast/breakfast.mp4) |
| [C · 分头过一天](docs/morning/day/carrying.png) | 工作日一起出门。一二开工后按 Tab 切布布，接单、取杯、送到公司。配送费进布布的钱包。点「约接下班」，再切回一二。 | [送单与碰面](docs/morning/day/workday.mp4) |
| [D · 骑车过桥](docs/morning/commute/wrap/bridge_ride.png) | 工作日在家门口按 R，一二骑电动车，布布坐后座。选「带我骑」或用 WASD 接管，空格刹车。停好车进公司，继续 2D 工作日。 | [上班和返程](docs/morning/commute/wrap/commute.mp4) |
| [E · 下班后，陪你去河边](docs/morning/stroll/wrap/hold.png) | 下班在公司门口碰面后按 H 去河边。再按 H 牵手或松手，E 走到长椅、坐下聊天。按 C 取景，G 换姿势，E 拍照。 | [牵手散步](docs/morning/stroll/wrap/stroll.mp4) |
| [F · 把晚霞带回家](docs/morning/memories/dinner.png) | 打开手机的「双熊相册」，选一张合影放进窗边相框。回家一起吃晚饭，次日还能点相框看原图。 | [装框与晚饭](docs/morning/memories/memories.mp4) |
| [G · 晚安，布布](docs/morning/night/lean.png) | 在沙发上「靠一会儿」，到床边道晚安、抱抱。选「一起入睡」盖好被子，次晨可以赖床，也可以一起掀被伸懒腰。 | [沙发依偎](docs/morning/night/goodnight.mp4) · [同床到次晨](docs/morning/night/bed/overnight.mp4) |

| 河边按下快门 | 在手机里挑照片 | 把照片留在家里 |
| :---: | :---: | :---: |
| ![一二和布布在晚霞下牵手坐在长椅上](docs/morning/stroll/wrap/photo_clean.png) | ![双熊相册里的河边合照](docs/morning/memories/album.png) | ![回家后查看住宅相框](docs/morning/memories/frame.png) |

### 上班时也能逛一逛

一二在办公层空闲时按 **V**，打开[云上薄荷事务所](docs/morning/office/tower.png)。拖动旋转、滚轮缩放，**0** 看全景，**1 / 2 / 3** 分别去[松果咖啡](docs/morning/office/cafe.png)、[薄荷事务所](docs/morning/office/studio.png)和[紫藤花园](docs/morning/office/garden.png)。选好楼层后，点地板让一二沿通道走动。参观期间工作时钟暂停，按 **V** 或 **Esc** 回原位。

[三层办公室实机](docs/morning/office/office.mp4) · [配乐预览](docs/morning/office/office-music.mp4) · [操作与建模](docs/morning/office/README.md)

## 一周故事

第一天是周一，床边另有[周二到周日的快捷入口](docs/morning/friday/start.png)。想听布布提起昨天的礼物，就从周六连续玩到周日。直接跳到周日可以体验邀约，之前没送过的玩偶不会凭空出现。

| 日子 · 点名称看图 | 今天会发生什么 | 实机录像 |
| --- | --- | --- |
| [H · 周六，和布布去约会](docs/morning/saturday/gift.png) | 去松果商场一楼领章，二楼按 E 下爪。抓空了按 Tab 交给对方，抓到后可以自留或送给对方。去三楼合影时，收礼的熊会抱着玩偶。 | [抓娃娃和送礼](docs/morning/saturday/saturday.mp4) |
| [I · 周日，今天换布布约你](docs/morning/sunday/invite.png) | 一起起床，听布布邀你去松果咖啡。可以答应、吃过早餐再说，或留在家里。到店选「和布布坐一桌」，轮流请客或各付各的，把第一口蛋糕留给对方。 | [分蛋糕和合影](docs/morning/sunday/sunday.mp4) |
| [J · 周一，偷偷给你准备了一份午餐](docs/morning/lunch/packing.png) | 早上点「布布做便当」，选煎蛋饭团或草莓吐司。上班后回消息，午休去茶水间开盒读便条，按 C 拍给布布看。晚上回家，坐到沙发上聊聊这顿午饭。 | [便当和回信](docs/morning/lunch/lunch.mp4) |
| [K · 周二，下雨了，我来接你](docs/morning/rain/walk.png) | 带上小黄伞，回复布布的雨天消息，下班去松果咖啡接布布。两只熊共撑一把伞回家，擦干脸、碰杯、聊聊这场雨。 | [雨天接人](docs/morning/rain/rain.mp4) |
| [L · 周三，今天一起去买菜](docs/morning/grocery/cart.png) | 下班在公司门口选「一起去买菜」，去鲜蔬摊。一二挑番茄或玉米，布布挑香菇或豆腐。商量谁付款，提袋回家选「一起煮汤」，切菜、下锅、搅拌。 | [从选菜到开饭](docs/morning/grocery/grocery.mp4) |
| [M · 周四，布布今天有点累](docs/morning/comfort/covered.png) | 下班点「问问布布」。陪布布慢慢走回家。点「陪布布坐坐」，听听今天发生了什么，递杯温水、盖好小毯子。布布想安静时，坐在旁边也好。 | [陪伴与次日回应](docs/morning/comfort/comfort.mp4) |
| [N · 周五，今晚我们看电影吧](docs/morning/friday/give.png) | 接受布布的邀约，去北街影院选片，坐到第二排。买了爆米花可以互相投喂。散场回家点「聊聊电影」，一起看[留下的两张票根](docs/morning/friday/keepsake.png)。 | [从邀约到散场](docs/morning/friday/friday.mp4) |

| 周日的草莓蛋糕 | 周一的便当便条 | 周五的第二排 |
| :---: | :---: | :---: |
| ![两只熊和草莓蛋糕的合影](docs/morning/sunday/photo.png) | ![午休时打开饭盒读布布的便条](docs/morning/lunch/letter.png) | ![一二和布布在电影院看鲸鱼跃出海面](docs/morning/friday/whale.png) |

## 日记与布置

在家按 **J** 翻双熊日记，按 **U** 布置房间。想把周末留在家里，可以把抓到的薄荷猫摆上书架，再把商场和咖啡店的照片并排放进双联相框。

| 玩法 · 点名称看图 | 试试看 | 实机录像 |
| --- | --- | --- |
| [O · 我们一起生活的这一周](docs/morning/diary/letter.png) | 在沙发上共读日记，轮流挑页。这周有 3 天记录、一起标记了两个不同的日子后，打开「布布写给你的信」，约好下一次早餐或拥抱。 | [读信与履约](docs/morning/diary/diary.mp4) |
| [P · 还记得那颗星星吗？](docs/morning/stars/answer.png) | 爱心表示收藏，星星表示想再来一次。给早餐画星星，次晨就能看到[布布的邀约](docs/morning/stars/request.png)。给咖啡店那页画星星，下个周日布布会带着旧合影来邀你，连上次点的拿铁都记得。 | [七天后的邀约](docs/morning/stars/stars.mp4) |
| [Q · 把我们的家慢慢布置起来](docs/morning/nest/display.png) | 让布布先挑家具，一二再搭配。选两张合影试摆到窗边或电视柜，给玩偶挑位置。点「一起看看」核对总价，确认后才扣一二的金币。 | [一起布置](docs/morning/nest/nest.mp4) |
| [R1 · 把家扩到阳台](docs/morning/terrace/after.png) | 在家空闲时按 F6 切换[原户型](docs/morning/terrace/before.png)和扩建房，按 F7 切全景或跟随。从双人书房走到阳台抱一下，再看看[家里的夜景](docs/morning/terrace/night.png)。 | [新旧住宅对照](docs/morning/terrace/terrace.mp4) |
| [R2 · 这个家，由我们来布置](docs/morning/moving/board.png) | 选「自由摆放」拖动家具和玩偶。绿色可以落位，堵住洗手台等生活路线时会变红。Z 撤销、Y 重做，确认前能对照原样。 | [拖放与防堵](docs/morning/moving/moving.mp4) |
| [R3 · 给家添几个喜欢的角落](docs/morning/corners/night.png) | 在「自由摆放 → 新摆件」里选双杯茶车、云朵夜灯、郁金香架和爪印地毯，换色后切到夜景试灯。两种户型各自记住摆放位置。 | [摆件与灯光](docs/morning/corners/corners.mp4) |

[挑家具与摆相框](docs/morning/nest/README.md) · [自由摆放操作](docs/morning/nest/README.md#move) · [新摆件配色](docs/morning/nest/README.md#corners) · [阳台拥抱](docs/morning/corners/hug.png)

| 给薄荷猫挑个座位 | 带阳台和双人书房的新家 | 两只熊的新衣服 |
| :---: | :---: | :---: |
| ![一二和布布把薄荷猫试摆在小书架上](docs/morning/nest/display.png) | ![扩建后的住宅全景，右边是书房和阳台](docs/morning/terrace/after.png) | ![一二试穿兔子装，布布试穿小鹿装](docs/morning/boutique/photo.png) |

## 衣柜与服装店

| 玩法 · 点名称看图 | 从试穿到出门 | 实机录像 |
| --- | --- | --- |
| [S1 · 今天穿什么好呢？](docs/morning/closet/photo.png) | 起床后按 I 开衣柜，Tab 换人。上衣、下装、鞋、帽子和背包可以分开搭。转身、试走、挥手，按 C 拍一张穿搭合照。 | [衣柜试穿](docs/morning/closet/closet.mp4) |
| [S2 · 一起逛服装店](docs/morning/boutique/photo.png) | 周末结伴去商场一楼或街边服装店，看看布布给一二挑的衣服。按 Tab 换人试穿。用赠帽券收下[软耳兔帽](docs/morning/boutique/first.png)，补齐兔子装，再回赠布布一套小鹿装。回家开衣柜，小爱心标出对方送的衣服。 | [挑衣与互赠](docs/morning/boutique/boutique.mp4) |
| [S3 · 穿着新衣去过一天](docs/morning/daily/compare.png) | 穿着新衣在 2D 住宅吃早饭，再去 3D 街道[骑车](docs/morning/closet/ride.png)。上车戴头盔，睡前换睡衣，次晨穿回自己的搭配。洗漱、工作等整幅特写保留原画。 | [穿搭实机](docs/morning/daily/native.mp4) |

[衣柜操作](docs/morning/closet/README.md) · [购买和赠送规则](docs/morning/boutique/README.md) · [日常穿搭覆盖范围](docs/morning/daily/README.md)

## 滨河公园

周末和布布一起出门，等两只熊在人行道停稳。按 **G / T / L** 能直接在三处切换。按 **C** 拍下不带按钮的合影，按 **K** 回到出发的街道，继续今天的约会。

| 地点 · 点名称看图 | 两只熊怎么玩 | 实机录像 |
| --- | --- | --- |
| [T1 · 双人公园秋千](docs/morning/park/photo.png) | 按 G 入园。E 一起蹬腿，H 牵手或松开，S 慢下来。按 V 切近景，看两只熊一起荡到最高点。 | [荡秋千](docs/morning/park/park.mp4) |
| [T2 · 今天的风，刚好适合放风筝](docs/morning/meadow/kite-photo.png) | 按 T 去草地。E 起跑放线，H 把线轴交给对方。按 2 玩飞盘，圆点进绿格时接住。按 3 铺开野餐垫，互喂草莓、碰杯。 | [风筝、飞盘和野餐](docs/morning/meadow/meadow.mp4) |
| [T3 · 湖面上的两只小熊](docs/morning/lake/rowing.png) | 按 L 上船。按 1 同步划桨，2 [钓鱼放生](docs/morning/lake/fish.png)，3 [撒豌豆喂小鸭](docs/morning/lake/ducks.png)，4 牵手、招手或相视合影。按 E 互动，H 换动作或换人。 | [湖上泛舟](docs/morning/lake/lake.mp4) |

[秋千操作](docs/morning/park/README.md) · [草地玩法](docs/morning/meadow/README.md) · [划船和钓鱼](docs/morning/lake/README.md)

## 松果集市

**[U · 认识我们身边的街坊](docs/morning/neighbors/photo.png)**　在双熊版里，一二独自步行或和布布同行时，停在人行道上按 **U**。早上花店老板棉棉给花苗浇水，邮递员阿橘分拣信件，面包师麦吉摆好新面包。中午再来，能碰上阿橘沿河送信。

| 初识花店的棉棉 | 和阿橘、麦吉、棉棉一起合影 | 次日，棉棉送来粉雏菊 |
| :---: | :---: | :---: |
| ![初次到花车前认识棉棉](docs/morning/neighbors/meet.png) | ![送完花，和三位街坊在集市合影](docs/morning/neighbors/photo.png) | ![棉棉还记得一二喜欢的花](docs/morning/neighbors/gift.png) |

- **聊一聊**　按 1 找棉棉、2 找阿橘、3 找麦吉。按 E 开口，E 或 F 回答。改天再来，按 E 收下街坊按你的喜好准备的花、明信片、信纸或面包。按 J 看街坊手账。
- **找铃铛**　找棉棉按 H 答应帮忙。去邮筒边找阿橘拿铃铛，还给棉棉，再把花束送给麦吉。每次交接都按 H。收到邀请后按 4 集合，C 拍大合影。按 K 回街上，再从手机里选照片装框。

[周六相识到周日回访 · 约 2 分钟](docs/morning/neighbors/neighbors.mp4) · [街坊手账与回礼](docs/morning/neighbors/README.md)

## 一起坐公交和地铁

**[V · 一起坐公交和地铁](docs/morning/transit/bus_enter.png)**　两只熊一起走到站台，等车停稳、车门打开，再一前一后上车。坐稳后按 **H** 牵手，按 **V** 拉近镜头，按 **C** 拍张没有界面的合影。回到街上，打开 **P → 双熊相册** 就能把照片摆进家里的相框。

| 松果里等 02 路 | 靠窗坐，牵个手 | 滨河公园换乘 1 号线 |
| :---: | :---: | :---: |
| ![一二和布布等黄色巴士进站](docs/morning/transit/bus_enter.png) | ![两只熊坐在窗边牵手](docs/morning/transit/bus_hand.png) | ![地铁开往松果广场](docs/morning/transit/rail_stop.png) |

- **上车**　双熊同行时在人行道停下，点「一起乘车」或按 **X**。选 **B** 公交或 **M** 地铁，按 **1–6** 选目的地，按 **E** 走到最近的站点。等车门开了再按 **E**。
- **下车**　到站按 **E**，两只熊走下车后回到目的地的 2D 街道。公交两熊共 **2 币**，地铁共 **3 币**，由一二付一次。上车前按 **K** 取消，上车后按 **K** 快速到站并下车。原来的「乘地铁」入口照常可用。

[66 秒连续实机](docs/morning/transit/transit.mp4)　00:10 上公交 · 00:16 牵手 · 00:29 换乘 · 00:45 地铁合影 · 00:56 打开相册 · 01:01 继续逛商场　[六站路线与操作](docs/morning/transit/README.md)

## 第一次和布布坐火车

**[W1 · 海风号 G207](docs/morning/rail/train.png)**　松果站的钟楼下，两只熊各拿一张票。过了闸机，等车门打开，一前一后上车。橙色小箱子放在行李架上，桌上有两个饭团。窗外的高楼渐渐变成田野和风车，穿过隧道，就能看见晴海市。

| 在松果站拿到车票 | 布布靠着一二打盹 | 抵达晴海市 |
| :---: | :---: | :---: |
| ![两只熊拿着票准备进站](docs/morning/rail/hall.png) | ![海风号 02 车厢里靠窗依偎](docs/morning/rail/rest.png) | ![两只熊在海港栈桥边合影](docs/morning/rail/shore.png) |

- **在松果广场换乘**　周末双熊同行，搭公交或地铁到 **6 松果广场**，下车后按 **Y**。在火车站按 **E** 选座，**1** 一二靠窗，**2** 布布靠窗。按提示付款、检票和上车。末班车 **16:30**，火车单程 **60 分钟**。一二支付双熊往返共 **20 币**，上车前按 **K** 可全额退票。市内车费另计。
- **在车上**　按 **D** 吃饭团，**H** 牵手，**F** 依偎，**V** 切到窗外，**C** 拍照。到站按 **E** 一起下车。
- **在海港**　按 **E** 沿栈桥走走，**H** 招手，**C** 拍张有灯塔的合影。按 **B** 去沙滩，或按 **K** 返回松果广场，再从 **P → 双熊相册** 把旅行照放进相框。

[看 1 分 55 秒连续实机](docs/morning/rail/rail.mp4)　00:21 出站换乘 · 00:26 选座 · 00:36 海风号进站 · 00:54 依偎 · 01:00 看海 · 01:15 栈桥 · 01:32 相册 · 01:48 公交回家　[路线与操作](docs/morning/rail/README.md)

## 布布，我们去海边吧

**[W2 · 晴海沙滩](docs/morning/beach/README.md)**　在晴海市栈桥按 **B**。点沙滩或按方向键自由走，也可以按 **1–4** 自动走到想玩的地方。按 **E** 和布布一起动手，四个地方可以随意换顺序。

| 1 · 拾贝 | 2 · 堆沙堡 | 3 · 踩浪花 | 4 · 野餐 |
| :---: | :---: | :---: | :---: |
| ![布布举起粉扇贝](docs/morning/beach/shell.png) | ![沙堡上的两面彩旗](docs/morning/beach/castle.png) | ![两只熊一起跳进浪花](docs/morning/beach/splash.png) | ![在格子野餐垫上分西瓜](docs/morning/beach/picnic.png) |
| 沿海找三枚小宝贝，放到野餐垫上 | 装沙、拍出塔楼、插上旗子 | 看白点进入金色区，跳出大水花 | 坐在海边碰一碰西瓜 |

**H** 牵手，**V** 看远景，**C** 把照片存进双熊相册。按 **K** 回栈桥，再按一次乘车返程。沙滩不加收车费，当天重进沙滩还能看到捡到的贝壳和堆好的沙堡。

[看 54 秒连续实机，从下车到返程装框](docs/morning/beach/beach.mp4) · [操作与验证](docs/morning/beach/README.md)

## 今晚，住在海边吧

**[W3 · 听海旅店](docs/morning/hotel/README.md)**　在晴海市栈桥按 **J**。按 **1 / 2** 挑房，先按 **E** 看房，喜欢再按 **E** 入住。301 海盐贝壳双人一晚 **12 币**，502 晚霞星光 **18 币**。一二付房费，海风号回程票自动延到次日。

| 选一间海景房 | 在阳台等日落 | 共盖一床被子 |
| :---: | :---: | :---: |
| ![晚霞星光房](docs/morning/hotel/suite.png) | ![一二和布布牵手看日落](docs/morning/hotel/sun.png) | ![小熊们盖着星星被子睡着了](docs/morning/hotel/sleep.png) |

阳台按 **H** 依偎，**V** 转身，**C** 合影。沿着 **E** 的提示回房、入睡，次日看晨光、退房。回到栈桥可以再按 **B** 去沙滩，按 **K** 乘车返程。周日回松果广场继续约会，周一早班车送两只熊回家，接上便当和通勤。

[看 55 秒连续实机](docs/morning/hotel/hotel.mp4)　00:04 [听海旅店前台](docs/morning/hotel/inn.png) · 00:08 看房 · 00:13 日落 · 00:23 道晚安 · 00:33 睁眼 · 00:41 再去沙滩 · 00:52 装框

## 从海边带回来的小礼物

**[W4 · 晴海收藏盒](docs/morning/gifts/README.md)**　在晴海市栈桥按 **G** 逛小铺，**1 / 2 / 3** 让两只熊捧起小灯塔、蓝帆船和贝壳风铃。挑好后按 **E** 看价格，再按一次确认。一二付 3、4 或 5 币，每趟最多带一件。想先去[住一晚](#今晚住在海边吧)，明早退房再来挑也行。

| 选一份纪念品 | 寄给未来的我们 | 回家一起拆礼物 |
| :---: | :---: | :---: |
| ![双熊在晴海小铺捧起灯塔](docs/morning/gifts/shop.png) | ![晚霞沙滩明信片](docs/morning/gifts/card.png) | ![拆出贝壳风铃后抱在一起](docs/morning/gifts/hug.png) |

- 去[沙滩](#布布我们去海边吧)捡的小海星、粉扇贝和蓝海螺，回家后能在[贝壳盒](docs/morning/gifts/tray.png)里看到第一次拾到的日子。
- 小铺按 **P**，选灯塔朝霞、蓝帆海湾或晚霞沙滩。按 **H** 翻面，**E** 投进邮筒。每趟能免费寄一张，收藏盒保留最近 12 张。
- 回到住宅按 **G**，和布布拆礼物、捧起海螺、[读阿橘送来的明信片](docs/morning/gifts/letter.png)。**K** 收好，周末约会回家后按 **F2** 保存。

[看 80 秒连续实机](docs/morning/gifts/gifts.mp4)　00:13 拾贝 · 00:21 逛小铺 · 00:36 投递 · 01:06 拆礼物 · 01:12 听海 · 01:17 读信

## 第一次和布布坐飞机

**[X · 松果航空](docs/morning/flight/README.md)**　周末和布布一起出门，在 **15:30** 前到[松果国际机场](docs/morning/flight/hall.png)。按 **X** 选公交或地铁，**Z** 选第 1 站西花巷，下车再按 **Z** 进机场。双熊当天往返 **30 币**，每程 90 分钟。

| 一起登机 | 飞到海上 | 在云上靠一会儿 |
| :---: | :---: | :---: |
| ![双熊从 A3 登机口走上舷梯](docs/morning/flight/boarding.png) | ![松果航空飞离跑道](docs/morning/flight/climb.png) | ![布布靠着一二打盹](docs/morning/flight/lean.png) |

- **1 / 2** 选谁靠窗，**E** 依次付款、值机、过安检、登机和系安全带。开始登机前按 **K** 可以全额退票。
- **H** 牵手，**F** 靠一会儿。巡航时按 **V** 看机翼，按 **D** 跟着布布找[爱心岛](docs/morning/flight/heart.png)，**C** 拍下来。回家后，窗边相框就能留住这片海。
- **E** 降落。在云朵岛观景台按 **H** 挥手、**C** 合影、**B** [一起逛岛](#云朵岛等一场双心烟花)。**E** 一起登机返程，或 **K** 快速飞回西花巷，接着逛街、约会或换乘。

[看 1 分 59 秒连续实机](docs/morning/flight/flight.mp4)　00:24 值机大厅 · 00:36 安检 · 00:46 登机 · 01:03 起飞 · 01:12 看窗外 · 01:15 找到爱心岛 · 01:22 依偎 · 01:30 着陆 · 01:58 摆相框

## 云朵岛，等一场双心烟花

**[Y · 云朵岛一日游](docs/morning/islet/README.md)**　下飞机后，在观景台按 **B**。牵着布布的手沿海上栈道散步，也可以按 **1 / 2 / 3** 带路，到站按 **E**。三站随便挑，往返机票里已经包含了岛上的活动。

| 换一口甜筒 | 船底游过一只海龟 | 和布布点亮灯塔 |
| :---: | :---: | :---: |
| ![两只熊在冰铺交换草莓和薄荷甜筒](docs/morning/islet/taste.png) | ![透过玻璃船底看海龟](docs/morning/islet/turtle.png) | ![一二和布布在两颗心中间合影](docs/morning/islet/hearts.png) |

- **云朵冰铺**　给一二和布布各挑一支甜筒，按 **E** 换着尝。第一次选的口味会留在手册里。
- **[玻璃船](docs/morning/islet/boat.png)**　按 **E** 俯看珊瑚礁，等小丑鱼、海龟和蝠鲼游到玻璃正中，再按 **E** 记下它们。错过了可以等下一圈。
- **爱心灯塔**　选「等到 17:30」，跟着布布的「短、长、短」给小船回灯号。集齐三枚章后按 **H** 看双心烟花，按 **C** 合影。想早点回城，白天就可以按 **K** 原路返回。
- **[双熊旅行手册](docs/morning/islet/favorite.png)**　按 **O** 翻开手册，选一枚章，按 **E** 设为最爱。回家后还能翻看，烟花合影也能放进相框。等动作结束按 **F2** 存档。

[看 1 分 53 秒连续实机](docs/morning/islet/islet.mp4)　00:14 交换甜筒 · 00:25 坐船 · 00:34 海龟 · 00:53 日落 · 01:04 双心烟花 · 01:24 摆相框 · 01:50 回家翻手册

## 开一家属于我们的小店

**[Z · 两颗豆子](docs/morning/roastery/README.md)**　周末一起出门，在人行道停稳按 **N**。布布可以接过你调好的咖啡，给花店老板棉棉画一朵花。轮到阿橘进门时，按 **Tab** 换个位置，试试自己来装饰。

| 给街坊做拿铁 | 棉棉的第一口 | 打烊后的五人合影 |
| :---: | :---: | :---: |
| ![熊脸杯里的小花拉花](docs/morning/roastery/latte.png) | ![棉棉接过双熊做的咖啡](docs/morning/roastery/mian.png) | ![两颗豆子与三位街坊](docs/morning/roastery/together.png) |

- **[进货](docs/morning/roastery/order.png)**　按 **P** 看采购单，**1 / 2 / 3** 加咖啡豆、鲜奶、草莓。第一次可以按 **R** 补齐当天用量，**E** 确认付款。剩余原料会留到下次。
- **做饮品**　按 **E** 迎客，照订单选蜂蜜拿铁、冰美式或草莓牛乳。黄点到绿区时按 **E**，再选爱心或小花。浓度和图案各有 1 币小费，递杯后才扣原料和 15 分钟。
- **[一起算账](docs/morning/roastery/paid.png)**　每天接待三位街坊，也能按 **K** 提前打烊。确认后，一二收回已用原料的成本，再和布布平分利润。三杯都结清后按 **H** 邀大家合影，按 **C** 拍下，回家摆进相框。

[看 1 分 12 秒连续实机](docs/morning/roastery/roastery.mp4)　00:07 进货 · 00:18 拿铁拉花 · 00:25 换班 · 00:33 冰美式 · 00:45 草莓牛乳 · 00:52 分账 · 00:56 合影 · 01:09 回家翻账本

## 今天，由我们自己安排

**[AA · 自由日程](docs/morning/plans/README.md)**　一起起床后，布布会考虑天气、余额和最近一起做过的事，问你今天想去哪儿。点她的邀请或按 **Q** 打开手帐。选「照常过」也能按原来的节奏玩。

| 早上的邀请 | 一二工作时，布布在送咖啡 | 周二的两站约会 |
| :---: | :---: | :---: |
| ![布布约一二放风筝](docs/morning/plans/invite.png) | ![一二写邮件，右上角能看到布布的进度](docs/morning/plans/desk.png) | ![先一起开店，再去草地](docs/morning/plans/two.png) |

- **请一天假**　用 **1 / 2 / 3** 把草地、咖啡店和海风号按顺序排进手帐，再点一次能取消。选「一起出门」后生效。到街上按 **Q** 出发，中途还能改安排。周末也能排路线。
- **各忙各的**　一起到公司后，布布会自己接单、去松果咖啡取餐、送回公司。按 **P** 看[布布的手机便签](docs/morning/plans/memo.png)，按 **Tab** 可以接手送单。
- **一起喝薄荷茶**　雨天、精力不足或昨天刚送过拿铁，布布会改去照料薄荷。她浇完水后，回家按 **Q** 一起喝茶。每天一次，花 10 分钟，两只熊各恢复最多 6 点精力。
- **早点回家**　完成一两项工作、布布也忙完后，按 **Q** 可以提前下班。请假或早退都没有当天工资，布布已赚的配送费照常保留。
- **[翻翻最近的小事](docs/morning/plans/history.png)**　手帐保留近两周实际做过的事，每天的第一件也会写进 **J 双熊日记**。回家合上手帐，按 **F2** 保存。

[看连续两天实机 · 132.5 秒](docs/morning/plans/plans.mp4)　00:05 布布邀约 · 00:30 手机便签 · 00:34 分头行动 · 00:44 提前下班 · 01:14 雨天再约 · 01:35 开店 · 02:01 放风筝 · 02:08 两日小记

## 家里来了一个小家伙

**[AB · 和布布一起养猫狗](docs/morning/pets/README.md)**　两只熊起床后按 **B**。按 **1 / 2** 看看小橘猫和小奶狗，**R** 换个名字，想好了再按 **E** 领养。每个双熊档可以养一只。

| 第一次见面 | 开饭啦 | 一家三口 |
| :---: | :---: | :---: |
| ![小奶狗在两只熊中间摇尾巴](docs/morning/pets/puppy.png) | ![小橘猫低头吃饭](docs/morning/pets/eat.png) | ![双熊日记里的领养合照](docs/morning/pets/diary.png) |

- **轮流摸摸头**　点小家伙的头或按 **E**，一二和布布轮流伸手。**F** 喂饭，**P** 一起传球，**S** 哄睡或叫醒。按 **K** 回到客厅，它会在沙发边散步，睡着了就接着打盹。
- **把今天留在日记里**　按 **V** 切换远近景，**C** 拍合影。回到客厅按 **P → 双熊相册** 换相框，按 **J** 看当天的日记。
- **一起长大**　同一天每种照顾只加一次亲密。旅行几天也不会扣分。一起出门再回家，醒着的小家伙会在门口迎接你。合上面板按 **F2** 保存双熊进度。

[看连续两天实机 · 1 分 58 秒](docs/morning/pets/pets.mp4)　00:12 领养年糕 · 00:18 轮流摸头 · 00:25 传球 · 00:31 合影 · 00:49 翻日记 · [01:41 回家迎门](docs/morning/pets/welcome.png) · 01:52 次日开饭

## 阳台上的小农场

**[AC · 和布布一起种菜](docs/morning/farm/README.md)**　原户型和扩建房都能玩。在家站稳按 **H**，点花盆或按 **1 / 2 / 3** 选小番茄、胡萝卜、草莓。**E** 播种，再按 **E** 浇水。照常出门，过一夜再来，每盆能收两份。旅行几天也不会枯掉。

| 一起浇水 | 第二天丰收 | 一人一碗 |
| :---: | :---: | :---: |
| ![布布给胡萝卜浇水](docs/morning/farm/water_carrot.png) | ![双熊和三盆成熟的蔬果](docs/morning/farm/ripe.png) | ![双熊一起喝番茄蔬菜汤](docs/morning/farm/share.png) |

- **给彼此做顿饭**　按 **F** 切菜，**E** 搅汤，再按 **E** 一起喝。每天能做一次，用掉番茄和胡萝卜各一份，两只熊各加 14 饱腹。早餐和晚餐照常玩。
- **给小店留一份**　在菜园按 **N** 送一份草莓。下次在[两颗豆子](#开一家属于我们的小店)做草莓牛乳，优先用自家种的，省下 2 币采购费。[看进货单](docs/morning/farm/stock.png)
- **把丰收拍下来**　按 **V** 切换远近，**C** 合影，**K** 回屋。按 **J** 看[当天的农场日记](docs/morning/farm/diary.png)，也可以把照片摆进家里的相框。

[看两日实机 · 2 分 19 秒](docs/morning/farm/farm.mp4)　00:06 播种 · 00:13 浇水 · 01:17 丰收合影 · 01:21 采摘 · 01:28 做饭 · 01:37 送货 · 02:02 进货 · 02:11 草莓牛乳 · 02:16 结算

## 布布，我们买辆车吧

**[AD · 两只熊的第一次自驾](docs/morning/motor/README.md)**　周末约会或工作日请假同行，在街上按 **J** 去松果车行。布布看中了蜂蜜黄的小圆，一二又试了试草莓红。买好车，先开去风车湖吧。

| 松果车行 | 穿过向日葵花田 | 风车湖合影 |
| :---: | :---: | :---: |
| ![双熊看车](docs/morning/motor/shop.png) | ![一二开车，布布坐在身边](docs/morning/motor/faces.png) | ![小熊和新车在湖边](docs/morning/motor/lake.png) |

- **挑一辆自己的车**　按 **1 / 2 / 3** 看三款车，价格分别是 **42 / 78 / 120 币**。按 **B** 让布布挑，**R** 试车色，**E** 去结账。选一二付款或两只熊平摊，再按 **E** 确认。每份双熊档可拥有一辆，买好后再次按 **J** 就能出发。
- **过桥去看风车**　出发前按 **Tab** 换驾驶员。**W / S** 加速、倒车，**A / D** 转向，**空格** 刹车。按 **V** 看看副驾的布布，**G** 让同伴领航，自己动方向或踩踏板就能接手。
- **把车停好再合影**　快到时镜头会抬高。在[黄色车位](docs/morning/motor/park.png)里摆正、刹停，按 **E** 停车。**C** 拍照，**Tab** 换布布开回来。单程用时 30 游戏分钟。回家 **J** 翻日记，合上后按 **F2** 保存。

[看自驾往返实机 · 1 分 23 秒](docs/morning/motor/motor.mp4)　00:08 布布挑车 · 00:15 拿钥匙 · 00:27 花田 · 00:32 蓝溪桥 · 00:40 手动入位 · 00:47 合影 · 00:49 换驾驶员 · 01:19 日记

## 今晚住在星空下

**[AE · 星松营地实机 · 58 秒](docs/morning/camp/camp.mp4)**　到了风车湖，先别急着回去。沿着灯串穿过松林，趁天还亮支起帐篷。晚上两只熊坐在火堆旁，等一颗流星划过湖面。

| 第一串给你 | 一起许个愿 | 次日清晨 |
| :---: | :---: | :---: |
| ![双熊分享彩椒串](docs/morning/camp/share.png) | ![篝火旁看流星](docs/morning/camp/stars.png) | ![湖边日出合影](docs/morning/camp/morning.png) |

- **开进松林**　双熊同行时按 **J** 自驾，到风车湖停好车，最晚 **19:00** 按 **T** 去星松营地。可以自己开，也可以按 **G** 让同伴领航。停稳后按 **E**。提早抵达会跳到 **16:30**，留出傍晚搭帐篷的时间。
- **两个人的晚餐**　按提示用 **E** 撑起帐篷、敲下地钉。按 **1 / 2** 选玉米或彩椒，按 **E** 上烤架。指针走进绿色时按 **E**，翻面后再来一次，两只熊一起分享烤串。
- **等一颗流星**　篝火旁按 **E** 看星星，按 **1 / 2** 许愿。星空和日出都能按 **V** 换镜头、**C** 拍照，两天的回忆分别记进日记。按 **E** 一起入睡，次日 **06:00** 看日出。
- **收拾回镇**　日出后按 **E** 返程，周日可以继续约会，工作日回家洗漱。想提前离开时，等动作结束按 **K**，再按 **E** 确认或 **K** 取消。

[实机时间点](docs/morning/实机录像索引.md)　00:02 环湖松径 · 00:15 搭帐篷 · 00:23 烧烤 · 00:31 篝火 · 00:35 流星合影 · 00:39 入睡 · 00:46 日出 · 00:56 回镇

## 经典 2D

在选择页按 **3**，接着原来的存档玩。想早点下班去看电影，可以到西街应聘设计师。想多攒点钱布置家，可以去北窗出版社做编辑。下班后再看看今天有谁想一起出去走走。

| [在茶水间约午饭](docs/office-tour.mp4) | [和朋友坐电梯逛三层商场](docs/mall-tour.mp4) | [等橘猫厨师做好咖喱饭](docs/diner-tour.mp4) |
| :---: | :---: | :---: |
| ![一二和同事在茶水间同桌吃饭](docs/friends-meal.png) | ![松果商场一楼的花园中庭](docs/mall-atrium.png) | ![服务员把餐点送到桌边](docs/diner-serve.png) |

**两个 2D 版本都能和同事成为朋友。** 在八楼按 **C** 找小满聊烘焙（好感 +12），做完第一项工作，趁小满有空约顿午饭（好感 +15）。这样第一天就能达到交朋友需要的 25 点。下班独自上街时再按 **C**，就可以约小满去书店或影院。双熊版里同一时间只能带一位同伴。

| 去哪里 · 点名称看图 | 可以试试 | 实机录像 |
| --- | --- | --- |
| [家里](docs/flat-day.png) | 走到冰箱拿鸡蛋，自己煮一碗面。晚上泡澡、请朋友来、读买回来的书。留意饱腹、精力、卫生、社交和娱乐，睡前看看这一天赚了多少钱。 | [全屋走动](docs/home-tour.mp4) · [早期厨房](docs/kitchen_walk.mp4) |
| [街区](docs/mall-map.png) | 按 M 选目的地，步行、租电动车或坐地铁 1 号线（共六站）。天气会变，路上有带宠物散步的街坊。去服装店换件外套，戴上帽子和围巾，再去河边看鸭子。 | [地铁、骑车和公园](docs/city-tour.mp4) |
| [八楼办公室](docs/hq-floor.png) | 行政写周报，设计画海报，编辑校对新书。开会后帮同事解个难题，老板交代的活可以自己做赚奖金，也能跨部门找人合作。每升一级，下班前可以申请一次加薪。 | [办公日常](docs/office-tour.mp4) · [早期工位](docs/office-demo.mp4) |
| [松果商场](docs/mall-plaza.png) | 周末去一楼领章、二楼抓娃娃、三楼拍照，回服务台领 30 金币和 8 点娱乐。朋友有时会主动提议吃饭或看电影，按 Y 跟着走，按 N 婉拒。 | [集章和拍照](docs/mall-tour.mp4) |
| [北街的店铺](docs/shops-books.png) | 逛书店试读推理小说、去唱片店试听，到画室聊画。影院能选《云上的邮差》或《月亮的海湾》，买好票和同伴并排坐下。 | [从书店到电影院](docs/shops-tour.mp4) |
| [街角餐厅](docs/diner-floor.png)与[松果咖啡](docs/cafe-line.png) | 点餐、排队、结账、入座。看看厨房怎样备菜、颠锅、出餐，再去咖啡店看拉花。花店包花、书店盖章、小吃店翻饼也各有动作。 | [餐厅与十家店](docs/diner-tour.mp4) · [接过拿铁](docs/cafe-tour.mp4) |

### 经典版详细攻略

<details>
<summary><strong>第一天怎么过 · 按键、做饭、三种职业的工资和下班时间</strong></summary>

#### 第一天

先点床头闹钟，或者按 **E** 起床。点蓝色水滴去洗漱，吃早餐可以回饱腹。最迟 09:00 到一楼大厅，迟到少拿 10 枚金币。时间由行动和走路推进，站着看画面不扣精力。

| 想做的事 | 操作 |
| --- | --- |
| 进行右下角的动作 | E、空格、回车或直接点击 |
| 选其他动作 | 点击场景里的气泡 |
| 逛街 | WASD 或方向键，按住 Shift 跑步，也能点地面 |
| 去店里、公司或回家 | 点对应入口，按方向键可以随时改道 |
| 书架、购票和老板选项 | 点击，或按数字 1 / 2 选择 |
| 暂停、看说明、重新开始 | 右上角暂停或 Esc。离开店铺请点出口 |
| 静音 | 点右上角的喇叭 |

公司在街道左边，家在右边。沿斑马线过马路，点附近路人打招呼，每天一次。人才市场在西街。工作前转职当天生效，下班后转职次日生效，保留职级和加薪。当日工资在第三项工作完成时确定，当天申请加薪不会回改已结算工资。精力不够做下一项工作或饱腹低于 15 时，可以吃午饭或休息。

| 岗位 | 初始日薪 | 三项基础精力消耗 | 最早下班 |
| --- | --- | --- | --- |
| 行政 | 100 | 72 | 17:30 |
| 设计 | 90 | 54 | 16:00 |
| 编辑 | 115 | 84 | 18:30 |

#### 先在家里走一圈

- 点地板，或用 WASD 和方向键直接走。点有图标的家具，小熊会绕开桌椅走过去再互动。移动键会取消自动路线。鼠标指向图标会出现动作名称。E、空格或回车执行右下角的动作。
- 早上到左下角洗漱，早餐后从正中绿色大门出发。晚上可以点沙发休息、浴缸泡澡、茶几请朋友来、电脑玩游戏、床睡觉。买了书架还能阅读。按 Esc 可查看操作。
- 做饭时点左上角冰箱，再按 E 取蛋，然后依次点砧板、灶台、餐桌。也可以取蛋后跟着右下角提示按 E。F 关冰箱。若想反悔，点砧板拿回鸡蛋，再点冰箱放回。赶时间可以在取蛋前直接点餐桌。每餐只结算一次，出门上班时未吃的早餐不保留。
- 无需重开存档。老存档已买的沙发和灶台对应靠垫和调味组，分别给休息和自制餐额外增加 8 点、3 点精力。旧版租约仍然每天扣 8 金币，并在窗边增加一幅画。两套都用这个连通户型。

[夜景](docs/flat-night.png) · [街道](docs/flat-street.jpg) · [人才市场](docs/flat-careers.png)

</details>

<details>
<summary><strong>上班路线 · 地铁站、早高峰、部门任务、奖金与加薪</strong></summary>

#### 街区与通勤

出门后用 **WASD** 或方向键走路，也能点击地面。沿两个十字路口的两侧走，往北到商店街，往南过斑马线到滨河公园。路边的水果摊、书店、唱片店、电影院、画展、面包店和河边都有活动。点 **地图** 或按 **M** 选目的地，走路或骑车都能导航。方向键接管，右下角可以停止导航。

| 交通方式 | 如何使用 | 时间与费用 |
| --- | --- | --- |
| 步行 | 点公司、回家或地图上的地点，按住 Shift 能跑 | 免费，按路程消耗时间和精力 |
| 电动车 | 按 **B** 租还车，或点上方按钮，也可以点路边的车 | 每次 2 金币，骑行不扣精力。进楼、乘地铁或参加活动自动还车，过街途中无法切换 |
| 地铁 | 点 **乘地铁** 自动走向最近的站口，或点地图的绿色 M。选站或按数字 1–6 上车，Esc 退出 | 每次 3 金币，4 分钟进出站加每段 4 分钟，票价和时间在抵达时结算 |

1 号线依次经过 **西花巷、办公园区、松果里、滨河公园、北街口、松果广场**。从家旁的松果里到办公园区乘车 8 分钟。出站后按 **E** 继续走到公司，到达公司一楼的时间决定是否排队。进站后选站可以直接看到各站用时。站台和车门会播放乘车动画。骑行时衣服、帽子、围巾随身保留。

[地铁进站](docs/city-train.png) · [同事录](docs/friends-friends.png) · [骑电动车](docs/city-bike.png) · [一起看小鸭](docs/city-ducks.png)

#### 去八楼上班

- 从街道进公司，在一楼点电梯或按 **E**。以到大厅的时间为准，09:00 整仍准时。乘梯用 5 个游戏分钟，09:01 起先让前面 4 人上楼，多等 12 分钟。比如 08:59 到就能在 09:04 上楼，09:01 到会在 09:18 上楼。迟到只在结薪时少拿 10 金币。
- 楼层前排从左到右是行政部、设计部和编辑部，各有 3 个工位。当天岗位在顶部显示，对应部门的中间座位是你的。三份工作共用楼层，各有不同的任务、会议议题和老板委托。
- 点地面、工位或气泡，小熊会绕开桌椅走过去。WASD 或方向键可以手动走，也能临时改道。**E** 会执行右下角显示的动作。点茶水间圆桌吃午饭，点咖啡机补精力。
- 第一项做完，两位同事去左上角的会议室等你。开完会回工位继续。另一个部门的同事也会喊「帮帮我！」，帮忙是可选的，每天一次，花 15 分钟和 4 点精力，得 8 金币和 14 点社交。
- 第二项做完，右上角老板会喊你。走进去再选 **1** 回工位独自做，或 **2** 去别的部门找人协作。独自做花 40 分钟，结薪多拿 20 金币。协作花 15 分钟，社交加 18。中途可以改道，回来接着做。
- 交完第三项结薪，满足条件可以找老板申请加薪，点电梯下楼回家。

[会议室实机画面](docs/hq-conference.png)

[整层办公室](docs/hq-floor.png) · [老板派活](docs/hq-choice.png) · [早高峰](docs/hq-lobby.png)

</details>

<details>
<summary><strong>约同事出门 · 六位同事、好感、商场导览、集章与玩偶</strong></summary>

#### 和同事成为朋友

小满爱烘焙、阿哲爱摄影、栗子爱音乐、南乔爱种花、林墨爱读推理小说、小羽爱旅行。

- 在八楼点同事，或按 **C** 打开同事录，数字 1–6 选人。对话里按 1 聊兴趣、2 打招呼、3 约午饭。也能用鼠标操作。等小熊走到同事旁边再结算，途中可改道。老板会到过道巡视，偶尔会有同事请假，会议中的同事散会后可以再找。
- 每位同事每天聊一次，聊兴趣好感 +12，寒暄 +5。完成第一项工作后可以共进午餐，好感 +15。午饭每天一次，想约同事就先别自己去吃。帮忙或协作也能培养关系，转职、睡觉、读档都会保留好感。
- 好感 25 成为朋友，和朋友吃饭多回 8 精力。达到 60 成为挚友，到公司时有挚友会带咖啡，精力多回 10。精力上限仍为 100。
- 下班后按 **C** 或选一家店，可以邀请当天出勤、好感至少 25 的同事一起走，也可以自己去。周末只要好感达到 25 即可邀请。同行时可步行或坐地铁，选人时自动还车。两个人会一起过街、进店、找座位，能连逛几家。当天第一次共同完成活动，朋友好感 +8、社交 +12。街上再按 **C** 可以道别，回家也会结束同行。

[茶水间午餐](docs/friends-meal.png)

#### 周末逛松果商场

第 1 天是周一。第 6、7 天是第一个周末，以后每七天循环。周六、周日不用打卡，没有迟到扣款和工资。洗漱后从家门出发，回家后还可以再出门，睡觉才结算。旧存档如果已经出门上班，会先做完原来那一天。

- 在街上按 **M** 选「松果商场」，小熊会走到北街东边的广场。也可以骑车，或者点「乘地铁」，选第 **6** 站「松果广场」，出站按 **E** 走到商场。平日也能逛，注意上班时间。
- 在商场里点地面或用 **WASD** 移动，点店招会自己走到店门。右侧扶梯一次走一层。按 **M** 打开导览，点楼层或按 **1、2、3**，小熊会走去坐观光电梯。同行的朋友会跟着换层。
- 九家店沿用街边店铺的商品、订单和当日进度。从店内点「回商场」会回到原楼层的店门，回街上要去一楼南门。

| 楼层 | 店铺 | 周末任选一项集章 |
| --- | --- | --- |
| [1F 花园中庭](docs/mall-atrium.png) | 服装店、花店、便利店 | 在左侧服务台领章，或购物结账 |
| [2F 灵感街区](docs/mall-books.png) | 书店、唱片店、画室 | 抓到娃娃、读完书、听唱片或赏画 |
| [3F 云上食集](docs/mall-dining.png) | 电影院、餐厅、咖啡馆 | 拍纪念照、看完电影或坐下用餐 |

周末每层一枚章，[集齐三枚](docs/mall-stamps.png) 后回一楼服务台领 **30 金币、8 点娱乐**。一天可领一次，睡觉后重置。首章、抓娃娃和拍照这条路线不用消费。

二楼的爪子会左右移动。看准玩偶按 **E** 下爪，落空可按 **E** 免费重试，每天最多带走一只。五种玩偶的收藏会保留。三楼的拍照屋会倒数，独自去能拍单人照，和朋友一起去能合影。导览里能看收藏和最近一张照片。

[观光电梯里的小熊和栗子](docs/mall-lift.png)

##### 商场里的顾客和同伴

顾客会从走廊进店选东西、排队、结账。买了商品会提着购物袋离开，还能带着袋子上扶梯。可以跟着顾客进店看全过程，也可以先在门口等。餐厅里有人等菜和用餐，其他人仍会逛店。重新启动游戏后路人会重新生成。

下班后或周末在街上按 **C** 约朋友。一起进商场后停一会儿，同事会根据时间、饱腹、个人喜好和余额提议吃饭或看电影。按 **Y** 跟着去，按 **N** 或 **Esc** 婉拒。走路途中用方向键或点「取消带路」可以中断。你自己选餐、买票，吃完或看完才结算。婉拒不掉好感，当天同一种提议只问一次。

[同事主动邀约](docs/mall-ask-cinema.png) · [同事带路](docs/mall-guide.png) · [顾客选购](docs/mall-shopping.png) · [提袋出店](docs/mall-bags.png) · [坐扶梯](docs/mall-passengers.png)

[松果广场](docs/mall-plaza.png) · [中庭](docs/mall-atrium.png) · [观光电梯](docs/mall-lift.png) · [抓娃娃](docs/mall-claw.png) · [双人合影](docs/mall-photo.png)

</details>

<details>
<summary><strong>进店以后 · 点餐取餐、咖啡拉花、读书、购票与十一家店的玩法</strong></summary>

#### 去街角餐厅吃饭

按 **M** 选 **餐厅**，在后排挑 **番茄面、咖喱饭或鲜蔬沙拉**。到左侧 **收银台** 结账，拿着点菜单去右下角点 **入座等菜**。有同事同行时，小熊会等对方走到桌边。

入座后厨房接单。橘猫厨师切好配菜，按菜品煮面、翻炒或拌沙拉，装盘放上出餐台。服务员取餐后，厨师就能接着做下一单。菜放到桌上，小熊才会拿起勺子。吃完才结算游戏时间和属性。按 **Esc** 可以暂停。中途退出，读档后当天再点 **入座等菜** 就能用已付订单重新出餐。

右后方两把椅子供其他客人使用，坐满时新客会在旁边等。客人等到自己的餐点，吃完、起身，再从门口离开。前桌留给小熊和同行同事。咖啡馆、小吃店和烘焙坊的顾客从柜台取餐后也会找座位吃喝。

[服务员刚把咖喱饭放在桌上](docs/diner-serve.png)

[全景](docs/diner-floor.png) · [颠锅](docs/diner-wok.png) · [送餐](docs/diner-tray.png) · [开饭](docs/diner-eat.png)

#### 在松果咖啡喝一杯

按 **M** 去咖啡馆。进门后点左上方的 **拿铁**，再点左边的 **收银台**。有其他顾客时小熊会去队尾，顶部会显示前面还有几人。小熊会跟着队伍往前走，同行的同事在旁边等。等候时按 **E** 离队，或用方向键、点地板直接改道。

轮到小熊时确认订单，看看兔子店员如何磨豆、萃取、打奶泡、拉花，再把杯子递过来。约 6.6 秒后小熊接到咖啡，扣 12 金币。点右边的 **入座享用**，小熊会端杯沿过道走到窗边。喝完才推进 15 个游戏分钟并恢复精力。按 **Esc** 可以暂停制作，右上角可开关音效。

[松果咖啡的店员和队伍](docs/cafe-line.png)

11 家室内店铺都有会动的店员。店内同时最多有 4 位顾客，另有小熊和同行同事。有人会再去别的货架比较，挑好后按先后顺序排队。顾客的消费不影响小熊的金币、时间或属性。重新进店时客流从头开始，未完成的排队不保留。已付款的餐点当天仍可取回。

小吃店会翻煎饼、摇奶茶和刷酱烤串，烘焙坊会夹面包、折纸打包。花店会包花束，服装店系礼盒，便利店扫码装袋。书店会夹书签、盖章。在唱片店或画室选好作品，也可以去柜台免费听店员落针试音、看店员装裱。顾客会坐下来读书、听唱片或欣赏画作。影院柜台会出票剪角，普通顾客在大厅候场后离开。只有小熊和同行同事会入厅观影。

[花店包花](docs/diner-flower.png) · [书店盖章](docs/diner-books.png) · [唱片试音](docs/diner-record.png) · [小吃店翻饼](docs/diner-snackbar.png)

[等候结账](docs/cafe-line.png) · [牛奶拉花](docs/cafe-milk.png) · [接过拿铁](docs/cafe-received.png)

#### 从书店一路逛到电影院

按 **M** 选店，小熊会先走到门口。进店后随时用 **WASD** 或方向键走动，也可以点地板。点货架、柜台、座位或出口会先走过去，临时改道就会取消这段自动行走。**E** 执行右下角的动作，**Esc** 合上打开的菜单。所有店都能当天重复进出。

- **书店**有推理、旅行和童话三个书架，一共六本书。拿书去右侧的椅子试读，按 **E** 翻页，按 **←** 回看。读到结尾再合上书会获得当天的阅读奖励。想带走就去左侧收银台，9 金币一本。买过的书长期保存，晚上回家点书房的书本图标重读，不需要先买书架。
- **影院**在左侧售票台选《云上的邮差》或《月亮的海湾》，每张 12 金币，同事自己买票。可选买 5 金币的爆米花。检票后走到第二排，等同行人坐好再开场。每部都是约 11 秒的原创无声动画，游戏内计 90 分钟。买过票、检过票都能当天离开再继续，每天一场。
- **唱片店和画室**可以试听三段不同旋律、近看画作。选好后到双人座试听或聊画。
- **咖啡馆、餐厅、小吃店和烘焙坊**先在后排点单，到左边收银台确认付款，再到右边坐下享用。当天离店或读档后仍能取回已付订单。同一款每天限购一次。
- **服装店、便利店和花店**先选商品，再去收银台确认购买。便利店最右侧还可以买书架、软垫、落地灯和调味罐。人才市场、看房和户外水果摊沿用原有服务点。

[两人一起逛书店](docs/shops-books.png)

[北街书店](docs/shops-books.png) · [影院选片](docs/shops-tickets.png) · [并排看电影](docs/shops-screen.png)

</details>

## 存档与相册

### 早安，布布 · AD.1

**第一次玩**会直接从第一天早晨开始。**已有进度**时，选择页按 **1**，游戏会选中最近保存的档位。看清天数、时间、地点和金币，点击**继续游戏**或按 **E**。点其他档位或按 **1 / 2 / 3** 切换。想另开一局，选空位点**新游戏**。覆盖已有进度会请你确认。

| 想做什么 | 怎么操作 |
| --- | --- |
| 保留刚刚做的事 | 起床、洗漱、做饭、结束外出等操作完成，双熊停稳后自动保存。按 **Esc** 可以看上次保存的时间和地点。 |
| 留一份想回去的进度 | 按 **F2** 或在暂停菜单点**保存游戏**。每个档位的自动档和手动档分开，自动保存不会覆盖手动档。Mac 可用 **fn + F2**。 |
| 继续或回退 | **继续游戏**取所选档位最新的有效进度。游戏中按 **F3** 优先读回该档位的手动档，未手动保存时读取自动档。读档会放弃此后的现场进度。 |
| 另存一份 | **Esc → 管理存档 → 选择档位 → 保存到这里**。保存成功后会切到目标档位。也可在这里读取其他档位或开始新游戏。 |
| 退出 | **Esc → 保存并退出**。手动档写入并校验成功后才会退出。点**退出，不再保存**会保留已经写入的手动档和自动档。 |
| 临时切换版本 | **F1** 回选择页，同一次运行中切回来可以原地继续。切出或关闭窗口时，双熊版会尝试保存当前可恢复的进度。 |

**什么时候能存？** 第一天床边、早晚在家、办公室、街道人行道和每日小结都支持。单独出门也能存。宠物、阳台菜园、车库和小店账本随双熊档保留。听海旅店入住后，等客房或阳台画面稳定，可以按 **F2**，下次直接继续住店。星松营地画面稳定、出现存档提示后，也支持自动保存和 **F2 / F3** 存读档。搭帐篷、翻烤和入睡动画中请等动作完成。

**暂时不能存时**，先放下手机、关掉面板、等动作或交易结束。骑行、自驾、列车、飞行、店内活动和过夜动画途中沿用上一次保存的进度。回到街上停稳或回家后再退出。需要确认进度时，优先用**保存并退出**。

**旧档和备份**　原双熊普通档和旅店档沿用 `user://bear_pair_day_v1.bin`，在存档 1 读取。另两档的文件名加 `.2`、`.3`，各自的自动档加 `.auto`。替换有效文件前保留上一份 `.bak`。主文件损坏时，游戏会尝试同一档位的可读备份。旧版本只存在内存里的早餐记录无法在退出后找回。三个双熊档共用本地相册。

**其他版本**　经典 2D 选 **3**，行动结束、走路停下和关闭窗口时自动保存。独立 3D 选 **2**，用 **F2 / F3** 存读档。两个版本各用自己的文件，双熊版不会改写它们。

**把合影带出游戏**　按 **P → 双熊相册**，可以翻页、收藏、换相框。游戏拍下的原图保存在 `user://morning/river/`。在 Mac 的 Finder 按 **⇧⌘G**，输入下面的路径。想剪视频可以复制 PNG，原文件和 `keepsakes.json` 留在原处，相册和相框还会用到。

```text
~/Library/Application Support/Godot/app_userdata/打工熊的一天/morning/river/
```

在同一个 `打工熊的一天` 数据目录下，经典档是 `bear_day_v1.cfg`，双熊档是 `bear_pair_day_v1.bin`。

## 更多实机录像

[打开双熊实机录像索引，按时间点找镜头](docs/morning/实机录像索引.md)　如果 GitHub 没有在线播放按钮，可以打开对应 MP4 文件页下载。

- **先看短片**　[周六抓娃娃 · 35 秒](docs/morning/saturday/moments.mp4) · [周日咖啡 · 28 秒](docs/morning/sunday/moments.mp4) · [周一便当 · 37 秒](docs/morning/lunch/moments.mp4) · [周二接人 · 46 秒](docs/morning/rain/moments.mp4)
- **早期版本对照**　[骑车通勤](docs/morning/commute/commute.mp4) · [河边散步](docs/morning/stroll/stroll.mp4) · [日常穿搭](docs/morning/daily/daily.mp4)。上方玩法表里放的是这三段后来录制的版本。

## 开发资料

[双熊路线与阶段记录](3D玩法规划与开发分工.md) · [双熊开发接续](docs/morning/接续.md) · [经典版玩法规划](玩法规划与开发分工.md) · [开发接力](docs/开发接力.md) · [归档与录制约定](docs/项目归档.md)

- **运行入口**　[版本选择页](launcher.tscn) · [双熊版](morning.tscn) · [经典版](main.tscn) · [独立 3D](bear3d_phase11.tscn)。在 Godot 里单独打开场景按 F6 运行会跳过选择页。
- **实现与验证**　[双熊日常](scripts/morning/) · [公园和集市入口](scripts/morning/park/home.gd) · [双熊相册](scripts/morning/memory/album.gd) · [经典版规则](scripts/life.gd) · [测试与实机脚本](tests/)
- **手机邀约预览**　在 Godot 中打开 [phone_preview.tscn](tests/phone_preview.tscn) 按 F6，完成周五的最后一项工作，就能收到林墨的电影邀约，记入日历并在周六赴约。试玩使用独立存档。常规游戏里可以按 C 邀同事出门。
- **美术工程**　[Blender 入门](docs/Blender入门.md) · [短绒小熊动作库](art_src/bear_plush/README.md) · [独立 3D 商场一楼样板](docs/bear3d_lab/商场一楼样板.md)

<details>
<summary><strong>原画、角色动作与 Blender 源文件</strong></summary>

- [网页生图指南](docs/网页生图指南.md) 提供参考帧和可直接复制的提示词。网页生图是可选的。新图先放到本地 `docs/待选素材/`，首次使用时创建。
- 当前小熊以 [短绒静态模型](art_src/bear_plush/bear_plush_static.blend)、[27 帧动作库](art_src/bear_plush/motion_27/bear_plush_27.blend)、[工作特写](art_src/bear_plush/plush_work.blend)、[洗漱](art_src/bear_plush/wash.blend) 和 [骑行](art_src/bear_plush/scooter_plush.blend) 为源文件。起床、餐饮、店铺交接、工位及换装的复现步骤见 [短绒角色说明](art_src/bear_plush/README.md)。保留 [旧版小熊](art_src/bear.blend) 供其他场景的原有烘焙脚本使用。
- Blender 4.5 工程还包含 [城市街道](art_src/street.blend)、[全屋](art_src/flat.blend)、[八楼办公室](art_src/hq_office.blend) 和 [电梯厅](art_src/hq_lobby.blend)。小熊时间轴上有 27 个标记，可选对应帧预览。建模脚本重新运行会覆盖对应文件，手改前请另存。
- Godot 使用 [assets](assets/) 的透明动作帧、背景和遮挡层。办公桌、房间与角色是预渲染素材。洗漱过场由短绒小熊的 Blender 场景渲染，保留原有 1.9 秒的播放和交互时序。
- [main.tscn](main.tscn) 提供全屋预览和交互定位点。[game.gd](scripts/game.gd) 管理操作和动作，[life.gd](scripts/life.gd) 管理时间、属性和存档，[world.gd](scripts/world.gd) 绘制场景，[hud.gd](scripts/hud.gd) 绘制界面。
- [运行截图](docs/) 包含 [卧室](docs/flat-start.png)、[办公室](docs/hq-floor.png)、[回家](docs/flat-night.png) 等实机画面。

</details>

<details>
<summary><strong>开发与测试 · 住宅、办公室、街道、店铺和商场</strong></summary>

下面命令里的 `GODOT` 默认是 `/Applications/Godot.app/Contents/MacOS/Godot`。若安装在别处，先执行 `export GODOT=/你的路径/Godot`。

1. 用 `art_src/flat.blend` 预览全屋。只添道具时先找同色系、低面数、拆分部件的家具。换整栋要重新校准镜头、地面坐标、门洞和遮挡。正式游戏不需要实时加载 Blender 场景。
2. 新家具先在 `art_src/flat.py` 或 `art_src/flat_kitchen.py` 安排位置。按平面坐标向右为 x 正向、向下为 y 正向。碰撞范围、交互站位和路线由 `scripts/flat.gd` 提供。图标命中、昼夜层、遮挡和动作在 `scripts/flat_view.gd`。鼠标与键盘统一走 `game.request()`，到位后执行动作。直接用 `interact()` 可能跳过走路。
3. 职业任务、精力、班次由 `scripts/life.gd` 的 SHIFTS 统一配置。新职业还需同步岗位名、底薪、索引范围及菜单行数。街道行人和车辆更新放在 `scripts/traffic.gd`，绘制在 `scripts/world.gd`。
4. 老的独立厨房保留在 `scripts/kitchen_room.gd` 和 `tests/kitchen_film.gd` 供对照。游戏里只有连通住宅。经典版测试请在添加主场景前设置 `game.testing = true`。不要同时运行两份正式游戏。
5. 只有需要重烘住宅时才执行下方第一组命令。脚本会重建 flat.blend，手改前先另存。修改了家具外形后，检查前景遮挡层、图标与碰撞是否仍然对应。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
/Applications/Blender.app/Contents/MacOS/Blender -b -t 5 --python-exit-code 1 -P art_src/flat.py -- day night mask open upgrades
"$GODOT" --headless --path . --script tests/bake_flat.gd
"$GODOT" --headless --path . --import
```

#### 扩展办公室

室内寻路由 `scripts/indoor.gd` 共用。办公室的地面投影、家具碰撞、站位和可选动作在 `scripts/hq.gd`，绘制、同事路线和点击区域在 `scripts/hq_view.gd`。任务次序由 `scripts/life.gd` 的 `office_task()` 决定。让玩家先走到交互点再改状态，沿用 `game.request()`。后续新增部门时一起检查座位、楼层标牌、同事路线和当天职业索引。

`CHECK_IN` 和 `QUEUE_MINUTES` 在 `scripts/life.gd`。电梯厅动画由 `scripts/elevator.gd` 控制，只有乘梯结束时才结算一次时间。更改排队规则后同步测试 08:59、09:00、09:01 和当天工资。

只有重做楼层美术才需要以下命令。它们会重建两份 Blender 工程与图片，请把手改模型先另存。若只改任务、数值或文案，无需重新渲染。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
BLENDER=/Applications/Blender.app/Contents/MacOS/Blender
"$BLENDER" -b -t 5 --python-exit-code 1 -P art_src/hq.py -- office mask lobby opened
"$BLENDER" -b -t 5 --python-exit-code 1 -P art_src/hq_people.py
"$BLENDER" -b -t 5 --python-exit-code 1 -P art_src/hq_walkers.py
"$GODOT" --headless --path . --script tests/bake_hq.gd
"$GODOT" --headless --path . --import
```

#### 扩展街区和同事

- [东区](art_src/district_east.blend) 和 [西区](art_src/district_west.blend) 共用投影和地面坐标，合起来是 5440 × 2970 的固定视角街区。Godot 按需加载预渲染场景。[地铁入口](art_src/metro_gate.blend)、[站台](art_src/metro_platform.blend)、[车厢](art_src/metro_train.blend)、[滑门](art_src/metro_doors.blend) 和 [电动车](art_src/scooter.blend) 是独立工程。
- `scripts/boulevard.gd` 负责街区静态通路、寻路和逐步移动，`traffic.gd` 负责行人、红绿灯和车辆避让。门口与站点要放在能站立的地面上。修改道路时同步检查实际渲染、可通行区域、路口和 `tests/city.gd`。
- 站点与活动集中在 `scripts/transit.gd`。新增活动要配置名字、价格、游戏分钟、五维属性、站位及图标，按需加入 OUTINGS 及 `scripts/city_view.gd` 地图。骑车租金在租车时扣，地铁费在到站时扣。地图按 M，乘车目的地跟随当前站点表。
- `scripts/colleagues.gd` 的 PEOPLE 对应员工头像序号，`bonds` 使用序号的字符串长期存档。原有顺序必须保持，换岗只变工位，不改身份。每日谈话与午餐记录在 flags。共同午餐的路线和老板巡视在 `scripts/hq_view.gd`。
- 重建以下素材会覆盖对应文件，手改过的模型请先另存。正常游玩不需要运行这些命令。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
BLENDER=/Applications/Blender.app/Contents/MacOS/Blender
"$BLENDER" -b --factory-startup -t 4 --python-exit-code 1 -P art_src/street.py -- --district
"$BLENDER" -b --factory-startup -t 4 --python-exit-code 1 -P art_src/street.py -- --district --west
"$BLENDER" -b --factory-startup -t 3 --python-exit-code 1 -P art_src/metro.py
"$BLENDER" -b --factory-startup -t 3 --python-exit-code 1 -P art_src/scooter.py
"$BLENDER" -b --factory-startup -t 3 --python-exit-code 1 -P art_src/hq_walkers.py -- 6
"$GODOT" --headless --path . --import
```

在项目根目录用终端复测。最后两条会短暂打开游戏窗口，另存一份测试存档并在测试结束时清理。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
for test in city colleagues hq flat careers neighbors continuity run shot kitchen
do
    "$GODOT" --headless --path . --script "tests/$test.gd" || break
done
"$GODOT" --path . --resolution 1280x720 --no-focus --audio-driver Dummy --script tests/play.gd -- --bench
"$GODOT" --path . --resolution 1280x720 --no-focus --audio-driver Dummy --script tests/hq_input.gd
```


#### 增加可走动的店铺

- 新商品和书目在 `scripts/shop_catalog.gd`，店内地面、障碍、付款和奖励在 `scripts/shops.gd`。互动先调用 `game.request()`，到站后再处理。书籍编号对应 `Life.library` 的下标值，老书保留原顺序。订单和检票记录按天放在 `flags`，演出中断后可重新入座，无需重付。
- `scripts/shop_view.gd` 按办公室投影画角色与家具按钮。`scripts/companion.gd` 在街道追随已走过的路线，室内和主角共用一张障碍网格，各自寻路。新增家具需同时调整碰撞和站位，并检查两个人都能走到。
- 书店、画室和唱片店对应 `art_src/browsing.py` 与 `browsing_*.blend`，另外七家店对应 `art_src/retail.py` 和 `retail_*.blend`。影院是 `art_src/cinema.blend`，场景、前景座椅和同事背影分别由 `cinema.py` 与 `cinema_people.py` 生成。重跑脚本前另存手改的 Blender 文件。店铺使用 `assets/shops` 和 `assets/staff` 中的预渲染贴图。电影用 `scripts/cinema_show.gd` 实时绘制。
- 在项目根目录运行以下测试。第一项检查交易、碰撞、存档、同行与旧进度，第二项使用真实按钮走完一趟，截图保存在 `docs/shops-*.png`。二者都用测试角色。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --path . --script tests/shop_routes.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 --script tests/stores.gd -- --shots
```


#### 店员、顾客和交接动作

- `scripts/shop_crowd.gd` 管理每位客人的目标、路径和队列。只有队首走到柜台才能开始交易。小熊的队列编号是 −1，真正的付款、收货和用餐奖励仍由 `scripts/shops.gd` 处理。顾客与队列不写进存档。添加店铺时要一起检查货架前、队尾、取货位、离店通道和同行同事的落脚点。
- `scripts/service_view.gd` 配置制服、商品、柜台遮挡和动作时序。店员动作可在 `art_src/shopkeepers.blend` 中查看。重建素材时，在工程根目录用 Blender 后台运行 `art_src/` 下的 `shopkeepers.py`、`shoppers.py`、`counter_goods.py`、`receive.py`、`latte.py`。后两项分别读取已有的 `bear.blend` 和 `food_motion.blend`。接杯和喝咖啡的服装使用原角色同帧的贴图。
- 重建店面时，`retail.py` 和 `browsing.py` 调用 `counter_layers.py`，同时渲染空柜台背景和透明前景。调整机器位置后，在 `service_view.gd` 里核对出液口和杯子轨迹。每个店员姿势占 200 × 220 像素，顾客为 144 × 176 像素。
- 下面的命令使用独立测试角色。第一条让每家店运行 60 秒模拟时间，再检查退队、暂停、余额不足、恢复订单和端杯路线。第二条实际点击咖啡馆的按钮并将截图放入 `docs`。额外传入 `--capture` 可在 `frames` 生成 24 帧每秒的原始画面和同步 WAV。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --path . --script tests/checkout.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 --script tests/cafe.gd -- --shots
```

#### 餐厅和其他店铺的动作

- `scripts/dining.gd` 分配座位并维护点菜单、厨师和托盘。餐厅以服务员放下这桌的菜为准切换到用餐，避免拿固定秒数代替到桌事件。新增餐桌时一起检查 `scripts/shops.gd` 的家具边界、椅子旁站位和送餐通道。
- `scripts/dining_view.gd`、`chef.gd` 和 `diner_people.gd` 负责镜头和交接位置。`scripts/specialty.gd` 根据店铺、商品和服务进度绘制柜台动作。经济和奖励统一在 `scripts/shops.gd` 结算。
- 动作使用 Blender 预渲染图集。厨房源文件为 `art_src/diner_kitchen.blend`。重建时可分别用 Blender 后台运行同目录的 `diner_kitchen.py`、`diner_people.py`、`diner_lounge.py`、`table_bite.py`、`specialty.py`。小熊舀饭动作依赖 `food_motion.blend`。
- 第一个测试会在做菜中途用独立存档模拟重进，验证同事同行、暂停、送餐和单次结算。第二个测试在游戏窗口点击按钮，保存本页的实机截图。去掉 `--tour` 只运行餐厅，追加 `--capture` 可生成原始画面和游戏音效。

```sh
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --path . --script tests/dining.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 --script tests/diner.gd -- --shots --tour
```

#### 维护松果商场

- 商场使用 Blender 制作的固定视角背景。模型为 `art_src/mall_exterior.blend` 和 `art_src/mall_level1.blend` 至 `mall_level3.blend`。背景图在 `assets/mall/`。下列 Blender 命令会重新生成模型和背景，手工修改模型前先另存副本。
- `scripts/mall.gd` 负责各层店门、通道、同伴和换层，`mall_view.gd` 负责投影、导览和乘梯镜头，`mall_crane.gd` 负责爪子动作与落点判定。调整布局时同步修改障碍、互动坐标和点击区。
- 进店沿用 `shops.gd` 的排队和结账逻辑。`Life.flags.mall_floor` 记录店铺的来路，离开商场才清除。每天的印章和奖励标记放在 `flags`，跨天保留的玩偶和照片放在 `souvenirs`。加新活动时要在动作完成后才盖章。

```sh
BLENDER="${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}"
"$BLENDER" -b --factory-startup -t 2 --python-exit-code 1 -P art_src/mall_exterior.py
"$BLENDER" -b --factory-startup -t 2 --python-exit-code 1 -P art_src/mall_interior.py
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --script tests/weekend.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script tests/mall.gd -- --shots
```

</details>

本仓库代码使用 [MIT](LICENSE) 协议。角色「一二」「布布」由抖音作者 @pandayier（黄小B）原创，相关形象与设定权利归原作者所有；本项目是非官方同人作品，角色形象、名称和原作设定不随 MIT 协议授权。完整说明见 [NOTICE](NOTICE)。报问题或交代码见 [CONTRIBUTING.md](CONTRIBUTING.md)。
