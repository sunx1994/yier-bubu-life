extends "res://tests/morning_office_play.gd"
## Real launcher, pointer buttons and isolated photo/save paths. Record from the street.
func tap_shop(id:String,seconds:float,label:="") -> bool:
	if not await buttons("beans_"+id): return false
	await wait_for(seconds,label)
	return true

func drink(i:int) -> bool:
	if not await tap_shop("go",2.33,["florist","post","baker"][i]): return false
	if i==1 and not await tap_shop("swap",1.81,"swap"): return false
	if not await tap_shop(["one","two","three"][i],.26,"brew" if i==0 else ""): return false
	for j in 100:
		if game.baristas.exact(): break
		await wait_for(.01,"")
	if not await tap_shop("go",1.84,"design" if i==0 else ""): return false
	if not await tap_shop("one" if i==1 else "two",.62,["milk","ice","fruit"][i]): return false
	await wait_for(2.17,["latte","black","berry"][i])
	if not await tap_shop("go",2.36,["mian","orange","bread"][i]): return false
	check(game.baristas.ledger.scores[i]==2,"two tips on order "+str(i))
	if i==0 and not await tap_shop("photo",.85,""): return false
	return true

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	for i in 150:
		if game.can_open_shop(): break
		await wait_for(.01,"")
	var l = game.life
	var start:int = l.minutes
	var wallet:int = l.coins
	var other:int = game.shift.money
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.36,"street")
	if not await tap_shop("open",1.93,"opening"): return
	if not await tap_shop("shop",1.22,""): return
	if not await tap_shop("fill",1.7,"order"): return
	if not await tap_shop("go",1.97,"stock"): return
	check(l.coins==wallet-12,"supplies")
	for i in 3:
		if not await drink(i): return
	check(l.minutes==start+45 and l.coins==wallet-12 and game.shift.money==other,"unpaid sales")
	if not await tap_shop("go",2.26,"checkout"): return
	if not await tap_shop("go",2.11,"paid"): return
	check(l.coins==wallet+13 and game.shift.money==other+12,"one payout")
	if not await tap_shop("group",3.07,"together"): return
	if not await tap_shop("photo",1.15,""): return
	if not await tap_shop("back",.58): return
	if not await tap_shop("back",1.39,"back"): return
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.27,"album")
	check(game.memories.current().begins_with("roastery-") and game.memories.names.size()==2,"real photos")
	if not await buttons("album_frame") or not await buttons("phone_close"): return
	if not await outing(["sat_home"]): return
	await wait_for(1.57,"home")
	if not await tap_shop("book",2.4,"book"): return
	if not await tap_shop("back",.34): return
	press(KEY_F2)
	await wait_for(1.64,"saved")
	check(game.slot.exists() and l.place=="night" and l.coins==wallet+13 and game.shift.money==other+12,"home save")
	movie = false
	print("ROASTERY PLAY ",frame," frames")
