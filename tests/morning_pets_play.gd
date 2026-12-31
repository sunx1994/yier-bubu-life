extends "res://tests/morning_plans_play.gd"
## Live launcher, isolated photo directory, regular controls only.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	movie = video
	frame = 0
	pressed_at = -1.
	if not await outing(["wake_pair"]): return
	await wait_for(1.12,"morning")
	if not await tap("pet_open",2.04,"meet"): return
	if not await tap("pet_dog",1.34,"puppy"): return
	if not await tap("pet_cat",1.32): return
	if not await tap("pet_name",1.14): return
	if not await tap("pet_adopt",1.62,"family"): return
	if not await tap("pet_eat",1.62,"eat"): return
	await wait_for(2.1,"")
	if not await tap("pet_pet",1.14,"stroke"): return
	check(game.family.owner==0 and game.family.action=="pet","tap head to pet")
	await wait_for(1.88,"")
	if not await tap("pet_pet",1.51,"bubu"): return
	await wait_for(1.44,"")
	if not await tap("pet_play",1.25,"ball"): return
	await wait_for(2.67,"")
	if not await tap("pet_lens",1.1,"near"): return
	if not await tap("pet_photo",1.14,"photo"): return
	if not await tap("pet_sleep",2.15,"sleep"): return
	if not await tap("pet_back",1.46,"nap"): return
	check(game.companion and game.companion.action=="sleep","nap follows us back into the room")
	if not await tap("pet_open",1.15): return
	if not await tap("pet_sleep",1.25,"hello"): return
	if not await tap("pet_back",3.2,"roam"): return
	check(game.life.souvenirs.pet.bond==4 and game.life.souvenirs.pet.name=="年糕","family saved in live state")
	if not await tap("phone",.33): return
	if not await tap("phone_album",1.4,"album"): return
	check(game.memories.current().begins_with("kitten-") and game.memories.picture!=null,"actual pet portrait")
	if not await tap("album_frame",.92): return
	if not await tap("phone_close",1.36,"frame"): return
	check(game.memories.print_image!=null,"photo in living room")
	if not await tap("log_open",2.55,"diary"): return
	check(game.diary.kind=="pet" and game.diary.photo!=null and game.diary.data[2]=="adopt","today's adoption with portrait")
	if not await tap("log_close",.77): return
	# Carry the same pet, delivery and photo through an ordinary day and night.
	if not await tap("plan_open",1.18) or not await tap("plan_separate",.48): return
	if not await outing(["wash","out","leave_pair","guide","lift"]): return
	if not await buttons("work"): return
	for i in 640:
		if game.can_clock_out(): break
		await wait_for(.01,"")
	await wait_for(.89,"paid")
	check(game.shift.order=="paid" and game.shift.money==game.shift.JOB.fee,"Bubu delivered coffee once, no reload")
	if not await tap("plan_open",.78) or not await tap("plan_early",.85): return
	if not await outing(["plan_leave","guide"]): return
	await wait_for(1.5,"welcome")
	check(game.life.place=="night" and game.companion and game.companion.greeting,"greeting at the door")
	press(KEY_F2)
	await wait_for(1.3,"saved")
	check(game.slot.exists() and game.life.coins==50,"normal checkpoint")
	if not await buttons("sleep"): return
	for i in 360:
		if game.life.place=="report": break
		await wait_for(.01,"")
	if not await outing(["next","wake_pair"]): return
	if not await tap("pet_open",1.86,"tomorrow"): return
	check(game.life.day==2 and not game.family.fed(2) and game.family.data.bond==4,"new day and no loss")
	if not await tap("pet_eat",1.56,"growing"): return
	await wait_for(2.1,"friend")
	check(game.family.title()=="开始黏人" and game.family.data.bond==5,"new bond level")
	if not await tap("pet_back",1.28): return
	print("PETS PLAY ",frame," frames")
