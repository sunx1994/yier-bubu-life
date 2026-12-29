extends "res://tests/morning_lunch.gd"
## Stage J wrap checks. Isolated album and checkpoint only. FIXTURE marks prepared state.
## Headless by default. With a window, pass -- OUTPUT for stills and live timings.

var shots := ""
var graphical := false

func shot(c, label: String, size := Vector2i(1280, 720)) -> void:
	if shots == "" or not graphical:
		return
	root.size = size
	DisplayServer.window_set_size(size)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(shots.path_join(label + ".png")) == OK, "shot " + label)

func watch(c, n: int) -> void:
	for i in n:
		c._process(1. / 60.)
		await process_frame
		await RenderingServer.frame_post_draw

func sample(seconds: float, label: String) -> void:
	var start := Time.get_ticks_usec()
	var previous := 0
	var peak := 0.0
	var count := 0
	while (Time.get_ticks_usec() - start) * 0.000001 < seconds:
		await process_frame
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if previous:
			peak = maxf(peak, (now - previous) * 0.001)
		previous = now
		count += 1
	var elapsed := (Time.get_ticks_usec() - start) * 0.000001
	print(label, "  fps=", snappedf(count / maxf(elapsed, 0.001), 0.1), "  peak_ms=", snappedf(peak, 0.1), "  frames=", count)

func monday():
	var c = trial()
	c.album = folder
	c.slot.path = path
	act(c, "wake_pair")
	act(c, "wash")
	check(c.offer_bento(), "FIXTURE Monday kitchen")
	return c

func notes() -> void:
	# FIXTURE: both cake directions, unshared coffee, first Monday and stale week.
	var l = Life.new()
	l.day = 8
	l.souvenirs.coffee_date = {"day": 7, "yier": "cake", "bubu": "coffee", "shared": true}
	Box.pack(l, "toast", false)
	var b := Box.today(l)
	check(b.cake and Box.letter(b)[0].contains("第一口蛋糕"), "Yier shared cake")
	l.flags.erase("bento")
	l.souvenirs.coffee_date = {"day": 7, "yier": "coffee", "bubu": "cake", "shared": true}
	Box.pack(l, "egg", true)
	b = Box.today(l)
	check(b.get("received") == true and Box.letter(b)[0].contains("昨天那颗草莓"), "Bubu shared cake")
	l.flags.erase("bento")
	l.souvenirs.coffee_date.shared = false
	Box.pack(l, "egg", false)
	b = Box.today(l)
	check(not b.cake and not Box.letter(b)[0].contains("昨天"), "ordered without sharing")
	l.flags.erase("bento")
	l.day = 1
	l.souvenirs.clear()
	Box.pack(l, "egg", true)
	b = Box.today(l)
	check(not b.cake and Box.letter(b)[0].contains("帮忙"), "first Monday invents nothing")
	l.flags.erase("bento")
	l.day = 8
	l.souvenirs.coffee_date = {"day": 0, "yier": "cake", "bubu": "coffee", "shared": true}
	Box.pack(l, "toast", false)
	check(not Box.today(l).cake, "old week is not yesterday")

func packing() -> void:
	var c = monday()
	var clock: int = c.life.minutes
	var coins: int = c.life.coins
	c.request("bento_offer")
	c.request("bento_toast")
	c.request("bento_egg")
	check(c.bento == "help" and c.dish == "toast", "reselect stays on help")
	key(c, KEY_ESCAPE)
	check(c.bento == "" and c.life.minutes == clock and c.life.coins == coins, "cancel choose is free")
	c.request("bento_offer")
	c.request("bento_egg")
	c.request("bento_solo")
	c.request("bento_both")
	check(c.bento == "walking" and not c.helping, "first helper choice wins")
	tick(c, 690)
	var b := Box.today(c.life)
	check(not b.is_empty() and b.dish == "egg" and not b.together, "solo egg packed once")
	check(c.life.minutes == clock + 10 and c.life.coins == coins, "one ten-minute charge")
	c.request("bento_offer")
	c.request("bento_solo")
	check(c.bento == "" and c.life.minutes == clock + 10, "no second box")
	act(c, "breakfast")
	act(c, "share_meal")
	check(c.life.flags.has("breakfast") and not Box.today(c.life).is_empty(), "breakfast stays independent")
	c.free()

	c = monday()
	make_box(c, true, true)
	b = Box.today(c.life)
	check(not b.is_empty() and b.dish == "toast" and b.together, "together toast")
	c.free()

func office_paths() -> void:
	var c = monday()
	make_box(c, false, false)
	if not commute(c):
		c.free()
		return
	var b := Box.today(c.life)
	key(c, KEY_TAB)
	check(c.shift.brown, "switch to Bubu after arrival")
	c.request("pair_order")
	tick(c, 40)
	key(c, KEY_TAB)
	check(not c.shift.brown and c.life.place == "office", "switch back while Bubu delivers")
	c.request("bento_message")
	check(c.phone.page == "bubu" and b.read, "message opens Bubu chat")
	key(c, KEY_1)
	key(c, KEY_1)
	check(b.reply == 0, "one reply only")
	key(c, KEY_ESCAPE)
	check(c.phone.page == "home", "back to phone home")
	key(c, KEY_3)
	check(c.phone.page == "album", "album still reachable")
	key(c, KEY_ESCAPE)
	key(c, KEY_4)
	check(c.phone.page == "bubu", "return to Bubu chat")
	key(c, KEY_P)
	if not reach(c, "work", func(): return c.life.work == 1) or not reach(c, "meeting", func(): return c.life.flags.has("meeting")):
		c.free()
		return
	act(c, "lunch")
	act(c, "bento_open")
	key(c, KEY_C)
	key(c, KEY_C)
	check(b.photo and not b.eaten, "photo without eating")
	key(c, KEY_ESCAPE)
	check(c.bento == "" and not c.life.flags.has("lunch"), "cancel after opening")
	act(c, "lunch")
	act(c, "bento_open")
	var before := take(c)
	act(c, "bento_eat")
	act(c, "bento_eat")
	tick(c, 280)
	check(b.eaten and c.life.flags.has("lunch"), "eat once")
	var eaten := take(c)
	act(c, "lunch")
	check(take(c) == eaten, "no second lunch settlement")
	check(c.life.coins == before[3], "bento does not spend coins")
	c.free()

	c = monday()
	make_box(c, true, false)
	if commute(c) and reach(c, "work", func(): return c.life.work == 1):
		c.request("pal%d" % (c.life.job_index() * 2))
		c.request("invite")
		for i in 1400:
			if c.life.flags.has("lunch_pal"):
				break
			tick(c, 1)
		check(c.life.flags.has("lunch") and c.life.flags.has("lunch_pal"), "colleague lunch first")
		check(not Box.today(c.life).eaten, "colleague meal does not eat the box")
		act(c, "lunch")
		check(c.bento == "" and c.life.flags.has("lunch"), "bento blocked after colleague lunch")
	c.free()

	c = monday()
	make_box(c, false, true)
	if commute(c) and reach(c, "work", func(): return c.life.work == 1) and reach(c, "meeting", func(): return c.life.flags.has("meeting")):
		act(c, "lunch")
		act(c, "bento_open")
		key(c, KEY_ESCAPE)
		check(not c.life.flags.has("lunch"), "open then cancel keeps lunch free")
		c.request("pal%d" % (c.life.job_index() * 2))
		c.request("invite")
		for i in 1400:
			if c.life.flags.has("lunch_pal"):
				break
			tick(c, 1)
		check(c.life.flags.has("lunch_pal") and not Box.today(c.life).eaten, "colleague lunch after cancel")
	c.free()

func missed_and_next() -> void:
	var c = monday()
	make_box(c, true, false)
	if not commute(c):
		c.free()
		return
	for id in ["work", "meeting", "rest", "work", "director", "team", "work", "leave", "guide"]:
		act(c, id)
	check(c.life.place == "night" and not Box.today(c.life).eaten and not c.life.flags.has("lunch"), "left without eating")
	check(c.flat.sofa_open(c).contains("没吃上"), "evening missed line")
	for id in ["sleep", "next", "wake_pair"]:
		act(c, id)
	check(c.life.day == 2 and Box.today(c.life).is_empty() and not c.note.contains("草莓吐司"), "missed box is not a Tuesday memory")
	c.free()

	c = trial()
	c.album = folder
	c.slot.path = path
	# FIXTURE: next Monday after a finished toast, without replaying the week.
	c.life.day = 8
	c.life.souvenirs.last_bento = {"day": 14, "dish": "toast", "together": false, "cake": false, "received": false, "arrived": true, "read": true, "reply": 1, "photo": true, "eaten": true}
	c.life.day = 15
	act(c, "wake_pair")
	check(c.life.day == 15 and c.note.contains("午餐交给我"), "next Monday offers a new box")
	check(Box.yesterday(c.life).contains("草莓吐司"), "last toast stays in household memory")
	act(c, "wash")
	check(c.offer_bento(), "next Monday can pack again")
	make_box(c, false, false)
	check(Box.today(c.life).dish == "egg" and c.life.day == 15, "new week new box")
	key(c, KEY_F2)
	check(not c.slot.exists() or c.life.place == "home", "home morning stays temporary")
	c.free()

	c = monday()
	make_box(c, false, true)
	if commute(c):
		key(c, KEY_F2)
		check(c.slot.exists(), "office checkpoint after arrival")
		c.free()
		c = trial()
		c.album = folder
		c.slot.path = path
		key(c, KEY_F3)
		check(Box.today(c.life).get("arrived", false) and Box.today(c.life).together, "F3 restores Monday bag")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("lunch-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	notes()
	packing()
	office_paths()
	missed_and_next()

	if graphical:
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = monday()
		c.set_process(true)
		c.request("bento_offer")
		await shot(c, "choose_1280")
		await sample(2.0, "choose_1280")
		c.request("bento_toast")
		await shot(c, "help_1280")
		c.request("bento_both")
		for i in 280:
			if c.bento == "packing":
				break
			tick(c, 1)
			await process_frame
		await watch(c, 90)
		await shot(c, "packing_1280")
		tick(c, 240)
		if commute(c):
			c.request("bento_message")
			await shot(c, "phone_1280")
			key(c, KEY_2)
			await shot(c, "reply_1280")
			key(c, KEY_P)
			if reach(c, "work", func(): return c.life.work == 1) and reach(c, "meeting", func(): return c.life.flags.has("meeting")):
				act(c, "lunch")
				await shot(c, "closed_1280")
				act(c, "bento_open")
				await watch(c, 80)
				await shot(c, "letter_1280")
				key(c, KEY_C)
				await shot(c, "photo_1280")
				act(c, "bento_eat")
				await watch(c, 50)
				await shot(c, "eat_1280")
				tick(c, 200)
		c.free()

		c = monday()
		c.set_process(true)
		c.request("bento_offer")
		await shot(c, "choose_1120", Vector2i(1120, 630))
		c.request("bento_egg")
		await shot(c, "help_1120", Vector2i(1120, 630))
		c.request("bento_solo")
		for i in 280:
			if c.bento == "packing":
				break
			tick(c, 1)
			await process_frame
		await watch(c, 90)
		await shot(c, "packing_1120", Vector2i(1120, 630))
		tick(c, 240)
		if commute(c):
			c.request("bento_message")
			await shot(c, "phone_1120", Vector2i(1120, 630))
			key(c, KEY_1)
			key(c, KEY_P)
			if reach(c, "work", func(): return c.life.work == 1) and reach(c, "meeting", func(): return c.life.flags.has("meeting")):
				act(c, "lunch")
				await shot(c, "closed_1120", Vector2i(1120, 630))
				act(c, "bento_open")
				await watch(c, 80)
				await shot(c, "letter_1120", Vector2i(1120, 630))
				key(c, KEY_C)
				await shot(c, "photo_1120", Vector2i(1120, 630))
		await sample(2.0, "phone_1120")
		c.free()

	print("MORNING_LUNCH_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
