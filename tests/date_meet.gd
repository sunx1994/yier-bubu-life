extends SceneTree
## godot --headless --path . --script tests/date_meet.gd
const Life = preload("res://scripts/life.gd")
const Phone = preload("res://scripts/phone.gd")
const Dates = preload("res://scripts/dates.gd")
const DateMeet = preload("res://scripts/date_meet.gd")
const Social = preload("res://scripts/colleagues.gd")
var game
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failures += 1

func book() -> void:
	var l = game.life
	l.phone_preview = true
	l.day = 5
	l.place = "office"
	l.work = 3
	l.minutes = 1050
	l.bonds[str(Phone.LIN_MO)] = Life.Colleagues.FRIEND
	l.coins = 80
	Phone.deliver(l)
	Phone.reply(l, "accept")
	l.new_day()
	l.execute("wake")
	l.execute("wash")
	l.execute("out")
	l.minutes = 14 * 60
	game.mall.enter(game)
	l.flags.mall_feet = DateMeet.MALL_MEET
	game.room_pos = DateMeet.MALL_MEET
	game.sync_camera()

func run() -> void:
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	await process_frame
	book()
	var l = game.life
	check(DateMeet.waiting(l) and DateMeet.visible(game) and DateMeet.action(game) == "date_meet", "Lin Mo waits on 1F")
	DateMeet.handle(game, "date_meet")
	check(game.pending == "date_meet" and game.animation == "greet", "greet shot")
	game._process(game.duration)
	check(l.phone.get("met", false) and int(l.flags.get("partner", -1)) == Phone.LIN_MO, "became companion")
	check(game.mall.plans.destination == "cinema", "lead to the film")
	var early = game.Life.new()
	game.life = early
	game.prepare_life()
	book()
	l = game.life
	l.minutes = 13 * 60
	game.room_pos = DateMeet.MALL_MEET
	check(DateMeet.action(game) == "date_wait" and not DateMeet.waiting(l), "early wait action")
	DateMeet.handle(game, "date_wait")
	check(l.minutes == 14 * 60 and DateMeet.waiting(l) and DateMeet.action(game) == "date_meet", "wait until they arrive")
	var late = game.Life.new()
	game.life = late
	game.prepare_life()
	book()
	l = game.life
	l.change(0, 31, [0, 0, 0, 0, 0])
	game.room_pos = DateMeet.MALL_MEET
	check(l.phone.get("left", false) and DateMeet.action(game) == "" and not DateMeet.visible(game), "late arrival empty")
	street()
	monday()
	print("Date meetup: ", failures, " failures.")
	quit(1 if failures else 0)

func street() -> void:
	game.life = game.Life.new()
	game.prepare_life()
	var l = game.life
	l.phone_preview = true
	l.day = 5
	l.place = "office"
	l.bonds[str(0)] = Life.Colleagues.FRIEND
	check(Dates.offer(l, 0, 0) and Phone.reply(l, "accept"), "bakery invite")
	l.new_day()
	l.execute("wake")
	l.execute("wash")
	l.execute("out")
	l.minutes = 10 * 60
	l.place = "street"
	l.position = DateMeet.waiter_street(game)
	game.sync_camera()
	check(DateMeet.waiting(l) and DateMeet.visible(game) and DateMeet.action(game) == "date_meet", "Xiaoman waits at bakery")
	DateMeet.handle(game, "date_meet")
	game._process(game.duration)
	check(l.phone.get("met", false) and int(l.flags.get("partner", -1)) == 0, "street companion")

func monday() -> void:
	game.life = game.Life.new()
	game.prepare_life()
	var l = game.life
	l.phone_preview = true
	l.day = 5
	l.place = "office"
	l.work = 3
	l.minutes = 1050
	l.bonds[str(Phone.LIN_MO)] = Life.Colleagues.FRIEND
	Phone.deliver(l)
	Phone.reply(l, "accept")
	l.new_day()
	l.phone.met = true
	l.phone.kept = true
	l.new_day()
	l.new_day()
	l.place = "office"
	l.work = 0
	l.flags.seat = Phone.LIN_MO
	game.sync_camera()
	game.room_pos = game.hq.spot("smalltalk", l)
	check(Dates.due(l, Phone.LIN_MO) and Social.response(l, Phone.LIN_MO) == Dates.ending(Phone.LIN_MO, true), "Monday office line")
	check(game.hq.social_action(game, "smalltalk") and game.pending == "smalltalk", "office chat starts")
	game._process(game.duration)
	check(l.phone.get("followup", false) and not Dates.due(l, Phone.LIN_MO), "Monday visit once")
