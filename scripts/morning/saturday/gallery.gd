extends "res://scripts/mall_view.gd"
const PairClaw = preload("res://scripts/morning/saturday/claw.gd")
const Portrait = preload("res://scripts/morning/saturday/portrait.gd")
const GIFT_TIME := 3.85
var presenting := -1.
var camera:SubViewport
var printout:ImageTexture
var print_name := ""

func _init() -> void:
	super._init()
	machine = PairClaw.new()

func enter(c) -> void:
	if c.on_date(): c.life.flags.date_visited = true
	super.enter(c)

func perform(c,id:String) -> void:
	if c.on_date() and (id.begins_with("lift_to") or id.begins_with("visit_") or id in ["crane","photo","service","es_up","es_down","mall_exit"]):
		var goal:Vector2 = c.room_pos+Vector2(-1.5 if c.room_pos.x>10. else 1.5,0)
		if id in ["es_up","es_down"]: goal = spots[id]-Vector2(1.5,0)
		wait_goal = Vector2(nearest(goal))/GRID
		if c.store.pal.feet.distance_to(wait_goal)>.13:
			waiting = id
			return
	super.perform(c,id)

func update_player(c,l,dt:float) -> void:
	super.update_player(c,l,dt)
	if not c.on_date() or c.timer>0: return
	if presenting>=0. and l.panel=="claw":
		presenting += dt
		if presenting>=GIFT_TIME:
			presenting = -1.
			show_panel(c,"")
			c.message("上三楼，带着"+machine.prize+"一起拍照吧！")
		return
	if l.panel!="": return
	c.follow_companion(dt,wait_goal if waiting!="" else Vector2.INF)
	if waiting!="" and c.store.pal.feet.distance_to(wait_goal)<.13:
		var id := waiting
		clear()
		super.perform(c,id)

func command(c,id:String) -> void:
	var l = c.life
	if c.on_date() and l.panel=="claw":
		if presenting>=0.: return
		if id=="sat_swap" and machine.result<0:
			l.flags.bubu_first = not c.bubu_first()
			machine.handoff()
			c.buttons.clear()
			c.play_cue("pop")
			return
		if machine.result==1 and id in ["sat_give","sat_keep","claw_close","mall_close"]:
			if not l.flags.has("mall_toy") or l.flags.has("date_toy"): return
			var giver := "布布" if c.bubu_first() else "一二"
			var peer := "一二" if c.bubu_first() else "布布"
			if not l.souvenirs.get("pair_owners") is Dictionary: l.souvenirs.pair_owners = {}
			l.souvenirs.pair_owners[machine.prize] = {"giver":giver,"owner":peer if id=="sat_give" else giver,"day":l.day}
			l.flags.date_toy = machine.prize
			l.souvenirs.display_toy = machine.prize
			presenting = 0.
			c.buttons.clear()
			c.play_cue("done")
			return
	super.command(c,id)

func menu(c) -> void:
	if c.on_date() and c.life.panel=="claw" and presenting>=0.:
		c.buttons.clear()
		machine.handover(c,presenting)
	else: super.menu(c)

func people(c) -> void:
	if not c.on_date():
		super.people(c)
		return
	if c.room_dest.x>=0:
		var p := Plan.screen(c.room_dest)
		c.draw_arc(p,11.+1.4*sin(c.elapsed*9.),0.,TAU,30,Color("fffaf0"),3.,true)
		c.draw_circle(p,5.,c.TEAL)
	var actors := [{"p":Plan.screen(c.room_pos),"lead":true},{"p":Plan.screen(c.store.pal.feet),"lead":false}]
	for g in guests.patrons: actors.append({"p":Flow.pose(g),"guest":g})
	actors.sort_custom(func(a,b): return a.p.y<b.p.y)
	for a in actors:
		if a.has("guest"): draw_guest(c,guests,a.guest)
		else: c.walker(a.lead,a.p,114.)

func header(c) -> void:
	if not c.on_date() or waiting=="":
		super.header(c)
		return
	var old := waiting
	waiting = ""
	super.header(c)
	waiting = old
	c.box(Rect2(447,31,210,41),12,NAVY)
	c.text_at("等一二一起走" if c.bubu_first() else "等布布一起走",Vector2(547,51),19,c.CREAM)

func lift(c,t:float,partner:int) -> void:
	c.in_lift = c.on_date()
	super.lift(c,t,partner)
	c.in_lift = false

func escalator_actor(c,lane:float,u:float,partner:int) -> void:
	if not c.on_date():
		super.escalator_actor(c,lane,u,partner)
		return
	for lead in [true,false]:
		var at := step_position(lane,u,lead)
		c.shadow(at,57,14,.38)
		c.pair_bear(lead==c.bubu_first(),at,110.,"idle",lane<6.)

# Keep the same physical distance at the landing, on the steps and at
# the destination. A time delay collapsed both bears onto the last step.
func step_position(lane:float,u:float,lead:bool) -> Vector2:
	var x := lerpf(UP.x,15.375,smoothstep(0.,.22,u))+3.5*clampf((u-.22)/.78,0.,1.)
	if not lead: x -= 1.5
	var height := .08+1.74*clampf((x-15.375)/3.5,0.,1.)
	return Plan.screen(Vector2(x,lane),height)

func begin(c,action:String,seconds:float) -> void:
	super.begin(c,action,seconds)
	if action!="mall_shot" or not c.on_date(): return
	printout = null
	if DisplayServer.get_name()=="headless": return
	camera = SubViewport.new()
	camera.size = Vector2i(1280,720)
	camera.disable_3d = true
	camera.render_target_update_mode = SubViewport.UPDATE_ONCE
	var card := Portrait.new()
	card.daily.copy_looks(c)
	card.claw = machine
	var prize:String = c.life.flags.get("date_toy","")
	card.index = PairClaw.TOYS.find(prize)
	if card.index>=0: card.left = c.life.souvenirs.pair_owners[prize].owner=="布布"
	card.pose = 18 if not c.life.flags.has("mall_photo") else 9
	camera.add_child(card)
	c.add_child(camera)

func snapshot(c) -> void:
	if not c.on_date():
		super.snapshot(c)
		return
	if not is_instance_valid(camera): return
	var t:float = c.duration-c.timer
	if t<.1: return
	c.dim()
	c.paper(Rect2(208,90,864,490),20)
	c.draw_texture_rect(camera.get_texture(),Rect2(224,101,832,468),false)
	if t<2.16:
		c.disk(Vector2(640,536),27.,NAVY,HONEY,3)
		c.text_at(str(3-int(t/.72)),Vector2(640,535),25,c.CREAM)
	else: c.draw_rect(c.SCREEN,Color(1,1,1,1.-smoothstep(2.16,2.65,t)))

func develop(c) -> String:
	if not is_instance_valid(camera): return ""
	var picture := camera.get_texture().get_image()
	camera.queue_free()
	camera = null
	if picture==null or picture.is_empty(): return ""
	printout = ImageTexture.create_from_image(picture)
	if c.album=="": return ""
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(c.album))!=OK: return ""
	var stamp := Time.get_datetime_string_from_system().replace(":","-")
	var name := "mall-%s-%d-d%d-m%d.png"%[stamp,Time.get_ticks_usec(),c.life.day,c.life.minutes]
	return name if picture.save_png(c.album.path_join(name))==OK else ""

func finish(c,id:String) -> void:
	if id!="mall_shot" or not c.on_date():
		super.finish(c,id)
		return
	var name := develop(c)
	super.finish(c,id)
	var photo:Dictionary = c.life.souvenirs.photo
	photo.bubu = true
	print_name = name
	photo.file = name
	photo.toy = c.life.flags.get("date_toy","")
	if name!="": c.life.flags.mall_print = true

func show_panel(c,name:String) -> void:
	super.show_panel(c,name)
	if name!="postcard": return
	var pic:Dictionary = c.life.souvenirs.photo
	var file:String = pic.get("file","")
	if pic.get("bubu",false) and file!=print_name:
		printout = c.memories._load_photo(file,false)
		print_name = file if printout else ""

func postcard(c) -> void:
	var pic:Dictionary = c.life.souvenirs.photo
	if not pic.get("bubu",false):
		super.postcard(c)
		return
	c.paper(Rect2(245,85,790,511),22)
	if printout: c.draw_texture_rect(printout,Rect2(264,103,752,423),false)
	else: c.text_at("这张合影暂时无法显示",Vector2(640,319),24,NAVY)
	var caption := "已存入双熊相册" if printout and pic.get("file","")!="" else "请重新拍照保存"
	c.text_at("松果商场   ·   "+caption,Vector2(294,559),20,SEA,0)
	c.cta(Rect2(811,536,186,46),"收好照片","mall_close","E",false,19)
