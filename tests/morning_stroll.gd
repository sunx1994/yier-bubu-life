extends "res://tests/morning_ride.gd"
## Headless checks of the actual rigs. FIXTURE starts on the original 2D street.
func meeting():
	var c = trial()
	c.life.place = "street"
	c.life.position = Vector2(Life.OFFICE,334)
	c.life.minutes = 1050
	c.life.work = 3
	c.life.flags = {"paid":100,"off":true}
	c.life.coins = 150
	c.breakfast.accompanied = true
	c.shift.active = true
	c.shift.money = 18
	c.shift.meet = "met"
	c.sync_camera()
	return c

func eligibility_e() -> void:
	var c = meeting()
	check(c.offer_ride() and c.offer_stroll(),"both optional exits after work")
	for state in ["none","booked","cancelled","missed"]:
		c.shift.meet = state
		c.request("walk_start")
		check(not c.stroll and not c.stage,"no invitation for "+state)
	c.shift.meet = "met"
	c.life.panel = "atlas"
	key(c,KEY_H)
	check(not c.stroll,"cannot bypass map")
	c.life.panel = ""
	c.life.day = 6
	c.life.flags.weekend = true # Original start_weekend() records the day before leaving home.
	check(not c.offer_stroll(),"no weekend commute")
	c.life.day = 1
	c.life.flags.erase("weekend")
	c.life.flags.erase("off")
	c.life.position.x = Life.HOME
	check(c.offer_ride() and not c.offer_stroll(),"morning ride unchanged")
	c.free()

func restart() -> void:
	var c = meeting()
	var before := take(c)
	var pavement: Vector2 = c.life.position
	key(c,KEY_H)
	key(c,KEY_K)
	key(c,KEY_R)
	tick(c,60)
	check(c.stroll and c.stage and not c.ride,"only one excursion while loading")
	for k in [KEY_TAB,KEY_F2,KEY_F3,KEY_P,KEY_R]: key(c,k)
	c.request("return")
	check(not c.slot.exists() and not c.shift.brown and not c.ride and c.phone.page=="","input locked")
	key(c,KEY_K)
	tick(c,60)
	check(not c.stroll and not c.stage and take(c)==before,"free return without moving")
	c.request("walk_start")
	tick(c,60)
	key(c,KEY_H)
	key(c,KEY_H)
	tick(c,64)
	check(c.stroll.hand and c.stroll.reach==1.,"no double toggle on approach")
	key(c,KEY_E)
	tick(c,420)
	key(c,KEY_ESCAPE)
	tick(c,30)
	check(c.stroll and not c.stroll.guide and is_zero_approx(c.stroll.speed),"stop walk")
	var stamp: int = c.life.minutes
	check(stamp==1053,"one shared distance clock")
	key(c,KEY_K)
	tick(c,60)
	check(c.life.position==pavement and c.life.minutes==stamp and c.offer_ride(),"return to exact office pavement with time preserved")
	key(c,KEY_F2)
	check(c.slot.exists(),"checkpoint after leaving")
	step(c,"start")
	check(c.ride and c.ride.home and not c.stroll,"can take scooter after a walk")
	step(c,"back")
	c.free()
	var loaded = trial()
	key(loaded,KEY_F3)
	check(loaded.offer_stroll() and loaded.life.minutes==stamp and loaded.shift.money==18,"cold resume in 2D")
	loaded.free()

func journey(fps:int) -> void:
	var c = meeting()
	c.request("walk_start")
	tick(c,61)
	var p = c.stroll
	var rig = c.stage.duet
	key(c,KEY_H)
	tick(c,64)
	check(p.hand and rig.palm_span<.12,"contact")
	key(c,KEY_E)
	var error := 0.
	var jump := 0.
	var previous:Vector3 = p.center
	for i in fps*13:
		c._process(1./fps)
		error = maxf(error,rig.contact_error)
		jump = maxf(jump,previous.distance_to(p.center))
		previous = p.center
		if not p.guide: break
	print(fps," fps · max grip error ",error," · path ",p.metres)
	check(p.near_seat() and jump<2.15/fps,"smooth guided arrival")
	check(error<.024,"contact while turning")
	check(c.life.minutes==1053 and c.life.coins==150 and c.shift.money==18,"unchanged wallets and shared walk")
	key(c,KEY_H)
	tick(c,67)
	check(rig.palm_span>1.5,"release")
	key(c,KEY_H)
	tick(c,65)
	key(c,KEY_E)
	var widest := 0.
	for i in 218:
		tick(c,1)
		widest = maxf(widest,rig.palm_span)
	check(widest<.14,"stay together throughout the approach and sit")
	check(p.sit==1. and rig.palm_span<.135,"seated handhold")
	key(c,KEY_E)
	check(p.talk==0 and p.line_time>0.,"dialogue")
	key(c,KEY_C)
	key(c,KEY_G)
	key(c,KEY_H)
	tick(c,130)
	check(p.photo and p.pose==1 and p.hand and c.life.minutes==1053,"photo locks time and posture")
	key(c,KEY_G)
	tick(c,3)
	check(p.pose==2 and rig.palm_span<.135,"wave with the free paws")
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(-70,0)
	var cam:Vector3 = c.stage.camera.position
	c._input(drag)
	tick(c,40)
	check(c.stage.camera.position.distance_to(cam)>.45 and rig.palm_span<.135,"reframe without moving the bears")
	key(c,KEY_ESCAPE)
	tick(c,1)
	var bear = c.stage.actors[0].bear
	check(bear.rig.get_bone_pose_scale(bear.rig.find_bone("ArmR")).is_equal_approx(Vector3.ONE),"release the wave pose")
	c.request("walk_up")
	tick(c,210)
	check(not p.photo and p.sit==0. and p.approach==0. and p.center.distance_to(previous)<.01,"get up at the same place")
	c.request("walk_home")
	c.request("walk_home")
	tick(c,70)
	check(c.has_route and c.life.place=="street" and not c.stage and not c.stroll,"automatic 2D return")
	tick(c,980)
	check(c.life.place=="night" and c.shift.meet=="home" and c.life.coins==150 and c.shift.money==18,"original night routine")
	c.free()

func run() -> void:
	# The inherited trial() installs this path before accepting inputs. This test
	# never loads, overwrites or deletes the player's user:// checkpoint.
	path = OS.get_temp_dir().path_join("river-%d-%d.bin"%[OS.get_process_id(), Time.get_ticks_usec()])
	if FileAccess.file_exists(path):
		quit(2)
		return
	eligibility_e()
	if not failures: restart()
	for fps in [15,24,60]:
		if not failures: journey(fps)
	print("MORNING STROLL ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
