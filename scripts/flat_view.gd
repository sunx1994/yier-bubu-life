extends "res://scripts/flat.gd"

const Mask = preload("res://scripts/flat_regions.gd")
const DEPTHS := [3.36,5.72,6.3,4.12,6.02,7.7,5.78,2.98,4.54,7.38,7.41]
const ATLAS_SCALE := 1.4
const SIZE := 126.0
const UPGRADES := {"sofa":Rect2(538,277,204,111),"lease":Rect2(1103,119,80,100),
	"plant":Rect2(475,112,78,154),"kitchen":Rect2(375,126,42,61),
	"shelf":Rect2(792,329,140,145),"lamp":Rect2(813,218,89,146)}
# Visible furniture hit areas, marker anchor, icon.
const PICKS := {
	"fridge":[Rect2(159,83,84,139),Vector2(195,111),"food"],
	"prep":[Rect2(306,137,88,76),Vector2(352,132),"food"],
	"stove":[Rect2(395,140,86,93),Vector2(443,128),"food"],
	"meal":[Rect2(209,241,176,73),Vector2(286,227),"food"],
	"wash":[Rect2(222,315,118,124),Vector2(279,341),"clean"],
	"bath":[Rect2(113,365,109,129),Vector2(156,360),"clean"],
	"out":[Rect2(528,108,96,149),Vector2(576,144),"left"],
	"event":[Rect2(653,184,160,78),Vector2(723,180),"social"],
	"sleep":[Rect2(883,219,272,161),Vector2(1046,220),"moon"],
	"play":[Rect2(950,391,175,90),Vector2(1030,388),"heart"],
	"visit":[Rect2(552,399,138,52),Vector2(630,423),"social"],
	"relax":[Rect2(533,272,214,124),Vector2(638,291),"energy"],
	"read":[Rect2(802,357,108,108),Vector2(849,355),"book"],
}

func patch(c, key: String, rect: Rect2, tint: Color) -> void:
	c.draw_texture_rect_region(c.tex("flat/"+key),rect,Rect2(rect.position*ATLAS_SCALE,rect.size*ATLAS_SCALE),tint)

func furnishing(c,id:String,night:bool,swapped:bool) -> void:
	var light := Color("d3b4a4") if night else Color.WHITE
	var slot := furniture_spot(id,swapped)
	var delta := Vector2.ZERO
	if slot!=id: delta = Vector2(342,97) if slot=="lamp" else Vector2(-342,-97)
	var r:Rect2 = UPGRADES[id]
	c.draw_texture_rect_region(c.tex("flat/upgrades"),Rect2(r.position+delta,r.size),Rect2(r.position*ATLAS_SCALE,r.size*ATLAS_SCALE),light)
	if id=="lamp" and night:
		c.draw_texture_rect(c.shade_tex,Rect2(Vector2(761,186)+delta,Vector2(190,196)),false,Color("ffbd485c"))

func depth_line(id:String,swapped:bool) -> float:
	return {"shelf":5.40,"sofa":4.12,"lamp":3.45}.get(furniture_spot(id,swapped),-1.0)

func furniture_ids(l) -> Array:
	return UPGRADES.keys().filter(func(id): return l.get(id))

func decorate(c, night: bool, front: bool) -> void:
	var swapped := swapped_spots(c.life)
	for id in furniture_ids(c.life):
		var line := depth_line(id,swapped)
		if front != (c.room_pos.y<line): continue
		furnishing(c,id,night,swapped)

func foreground(c, base: String) -> void:
	for i in Mask.ITEMS.size():
		if c.room_pos.y>=DEPTHS[i] or (i==7 and c.animation in ["wake","sleep","snooze"]): continue
		var layer: Array=Mask.ITEMS[i]
		var r: Rect2=layer[0]
		c.draw_texture_rect_region(c.tex(base+"_front"),Rect2(r.position/ATLAS_SCALE,r.size/ATLAS_SCALE),Rect2(layer[1],r.size))

func fried_egg(c, p: Vector2, size: float) -> void:
	for i in 5:
		c.draw_circle(p+Vector2(cos(i*TAU/5.0),sin(i*TAU/5.0)*.65)*size*.46,size*.56,Color("ffefcb"))
	c.disk(p+Vector2(1,-1),size*.43,Color("ffbf33"),Color("e39835"),1)

func kitchen(c, night: bool) -> void:
	if door_open:
		patch(c,"fridge",Rect2(160,79,86,146),Color("e4c7b6") if night else Color.WHITE)
		c.box(Rect2(151,103,13,119),5,Color("a3d5c1"),Color("598c81"),1.8)
	var step := ingredient(c.life)
	if step=="board" and c.animation!="stove":
		c.disk(screen(Vector2(3.07,.67),1.12),6.5,Color("fff8e4"),Color("bd8459"),1.3)
	if c.animation=="stove":
		var q := screen(Vector2(4.34,.63),1.21)
		var t: float = 1.0-c.timer/c.duration
		c.draw_circle(q,19,Color(1.0,.66,.2,.26+.14*sin(c.elapsed*23)))
		fried_egg(c,q+Vector2(0,-29*sin(PI*clampf((t-.34)/.35,0,1))),13)
		for i in 4:
			var a := fmod(t*3+i*.25,1.0)
			c.draw_arc(q+Vector2(-12+i*8.0+3*sin(7*a),-13-26*a),4,-2.6,1.4,9,Color(1,1,1,1-a),2,true)
	if step=="plate" and c.animation not in ["cook","breakfast"]:
		var bowl := screen(Vector2(2.89,3.37),.92)
		c.disk(bowl,15,Color("db8055"),Color("ad5034"),1.3)
		c.disk(bowl-Vector2(0,5),14,Color("f8ca73"),Color("ffe9c1"),2)
		fried_egg(c,bowl-Vector2(0,6),9)

func avatar(c, night: bool) -> void:
	var anchor := screen(c.room_pos)
	var tone := Color("edc9b9") if night else Color.WHITE
	var at_bed: bool = c.life.place in ["bed","report"] or c.animation in ["wake","sleep","snooze"]
	if at_bed:
		var pose: Sprite2D = c.get_node("BedroomLayout/SleepPose")
		if c.animation in ["wake","sleep","snooze"]:
			c.acting.bed_action(c,c.animation,1.0-c.timer/c.duration,pose,screen(START),anchor)
		else:
			c.shadow(pose.position+Vector2(0,-18),158,51,.47)
			c.bear_frame("bear/sleep",pose.position+Vector2(0,1.3*sin(c.elapsed*2)),pose.scale.x*320,.9375,false,pose.rotation,tone)
			for i in 3:
				var u := fmod(c.elapsed*.42+i/3.,1.)
				var p := pose.position+Vector2(55+u*23,-95-u*53)
				var fade := sin(u*PI)
				c.text_at("Z",p+Vector2(1,2),18,Color(0.16,.16,.2,fade),1,true)
				c.text_at("Z",p,18,Color(1,.99,.86,fade),1,true)
		return
	var flip: bool=c.facing_right
	var side := SIZE
	var action: String=c.animation
	var mode := "bear/front_blink" if c.blinking() else "bear/front"
	var bob := 1.16*sin(c.elapsed*3.2)
	if action=="stove" or (door_open and not c.walking):
		mode="bear/back"
		flip=false
		bob=-2.4*absf(sin(c.elapsed*8)) if not door_open else bob
		if action=="stove":
			var t: float = c.timer/c.duration
			anchor.x -= 34*smoothstep(.0,.15,t)*smoothstep(.0,.15,1-t)
	elif action!="" and c.CLIPS.has(action):
		mode=c.motion_key(action)
		flip=action=="visit"
		var sit := smoothstep(0,.2,1-c.timer/c.duration)*smoothstep(0,.2,c.timer/c.duration)
		if action=="relax":
			anchor=anchor.lerp(screen(Vector2(8.7,4.26),.66),sit)
		elif action=="bath":
			anchor=anchor.lerp(Vector2(163,444),sit)
	elif c.walking:
		var phase := int(c.step_phase)%8
		if c.vertical==0:
			mode="motion/stride/%02d"%phase
		else:
			mode=("bear/down" if c.vertical>0 else "bear/back")+str(phase/2)
			flip=false
		bob=-2.6*absf(sin(c.step_phase*PI/4))
	c.shadow(anchor+Vector2(0,-2),89,22,.48)
	c.bear_frame(mode,anchor+Vector2(0,bob),side,.9375,flip,0,tone)
	if action=="read":
		var page := anchor+Vector2(0,bob-32)
		c.icon("book",page,1.28)
		c.draw_line(page+Vector2(0,-10),page+Vector2(11*cos(c.elapsed*6),-13),Color("fff5d9"),3,true)
	if action=="bath":
		for i in 11:
			var u:=fmod(i*.371+c.elapsed*.65,1.)
			var center:=anchor+Vector2(32*sin(i*4+u),-8-u*u*68)
			c.disk(center,3+6*(1-u),Color(.88,.98,1,.85-u*.78),Color(1,1,1,1-u),1.2)
	if ingredient(c.life)=="hand" and action=="":
		var p := anchor+Vector2(25 if flip else -25,-30+bob)
		c.disk(p,7,Color("fff6df"),Color("b78051"),1.5)

func guest(c) -> void:
	if c.life.place!="night" or (c.animation!="visit" and not c.life.flags.has("visit")): return
	var t := smoothstep(.0,1.3,guest_time)
	var p := screen(DOOR.lerp(Vector2(6,3.31),t))
	c.shadow(p,50,13,.4)
	var frame := int(guest_time*9)%8 if t<1 else 2
	var art := "town/pal2_%d"%frame if t<1 else "town/pal2"
	c.image_at(art,p+Vector2(0,sin(c.elapsed*4)),113,.91,c.room_pos.x>6)
	if guest_time<2.2: c.icon("heart",p+Vector2(0,-101),.84)

func marker(_c,id:String) -> Vector2:
	return PICKS["meal" if id in ["breakfast","cook","dinner"] else id][1]

func pick_area(_id:String,r:Rect2) -> Rect2:
	return r

func actions(c) -> void:
	if c.timer>0 or c.paused or c.life.panel!="": return
	if c.life.place=="bed":
		c.hit(Rect2(875,183,291,209),"wake")
		c.chip(Vector2(984,176),"wake","起床","clock",true)
		if not c.life.flags.has("snooze"): c.chip(Vector2(1040,398),"snooze","再睡半小时","moon")
		return
	if c.life.place not in ["home","night"]: return
	if c.room_dest.x>=0:
		var goal := screen(c.room_dest)
		c.draw_arc(goal,10+2*sin(c.elapsed*6),0,TAU,24,Color("fff0c5"),2,true)
		c.draw_circle(goal,4,c.GOLD)
	var label := ""
	var hover_at := Vector2.ZERO
	var main := primary(c)
	for id in options(c.life):
		var cfg: Array = PICKS["meal" if id in ["breakfast","cook","dinner"] else id]
		var at: Vector2 = marker(c,id)
		var hot: bool=c.hit(pick_area(id,cfg[0]),id)
		hot=c.hit(Rect2(at-Vector2(21,21),Vector2(42,42)),id) or hot
		if hot:
			label=caption(id,c.life)
			if label=="": label=c.LABEL.get(id,id)
			hover_at=at
		var active: bool=id==main
		if active: at.y+=2*sin(c.elapsed*3.7)
		if id=="fridge" and door_open: continue
		if not hot and screen(c.room_pos).distance_to(at+Vector2(0,54))<50: continue
		var radius := 18.0 if active or hot else 14.0
		c.disk(at+Vector2(1,3),radius+1,Color("663c2877"),Color("663c2833"),1)
		c.disk(at,radius,Color("ffca69") if active or hot else Color("fff8e8f5"),c.INK,1.8)
		c.icon(cfg[2],at,.75 if active or hot else .61)
	if label!="":
		var w:float=c.face.get_string_size(label,0,-1,17).x+27
		var p := hover_at-Vector2(0,40)
		c.box(Rect2(p-Vector2(w/2,17),Vector2(w,34)),16,c.CREAM,c.INK,1.8,2)
		c.text_at(label,p,17)

func draw(c) -> void:
	var night: bool=c.life.place in ["night","report"]
	var base := "flat/night" if night else "flat/day"
	c.draw_texture_rect(c.tex(base),c.SCREEN,false)
	decorate(c,night,false)
	kitchen(c,night)
	guest(c)
	avatar(c,night)
	foreground(c,base)
	decorate(c,night,true)
	actions(c)

func header(c) -> void:
	var here := room(c.room_pos)
	var tip := "点家具互动，或用方向键走动"
	if c.life.place=="bed": here="卧室"; tip="周末不用上班，去松果商场集章吧" if c.life.weekend() else "新的一天，从伸个懒腰开始"
	elif c.animation=="stove": tip="滋啦……翻一面就好了"
	elif c.animation in ["cook","breakfast"] and ingredient(c.life)=="plate": tip="面汤还烫，先吹一吹"
	elif c.animation=="bath": tip="水温刚刚好"
	elif c.animation=="relax": tip="沙发上打个盹"
	elif c.animation=="read": tip="再看一页就好"
	elif c.note_time>0 and c.note!="": tip=c.note
	elif c.room_action!="":
		var goal := room(spot_for(c.room_action))
		tip="正在走向"+goal if goal!=here else "正在走过去"
	elif ingredient(c.life)=="hand": tip="手里有鸡蛋，去砧板备菜"
	elif ingredient(c.life)=="board": tip="备好菜了，去灶台煎蛋"
	elif ingredient(c.life)=="plate": tip="煎蛋面好了，去餐桌吃吧"
	elif c.life.place=="home" and c.life.flags.has("wash") and c.life.weekend(): tip="今天休息，出门后按 M 选松果商场"
	elif c.life.place=="home" and c.life.flags.has("wash"): tip="9 点前到公司，记得吃早餐" if not c.life.flags.has("breakfast") else "准备好了，从玄关出门"
	elif c.life.place=="night" and not c.life.flags.has("cook") and not c.life.flags.has("dinner"): tip="打开冰箱做晚饭，或点餐桌直接吃"
	var w := clampf(c.face.get_string_size(tip,0,-1,17).x+148,284,629)
	c.box(Rect2(640-w/2,20,w,47),23,Color("142d40de"),Color("f5d8a774"),1.5)
	c.icon("home",Vector2(669-w/2,43),.84)
	c.text_at(here,Vector2(714-w/2,43),18,Color("ffdb94"))
	c.stroke([Vector2(751-w/2,31),Vector2(751-w/2,56)],Color("fff1d770"),1.1)
	c.text_at(tip,Vector2(696,43),17,c.CREAM)
