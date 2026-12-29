extends "res://tests/morning_corners_play.gd"
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("after.bin")
	press(KEY_F3)
	await wait_for(2.4,"load")
	check(game.life.day==7 and game.nest.complete() and not game.flat.expanded,"compact saved home")
	var money:int=game.life.coins
	var minutes:int=game.life.minutes
	if failures or not await buttons("nest_open"): return
	for i in 230:
		if game.draft: break
		await wait_for(.01,"")
	await wait_for(.65,"book")
	if not await buttons("nest_board"): return
	if not await buttons("nest_gifts"): return
	if not await place_gift("rug",Vector2(6.75,2),"rug"): return
	if not await place_gift("cart",Vector2(8.75,2.5),"cart"): return
	if not await place_gift("tulip",Vector2(4.25,5.5),"tulip"): return
	if not await place_gift("cloud",Vector2(12.5,7.25),"cloud"): return
	if not await buttons("nest_review"): return
	await wait_for(1.05,"preview")
	if not await buttons("nest_yes"): return
	await wait_for(1.5,"done")
	if not await buttons("nest_back"): return
	await wait_for(1.,"compact")
	check(game.flat.positions.size()==4 and money==game.life.coins and minutes==game.life.minutes,"free furniture and normal time")
	print("R3 compact 1120x630, ",game.flat.positions.size()," gifts at ",game.life.clock())
