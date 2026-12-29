extends "res://tests/morning_stroll.gd"
## Verify using a private day checkpoint. No access to the player's album.
const Looks = preload("res://scripts/morning/closet/looks.gd")

func defaults_and_guards() -> void:
	var c = trial()
	var both := [Looks.ORIGINAL,Looks.ORIGINAL]
	check(Looks.read(c.life)==both and not c.life.souvenirs.has("closet"),"old game has original outfits")
	key(c,KEY_I)
	check(not c.closet and not c.studio,"sleep has priority")
	c.life.souvenirs.closet = {"yier":[1,8,3,-1,0],"bubu":["x",3,3]}
	check(Looks.read(c.life)==[[1,0,3,0,0],Looks.ORIGINAL],"invalid slots use safe defaults")
	c.life.souvenirs.closet = 7
	check(Looks.read(c.life)==both,"invalid records are optional")
	c.life.souvenirs.erase("closet")
	act(c,"wake_pair")
	c.life.flags.ingredient = "hand"
	key(c,KEY_I)
	check(not c.closet,"no wardrobe while carrying food")
	c.life.flags.erase("ingredient")
	c.paused = true
	key(c,KEY_I)
	check(not c.closet,"pause")
	c.paused = false
	c.life.panel = "atlas"
	key(c,KEY_I)
	check(not c.closet,"no nested panels")
	c.life.panel = ""
	for i in 2:
		var expanded:bool = c.flat.expanded
		var before := take(c)
		var feet := [c.room_pos,c.bubu]
		var keeps:Dictionary = c.life.souvenirs.duplicate(true)
		key(c,KEY_I)
		check(c.closet!=null and c.life.panel=="closet" and not c.studio,"enter and defer stage")
		if not c.closet: break
		tick(c,6)
		check(c.studio!=null and c.studio.actors.size()==2,"two independent actors")
		c.request("style_pick_1")
		key(c,KEY_TAB)
		c.request("style_pick_2")
		check(c.closet.pair==[Looks.PRESETS[1],Looks.PRESETS[2]],"switch without changing partner")
		c.request("style_match")
		c.request("style_tab_3")
		c.request("style_pick_3")
		check(c.closet.selected()==3 and c.closet.pair==[Looks.PRESETS[2],[2,2,3,2,0]],"matching copies, then independent shoes")
		check(c.closet.pose==1 and c.studio.tailors[1].pieces.lemonShoes[0].visible,"walk in boots")
		c.request("style_tab_5")
		c.request("style_pick_1")
		tick(c,60)
		check(is_equal_approx(c.closet.angle,PI) and c.studio.actors[1].slot_on("Pack"),"automatic back view")
		key(c,KEY_LEFT)
		tick(c,60)
		check(absf(c.closet.angle-PI*.5)<.001,"turn a quarter")
		for k in [KEY_F2,KEY_F3,KEY_F6,KEY_P]: key(c,k)
		c.request("wash")
		tick(c,80)
		check(not c.slot.exists() and c.flat.expanded==expanded and not c.paused and not c.lead_bubu,"no underlying input")
		key(c,KEY_ESCAPE)
		check(not c.closet and not c.studio and c.life.panel=="" and c.can_dress(),"close and release")
		check(before==take(c) and keeps==c.life.souvenirs and feet==[c.room_pos,c.bubu],"cancel preserves both actors and day")
		key(c,KEY_F6)
		tick(c,70)
		check(c.flat.expanded!=expanded,"swap between original and expanded layouts")
	c.free()

func save_and_ride() -> void:
	var c = trial()
	act(c,"wake_pair")
	var before := take(c)
	key(c,KEY_I)
	tick(c,5)
	if not c.studio:
		check(false,"missing wardrobe")
		c.free()
		return
	for i in 2:
		c.request("style_who_"+str(i))
		for n in [1,2,3,0]:
			c.request("style_pick_"+str(n))
			var a = c.studio.actors[i]
			check(c.closet.selected()==n and a.slot_on("Top")==(n==0) and a.slot_on("Shoes")==(n==0),"base layer visibility")
			for j in [1,2,3]:
				var kit:String = Looks.STYLES[j]
				for suffix in ["","Top","Pants","Shoes"]:
					var correct := true
					for node in c.studio.tailors[i].pieces[kit+suffix]:
						if node.visible!=(n==j) or not node.get_parent() is BoneAttachment3D: correct = false
					check(correct,"joint and visibility: "+kit+suffix)
		c.request("style_pick_"+str(1+2*i))
	key(c,KEY_E)
	var expected := [Looks.PRESETS[1],Looks.PRESETS[3]]
	check(before==take(c) and Looks.read(c.life)==expected,"no fees or time charged on save")
	key(c,KEY_I)
	check(c.closet.pair==expected,"reopen wardrobe")
	c.request("style_match")
	key(c,KEY_ESCAPE)
	check(Looks.read(c.life)==expected,"cancel edit of saved look")
	act(c,"wash")
	act(c,"out")
	act(c,"leave_pair")
	check(c.offer_ride(),"normal morning still playable")
	key(c,KEY_I)
	check(not c.closet,"no street wardrobe")
	key(c,KEY_F2)
	check(c.slot.exists(),"independent day save")
	c.free()
	c = trial()
	key(c,KEY_F3)
	check(c.offer_ride() and Looks.read(c.life)==expected,"new game instance restores outfits at door")
	if not c.offer_ride():
		c.free()
		return
	step(c,"start")
	check(c.stage and c.stage.outdoor_hats.size()==2,"outdoor outfits")
	if c.stage and c.stage.outdoor_hats.size()==2:
		step(c,"board")
		for i in 2:
			check(c.stage.hats[i].visible and not c.stage.outdoor_hats[i].visible,"helmet replaces hat")
		check(not c.stage.bears[0].bear.parts.Belly.visible,"taking off pack preserves jacket")
		c.request("ride_guide")
		for i in 1500:
			tick(c,1)
			if c.ride.ready_to_park(): break
		step(c,"park")
		check(c.ride.parked and c.life.coins==48 and c.life.minutes==478,"unmodified commute cost")
		for i in 2:
			check(not c.stage.hats[i].visible and c.stage.outdoor_hats[i].visible,"restore hat after parking")
		check(not c.stage.bears[0].slot_on("Pack") and c.stage.bears[1].slot_on("Pack"),"original bags after parking")
	c.free()

func evening_outfits() -> void:
	var c = meeting()
	var s := Looks.new(c.life)
	s.choose(3)
	s.save(c.life)
	key(c,KEY_H)
	tick(c,60)
	check(c.stroll and c.stage!=null,"walk opens")
	if c.stage:
		check(not c.stage.actors[0].slot_on("Top") and c.stage.actors[1].slot_on("Top"),"only one bear changed")
		key(c,KEY_H)
		tick(c,60)
		key(c,KEY_K)
		tick(c,60)
		check(not c.stroll and Looks.read(c.life)[0]==Looks.PRESETS[3],"stroll exit leaves outfit intact")
	c.life.place = "night"
	c.shift.meet = "home"
	tick(c,60)
	key(c,KEY_I)
	check(c.closet!=null,"evening at home")
	c.request("style_pick_0")
	key(c,KEY_ENTER)
	check(not c.life.souvenirs.has("closet"),"both pajamas remove optional record")
	c.free()

func run() -> void:
	defaults_and_guards()
	save_and_ride()
	evening_outfits()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("CLOSET ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
