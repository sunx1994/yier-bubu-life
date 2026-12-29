extends "res://tests/morning_stroll.gd"
## Headless. All fixture photographs and checkpoints live in a new temp folder.
var folder := ""
const OLD := "river-2026-04-01T18-29-01-17.png"
const NEW := "river-2026-04-01T18-30-02-22-d6-m1061.png"

func evening():
	var c = meeting()
	c.album = folder
	c.request("guide")
	tick(c,1200)
	check(c.life.place=="night" and c.shift.meet=="home" and c.available(),"return via 2D")
	return c

func photos() -> void:
	var c = evening()
	var book = c.memories
	var before := take(c)
	key(c,KEY_P)
	key(c,KEY_3)
	check(c.phone.page=="album" and not book.picture and book.current()=="","empty album")
	key(c,KEY_LEFT)
	key(c,KEY_F2)
	key(c,KEY_TAB)
	key(c,KEY_E)
	check(not c.slot.exists() and c.phone.page=="album" and not c.lead_bubu,"album owns input")
	key(c,KEY_ESCAPE)
	check(c.phone.page=="home","back to phone")
	key(c,KEY_2)
	check(c.phone.page=="calendar","existing calendar")
	key(c,KEY_ESCAPE)
	var fixture := Image.create(1280,720,false,Image.FORMAT_RGB8)
	for name in [NEW,OLD]:
		fixture.fill(Color.BLUE if name==NEW else Color.RED)
		check(fixture.save_png(folder.path_join(name))==OK,"FIXTURE "+name)
	var damaged := FileAccess.open(folder.path_join("river-9999.png"),FileAccess.WRITE)
	damaged.store_string("not a photograph")
	damaged.close()
	key(c,KEY_3)
	check(book.picture!=null and book.current()==NEW and book.caption()=="第 6 天    17:41","new day and time, damaged file skipped")
	c.request("album_star")
	c.request("album_frame")
	check(book.framed==NEW and book.print_image!=null and NEW in book.stars,"favorite and frame")
	key(c,KEY_RIGHT)
	check(book.current()==OLD and book.caption()=="2026.04.01    18:29","legacy date")
	c.request("album_frame")
	check(book.framed==OLD and not OLD in book.stars,"change frame independently")
	c.request("album_filter")
	check(book.current()==NEW and book.names.size()==1,"filter")
	c.request("album_star")
	check(book.current()=="" and not book.picture,"remove last favorite in filter")
	c.request("album_filter")
	c.request("album_star")
	key(c,KEY_P)
	check(take(c)==before and not book.picture,"no clock, wages or daily stats spent")
	key(c,KEY_F2)
	check(c.slot.exists(),"checkpoint after album")
	c.free()
	c = trial()
	c.album = folder
	key(c,KEY_F3)
	tick(c,3)
	book = c.memories
	check(c.life.place=="night" and book.framed==OLD and book.print_image and NEW in book.stars,"cold launch and F3")
	c.request("frame_album")
	check(c.phone.page=="album" and book.current()==OLD,"tap frame opens selected photograph")
	c.request("album_frame")
	check(book.framed=="" and not book.print_image,"take down")
	c.request("album_frame")
	key(c,KEY_P)
	check(DirAccess.rename_absolute(folder.path_join(OLD),folder.path_join("missing.png"))==OK,"FIXTURE move original")
	c.request("frame_album")
	check(not book.print_image and book.framed=="" and book.current()==NEW,"missing framed photo recovers")
	key(c,KEY_P)
	c.free()

func shared(cooked:bool) -> void:
	var c = evening()
	var start:int = c.life.minutes
	var id := "cook" if cooked else "dinner"
	if cooked:
		for action in ["fridge","fridge","prep","stove"]: act(c,action)
		check(c.Flat.ingredient(c.life)=="plate" and c.life.minutes==start+10,"one cooked plate")
		key(c,KEY_TAB)
		check(c.lead_bubu,"Bubu invites")
	var stamp := take(c)
	var stats:Array = c.breakfast.needs.duplicate()
	c.request(id)
	check(c.phase==c.Phase.MEAL,"supper choice")
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and take(c)==stamp,"cancel at prompt")
	c.request(id)
	key(c,KEY_E)
	tick(c,5)
	check(c.breakfast.arrival=="table" and not c.slot.allowed(c,false),"both walk, no mid-route checkpoint")
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and take(c)==stamp,"cancel approach")
	c.request(id)
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing: break
		tick(c,1)
	check(c.animation==id and c.pending==id and c.breakfast.sharing,"one shared held action "+id)
	check(c.room_pos.distance_to(c.Flat.SPOTS.dinner)<.15 and c.bubu.distance_to(c.Breakfast.LEFT_CHAIR)<.15,"opposite seats")
	key(c,KEY_TAB)
	key(c,KEY_E)
	key(c,KEY_P)
	key(c,KEY_F3)
	check(take(c)==stamp and c.breakfast.needs==stats and c.phone.page=="","no early award or loading")
	tick(c,360)
	check(c.life.minutes==start+(35 if cooked else 30) and c.life.flags.has(id),"original time exactly once")
	check(c.Flat.ingredient(c.life)=="fridge" and not c.flat.hungry(c.life),"no leftover plate")
	check(c.breakfast.needs[0]==mini(100,stats[0]+(58 if cooked else 48)),"feed Bubu once")
	check(c.life.coins==150 and c.shift.money==18,"wallets untouched")
	var final_state := take(c)
	var final_bubu:Array = c.breakfast.needs.duplicate()
	act(c,id)
	act(c,"share_meal")
	check(take(c)==final_state and c.breakfast.needs==final_bubu,"no second supper")
	key(c,KEY_F2)
	c.free()
	c = trial()
	c.album = folder
	key(c,KEY_F3)
	check(c.life.place=="night" and not c.flat.hungry(c.life) and c.breakfast.needs==final_bubu,"cold F3 after meal")
	c.free()

func solo() -> void:
	var c = evening()
	var d = evening()
	d.shift.active = false
	var stats:Array = c.breakfast.needs.duplicate()
	act(d,"dinner")
	c.request("dinner")
	act(c,"eat_alone")
	check(take(c)==take(d) and c.life.flags.has("dinner"),"solo matches original dinner")
	check(c.breakfast.needs==stats,"solo leaves Bubu unchanged")
	c.free()
	d.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("memories-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	photos()
	shared(false)
	shared(true)
	solo()
	print("MORNING MEMORIES ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
