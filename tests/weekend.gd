extends "res://tests/shop_routes.gd"
## Full outings, including old saves made during a shift. Only uses private fixtures.
func settle(action:String) -> void:
	for i in 950:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0 and not game.store.waiting and game.mall.waiting=="":
			return
		step()
		if game.life.place=="mall":
			check(game.mall.can_stand(game.room_pos),"obstacle en route to "+action)
	check(false,"timeout "+action+" from "+str(game.life.position))

func legacy() -> void:
	var path:="user://legacy-mall-%s.cfg" % Time.get_ticks_usec()
	var cfg:=ConfigFile.new()
	cfg.set_value("game","needs",[55,55,60,65,70])
	cfg.set_value("game","day",6)
	cfg.set_value("game","place","office")
	cfg.set_value("game","work",1)
	check(cfg.save(path)==OK,"save legacy fixture")
	var old=game.Life.new()
	old.load_game(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(old.place=="office" and old.work==1 and not old.weekend() and old.souvenirs.is_empty(),"old shift must survive")
	old.new_day()
	check(old.weekend() and old.flags.has("off"),"Sunday after legacy shift")

func morning() -> void:
	act("wake")
	act("wash")
	act("out")
	check(game.life.place=="street","left home")

func stores() -> void:
	var m=game.mall
	for n in range(1,4):
		if n>1: act("es_up")
		check(m.level==n and m.flow.roster.size()==24,"weekend crowd "+str(n))
		for i in 3:
			var shop:String=m.LEVELS[n-1][i]
			act("visit_"+shop)
			check(game.life.place=="store" and game.store.kind==shop,"enter "+shop)
			if failures: return
			doors[shop]=true
			if i==0: restore_save()
			if shop=="flower":
				var before:int=game.life.coins
				act("rack0")
				act("cash")
				check(m.stamps(game.life)==0 and game.life.coins==before,"no stamp before purchase")
				act("pick0")
				check(game.life.coins<before and m.stamps(game.life)==1,"shopping stamp")
			act("shop_exit")
			check(game.life.place=="mall" and m.level==n and game.room_pos==m.DOORS[i],"return from "+shop)
			restore_save()
			check(m.level==n and game.room_pos==m.DOORS[i],"saved floor "+shop)
			if failures: return
	check(doors.size()==9,"all nine shops")

func play() -> void:
	var m=game.mall
	var l=game.life
	act("photo")
	act("mall_close")
	check(l.souvenirs.photo.pal==-1 and m.stamps(l)==2,"solo photo")
	act("es_down")
	act("crane")
	var before:int=l.coins
	act("claw_drop")
	for i in 21: step()
	check(m.machine.result==-1 and m.stamps(l)==2 and not l.flags.has("mall_toy"),"miss")
	act("claw_drop")
	for i in 5: step()
	act("claw_drop")
	for i in 40: step()
	check(m.machine.result==1 and m.stamps(l)==3 and l.coins==before,"free retry")
	act("claw_close")
	act("crane")
	check(l.panel=="toys","daily toy limit")
	act("mall_close")
	act("es_down")
	act("service")
	check(l.coins==before+30,"first gift")
	restore_save()
	act("service")
	check(game.life.coins==before+30 and game.life.panel=="directory","no double gift")
	act("mall_close")
	act("mall_exit")
	check(game.life.place=="street" and not game.life.flags.has("mall_floor"),"back to plaza")

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	legacy()
	for day in range(1,6):
		game.life.day=day
		check(not game.life.weekend(),"weekday "+str(day))
	game.life.new_day()
	game.sync_camera()
	morning()
	check(game.life.weekend() and game.life.flags.has("off") and game.life.total_pay()==0,"Saturday")
	game.life.execute("lobby")
	check(game.life.place=="street" and not game.life.flags.has("late"),"no weekend shift")
	act("metro")
	check(game.life.panel=="metro","station")
	act("rail5")
	check(game.life.position==game.City.GATES[5],"new stop")
	check(game.suggested()=="mall","metro exit action")
	act(game.suggested())
	check(game.life.place=="mall","arrive")
	if failures==0: stores()
	if failures==0: play()
	if failures==0:
		act("guide")
		check(game.life.place=="night" and "out" in game.flat.options(game.life),"home before bedtime")
		act("out")
		check(game.life.place=="street" and game.mall.stamps(game.life)==3,"second outing")
		act("guide")
		act("sleep")
		act("next")
		check(game.life.day==7 and game.life.weekend() and game.mall.stamps(game.life)==0,"Sunday reset")
		check(game.life.souvenirs.has("蜂蜜小熊") and game.life.souvenirs.get("photo",{}).get("day")==6,"souvenirs")
		morning()
		act("guide")
		act("sleep")
		act("next")
		check(game.life.day==8 and not game.life.weekend() and not game.life.flags.has("off"),"Monday reset")
		morning()
		act("atlas")
		act("pin_mall")
		check(game.life.place=="mall" and game.mall.flow.roster.size()==18,"weekday shopping on foot")
		act("service")
		check(game.life.panel=="directory" and game.mall.stamps(game.life)==0,"no weekday stamps")
		act("mall_close")
		act("mall_exit")
		act("guide")
		check(game.life.place=="lobby","back to work")
	print("Weekend routes: ",doors.size()," stores, ",steps," ticks, ",failures," failures.")
	quit(1 if failures else 0)
