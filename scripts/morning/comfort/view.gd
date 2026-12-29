extends "res://scripts/morning/grocery/home_view.gd"
const CareState = preload("res://scripts/morning/comfort/care.gd")
const ART_M := "morning/comfort/"

func nod_frame(c) -> int:
	if CareState.feeling(c)=="easy": return 0
	return roundi(6.*smoothstep(.15,.86,.5+.5*sin(c.elapsed*1.93)))

func partner(c,night:bool) -> void:
	if c.can_sit() and not c.stepping and not c.lead_bubu and CareState.feeling(c)!="easy":
		var feet := screen(c.bubu)
		c.shadow(feet,92,23,.47)
		c.image_at(ART_M+"gate%02d"%nod_frame(c),feet+Vector2(0,sin(c.elapsed*2.)),FRAME,FOOT,c.room_pos.x>c.bubu.x,0,WARM if night else Color.WHITE)
	else: super.partner(c,night)

func header(c) -> void:
	if c.breakfast.arrival=="care":
		banner(c,"一起","去沙发坐坐  ·  Esc 取消","heart")
		return
	if c.life.place=="home" and c.note_time>0 and c.note.begins_with("布布：") and not CareState.memory(c.life,1).is_empty() and c.phase==c.Phase.FREE:
		banner(c,"布布",c.note.trim_prefix("布布："),"heart")
		return
	super.header(c)

func bedside_line(c) -> String:
	var m := CareState.memory(c.life)
	if m.is_empty() or hug_again: return super.bedside_line(c)
	if m.close: return "刚才在沙发上差点睡着啦。晚安。"
	if m.heard: return "谢谢你，听我说了那么久。"
	if m.water: return "杯子我明早洗。你也早点睡吧。"
	return "谢谢你安安静静陪着我。"

func care_scene(c) -> void:
	var state = c.care
	var t:float = state.age
	var outside:bool = state.scene in ["gate","going"]
	var point:Vector2 = c.life.position-Vector2(c.camera_x-63,c.camera_y+89) if outside else COUCH_CENTER
	var focus := smoothstep(0.,.76 if outside else 1.22,t)
	if state.scene=="going": focus = 1.-smoothstep(0,.72,t)
	elif state.scene=="rise": focus = 1.-smoothstep(.61,2.12,t)
	elif state.scene not in ["gate","sit"]: focus = 1.
	var zoom := 1.+(1.18 if outside else 2.45)*focus
	var target := Vector2(640,300 if outside else 279)
	var offset := (target-point)*focus+point*(1.-zoom)
	c.lens = Transform2D(0,Vector2.ONE*zoom,0,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
	c.local_frame()
	if outside:
		c.street()
	else:
		var night := night_light(c.life)
		backdrop(c,night)
		decorate(c,night,false)
		kitchen(c,night)
		guest(c)
		var landing:float = 2.12-t if state.scene=="rise" else (t if state.scene=="sit" else 3.)
		if landing<1.14: sofa_pose(c,landing)
		else: seated(c,state,WARM if night else Color.WHITE)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

func seated(c,s,tint:Color) -> void:
	var t:float = s.age
	var pose_key := "notice"
	var f := 8.
	var drink := false
	match s.scene:
		"sit": f = 8.*smoothstep(1.14,1.94,t)
		"listen": f = 8.-3.*smoothstep(.15,1.4,t)
		"offer","sip":
			pose_key = "pass"
			drink = true
			f = 0.
			if s.scene=="sip":
				f = 14.*smoothstep(.06,1.51,t)+4.*smoothstep(1.62,2.08,t)-4.*smoothstep(2.69,3.22,t)
		"cover":
			if s.water and t<.58:
				pose_key = "pass"
				f = 14.*(1.-smoothstep(0.,.58,t))
			else:
				pose_key = "wrap"
				f = 11.*smoothstep(.58 if s.water else 0.,1.68,t)
		"rest":
			pose_key = "rest" if s.close else "quiet"
			f = (10. if s.close else 5.)*smoothstep(0.,1.18,t)
		"rise":
			if t<.57:
				pose_key = "rest" if s.close else "quiet"
				f = (10. if s.close else 5.)*(1.-smoothstep(0.,.57,t))
			else:
				pose_key = "wrap"
				f = 11.*(1.-smoothstep(.57,1.,t))
	if pose_key=="notice" and s.mood=="easy": f = minf(f,4.)
	var breath := sin(c.elapsed*2.28)*.94
	c.shadow(COUCH_CENTER+Vector2(0,49),212,43,.52)
	c.local_frame(COUCH_CENTER+Vector2(0,breath),.036)
	var height := FRAME*352./288.
	c.draw_texture_rect(c.tex(ART_M+pose_key+"%02d"%roundi(f)),Rect2(-FRAME,-height*.5,2*FRAME,height),false,tint)
	c.local_frame()
	if drink and f<1.: steam(c,COUCH_CENTER+Vector2(18,17),c.elapsed,1.,3,16)
	if s.scene=="rest" and s.close and t>1.12:
		c.icon("heart",COUCH_CENTER+Vector2(0,-58+breath*1.4),.68*smoothstep(1.12,1.57,t))

func care_controls(c) -> void:
	var s = c.care
	if s.scene in ["rise","going"]: return
	var at_gate:bool = s.scene=="gate"
	var context := "公司门口" if at_gate else "客厅"
	if s.scene=="rest": context = "靠一会儿" if s.close else "静静陪伴"
	# Leave space between their ears for the heart as they settle together.
	var center := 640. if at_gate else 181.
	c.box(Rect2(center-149,22,298,48),24,Color("163d41f2"),Color("f4dcac"),1.5)
	c.text_at("周四   "+c.life.clock()+"    ·    "+context,Vector2(center,46),19,c.CREAM)
	c.cta(Rect2(1060,24,190,44),"Esc  回到街上" if at_gate else "Esc  取消休息","care_exit","",true,17)
	var lines:Array = s.lines(c)
	var choices:Array = s.options()
	if lines[1]!="":
		var y := 543 if choices.size()>0 else 594
		c.paper(Rect2(164,y,952,132 if choices.size()>0 else 88),25)
		c.flat.portrait(c,lines[0]=="布布",Vector2(224,y+43),28)
		c.text_at(lines[0],Vector2(295,y+43),20,c.TEAL)
		c.text_at(lines[1],Vector2(698,y+43),22)
	if choices.is_empty(): return
	if s.scene=="offer": c.hit(Rect2(645,306,130,126),"care_pass")
	var width := 250. if choices.size()>1 else 306.
	for j in choices.size():
		var x := 640.-width*.5+(width+18.)*(j-.5*(choices.size()-1))
		var id:String = choices[j]
		var label:String = CareState.LABELS[id]
		if id=="care_done": label = "一起休息 20 分钟"
		c.cta(Rect2(x,618,width,48),label,id,str(j+1) if choices.size()>1 else "E",j>0,19)
