extends "res://tests/morning_stroll_play.gd"
## Take the current outfits through a full workday and the 3D riverside photo.
## Run like morning_closet_play.gd with a fresh output folder and preview force.
func steps() -> void:
	game.slot.path = out.path_join("day.bin")
	await super.steps()
	if failures: return
	if not await buttons("style_open"): return
	await wait_for(.55,"reopen")
	check(game.closet.pair==[[1,1,1,1,0],[2,2,2,2,0]],"still wearing morning choices")
	await buttons("style_cancel")

func buttons(id:String) -> bool:
	if id=="wash":
		for item in ["terrace_swap","style_open","style_pick_1","style_who_1","style_pick_2"]:
			if not await super.buttons(item): return false
		await wait_for(.6,"matching")
		check(game.flat.expanded and game.closet.who==1,"both cards on expanded layout")
		if not await super.buttons("style_save"): return false
	if id=="walk_hand" and game.stage:
		for bear in game.stage.actors:
			check(not bear.slot_on("Top") and not bear.slot_on("Shoes"),"3D stroll uses custom outfits")
	return await super.buttons(id)
