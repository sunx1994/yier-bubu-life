extends "res://tests/morning_saturday.gd"
## Real Saturday date and private F2. Alternate fixtures exercise the street branch and low funds.
const Wardrobe = preload("res://scripts/morning/closet/looks.gd")
const Boutique = preload("res://scripts/morning/closet/boutique.gd")

func button(c,id:String) -> void:
	c.request("style_"+id)
	tick(c,3)

func visit_shop(c) -> bool:
	for action in ["sat_start","wash","out","leave_pair"]: act(c,action)
	if not venue(c,"sat_go","mall",1): return false
	if not venue(c,"visit_cloth","store"): return false
	check(c.invitation_line.contains("小兔装"),"automatic recommendation before input")
	check(c.on_date() and c.store.kind=="cloth" and Boutique.eligible(c),"date reaches real clothing store")
	button(c,"later")
	check(not c.closet and c.declined and c.life.panel=="","invitation optional")
	button(c,"open")
	check(c.closet is Boutique and c.studio!=null,"try after declining")
	return c.closet!=null and c.studio!=null

func present(c,who:int,cost:int) -> void:
	var q = c.closet
	var funds := [c.life.coins,c.shift.money]
	button(c,"gift")
	check(q.phase=="bill" and q.bill.bear==who and q.bill.payer==1-who and q.bill.cost==cost,"recipient and quote")
	button(c,"pay")
	funds[1-who] -= cost
	check(q.phase=="present" and c.studio.box.visible,"gift animated")
	var records:Dictionary = Wardrobe.owned(c.life)
	for keycode in [KEY_E,KEY_ESCAPE,KEY_TAB,KEY_F2,KEY_I]: key(c,keycode)
	for id in ["style_pay","style_other","style_save","shop_exit","pause","cash"]: c.request(id)
	check(q.phase=="present" and funds==[c.life.coins,c.shift.money] and records==Wardrobe.owned(c.life),"no double charge or underlying input")
	tick(c,210)
	check(q.phase=="receipt" and not c.studio.box.visible and not c.slot.exists(),"receive once")

func shopping_day(c) -> void:
	if not visit_shop(c): return
	var q = c.closet
	var l = c.life
	var before := take(c)
	var wallet:int = l.coins
	check(q.who==0 and q.tab==4 and q.coupon() and c.shift.money==0,"Bubu chooses a first hat with empty wallet")
	button(c,"tab_0")
	button(c,"walk")
	check(q.pose==1 and q.pair[0]==Wardrobe.PRESETS[4],"try and walk")
	button(c,"gift")
	button(c,"pay")
	check(q.phase=="bill" and q.notice!="" and Wardrobe.owned(l).is_empty(),"not enough money")
	button(c,"back")
	button(c,"cancel")
	check(take(c)==before and not c.studio and not l.souvenirs.has("bubu_first_hat"),"free preview")
	key(c,KEY_I)
	tick(c,6)
	q = c.closet
	button(c,"gift")
	# A second tap at the overlapping confirm area must not accept the gift.
	c.hit(Rect2(982,600,258,64),"style_pay")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = Vector2(1024,614)
	tap.pressed = true
	c._input(tap)
	check(q.phase=="bill" and not l.souvenirs.has("bubu_first_hat"),"double tap guard")
	key(c,KEY_ESCAPE)
	check(q.phase=="browse" and q.coupon(),"Esc cancels bill, keeps coupon")
	present(c,0,0)
	check(l.souvenirs.bubu_first_hat and Wardrobe.owned(l).size()==1,"one-time hat")
	check(Wardrobe.read(l)==[[0,0,0,4,1],Wardrobe.ORIGINAL],"only hat committed")
	button(c,"more")
	check(q.tab==0 and q.price(4)==14 and not q.coupon(),"set discount")
	button(c,"self")
	button(c,"pay")
	tick(c,210)
	check(l.coins==wallet-14 and q.phase=="receipt" and Wardrobe.owned(l).size()==4,"fill set")
	check(Wardrobe.owned(l)["0/4/4"].from==1 and Wardrobe.owned(l)["0/3/4"].from==0,"do not replace original giver")
	button(c,"more")
	button(c,"self")
	button(c,"gift")
	check(q.phase=="browse" and l.coins==wallet-14,"already owned")
	button(c,"who_1")
	button(c,"pick_5")
	present(c,1,18)
	check(Wardrobe.owned(l).size()==8 and l.coins==wallet-32 and l.minutes==before[2],"gift back")
	button(c,"other")
	button(c,"pick_5")
	button(c,"cancel")
	var looks := [Wardrobe.PRESETS[4],Wardrobe.PRESETS[5]]
	check(Wardrobe.read(l)==looks and l.panel=="" and not c.studio,"unpaid try-on discarded")
	button(c,"open")
	button(c,"tab_4")
	button(c,"pick_5")
	check(not c.closet.coupon() and c.closet.quote(true).cost==4,"no repeat voucher on re-entry")
	button(c,"cancel")
	if not venue(c,"shop_exit","mall",1): return
	if not venue(c,"mall_exit","street"): return
	if not venue(c,"sat_home","night"): return
	key(c,KEY_F2)
	check(c.slot.exists(),"weekend home checkpoint")
	var replay = trial()
	key(replay,KEY_F3)
	check(Wardrobe.read(replay.life)==looks and Wardrobe.owned(replay.life).size()==8 and replay.life.coins==l.coins,"cold restore")
	button(replay,"open")
	if replay.closet:
		check(replay.closet.choices()==[0,1,2,3,4],"only owned in home catalogue")
		button(replay,"pick_5")
		button(replay,"match")
		check(replay.closet.pair==looks,"matching does not duplicate purchases")
		button(replay,"who_1")
		button(replay,"pick_0")
		button(replay,"save")
		check(Wardrobe.read(replay.life)[1]==Wardrobe.ORIGINAL and Wardrobe.owned(replay.life).size()==8,"change clothes without losing ownership")
	else: check(false,"home closet after restore")
	replay.free()
	act(c,"night_bed")
	act(c,"night_tuck")
	act(c,"next")
	check(l.day==7 and Wardrobe.read(l)==looks and Wardrobe.owned(l).size()==8,"next day retains clothing")
	check(l.souvenirs.bubu_first_hat and not l.flags.has("boutique_purchase"),"voucher stays used next day")

func branch() -> void:
	var c = trial()
	var l = c.life
	l.day = 7
	l.start_weekend()
	l.place = "street"
	l.position = Vector2(-1660,334)
	l.flags.bubu_date = true
	c.sync_camera()
	c.request("cloth")
	tick(c,60)
	check(Boutique.eligible(c) and not l.flags.has("mall_floor"),"street shop")
	c.paused = true
	key(c,KEY_I)
	check(not c.closet,"blocked while paused")
	c.paused = false
	l.panel = "goods"
	key(c,KEY_I)
	check(not c.closet and l.panel=="goods","original counter keeps control")
	l.panel = ""
	c.shift.money = 18
	button(c,"open")
	if c.closet:
		button(c,"tab_1")
		button(c,"pick_5")
		present(c,0,6)
		check(c.shift.money==12 and Wardrobe.read(l)[0]==[5,0,0,0,1],"Bubu pays from delivery wallet")
		button(c,"other")
		button(c,"tab_3")
		button(c,"self")
		button(c,"pay")
		tick(c,215)
		check(c.shift.money==8 and Wardrobe.read(l)[1][2]==5,"Bubu self purchase")
		button(c,"cancel")
		var home := Wardrobe.new(l)
		home.choose(5)
		check(home.pair[0]==[5,0,0,0,1],"partial sets only apply owned pieces")
		var funds:int = l.coins
		act(c,"rack0")
		check(c.store.selected_id(l)=="coat","legacy rack")
		act(c,"cash")
		check(l.panel=="take","original counter")
		button(c,"open")
		check(not c.closet,"legacy payment modal blocks fitting")
		act(c,"pick0")
		check(l.coat and l.coins==funds-22 and Wardrobe.owned(l).size()==2,"legacy shopping retains its own price and wardrobe")
		l.souvenirs.boutique = {"0/1/5":{"from":999,"day":7}}
		check(Wardrobe.read(l)==[Wardrobe.ORIGINAL,Wardrobe.ORIGINAL],"malformed ownership")
	else: check(false,"street fitting opened")
	l.flags.erase("bubu_date")
	button(c,"open")
	check(not c.closet,"solo shopping unchanged")
	c.free()

func run() -> void:
	var c = trial()
	shopping_day(c)
	c.free()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	path += ".street"
	branch()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("BOUTIQUE ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
