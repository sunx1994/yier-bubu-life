extends SceneTree
## --shots saves office stills. --capture additionally writes a 24fps walkthrough under frames/.
const Life=preload("res://scripts/life.gd")
const HQ=preload("res://scripts/hq.gd")
var game
var shots:=false
var film:=false
var frame:=0
var failures:=0

func _initialize() -> void: run.call_deferred()

func check(ok:bool,why:String) -> void:
	if not ok:
		push_error(why)
		failures+=1

func snap(id:String) -> void:
	if not shots: return
	game.mouse=Vector2.ZERO
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img.save_png("res://docs/hq-"+id+".png")==OK,id)

func tick(count:int) -> void:
	for i in count:
		game._process(1./24.)
		game.mouse=Vector2.ZERO
		if film:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_jpg("res://frames/%04d.jpg"%frame,.958)==OK,"frame")
		frame+=1

func finish() -> void:
	for i in 300:
		if game.timer<=0 and game.room_dest.x<0: return
		await tick(1)
	check(false,"timeout "+game.room_action)

func visit(id:String) -> void:
	game.request(id)
	await finish()
	check(game.room_pos.distance_to(game.hq.spot(id,game.life))<.15,id+" reached")
	await tick(6)

func audits() -> void:
	for m in [539,540,541]:
		var l:=Life.new()
		l.minutes=m
		l.place="street"
		l.execute("lobby")
		l.execute("lift")
		var queued:bool=m>540
		check(l.place=="office" and l.minutes==m+5+(12 if queued else 0),"queue time")
		check(l.flags.has("late")==queued and l.total_pay()==(90 if queued else 100),"check-in")
		l.execute("lift")
		check(l.minutes==m+5+(12 if queued else 0),"no double charge")
		print("Lobby ",m," -> ",l.clock()," wait ",l.flags.lift_wait)
	var h:=HQ.new()
	for i in 3:
		var l:=Life.new()
		l.job=i
		for day in [1,2]:
			l.day=day
			for id in HQ.ACTIONS:
				var at:=h.spot(id,l)
				check(h.can_stand(at) and h.plan(HQ.ENTRY,at),"route "+id+" "+str(i))
				check(HQ.floor_at(HQ.screen(at)).distance_to(at)<.001,"projection")
				var p:=HQ.ENTRY
				for n in 360:
					if h.cursor>=h.route.size(): break
					p=h.advance(p,.022)
					check(h.can_stand(p),"clipped "+id)
				check(p.distance_to(at)<.01,"exact standing position")
	var blocked:=h.manual(Vector2(3.25,6.375),Vector2.DOWN.rotated(HQ.YAW),1.)
	check(blocked.y<6.7,"solid furniture")

func run() -> void:
	audits()
	shots="--shots" in OS.get_cmdline_user_args()
	film="--capture" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://frames"))
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	var l=game.life
	l.place="street"
	l.day=13
	l.minutes=541
	l.job=1
	l.rank=1
	l.coat=true
	l.hat=true
	l.scarf=true
	l.coins=1115
	l.needs=[84,95,95,58,80]
	l.position=Vector2(Life.OFFICE,334)
	game.sync_camera()
	game.request("enter")
	check(l.place=="lobby","arrive")
	await tick(18)
	await snap("lobby")
	game.request("lift")
	await tick(20)
	game.interact("pause")
	var left:float=game.timer
	game._process(4.)
	check(game.timer==left and l.minutes==541,"pause at queue")
	game.interact("pause")
	await tick(27)
	await snap("doors")
	await finish()
	check(l.place=="office" and l.minutes==558,"exit lift")
	await tick(23)
	await snap("floor")
	game.request("work")
	game.walk_room(.1,Vector2.DOWN)
	check(game.room_action=="" and l.work==0,"cancel a walk")
	game.request("work")
	await tick(17)
	await snap("walk")
	await finish()
	check(l.work==1 and l.panel=="","first assignment")
	await tick(14)
	await snap("call")
	await visit("assist")
	check(l.flags.has("assist") and l.coins==1123,"help")
	game.request("assist")
	check(game.room_dest.x<0 and l.coins==1123,"no second help payment")
	await visit("lunch")
	check(l.flags.has("lunch"),"lunch")
	game.request("meeting")
	await tick(53)
	await snap("conference")
	await finish()
	check(l.flags.has("meeting"),"briefing")
	await visit("work")
	check(l.work==2 and l.panel=="" and l.office_task()=="director","manager calls")
	await tick(20)
	await snap("director")
	game.request("work")
	check(game.timer==0 and game.room_dest.x<0,"no early delivery")
	await visit("director")
	check(l.panel=="boss","reached manager")
	await snap("choice")
	await tick(26)
	game.request("team")
	check(l.panel=="" and l.office_task()=="team" and not l.flags.has("team"),"pending collaboration")
	await tick(15)
	await snap("team")
	await finish()
	check(l.flags.has("team") and not l.flags.has("bonus"),"helped by other dept")
	await visit("work")
	check(l.work==3 and l.coins==1218 and l.total_pay()==95,"pay exactly once")
	await tick(18)
	await snap("pay")
	await visit("raise")
	check(l.total_pay()==95 and l.raised==1,"raise does not change today")
	await visit("leave")
	check(l.place=="street" and l.flags.has("off"),"go down")
	await tick(16)
	print("Office tour ",frame," frames / ",failures," failures")
	quit(1 if failures else 0)
