extends "res://scripts/morning/motor/home.gd"
## Yier's location and pending work stay live. Bubu borrows the existing flat grid.
const AT_HOME := {"meal":"吃早餐","pet":"照顾宠物","garden":"浇菜","look":"换衣服","meet":"约下班","out":"出门接单"}
const SHORTCUT := [KEY_1,KEY_2,KEY_3,KEY_I,KEY_P,KEY_E]
var solo_path := Indoor.new()
var solo_task := ""
var solo_age := 0.
var solo_chat := false

func solo_busy() -> bool:
	return solo_task!="" or stepping or solo_chat

func clear_solo() -> void:
	solo_path.clear()
	solo_task = ""
	stepping = false
	solo_chat = false
	solo_age = 0.

func alone() -> bool:
	return life.flags.get("solo_focus",false)==true

func can_visit() -> bool:
	if shift.active or life.weekend() or breakfast.accompanied or paused or phone.page!="" or life.panel!="": return false
	if ride or stroll or crossing!="" or waiting or curtain>0. or (timer>0 and animation!="work"): return false
	if life.place=="office": return true
	return life.place=="street" and not City.bikes(life) and store.pal.who(life)<0 and not Traffic.in_road(life.position.y)

func solo_switch() -> void:
	if not can_visit(): return
	if not alone() and (room_dest.x>=0 or has_route):
		message("等一二走到目的地再切换吧。")
		return
	clear_solo()
	buttons.clear()
	if alone():
		life.flags.erase("solo_focus")
	else:
		flat.setup(life)
		if not flat.can_stand(bubu): bubu = Vector2(flat.nearest(SOFA))/flat.GRID
		life.flags.solo_focus = true
		message("一二，我在家呢。出门前先做点什么？",3.)
	play_cue("pop")

func commit(id:String) -> void:
	var shared := breakfast.sharing
	var walking_together := life.place=="store" and breakfast.accompanied
	super.commit(id)
	if walking_together and life.place=="store": breakfast.accompanied = true
	if shared and id=="breakfast": life.flags.bubu_ate = true
	if id=="lift" and can_visit(): message("布布还在家，按 Tab 看看她在做什么。",4.)

func walk_room(delta:float,input_dir:=Vector2.ZERO) -> void:
	if not alone(): super.walk_room(delta,input_dir)

func walk(delta:float,input_dir:=Vector2.ZERO) -> void:
	if not alone(): super.walk(delta,input_dir)

func solo_command(cmd:String) -> void:
	if cmd=="tab": solo_switch(); return
	if cmd=="meet":
		solo_chat = not solo_chat
		buttons.clear()
		return
	if solo_chat:
		if cmd=="out":
			life.flags.solo_meet = not life.flags.get("solo_meet",false)
			solo_chat = false
			message("出门后到公司门口等一二。" if life.flags.solo_meet else "好，今天各自回家。")
			play_cue("bell")
		return
	if cmd=="pet" and not companion:
		message("还没领养小家伙，等一二回家再一起看看吧。")
		return
	var goals := {"meal":Breakfast.LEFT_CHAIR,"look":Flat.START,"out":Flat.DOOR,
		"garden":Flat.SPOTS.event,"pet":companion.feet if companion else SOFA}
	if cmd not in goals: return
	solo_path.grid = flat.grid
	if solo_path.plan(bubu,goals[cmd]):
		if cmd=="pet": companion.wait = 5.
		solo_task = cmd
		solo_age = 0.
		message("布布要去"+AT_HOME[cmd]+"。")
	else: message("这里走不过去，换个位置试试。")

func solo_finish(cmd:String) -> void:
	match cmd:
		"meal":
			if life.flags.get("bubu_ate",false):
				message("已经吃饱啦，留点肚子吃午饭吧。")
				return
			life.flags.bubu_ate = true
			breakfast.needs[0] = mini(100,breakfast.needs[0]+45)
			breakfast.needs[1] = mini(100,breakfast.needs[1]+5)
			message("热乎乎的早餐，布布吃饱啦！")
		"look":
			var wardrobe := Looks.new(life)
			wardrobe.who = 1
			var list := wardrobe.choices()
			var pick:int = list[(list.find(wardrobe.selected())+1)%list.size()]
			wardrobe.choose(pick)
			wardrobe.save(life)
			message("试试这套「"+Looks.LABELS[0][pick]+"」。再按 I 换一套。")
		"pet":
			var pet := Family.new(life)
			pet.command(life,"sleep" if pet.action=="sleep" else "pet" if pet.fed(life.day) else "eat")
			message(pet.line)
		"garden":
			var plot := Garden.new(life)
			for i in 3:
				if plot.level(i)==1:
					plot.selected = i
					plot.command(self,"go")
					message("给"+Garden.CROPS[i]+"浇过水了，明天一起看吧。")
					return
			message("没有需要浇水的种子啦，等一二回来一起种吧。")
		"out":
			life.flags.erase("solo_focus")
			life.flags.solo_dispatch = true
			shift.active = true
			shift.brown = true
			shift.feet = Shift.GATE
			if life.flags.get("solo_meet",false): shift.command(self,"pair_meet")
			shift.say("到公司门口啦！可以接单，也能按 Tab 切回一二。")
			buttons.clear()

func solo_tick(dt:float) -> void:
	var old := bubu
	var input := axes()
	if input!=Vector2.ZERO and not solo_chat:
		clear_solo()
		bubu = flat.manual(old,input,dt)
	elif solo_task!="" and not solo_chat:
		bubu = solo_path.advance(old,dt)
		if solo_path.cursor>=solo_path.route.size():
			if solo_task=="walk":
				clear_solo()
				return
			solo_age += dt
			if solo_age> (2.3 if solo_task=="meal" else .65):
				var cmd := solo_task
				clear_solo()
				solo_finish(cmd)
				play_cue("done")
	var diff := Flat.screen(bubu)-Flat.screen(old)
	stepping = diff.length()>.01
	if stepping:
		right = diff.x>0
		direction = int(signf(diff.y)) if absf(diff.y)>absf(diff.x) else 0
		stride += diff.length()/10.

func _process(delta:float) -> void:
	super._process(delta)
	if not paused and alone(): solo_tick(minf(delta,.08))

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	var id := button_id(e.position) if tap else ""
	if not paused and life.panel in ["duo_bill","duo_table"]:
		if press: store.dinner.key(self,e.keycode)
		elif tap: store.dinner.command(self,id)
		return
	if can_visit() and ((press and e.keycode==KEY_TAB) or id=="solo_tab"):
		solo_switch()
		return
	if alone() and not paused:
		if press:
			if e.keycode==KEY_ESCAPE and solo_chat: solo_chat = false
			elif e.keycode in [KEY_ESCAPE,KEY_PAUSE]: interact("pause")
			elif e.keycode in [KEY_F2,KEY_F3]: use_slot(e.keycode==KEY_F3)
			elif e.keycode in SHORTCUT: solo_command(AT_HOME.keys()[SHORTCUT.find(e.keycode)])
		elif tap:
			if id=="pause": interact("pause")
			elif id.begins_with("solo_"): solo_command(id.trim_prefix("solo_"))
			elif not solo_chat:
				var point := flat.click_floor(e.position)
				if point!=Vector2.INF:
					solo_path.grid = flat.grid
					if solo_path.plan(bubu,point): solo_task = "walk"
		return
	super._input(e)

func draw_ui() -> void:
	super.draw_ui()
	if can_visit() and not alone():
		var r := Notebook.free_spot(self,Rect2(32,491,186,45))
		if r.has_area(): house_button(r,"solo_tab","切到布布","Tab")

func _draw() -> void:
	if life.panel in ["duo_bill","duo_table"]:
		daily.sync(self)
		buttons.clear()
		store.dinner.draw(self)
		return
	if not alone():
		super._draw()
		return
	daily.sync(self)
	buttons.clear()
	flat.setup(life)
	if flat.expanded: house_view(true)
	flat.backdrop(self,false)
	flat.decorate(self,false,false)
	flat.kitchen(self,false)
	draw_companion("flat/day",false)
	if solo_task=="meal" and solo_age>0. and not life.flags.get("bubu_ate",false):
		var pos := Flat.screen(bubu)
		image_at("morning/breakfast/bubu"+str(roundi(4.5-4.5*cos(solo_age*6.))),pos,flat.FRAME)
		flat.simple_meal(self,pos+Vector2(71,-24),solo_age,1.35)
	else: flat.partner(self,false)
	flat.occlude(self,"flat/day",false,bubu)
	if flat.expanded: house_view(false)
	box(Rect2(26,21,341,60),30,CREAM,INK,2,3)
	flat.portrait(self,true,Vector2(60,51),24)
	text_at("布布在家   "+life.clock(shift.now(self))+"   饱腹 %d"%breakfast.needs[0],Vector2(214,51),20)
	box(Rect2(390,23,501,54),27,Color("193e40ef"))
	text_at(note if note_time>0 else ("一二在街上" if life.place=="street" else DayView.yier_state(self)),Vector2(641,50),18,CREAM)
	house_button(Rect2(914,27,196,46),"solo_tab","切回一二","Tab")
	house_button(Rect2(1120,27,134,46),"pause","暂停","Esc")
	for i in 6:
		var k:String = AT_HOME.keys()[i]
		cta(Rect2(31+204*i,625,191,60),AT_HOME[k],"solo_"+k,["1","2","3","I","P","E"][i],i!=5,19)
	if solo_chat:
		buttons.clear()
		dim()
		paper(Rect2(348,210,584,290),25)
		text_at("一二   ·   手机消息",Vector2(640,257),23)
		var booked:bool = life.flags.get("solo_meet",false)
		text_at("说好了，公司门口见！" if booked else "布布，今天下班来接我吗？",Vector2(640,330),22,TEAL)
		cta(Rect2(380,400,207,57),"返回","solo_meet","P",true)
		cta(Rect2(605,400,291,57),"取消约定" if booked else "好，门口见","solo_out","E")
	if paused: pause_menu()
