extends "res://scripts/morning/terrace/home.gd"
## Dressing is an isolated preview. No 3D viewport exists until the closet is opened.
const Looks = preload("res://scripts/morning/closet/looks.gd")
const FittingUI = preload("res://scripts/morning/closet/panel.gd")
const FITTING := "res://scripts/morning/closet/studio.gd"
const Boutique = preload("res://scripts/morning/closet/boutique.gd")
const Rack = preload("res://scripts/morning/closet/counter.gd")
const SHOWROOM := "res://scripts/morning/closet/showroom.gd"
var daily := preload("res://scripts/morning/closet/daily.gd").new()
var declined := false
var invitation_line := ""
var closet:Looks
var studio

func commit(id:String) -> void:
	super.commit(id)
	if id=="return" and life.place=="night" and life.flags.get("boutique_purchase",false) and not life.flags.has("mall_print") and not life.flags.has("cafe_print"):
		message("布布把新衣挂好啦。按 I 打开衣柜看看吧！",4.)

func can_dress() -> bool:
	return free_to_read() and at_rest() and not releasing

func _input(event:InputEvent) -> void:
	var key:bool = event is InputEventKey and event.pressed and not event.echo
	var tap:bool = event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT
	if not closet:
		if tap and event.pressed and button_id(event.position)=="style_later":
			request("style_later")
			return
		if (key and event.keycode==KEY_I) or (tap and event.pressed and button_id(event.position)=="style_open"):
			request("style_open")
			return
		super._input(event)
		return
	if key:
		match event.keycode:
			KEY_TAB: request("style_who_"+str(1-closet.who))
			KEY_ESCAPE: request("style_cancel")
			KEY_E,KEY_ENTER: request("style_save")
			KEY_C: request("style_snap")
			KEY_LEFT: request("style_left")
			KEY_RIGHT: request("style_right")
	elif tap:
		closet.drag = false
		if not event.pressed: return
		var id := button_id(event.position)
		if id=="style_pay" and closet is Boutique and closet.age<closet.confirm_after: return
		if id=="style_spin" and (not closet is Boutique or closet.phase=="browse"):
			closet.drag = true
			closet.start_x = event.position.x
			closet.start_angle = closet.angle
		elif id.begins_with("style_"): request(id)
	elif event is InputEventMouseMotion and closet.drag:
		closet.goal = closet.start_angle+(event.position.x-closet.start_x)*.012
		closet.angle = closet.goal

func request(id:String) -> void:
	if not closet:
		if id=="style_later" and Boutique.eligible(self) and life.panel=="":
			declined = true
			buttons.clear()
			queue_redraw()
			return
		if id=="style_open":
			if can_dress():
				closet = Looks.new(life)
				closet.who = int(lead_bubu)
			elif life.panel=="" and Boutique.eligible(self):
				closet = Boutique.new(self)
				declined = true
			else: return
			life.panel = "closet"
			buttons.clear()
			play_cue("pop")
			queue_redraw()
		elif not id.begins_with("style_"): super.request(id)
		return
	if not id.begins_with("style_") or life.panel!="closet": return
	if closet is Boutique:
		if not studio:
			if id!="style_cancel": return
		elif not closet.handle(self,id): return
	if id in ["style_cancel","style_save"]:
		if id=="style_save":
			closet.save(life)
			message("穿好啦！睡前换回睡衣，明早再穿上。" if life.souvenirs.has("closet") else "换回原来的睡衣啦。",3.)
		if studio: studio.free()
		closet = null
		studio = null
		life.panel = ""
		buttons.clear()
		wait_release = true
		play_cue("done" if id=="style_save" else "tap")
		queue_redraw()
		return
	var n := id.get_slice("_",2).to_int()
	if id.begins_with("style_pick_"):
		closet.choose(n)
		if studio: studio.dress(closet)
	elif id.begins_with("style_tab_") and n>=0 and n<Looks.TABS.size():
		closet.tab = n
		closet.goal = PI if n==5 else 0.
	elif id.begins_with("style_who_") and n in [0,1]:
		closet.who = n
		closet.line = "轮到你啦，布布。" if n==1 else "一二，试试我选的这件？"
	elif id=="style_match":
		closet.match_pair()
		if studio: studio.dress(closet)
	elif id=="style_snap":
		if closet.flash>0.: return
		if studio and studio.photograph(self):
			closet.flash = .32
			closet.line = "合影存进双熊相册啦！"
			play_cue("bell")
		else: closet.line = "没存下照片，再试一次吧。"
		return
	else:
		match id:
			"style_left": closet.goal -= PI*.5
			"style_right": closet.goal += PI*.5
			"style_front": closet.goal = 0.
			"style_walk": closet.pose = 0 if closet.pose==1 else 1
			"style_hi": closet.pose = 0 if closet.pose==2 else 2
			_: return
	play_cue("tap")
	queue_redraw()

func _process(delta:float) -> void:
	if not closet:
		super._process(delta)
		if life.place!="store":
			declined = false
			invitation_line = ""
		elif room_dest.x>=0: declined = true
		elif invitation_line=="" and not declined and life.panel=="" and Boutique.eligible(self):
			var offer := Boutique.new(self)
			invitation_line = "一二，来试试我给你挑的%s？"%("小鹿装" if offer.recommendation()==5 else "小兔装")
			if offer.count_owned(0,4)==4 and offer.count_owned(0,5)==4:
				invitation_line = "一二，陪我再试一次新造型吧？"
		return
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_DRAG if closet.drag else Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	if not studio and closet.intro>=1:
		var model = load(SHOWROOM if closet is Boutique else FITTING)
		if not model or not model.can_instantiate():
			request("style_cancel")
			message("衣柜暂时打不开，先回房间吧。")
			return
		studio = model.new()
		add_child(studio)
		studio.build(closet)
	closet.intro = mini(closet.intro+1,4)
	closet.spin(minf(.08,delta))
	if studio: studio.refresh(closet)
	queue_redraw()

func _draw() -> void:
	if not closet:
		daily.sync(self)
		super._draw()
	elif studio and closet.intro>=3:
		if closet is Boutique: Rack.render(self,closet,studio)
		else: FittingUI.draw(self,closet,studio)
	else:
		buttons.clear()
		draw_rect(SCREEN,CREAM)
		flat.portrait(self,false,Vector2(597,329),37)
		flat.portrait(self,true,Vector2(683,329),37)
		text_at("今天穿什么好呢？",Vector2(640,400),22)

func draw_ui() -> void:
	super.draw_ui()
	if can_dress(): FittingUI.entry(self)
	elif life.panel=="" and Boutique.eligible(self): Rack.invitation(self,declined,invitation_line)

# The original game remains an independent scene. These two hooks only affect
# the live morning actors. Portrait crops and saved photographs use their own UVs.
func image_at(key:String,anchor:Vector2,side:float,foot:=.9375,flip:=false,rot:=0.,tint:=Color.WHITE) -> void:
	if daily.pair.is_empty() or not daily.FRAMES.has(key):
		super.image_at(key,anchor,side,foot,flip,rot,tint)
		return
	local_frame(anchor,rot,Vector2(-1 if flip else 1,1))
	daily.frame(self,key,Rect2(-side*.5,-side*foot,side,side),tint)
	local_frame()

func bear_frame(key:String,anchor:Vector2,side:float,foot:=.9375,flip:=false,rot:=0.,tint:=Color.WHITE,wardrobe_key:="") -> void:
	if not daily.pair.is_empty() and wardrobe_key=="":
		local_frame(anchor,rot,Vector2(-1 if flip else 1,1))
		var dst := Rect2(-side*.5,-side*foot,side,side)
		if daily.draw(self,key,dst,tint):
			if dressed():
				clothes(key,dst.grow(side*.15),Rect2(-48,-48,416,416),tint,[life.coat,life.scarf,life.hat and daily.pair[0][3]==0])
			local_frame()
			return
	super.bear_frame(key,anchor,side,foot,flip,rot,tint,wardrobe_key)
