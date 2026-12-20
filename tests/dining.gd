extends "res://tests/shop_routes.gd"
## Exercise a paid order with a friend, including an interrupted meal.
## The inherited route driver checks walking, furniture, and save isolation.

func freeze_order() -> void:
	var d=game.store.crowd.dining
	game.request("pause")
	var clock:float=game.store.crowd.clock
	var pos:Vector2=d.staff_pos
	var timer:float=game.timer
	var progress:float=d.fraction()
	for i in 25: step()
	check(game.paused and game.timer==timer and game.store.crowd.clock==clock,"running during pause")
	check(pos==d.staff_pos and progress==d.fraction(),"tray advanced during pause")
	game.request("pause")

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	start("restaurant",true)
	act("rack1")
	act("cash")
	act("pick0")
	check(game.life.coins==184 and game.life.flags.get("paid_restaurant")==1,"incorrect bill")
	var minutes:int=game.life.minutes
	var hunger:int=game.life.needs[0]
	var s=game.store
	var d=s.crowd.dining
	game.request("seat")
	for i in 450:
		step()
		if game.animation=="table" and d.player_job!=null and d.chef==d.player_job: break
	check(d.player_job!=null and d.chef==d.player_job,"chef did not receive order")
	# Relaunch from a save during cooking. Only the paid bill is durable.
	game.timer=0.
	game.pending=""
	game.animation=""
	restore_save()
	check(d.player_job==null and game.life.flags.get("paid_restaurant")==1,"missing saved order")
	check(s.pal.who(game.life)==2,"lost companion")
	game.request("seat")
	var seen:={}
	var last:=0.
	for i in 450:
		var prev:Vector2=d.staff_pos
		step()
		check(s.can_stand(d.staff_pos) and d.staff_pos.distance_to(prev)<.38,"waiter crossed furniture or jumped")
		check(game.life.coins==184 and game.life.minutes==minutes and game.life.needs[0]==hunger,"early reward")
		if game.animation=="meal": break
		if game.animation!="table": continue
		check(s.pal.feet.distance_to(s.seat_peer())<.15,"did not wait for companion")
		check(d.player_job!=null and d.player_job.slot==1 and d.fraction()>=last,"wrong dish or backwards progress")
		last=d.fraction()
		var key:String="cook" if d.chef==d.player_job else (d.phase if d.tray==d.player_job else "queue")
		if key in ["cook","deliver"] and not seen.has(key): freeze_order()
		seen[key]=true
	for state in ["cook","pickup","deliver","present"]:
		check(state in seen,"missed "+state)
	check(game.animation=="meal" and d.player_job==null,"tray did not reach player")
	settle("meal")
	check(game.life.minutes==minutes+25 and game.life.needs[0]>hunger and game.life.flags.has("curry"),"no meal")
	check(game.life.bonds.get("2")==38 and game.life.flags.has("outing_done"),"no social reward")
	act("seat")
	check(game.life.coins==184 and game.life.minutes==minutes+25 and game.life.bonds.get("2")==38,"charged or rewarded twice")
	print("Dining: companion, cooking, pause, recovery, handoff and settlement. ",steps," ticks, ",failures," failures.")
	quit(1 if failures else 0)
