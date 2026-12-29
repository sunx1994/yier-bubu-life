extends "res://tests/morning_boutique.gd"
## Exercise the real wardrobe, rigs, day clock and sleep route. Private test checkpoint.
const Looks = preload("res://scripts/morning/closet/looks.gd")
const Daily = preload("res://scripts/morning/closet/daily.gd")

func pieces(d,key:String) -> Array:
	return d.layers(key).map(func(row): return row[0])

# The uncompressed PNGs are authoring references. Compare the face at its
# original 1:1 sprite coordinates before any screen zoom or warm lighting.
func face_pixels() -> void:
	var d := Daily.new()
	d.pair = [Looks.PRESETS[4],Looks.PRESETS[5]]
	var region := Rect2i(80,90,136,70)
	for key in ["bear/front","morning/front"]:
		var src := Image.new()
		var art := Image.new()
		var file:String = "res://assets/morning/daily/"+key.replace("/","-")+".png"
		if src.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/"+key+".png"))!=OK or art.load_png_from_buffer(FileAccess.get_file_as_bytes(file))!=OK:
			check(false,"missing face reference "+key)
			continue
		src.convert(Image.FORMAT_RGBA8)
		art.convert(Image.FORMAT_RGBA8)
		var composed := Image.create(src.get_width(),src.get_height(),false,Image.FORMAT_RGBA8)
		for row in d.layers(key):
			composed.blend_rect(art,Rect2i(row[1],row[2],row[3],row[4]),Vector2i(row[5],row[6]))
		check(src.get_region(region).get_data()==composed.get_region(region).get_data(),"original face pixels "+key)

func coverage() -> void:
	var d := Daily.new()
	d.pair = [Looks.PRESETS[4],Looks.PRESETS[5]]
	for key in Daily.FRAMES:
		var atlas:String = "res://assets/morning/daily/"+key.replace("/","-")+".png"
		var texture := load(atlas) as Texture2D
		check(texture!=null,"imported "+key)
		if not texture: continue
		var bounds := Rect2(Vector2.ZERO,texture.get_size())
		var ids := []
		var valid := true
		for row in Daily.FRAMES[key]:
			var rect := Rect2(row[1],row[2],row[3],row[4])
			valid = valid and row[0] not in ids and bounds.encloses(rect) and rect.has_area()
			ids.append(row[0])
		check(valid and not d.layers(key).is_empty(),"valid UVs and visible pose "+key)
	for i in 2:
		var base := Daily.PER_BEAR*i
		var root_key := "bear/" if i==0 else "morning/"
		for style in range(1,6):
			d.pair[i] = Looks.PRESETS[style]
			for stem in ["front","walk","down","back"]:
				for n in range(8 if stem=="walk" else 1 if stem=="front" else 4):
					var key:String = root_key+stem+("" if stem=="front" else str(n))
					var selected := pieces(d,key)
					for slot in [0,6,12,18]:
						check(base+slot+style in selected,"visible %s piece %d of %d"%[key,slot,style])
					check(base+25 in selected,"original face "+key)
					if i==0 and stem=="walk":
						check(selected==pieces(d,"motion/stride/%02d"%n),"indoor equivalent")
	d.pair = [[2,4,3,1,0],[5,2,1,4,1]]
	check(pieces(d,"bear/back0")==[10,2,15,25,19],"mix with no satchel")
	check(pieces(d,"morning/back0")==[34,31,39,50,51,48],"Bubu back with satchel")
	for key in ["morning/hug22","morning/breakfast/pass09","morning/night/sofa15"]:
		var ids := pieces(d,key)
		check(ids.has(19) and ids.has(48) and ids.has(2) and ids.has(31),"two distinct outfits "+key)
	check(d.layers("motion/type/00").is_empty(),"unbaked actions use original")
	check(d.layers("morning/night/bed00").is_empty(),"duvet always untouched")

func daily_transition() -> void:
	var c = trial()
	act(c,"wake_pair")
	var d = c.daily
	d.sync(c)
	check(d.pair.is_empty(),"old game retains original artwork")
	var before := take(c)
	key(c,KEY_I)
	c.request("style_pick_1")
	d.sync(c)
	check(d.pair.is_empty(),"preview is private")
	key(c,KEY_ESCAPE)
	key(c,KEY_I)
	c.request("style_pick_3")
	c.request("style_who_1")
	c.request("style_pick_2")
	key(c,KEY_ENTER)
	d.sync(c)
	var expected := [Looks.PRESETS[3],Looks.PRESETS[2]]
	check(d.pair==expected and take(c)==before,"immediate commit without life changes")
	key(c,KEY_I)
	c.request("style_pick_0")
	key(c,KEY_ESCAPE)
	d.sync(c)
	check(d.pair==expected,"cancel leaves saved pair")
	for action in ["wash","out","leave_pair"]: act(c,action)
	d.sync(c)
	check(c.offer_ride() and d.pair==expected,"2D street")
	key(c,KEY_R)
	tick(c,90)
	if c.stage:
		for i in 2:
			var actor = c.stage.bears[i]
			check(not actor.slot_on("Top") and actor.slot_on("Pack")==bool(expected[i][4]),"outdoor 3D matches 2D")
		key(c,KEY_K)
		tick(c,90)
		d.sync(c)
		check(c.stage==null and d.pair==expected,"return from 3D")
	else: check(false,"outdoor stage")
	c.free()

func overnight() -> void:
	var c = evening()
	var d = c.daily
	var expected := [Looks.PRESETS[4],Looks.PRESETS[5]]
	var book := {}
	for i in 2:
		for t in range(1,5):
			book[Looks.piece(i,t,4+i)] = {"day":1,"from":1-i}
	c.life.souvenirs.closet = {"yier":expected[0],"bubu":expected[1]}
	d.sync(c)
	check(d.pair[0][3]==0 and d.pair[1][3]==0,"unowned hats filtered")
	c.life.souvenirs.boutique = book
	d.sync(c)
	check(d.pair==expected,"confirmed gifts after work")
	var funds := [c.life.coins,c.shift.money]
	c.request("night_sofa")
	if until(c,"relax"):
		d.sync(c)
		check(d.pair==expected,"seated")
	tick(c,500)
	c.request("night_bed")
	if until(c,"hug"):
		d.sync(c)
		check(d.pair.is_empty() and Looks.read(c.life)==expected,"bedtime pajamas do not erase choices")
	until(c,"bedside")
	key(c,KEY_ESCAPE)
	d.sync(c)
	check(d.pair==expected,"stay up restores outfit")
	c.request("night_bed")
	until(c,"bedside")
	c.request("night_tuck")
	tick(c,390)
	act(c,"next")
	d.sync(c)
	check(c.life.place=="bed" and d.pair.is_empty(),"pajamas at dawn")
	act(c,"wake_pair")
	d.sync(c)
	check(c.life.day==2 and d.pair==expected and [c.life.coins,c.shift.money]==funds,"next morning, no repurchase")
	c.free()

func boutique_to_daily(c) -> void:
	if not visit_shop(c): return
	var funds := [c.life.coins-32,c.shift.money]
	present(c,0,0) # Bubu's voucher covers the rabbit hat.
	for id in ["more","self","pay"]: button(c,id)
	tick(c,210)
	button(c,"other")
	present(c,1,18)
	button(c,"cancel")
	c.daily.sync(c)
	var purchased := Looks.owned(c.life).duplicate(true)
	check(purchased.size()==8 and c.daily.pair==[Looks.PRESETS[4],Looks.PRESETS[5]],
		"both purchased sets selected on leaving the fitting room")
	if not venue(c,"shop_exit","mall",1): return
	if not venue(c,"mall_exit","street"): return
	if not venue(c,"sat_home","night"): return
	# Change only Yier's shoes to distinguish a saved mix from the last purchase.
	for id in ["open","who_0","tab_3","pick_3","save"]: button(c,id)
	var expected := [[4,4,3,4,0],Looks.PRESETS[5]]
	check(Looks.read(c.life)==expected and [c.life.coins,c.shift.money]==funds,"home wardrobe commits mix without another charge")
	key(c,KEY_F2)
	check(c.slot.exists(),"save confirmed mix at home")
	var restored = trial()
	key(restored,KEY_F3)
	var d = restored.daily
	d.sync(restored)
	check(restored.life.day==6 and restored.life.place=="night" and d.pair==expected,"cold load restores the confirmed mix")
	for id in ["night_bed","night_tuck","next"]: act(restored,id)
	d.sync(restored)
	check(restored.life.place=="bed" and d.pair.is_empty(),"new clothes put away at dawn")
	act(restored,"wake_pair")
	d.sync(restored)
	check(restored.life.day==7 and restored.life.place=="home" and d.pair==expected,"Sunday restores both confirmed outfits")
	check(pieces(d,"bear/front")==[10,4,15,25,22] and pieces(d,"morning/front")==[37,31,43,51,49],
		"rabbit hat, rain boots and deer outfit reach the right 2D sprites")
	check(Looks.owned(restored.life)==purchased and restored.life.souvenirs.get("bubu_first_hat")==true
		and [restored.life.coins,restored.shift.money]==funds,
		"purchase history, used voucher and both balances survive the night")
	restored.free()

func run() -> void:
	path = OS.get_temp_dir().path_join("daily-%d-%d.bin"%[OS.get_process_id(),Time.get_ticks_usec()])
	face_pixels()
	coverage()
	daily_transition()
	overnight()
	var shopper = trial()
	boutique_to_daily(shopper)
	shopper.free()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("DAILY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
