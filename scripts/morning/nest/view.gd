extends "res://scripts/morning/diary/view.gd"
const ChickRack = preload("res://scripts/morning/hobbies/rack.gd")
const Plan = preload("res://scripts/morning/moving/plan.gd")
const Board = preload("res://scripts/morning/moving/board.gd")
var positions := {}
const Controls = preload("res://scripts/morning/nest/catalogue.gd")
const FRAME_AT := {"tv":Vector2(614,476),"window":Vector2(1017,208)}
const TOY_AT := {"sofa":Vector2(702,333),"shelf":Vector2(832,345),"desk":Vector2(1096,403)}
const DEPTH := {"sofa":4.12,"shelf":5.40,"desk":5.78,"window":1.24,"tv":7.41}

func spot_for(id:String) -> Vector2:
	if id=="read": return Plan.reading(positions)
	return super.spot_for(id)

func pick_area(id:String,r:Rect2) -> Rect2:
	if id=="read" and positions.has("shelf"):
		return Board.bounds("shelf",screen(positions.shelf))
	return super.pick_area(id,r)

func furniture_ids(l) -> Array:
	if positions.is_empty(): return super.furniture_ids(l)
	var ids := super.furniture_ids(l)
	var items := Plan.layers(ids,positions,swapped_spots(l))
	for id in ids:
		if id not in Plan.NAMES: items.append(id)
	return items

func depth_line(id:String,swapped:bool) -> float:
	if id=="rug": return -1.
	if positions.has(id): return positions[id].y+(.13 if id=="shelf" else 0.)
	return super.depth_line(id,swapped)

func marker(c,id:String) -> Vector2:
	if id=="read" and positions.has("shelf"):
		return screen(positions.shelf)+Vector2(24,-89 if positions.shelf.y<3.15 else -50)
	if id=="read" and c.nest.toys.has("shelf"): return Vector2(881,419)
	if id=="sleep" and c.nest.spot=="window": return Vector2(1102,231)
	return super.marker(c,id)

func furnishing(c,id:String,night:bool,swapped:bool) -> void:
	if positions.has(id):
		Board.piece(c,id,screen(positions[id]),night)
		return
	# The original atlas bakes the lamp foot into the shelf top. Split them at
	# the wood seam so buying one doesn't bring the other one's stem along.
	var tint := Color("d3b4a4") if night else Color.WHITE
	if id=="shelf":
		patch(c,"upgrades",Rect2(792,366,140,108),tint)
		patch(c,"upgrades",Rect2(792,359,49,7),tint)
		return
	if id!="lamp":
		super.furnishing(c,id,night,swapped)
		return
	var offset := Vector2(-342,-97) if swapped else Vector2.ZERO
	var foot := Vector2(857,361)+offset
	c.shadow(foot+Vector2(1,4),54,15,.36)
	c.local_frame(foot,.062,Vector2(1,.36))
	c.disk(Vector2.ZERO,19,Color("b67650")*tint,Color("956043")*tint,1.4)
	c.draw_circle(Vector2(0,-3),17,Color("d6935b")*tint,true,-1,true)
	c.local_frame()
	var r := Rect2(813,218,89,141)
	c.draw_texture_rect_region(c.tex("flat/upgrades"),Rect2(r.position+offset,r.size),Rect2(r.position*ATLAS_SCALE,r.size*ATLAS_SCALE),tint)
	if night: c.draw_texture_rect(c.shade_tex,Rect2(foot-Vector2(96,175),Vector2(190,196)),false,Color("ffbd485c"))

func header(c) -> void:
	if c.breakfast.arrival=="nest": banner(c,"一起","去沙发上挑家具  ·  Esc 取消","heart")
	else: super.header(c)

func frame_at(spot:String) -> Vector2:
	return FRAME_AT[spot]

func toy_at(spot:String) -> Vector2:
	return TOY_AT[spot]

func perch_at(place:String,points:Dictionary,seated:=false) -> Vector2:
	if place=="shelf" and points.has(place): return screen(points.shelf)+Vector2(-25,-94)
	var at := toy_at(place)
	if seated and place=="sofa": at.x = 730
	return at

func in_front(spot:String,y:float) -> bool:
	if spot=="shelf" and positions.has(spot): return y>=depth_line(spot,false)
	return y>=DEPTH[spot]

func frame_hit(spot:String) -> Rect2:
	return Rect2(frame_at(spot)-Vector2(56,22),Vector2(112,44))

func entry(c) -> void:
	if c.has_method("open_studio") and c.can_pet() and (c.life.souvenirs.has("studio") or c.life.souvenirs.has("pendants")): ChickRack.hit(c,self)
	var r := Rect2(22,535,146,46)
	c.box(r,23,Color("326f63") if c.hit(r,"nest_open") else PINE,STITCH,2,4)
	c.icon("home",Vector2(48,558),.84)
	c.text_at("布置",Vector2(91,558),19,LINEN)
	c.box(Rect2(128,545,25,26),7,Color("fff0c9"))
	c.text_at("U",Vector2(140,558),16,c.INK,1,true)
	if c.nest.spot!="":
		var area := frame_hit(c.nest.spot)
		var at := area.get_center()
		if c.hit(area,"nest_zoom"):
			c.box(Rect2(at-Vector2(62,63),Vector2(124,32)),16,PINE)
			c.text_at("看双联相框",at-Vector2(0,47),16,c.CREAM)

func mementos(c,night:bool,front:bool) -> void:
	if not front and (c.life.souvenirs.has("studio") or c.life.souvenirs.has("pendants")): ChickRack.draw(c,night)
	# In sofa close-ups there is no second foreground pass. Keep the shelf
	# beneath its toy even when only the edge of the study is in the shot.
	if not front and (c.evening.resting or c.life.panel in ["diary","friday","comfort"] or c.phase==c.Phase.PASS or (c.breakfast.sharing and c.animation in Meal.MEALS)):
		for id in Plan.layers(Plan.bought(c.life),positions,swapped_spots(c.life)):
			if (id=="shelf" or positions.has(id)) and c.room_pos.y<depth_line(id,false):
				furnishing(c,id,night,swapped_spots(c.life))
	if not c.life.souvenirs.get("nest") is Dictionary:
		super.mementos(c,night,front)
		return
	show_pieces(c,c.nest,night,front)

func show_pieces(c,s,night:bool,front:bool,editing:=false,hide_toy:="") -> void:
	var seated:bool = editing or c.life.panel in ["diary","friday","comfort"] or c.evening.resting
	for place in s.toys:
		if not editing and front and in_front(place,c.room_pos.y): continue
		if not editing and not front and not in_front(place,c.room_pos.y) and c.together() and not seated: continue
		if s.toys[place]==hide_toy: continue
		var at := perch_at(place,positions,seated)
		c.mall.machine.draw_prize(c,s.Crane.TOYS.find(s.toys[place]),at,.48 if place=="sofa" else .43)
	if s.spot=="" or (front and in_front(s.spot,c.room_pos.y)): return
	var center:Vector2 = frame_at(s.spot)
	c.shadow(center+Vector2(1,21),129,12,.46)
	c.local_frame(center,.063)
	for side in 2:
		var x := -54. if side==0 else 1.
		c.box(Rect2(x,-18,54,38),3,Color("995432"),Color("733c29"),1.3,2)
		c.box(Rect2(x+1,-17,52,35),2,Color("f2bb79"))
		c.box(Rect2(x+3,-15,48,31),1,LINEN)
		if s.prints[side]: c.draw_texture_rect(s.prints[side],Rect2(x+4,-13,46,25.875),false,WARM if night else Color.WHITE)
		else: c.icon("heart",Vector2(x+27,0),.62)
	for y in [-12,10]: c.box(Rect2(-2,y,5,6),1,c.GOLD)
	c.local_frame()

func follow(s,dt:float) -> void:
	var target := Vector2(640,310)
	var scale := 1.26
	match s.page:
		"items":
			if s.focus!="":
				var item:Rect2 = UPGRADES[furniture_spot(s.focus,s.swap)]
				if s.focus in s.points: item = Board.bounds(s.focus,screen(s.points[s.focus]))
				target = item.get_center().lerp(COUCH_CENTER,.46)
				target.y = maxf(249.,target.y)
				scale = 1.7
			else: scale = 1.55
		"photos":
			if s.spot!="": target = frame_at(s.spot).lerp(COUCH_CENTER,.45)
			target.y = clampf(target.y,258.,348.+frame_at("tv").y-FRAME_AT.tv.y)
			scale = 1.56
		"toys":
			var per = s.toys.find_key(s.selected)
			if per!=null: target = perch_at(per,s.points,true).lerp(COUCH_CENTER,.49)
			target.y = minf(336.,target.y)
			scale = 1.72
		"done": scale = 1.34
		"review": scale = 1.04
	var ease := 1.-exp(-5.*dt)
	s.aim = s.aim.lerp(target,ease)
	s.zoom = lerpf(s.zoom,scale,ease)

func preview(c,s,t:float) -> void:
	var saved := positions
	if s.page=="move" or (s.page=="review" and s.editor.reviewing):
		var data = c.nest if s.editor.comparing else s
		positions = s.editor.proposed if s.editor.moved and s.editor.held in Plan.NAMES else data.points
		Board.room(c,self,s,data)
	else:
		positions = s.points
		catalogue_preview(c,s,t)
	positions = saved

func catalogue_preview(c,s,t:float) -> void:
	var offset:Vector2 = Vector2(640,277)-s.aim*s.zoom
	offset = focus_bounds(offset,s.zoom)
	c.lens = Transform2D(0,Vector2.ONE*s.zoom,0.,offset)
	c.local_frame()
	var night := night_light(c.life)
	backdrop(c,night)
	for id in Plan.layers(Plan.bought(c.life,s.basket),positions,s.swap):
		furnishing(c,id,night,s.swap)
	for item in UPGRADES:
		if item in Plan.NAMES or not s.placed(c.life,item): continue
		if item=="sofa" and s.page=="items" and s.focus=="sofa":
			# Pull the two cushions out just enough to see them around the seated pair.
			for side in [-1,1]:
				var piece := Rect2(538 if side<0 else 640,277,102,111)
				var dst := Rect2(piece.position+Vector2(19*side,-8),piece.size)
				c.draw_texture_rect_region(c.tex("flat/upgrades"),dst,Rect2(piece.position*ATLAS_SCALE,piece.size*ATLAS_SCALE),Color("d3b4a4") if night else Color.WHITE)
		else: furnishing(c,item,night,s.swap)
	kitchen(c,night)
	guest(c)
	show_pieces(c,s,night,false,true)
	if t<1.13: sofa_pose(c,t)
	elif s.page=="done": sofa_pose(c,1.13+s.age)
	else:
		var f := roundi(9*smoothstep(1.13,2.03,t))
		var h := FRAME*440./360.
		c.shadow(COUCH_CENTER+Vector2(0,49),212,43,.52)
		c.local_frame(COUCH_CENTER+Vector2(0,sin(c.elapsed*2.3)*.94),.036)
		c.draw_texture_rect(c.tex("morning/diary/read%02d"%f),Rect2(-FRAME,-h*.5,FRAME*2.,h),false,WARM if night else Color.WHITE)
		c.local_frame()
	if s.page=="items" and s.focus!="" and s.placed(c.life,s.focus):
		var item:Rect2 = UPGRADES[furniture_spot(s.focus,s.swap)]
		if s.focus in positions: item = Board.bounds(s.focus,screen(positions[s.focus]))
		var at := item.get_center()-Vector2(0,item.size.y*.43+4*sin(c.elapsed*3.))
		if s.focus=="sofa": at.y -= 48.
		if s.focus in ["lamp","plant","kitchen"]: at = item.get_center()+Vector2(39,-14+4*sin(c.elapsed*3.))
		c.icon("heart",at,.72)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

func catalogue(c,s) -> void:
	Controls.draw(c,s)
