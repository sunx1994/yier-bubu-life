extends "res://tests/morning_moving.gd"
## Disposable homes and F2 files only. Both choices and collisions survive reloads.
const SET := {"cart":Vector2(17.5,4.75),"rug":Vector2(17.5,6.5),
	"cloud":Vector2(9.75,7.5),"tulip":Vector2(18.25,8.25)}

func open_gifts(c) -> void:
	act(c,"nest_open")
	c.request("nest_board")
	c.request("nest_gifts")
	check(c.draft.editor.gifts,"gift tray")

func commit_gifts(c) -> void:
	for id in ["review","yes","back"]: c.request("nest_"+id)
	check(c.draft==null,"layout confirmed")

func place(c,id:String,point:Vector2) -> void:
	var s = c.draft
	var e = s.editor
	e.begin(c,s,"nest_tray_"+id,Vector2(80,645))
	var to:Vector2 = e.view()*(c.flat.screen(point)+e.grab)
	e.aim(c,s,to)
	e.drop(c,s,to)
	check(s.points.get(id)==point,"place "+id+" "+e.warning)

func rules() -> void:
	for large in [false,true]:
		var p := Plan.new(large)
		var keys := Plan.HOME.keys()
		var mat := {"rug":Vector2(6.75,2)}
		check(p.check(keys,mat,true)=="","entry rug")
		check(p.walls(keys,mat,true)==p.walls(keys,{},true),"no rug collisions")
		check(p.check(keys,{"rug":Vector2(8,4)},false)!="","no rug over sofa")
		check(p.check(keys,{"cart":Vector2(3.,7.)},false).contains("洗手台"),"cart cannot block washing")
		check(p.check(keys,{"tulip":Vector2(6.5,1.75)},false).contains("玄关"),"cannot block exit")
		check(p.check(keys,{"cart":Vector2(3.75,7.25),"tulip":Vector2(3.75,7.25)},true)!="","solid overlap")
		check(p.check(keys,{"rug":Vector2(3.75,7.25),"cart":Vector2(3.75,7.25)},true)=="","cart on rug")
		for id in Plan.GIFTS:
			check(p.check(keys,{id:Vector2(3.75,7.25)},false)=="","both plans fit "+id)
			check(p.check(keys,{id:Vector2(-2,4)},false)!="","bounds "+id)
			check(p.check(keys,{id:Vector2.INF},false)!="","finite "+id)
	check(Plan.tones_for({"flat":{"cart":true,"tulip":99,"cloud":-1,"rug":"1"}},"flat",SET).is_empty(),"bad palette ignored")
	check(Plan.tones_for({"terrace":[]}, "terrace",SET).is_empty(),"bad room data")
	check(Plan.tones_for({"flat":{"cart":2}},"flat",{}).is_empty(),"nothing saved off floor")

func upgrade() -> void:
	var c = sunday()
	for id in Plan.HOME: c.life.set(id,true)
	c.life.souvenirs.nest = {"rooms":{"terrace":DECK.duplicate()},"swap":true}
	key(c,KEY_F6)
	check(c.flat.positions==DECK and c.nest.tones.is_empty(),"R2 remains intact")
	open_gifts(c)
	place(c,"rug",Vector2(17.5,6.5))
	c.request("nest_color_rug_0")
	commit_gifts(c)
	c = cold(c)
	check(c.nest.tones=={"rug":0} and c.flat.positions.size()==4,"decorate existing R2 layout")
	for id in DECK:
		check(c.flat.positions.get(id)==DECK[id],"original item retained "+id)
	c.life.souvenirs.nest.rooms.terrace.rug = "broken"
	c.flat.setup(c.life)
	check(c.flat.positions==DECK,"invalid gift does not reset R2")
	c.free()

func budget() -> void:
	var c = sunday()
	c.life.coins = 15
	open_gifts(c)
	var before := take(c)
	var s = c.draft
	c.request("nest_color_cart_2")
	place(c,"cart",Vector2(3.75,7.25))
	c.request("nest_light")
	check(not s.editor.lighting(true) and take(c)==before,"day preview at night, detached from life")
	c.request("nest_basics")
	tray(c,"lamp",Vector2(9.5,2.25))
	check(s.total(c)==15 and s.basket==["lamp"],"only original purchase charged")
	c.request("nest_gifts")
	c.request("nest_reset")
	check(s.points.is_empty() and s.tones.is_empty() and s.total(c)==15,"reset preserves basket")
	key(c,KEY_Z)
	check(s.points.size()==2 and s.tones.cart==2,"undo entire reset")
	key(c,KEY_ESCAPE)
	check(c.draft==null and take(c)==before and not c.life.lamp and not c.life.souvenirs.has("nest"),"cancel leaves no trace")
	open_gifts(c)
	place(c,"cart",Vector2(3.75,7.25))
	c.request("nest_basics")
	tray(c,"lamp",Vector2(9.5,2.25))
	commit_gifts(c)
	check(c.life.lamp and c.life.coins==0 and c.flat.positions.has("cart"),"mixed basket paid once")
	c.free()

func full_day() -> void:
	var c = sunday()
	c.life.coins = 0
	key(c,KEY_F6)
	open_gifts(c)
	var before := take(c)
	var s = c.draft
	for id in SET: place(c,id,SET[id])
	for i in 3:
		c.request("nest_color_cart_"+str(i))
		check(s.tones.get("cart",0)==i,"palette "+str(i))
	key(c,KEY_Z)
	check(s.tones.cart==1,"undo colour")
	key(c,KEY_Y)
	check(s.tones.cart==2,"redo colour")
	c.request("nest_store_cart")
	check(not s.points.has("cart"),"store gift")
	key(c,KEY_Z)
	check(s.points==SET and s.tones.cart==2,"undo store")
	c.request("nest_color_rug_0")
	c.request("nest_color_cloud_2")
	c.request("nest_color_tulip_0")
	var palette := {"cart":2,"rug":0,"cloud":2,"tulip":0}
	check(s.total(c)==0 and s.tones==palette and c.flat.positions.is_empty() and take(c)==before,"free and provisional")
	c.request("nest_review")
	c.request("nest_compare")
	check(s.editor.comparing and c.nest.points.is_empty(),"compare original")
	c.request("nest_edit")
	commit_gifts(c)
	check(c.flat.positions==SET and c.nest.tones==palette and take(c)==before,"placements have no life costs")
	c = cold(c)
	check(c.nest.tones==palette and c.flat.positions==SET,"fresh scene load")
	for id in SET:
		check(c.flat.can_stand(SET[id])==(id=="rug") and c.path.can_stand(SET[id])==(id=="rug"),"shared grid "+id)
	key(c,KEY_F6)
	check(c.flat.positions.is_empty() and c.nest.tones.is_empty(),"separate floor")
	open_gifts(c)
	place(c,"rug",Vector2(6.75,2))
	c.request("nest_color_rug_2")
	commit_gifts(c)
	c = cold(c)
	check(c.nest.tones=={"rug":2} and c.flat.can_stand(c.Flat.DOOR),"walk over compact rug")
	key(c,KEY_F6)
	check(c.flat.positions==SET and c.nest.tones==palette,"both plans persist")
	open_gifts(c)
	c.request("nest_store_cloud")
	commit_gifts(c)
	check(not c.nest.tones.has("cloud") and c.flat.can_stand(SET.cloud),"storage unblocks floor")
	act(c,"night_sofa")
	tick(c,220)
	check(c.life.flags.has("relax"),"same sofa")
	act(c,"night_bed")
	act(c,"night_tuck")
	act(c,"next")
	check(c.life.day==8 and c.life.place=="bed","sleep together")
	c = cold(c)
	act(c,"wake_pair")
	act(c,"wash")
	check(c.life.flags.has("wash") and c.flat.positions.has("cart") and not c.flat.positions.has("cloud"),"wash and storage overnight")
	act(c,"breakfast")
	act(c,"share_meal")
	check(c.life.flags.has("breakfast"),"breakfast")
	c.free()

func run() -> void:
	folder = path+"-album"
	DirAccess.make_dir_recursive_absolute(folder)
	rules()
	upgrade()
	budget()
	full_day()
	DirAccess.remove_absolute(folder)
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("CORNERS ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
