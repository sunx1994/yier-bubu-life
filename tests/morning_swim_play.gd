extends "res://tests/morning_day_edges.gd"
## Real-input gameplay showcase & recorder for AN.1 Pine Swimming Hall ("松果游泳馆").
## Drives the live game strictly via real InputEventKey (press & release) and InputEventMouseButton
## clicks, writes 1280x720@24fps PNG frames + synchronized cue event timestamps to a temporary
## directory, saves 3 curated stills if requested, and verifies auto-save/album/diary in a fresh process.

const FPS := 24
const STEP := 1.0 / float(FPS)

var out_dir := ""
var shots_dir := ""
var frame_idx := 0
var events: Array = []
var record_on := false
var game

func _log_cue(name: String, gain := 0.85) -> void:
	if record_on:
		events.append({"t": float(frame_idx) * STEP, "cue": name, "gain": gain})

func _snap_frame() -> void:
	if not record_on:
		return
	var img := root.get_texture().get_image()
	img.save_jpg(out_dir.path_join("frames/f_%05d.jpg" % frame_idx), 0.96)
	frame_idx += 1

func _save_shot(filename: String) -> void:
	if shots_dir == "":
		return
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var img := root.get_texture().get_image()
	img.save_png(shots_dir.path_join(filename))

func _step_sec(secs: float, kick_auto := false) -> void:
	var n := maxi(1, int(round(secs * float(FPS))))
	for _i in n:
		if kick_auto and game.swim:
			var sw = game.swim.swimmers[game.swim.active if game.swim.stage == "swim" else game.swim.race_player]
			if sw.cycle >= 0.54 and sw.cycle <= 0.72 and not sw.boost_used and not sw.at_wall and not sw.waiting:
				_tap_key(KEY_SPACE)
		# Watch swim stroke cues so audio syncs tightly with real water kicks
		var prev_sc := [0, 0]
		if game.swim:
			prev_sc = [game.swim.swimmers[0].stroke_count, game.swim.swimmers[1].stroke_count]
		game._process(STEP)
		if game.swim and game.swim.stage in ["swim", "race"]:
			for bi in 2:
				if game.swim.swimmers[bi].stroke_count > prev_sc[bi]:
					_log_cue("foam", 0.52 if bi == game.swim.active else 0.30)
		await process_frame
		_snap_frame()

func _press_key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	game._input(e)

func _tap_key(code: Key, cue := "") -> void:
	_press_key(code, true)
	_press_key(code, false)
	if cue != "":
		_log_cue(cue, 0.75)

func _click_btn(id: String, cue := "tap") -> bool:
	for b in game.buttons:
		if b.id == id:
			var pos: Vector2 = b.rect.get_center()
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.position = pos
			e.pressed = true
			game._input(e)
			var up := InputEventMouseButton.new()
			up.button_index = MOUSE_BUTTON_LEFT
			up.position = pos
			up.pressed = false
			game._input(up)
			if cue != "":
				_log_cue(cue, 0.80)
			return true
	return false

func run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = OS.get_temp_dir().path_join("an1-play-%d" % OS.get_process_id())
	var i := 0
	while i < args.size():
		if args[i] == "--out" and i + 1 < args.size():
			out_dir = args[i + 1]
			i += 2
		elif args[i] == "--shots" and i + 1 < args.size():
			shots_dir = args[i + 1]
			i += 2
		else:
			i += 1

	DirAccess.make_dir_recursive_absolute(out_dir.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("photos"))

	# Build clean isolated pair session via real main scene (never touches player's real saves!)
	game = trial()
	game.slot.path = out_dir.path_join("pair.bin")
	game.album = out_dir.path_join("photos")
	game.start_profiles()
	game.save_action("load")
	game.paused = false

	# Export authentic in-game sound cues to WAV for stereo mix
	for cue in ["tap", "pop", "foam", "done", "stamp", "no"]:
		var wav = game.audio.sound_for(cue)
		if wav:
			wav.save_to_wav(out_dir.path_join(cue + ".wav"))

	# Move Saturday pair out onto street (off-camera setup)
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(game, id)
	game.paused = false
	check(game.can_swing(), "pair ready on street")
	await process_frame
	await process_frame

	# === START RECORDING (1280x720 @ 24fps) ===
	record_on = true

	# 1. Street -> G opens Park Swing -> real mouse click on "去游泳" button (~3.2 s)
	await _step_sec(0.8)
	_tap_key(KEY_G, "tap")
	await _step_sec(1.6)
	check(game.swing != null, "swing page opened")
	check(_click_btn("swim_open", "pop"), "clicked 去游泳 on swing page")
	check(game.swim != null and game.life.panel == "swim", "entered Pine Swimming Hall")

	# 2. Hall panoramic intro + Gear selection (~5.6 s)
	await _step_sec(2.4)
	_save_shot("01_hall_overview.png")
	_tap_key(KEY_E, "tap") # intro -> gear
	await _step_sec(1.0)
	_tap_key(KEY_1, "tap") # try sky-blue cap
	await _step_sec(0.55)
	_tap_key(KEY_1, "tap")
	_tap_key(KEY_1, "tap")
	_tap_key(KEY_1, "tap") # cycle back to coral-red
	await _step_sec(0.5)
	_tap_key(KEY_TAB, "tap") # switch preview to Bubu
	await _step_sec(0.45)
	_tap_key(KEY_2, "tap") # toggle goggles off
	await _step_sec(0.45)
	_tap_key(KEY_2, "tap") # toggle goggles back on
	await _step_sec(0.5)
	_tap_key(KEY_E, "foam") # gear -> edge (enter water!)
	await _step_sec(1.1)

	# 3. Free swim: Yier pushes off first -> holds W + kick -> H waits for Bubu -> Bubu catches up -> V waterline close-up -> reach 25m wall -> Tab swap -> Bubu leads return (~18.5 s)
	_tap_key(KEY_E, "foam") # Yier pushes off!
	_press_key(KEY_W, true)
	await _step_sec(2.6, true) # Yier swims ahead while Bubu hesitates half a beat
	_press_key(KEY_W, false)
	# Player actively presses H ("等一下") to tread water and wave for Bubu!
	_tap_key(KEY_H, "tap")
	await _step_sec(2.7)
	check(game.swim.data.first_catchup, "Bubu caught up while Yier waited")
	# Switch to waterline close-up view (V) & swim side-by-side!
	_tap_key(KEY_V, "tap")
	_press_key(KEY_W, true)
	await _step_sec(2.4, true)
	_save_shot("02_swim_waterline.png")
	# Switch back to elevated dual-lane camera (V) and finish first 25 m lap together!
	_tap_key(KEY_V, "tap")
	for _seg in 14:
		await _step_sec(0.75, true)
		if game.swim.stage == "edge":
			break
	_press_key(KEY_W, false)
	check(game.swim.stage == "edge" and game.swim.data.first_swim, "reached 25 m wall together")
	await _step_sec(1.4)

	# Swap control to Bubu via Tab & push off return lap!
	_tap_key(KEY_TAB, "tap")
	await _step_sec(0.6)
	_tap_key(KEY_E, "foam")
	check(game.swim.data.lead_swap, "Bubu leads return lap")
	_press_key(KEY_W, true)
	await _step_sec(2.6, true)
	_press_key(KEY_W, false)
	# Return cleanly to poolside edge to start 25 m friendly race
	_tap_key(KEY_K, "tap")
	await _step_sec(0.8)

	# 4. 25 m Friendly Race: 3-beat countdown -> lock-swap demo -> real W + Space kick sprint to touch wall (~15.5 s)
	_tap_key(KEY_R, "tap")
	await _step_sec(1.0)
	_log_cue("tap", 0.65)
	await _step_sec(1.0)
	_log_cue("tap", 0.65)
	await _step_sec(1.1)
	_log_cue("done", 0.85)
	check(game.swim.stage == "race", "race started cleanly")
	_press_key(KEY_W, true)
	await _step_sec(1.2, true)
	# Demonstrate mid-race swap lock hint!
	_tap_key(KEY_TAB, "no")
	for _seg in 22:
		await _step_sec(0.75, true)
		if game.swim.stage == "race_result":
			break
	_press_key(KEY_W, false)
	check(game.swim.stage == "race_result" and game.swim.data.races >= 1, "race finished cleanly")
	_log_cue("done", 0.95)
	await _step_sec(2.0)

	# 5. Poolside Towel + UI-free Photo + Clean exit back to Street (~6.0 s)
	_tap_key(KEY_T, "pop")
	await _step_sec(1.3)
	_save_shot("03_poolside_towel.png")
	_tap_key(KEY_C, "stamp")
	await _step_sec(1.4)
	check(game.swim.data.photo.begins_with("swim-"), "UI-free swim photo saved")
	_tap_key(KEY_E, "tap") # race_result -> edge
	await _step_sec(0.5)
	_tap_key(KEY_K, "tap") # edge -> street
	await _step_sec(1.2)
	check(game.swim == null and game.life.panel == "" and game.life.place == "street", "returned cleanly to street")

	record_on = false
	var meta := {
		"fps": FPS,
		"frames": frame_idx,
		"duration": float(frame_idx) * STEP,
		"events": events,
	}
	var jf := FileAccess.open(out_dir.path_join("events.json"), FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  "))
	jf.close()

	# Verify saved state, album & diary in a brand-new isolated Godot process!
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/morning_swim.gd", "--", "replay", out_dir])
	check(code == 0, "fresh-process replay after live recording succeeded")

	print("SWIM PLAY RECORDED ", frame_idx, " frames (%.2fs), " % (float(frame_idx) * STEP), checks, " checks, ", failures, " failures.")
	game.free()
	quit(1 if failures else 0)
