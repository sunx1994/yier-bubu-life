extends "res://scripts/phone_view.gd"
## Keep the original invitation, reply and calendar views and their hit targets.
const Catalog = preload("res://scripts/bear3d_lab/life/catalog.gd")
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
const APPS := ["chat","calendar","plans","map","closet"]
const TITLES := ["聊天","日历","双熊安排","街区地图","衣柜"]
const PLAN_KEYS := [KEY_1,KEY_2,KEY_O,KEY_3,KEY_G]
const MARKS := ["office","mall","bridge","cafe","cloth","home"]

func key(c,k: Key) -> void:
	if page == "map" and k in [KEY_1,KEY_2,KEY_3]:
		command(c,"go_"+["cafe","cloth","mall"][k-KEY_1])
	elif page == "home" and k >= KEY_3 and k <= KEY_5:
		command(c,"phone_"+APPS[k-KEY_1])
	elif page == "plans" and k in PLAN_KEYS:
		command(c,"plan_"+str(PLAN_KEYS.find(k)))
	elif page == "closet" and k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
		command(c,"wear_"+str(k-KEY_1))
	else:
		super.key(c,k)

func command(c,id: String) -> void:
	if page == "home" and id in ["phone_plans","phone_map","phone_closet"]:
		navigate(id.trim_prefix("phone_"))
	elif page == "map" and id in ["go_cafe","go_cloth","go_mall"]:
		var d = c.district.day_state
		if d.inside or d.mounted or d.lead_id != "yier": return
		d.guide_to(id.trim_prefix("go_"))
		super.command(c,"phone_close")
	elif page == "plans" and id.begins_with("plan_"):
		c.plan(PLAN_KEYS[int(id.trim_prefix("plan_"))])
	elif page == "closet" and id.begins_with("wear_"):
		if c.district.riders:
			c.district.day_state.announce("停车后再换装或存档")
			return
		var index := int(id.trim_prefix("wear_"))
		if index == 4:
			_couple(c)
		else:
			c.change_clothes(index)
	else:
		super.command(c,id)
		return
	c.buttons.clear()
	c.queue_redraw()
	c.play_cue("tap")

func _couple(c) -> void:
	var s = c.district
	var ypack: bool = s.yier.slot_on("Pack")
	var bpack: bool = s.bubu.slot_on("Pack")
	var couple: bool = s.yier.slot_on("Top") and s.bubu.slot_on("Top") and s.bubu.stars_on
	s.yier.set_outfit(true)
	s.bubu.set_outfit(true)
	s.bubu.set_stars(not couple)
	s.yier.set_slot("Pack",ypack)
	s.bubu.set_slot("Pack",bpack)

func tile(c, rect: Rect2, id: String, title: String, selected := false) -> void:
	var hot: bool = c.hit(rect,id)
	c.box(rect,17,Color("ffedc0") if hot else MINT if selected else PAPER,RULE,2)
	c.text_at(title,rect.get_center(),18,GREEN if selected else c.INK)

func _bubu_line(c) -> String:
	var d = c.district.day_state
	if d.bubu.order_id != "":
		return "布布  ·  在途 %s" % Catalog.order(d.bubu.order_id).get("item","外卖")
	if d.meet_at >= 0:
		return "布布  ·  %s 接下班" % c.life.clock(c.off_time())
	if d.together:
		return "布布  ·  与一二同行"
	match d.bubu.activity:
		"stroll":
			return "布布  ·  去" + str(Catalog.PLACES.get(d.bubu.leisure,""))
		"break":
			return "布布  ·  休息"
		_:
			return "布布  ·  自由活动"

func home(c) -> void:
	c.box(Rect2(430,184,420,128),25,MINT)
	c.text_at("第 %d 天   ·   %s" % [c.life.day,c.life.job_name()],Vector2(456,218),22,GREEN,0)
	c.text_at("今天休息" if c.life.weekend() else "下班  " + c.life.clock(c.off_time()),Vector2(456,250),17,MUTED,0)
	c.text_at(_bubu_line(c),Vector2(456,280),16,GREEN,0)
	c.bear_frame("bear/sit",Vector2(778,287),111)
	for i in APPS.size():
		var area := Rect2(430+216*(i%2),328+90*(i/2),420 if i==4 else 204,74)
		tile(c,area,"phone_"+APPS[i],"%d    %s" % [i+1,TITLES[i]],i == 2)
	if Phone.unread(c.life):
		badge(c,Vector2(610,344))

func draw(c) -> void:
	super.draw(c)
	var s = c.district
	var d = s.day_state
	match page:
		"plans":
			c.text_at("双熊安排",Vector2(640,202),22,GREEN)
			c.text_at(d.event,Vector2(640,232),15,MUTED)
			c.text_at("一二 %d 金币   ·   布布 %d 熊币" % [c.life.coins,d.bubu.income],Vector2(640,255),15,GREEN)
			var item: Dictionary = s.selected_order()
			var order_line := "2   今日已送达，明天再接"
			if d.bubu.order_id != "":
				order_line = "2   在途 %s  ·  不可改预览结算" % Catalog.order(d.bubu.order_id).get("item","外卖")
			elif d.bubu.paid_day != d.day():
				order_line = "2   布布接单 · %s  +%d" % [item.item,item.fee]
			var lines := ["1   导航到"+Catalog.PLACES[c.portal()],order_line,
				"O   预览下一单","3   取消接人" if d.meet_at >= 0 else "3   约布布 "+c.life.clock(c.off_time())+" 接下班","G   分开活动" if d.together else "G   一起走"]
			for i in lines.size():
				tile(c,Rect2(438,273+i*62,404,52),"plan_"+str(i),lines[i],i==0)
		"closet":
			c.text_at("双熊衣柜",Vector2(640,202),23,GREEN)
			for i in 4:
				var actor = s.yier if i < 2 else s.bubu
				var on: bool = actor.slot_on("Top" if i%2==0 else "Pack")
				var label := ("一二" if i<2 else "布布") + (" · 日常装" if i%2==0 else " · 背包")
				tile(c,Rect2(446,232+58*i,388,50),"wear_"+str(i),"%d   %s     %s" % [i+1,label,"穿戴中" if on else "未穿戴"],on)
			var couple: bool = s.yier.slot_on("Top") and s.bubu.slot_on("Top") and s.bubu.stars_on
			tile(c,Rect2(446,464,388,50),"wear_4","5   情侣装     %s" % ("穿戴中" if couple else "未穿戴"),couple)
			c.text_at("室内沿用一二外套图层   ·   换装不改另一只背包" if not s.riders else "骑车中请先停车再换装或存档",Vector2(640,545),16,MUTED)
			if d.inside:
				c.text_at("一二在室内，布布仍在街上",Vector2(640,572),16,GREEN)
		"map":
			c.text_at("滨河街区   ·   北",Vector2(640,202),22,GREEN)
			c.box(Rect2(433,237,414,280),22,MINT)
			c.draw_line(Vector2(633,348),Vector2(750,348),Color("8ed7df"),26)
			c.draw_line(Vector2(684,258),Vector2(684,492),PAPER,36)
			for id in MARKS:
				var at: Vector3 = Doors.SPOTS[id] if Doors.SPOTS.has(id) else s.world.get_location(id).position
				var y := 376.0+at.z*9.25
				var here: bool = (id==c.portal()) or (id=="mall" and c.life.place=="mall") or (id=="cloth" and c.life.flags.get("shop")=="cloth")
				c.text_at(Doors.title(id) if Doors.title(id)!="" else Catalog.PLACES.get(id,id),Vector2(520,y),17,GREEN if here else MUTED)
				c.draw_line(Vector2(588,y),Vector2(680,y),Color("b5ccbf"),2)
				if Doors.SPOTS.has(id):
					c.disk(Vector2(684+at.x*9.25,y),5,Color("d9885f"),c.INK,1)
			var points := [d.yier.pos,d.bubu.pos,s.drive.center]
			for i in points.size():
				var p: Vector3 = points[i]
				c.disk(Vector2(684+p.x*9.25,376+p.z*9.25),7,[Color.WHITE,Color("a96339"),GREEN][i],c.INK,2)
			c.text_at("白 · 一二     棕 · 布布     绿 · 电动车",Vector2(640,540),16,MUTED)
			if not d.inside and not d.mounted and d.lead_id == "yier":
				for i in 3:
					tile(c,Rect2(436+i*138,557,130,40),"go_"+["cafe","cloth","mall"][i],["1 咖啡店","2 服装店","3 商场"][i])
			else:
				c.text_at("商场内 M 为楼层导览" if c.life.place=="mall" else "切至一二在街上步行，可选店铺导航",Vector2(640,576),15,GREEN)
		"calendar":
			c.text_at(_bubu_line(c)+"   ·   一二 "+("休息日" if c.life.weekend() else c.life.clock(c.off_time())+" 下班"),Vector2(640,598),15,GREEN)
