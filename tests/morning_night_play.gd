extends "res://tests/morning_memories_play.gd"
## Follow the real launcher route through work, riverside, album and dinner.
## Capture only the last part, using the same mouse input and an isolated album.
var capture_night := false

func steps() -> void:
	capture_night = video
	video = false
	await super.steps()

func buttons(id:String) -> bool:
	if id=="share_meal" and game.life.place=="night":
		movie = capture_night
		frame = 0
		pressed_at = -1.
		await wait_for(.77,"choice")
	return await super.buttons(id)

func hold_until(action:String) -> bool:
	for i in 480:
		if game.animation==action or (action=="hug" and game.phase==game.Phase.HUG): return true
		await wait_for(.01,"")
	check(false,"missing "+action)
	return false

func bedtime() -> void:
	var at:int = game.life.minutes
	if not await buttons("night_sofa"): return
	if not await hold_until("relax"): return
	await wait_for(1.77,"sofa")
	await wait_for(1.69,"lean")
	await wait_for(4.85,"evening")
	if not await buttons("night_bed"): return
	if not await hold_until("hug"): return
	await wait_for(1.81,"hug")
	await wait_for(2.84,"goodnight")
	check(game.life.minutes==at+20 and game.phase==game.Phase.BEDSIDE,"one rest and uncharged hug")
	if not await buttons("night_again"): return
	await wait_for(3.78,"")
	if not await buttons("night_tuck"): return
	await wait_for(1.62,"lay")
	await wait_for(1.33,"quilt")
	await wait_for(1.03,"dream")
	await wait_for(2.26,"report")
	check(game.life.day==1 and game.life.place=="report","first report")
	if not await buttons("next"): return
	await wait_for(1.7,"morning")
	if not await buttons("wake_pair"): return
	await wait_for(2.27,"stretch")
	await wait_for(3.3,"tomorrow")
	check(game.life.day==2 and game.life.place=="home" and game.breakfast.active and game.bubu==game.Evening.BEDSIDE,"both awake by bed")
	if not await buttons("to_bubu"): return
	await wait_for(1.08,"bubu")
	check(game.lead_bubu and game.life.coins==150 and game.shift.money==18,"normal switch and both wallets")
