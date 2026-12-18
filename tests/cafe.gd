extends SceneTree
## Real hit targets, pedestrian movement and playback. Optional -- --shots or
## -- --capture with a 1280×720 window. No personal save is read or written.
# The dummy audio driver runs at wall-clock speed, independent of rendering.
# Capture the actual single-channel sounds on the same timeline as the frames.
class Recording extends "res://scripts/game.gd":
	var samples:=PackedByteArray()

	func play_cue(id:String) -> void:
		if life.muted: return
		if id in ["grinder","espresso","foam","cup"] and not audio.sounds.has(id):
			audio.sounds[id]=audio.cafe_sound(id)
		if not audio.sounds.has(id): return
		samples.resize(2*roundi(elapsed*audio.RATE))
		samples.append_array(audio.sounds[id].data)

	func finish_audio() -> Error:
		var wav:=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=audio.RATE
		samples.resize(2*roundi(elapsed*audio.RATE))
		wav.data=samples
		return wav.save_to_wav(ProjectSettings.globalize_path("res://frames/sound.wav"))

var game
var film:=false
var shots:=false
var frame:=0
var failures:=0

func _initialize() -> void: start.call_deferred()
func check(ok:bool,what:String) -> void:
	if not ok:
		failures+=1
		push_error(what)

func tick(count:int) -> void:
	for i in count:
		game._process(1./24.)
		game.mouse=Vector2.ZERO
		if film and failures==0:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_jpg("res://frames/%04d.jpg"%frame,.956)==OK,"encode")
		frame+=1

func click(id:String) -> void:
	if not shots and not film:
		game.request(id)
		return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	for b in game.buttons:
		if b.id!=id: continue
		var p:Vector2=b.rect.get_center()
		if game.button_id(p)!=id: continue
		var e:=InputEventMouseButton.new()
		e.position=p
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		game._input(e)
		return
	check(false,"No live button for "+id+" in "+game.life.place+" "+game.life.panel)

func snap(label:String) -> void:
	if not shots: return
	game.queue_redraw()
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/cafe-"+label+".png")==OK,label)

func finish() -> void:
	for j in 900:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0 and not game.store.waiting: return
		await tick(1)
	check(false,"stuck at "+str(game.room_pos)+" heading to "+str(game.room_dest))

func visit(id:String) -> void:
	await click(id)
	await finish()

func start() -> void:
	film="--capture" in OS.get_cmdline_user_args()
	shots="--shots" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute("res://frames")
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	game=load("res://main.tscn").instantiate()
	if film:
		# Release the two unparented audio nodes before replacing the script.
		game.audio.free()
		game.acting.key_sound.free()
		game.set_script(Recording)
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	var l=game.life
	l.place="street"
	l.position=Vector2(1670,334)
	l.minutes=500
	l.coins=128
	l.day=5
	l.needs=[68,55,94,78,85]
	game.sync_camera()
	await process_frame
	game.request("shop1")
	await tick(21)
	await snap("welcome")
	await click("rack0")
	await tick(25)
	await snap("browse")
	await finish()
	await tick(13)
	await snap("order")
	await click("cash")
	await tick(28)
	await snap("queue")
	await tick(26)
	await snap("line")
	await finish()
	print("Till arrival ",frame,"  sales ",game.store.crowd.sales)
	check(l.panel=="take" and game.store.crowd.sales>=2,"wait for both visitors")
	await tick(20)
	await click("pick0")
	await tick(36)
	await snap("grind")
	await tick(21)
	await snap("brew")
	await tick(37)
	await snap("milk")
	await tick(8)
	await snap("heart")
	await tick(27)
	await snap("pass")
	await tick(11)
	await snap("take")
	await tick(8)
	await snap("received")
	check(l.coins==128 and not l.flags.has("paid_cafe"),"no early charge")
	await finish()
	check(l.coins==116 and l.flags.get("paid_cafe")==0,"one drink")
	await tick(13)
	await snap("carry")
	await click("seat")
	await tick(30)
	await snap("walk")
	await tick(65)
	await snap("sip")
	await finish()
	await tick(14)
	check(l.flags.has("coffee") and not l.flags.has("paid_cafe"),"served")
	print("Cafe frames: ",frame)
	if film: check(game.finish_audio()==OK,"capture sound")
	film=false
	if shots and not failures:
		await visit("shop_exit")
		for id in ["books","cinema","mart","bakery","flower","cloth","snackbar","restaurant","record","gallery"]:
			game.request(game.store.Catalog.DOORS.find_key(id))
			await finish()
			check(l.place=="store" and game.store.kind==id,"entry "+id)
			await tick(109)
			await snap(id)
			await visit("shop_exit")
	print("Cafe test ended with ",failures," failures.")
	quit(1 if failures else 0)
