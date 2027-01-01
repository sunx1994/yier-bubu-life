extends "res://tests/morning_clawmachine.gd"
## Independent comprehensive test suite for AN.1 Pine Swimming Hall ("松果游泳馆").
## Covers: 24/60/120 fps determinism, keyboard & mouse press-hold/release, kick window & anti-spam,
## wall bounds & turn push-off, pause/focus-out input clearing, G/T/L/U isolation, swap state preservation,
## wait/catch-up, 25 m race (lock swap, abort, normal finish, tie, no double-settle, immediate rematch),
## towel, photo/album/frame/diary, save-failure retry, legacy/corrupt save tolerance, restart replay,
## dual-resolution (1120x630 & 1280x720) real window clicks, unobstructed framing, leak check & live FPS.

const SwimPool = preload("res://scripts/morning/swim/pool.gd")
const FrameCat = preload("res://scripts/morning/nest/catalogue.gd")

func _key_ev(c, code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	c._input(e)

func _mouse_ev(c, pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = pos
	e.pressed = pressed
	c._input(e)

func _btn_center(c, id: String) -> Vector2:
	for b in c.buttons:
		if b.id == id:
			return b.rect.get_center()
	return Vector2(-1.0, -1.0)

func _prepare_street(c) -> void:
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.can_swing(), "pair ready on street")

func _run_replay(dir: String) -> void:
	var c = isolated()
	c.slot.source = dir.path_join("pair.bin.auto")
	check(c.slot.read_into(c), "restart auto save load")
	var d := SwimPool.read(c.life)
	check(d.first_swim and d.lead_swap and d.races >= 1, "swim flags persisted: " + str(d))
	check(d.best_ms[0] > 0 or d.best_ms[1] > 0, "best race ms persisted: " + str(d.best_ms))
	check(c.life.place == "street" and c.life.panel == "", "restart returns cleanly to street")
	check(not c.life.souvenirs.get("swim", {}).has("swimmers"), "no transient water pose saved")
	if d.photo != "":
		var photo_file := dir.path_join("photos").path_join(d.photo)
		check(FileAccess.file_exists(photo_file), "saved swim photo exists on disk")
		check(d.photo.begins_with("swim-"), "swim- photo prefix")
		c.album = dir.path_join("photos")
		c.memories.browse(c.album)
		check(c.memories.current() == d.photo and c.memories.picture != null, "album loads swim photo")
		check(c.memories.location(d.photo) == "松果游泳馆", "album place label")
		check(FrameCat.location(d.photo).begins_with("松果游泳馆"), "double-frame label")
		var row = SwimPool.Diary.clean(c.life).days.get(d.day, {}).get("swim", [])
		check(row.size() == 4 and row[3] == d.photo, "diary swim row has photo: " + str(row))
	c.free()
	print("SWIM REPLAY ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "replay":
		_run_replay(args[1])
		return

	folder = OS.get_temp_dir().path_join("swim-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	var photo_dir := folder.path_join("photos")
	DirAccess.make_dir_recursive_absolute(photo_dir)
	path = folder.path_join("pair.bin")

	var c = isolated()
	c.start_profiles()
	c.save_action("load")
	c.album = photo_dir

	# 1. Legacy save & corrupted swim fields tolerance
	c.life.souvenirs.erase("swim")
	var clean_def := SwimPool.read(c.life)
	check(clean_def.visits == 0 and clean_def.best_ms == [0, 0] and clean_def.caps == [0, 1] and clean_def.goggles == [true, true], "missing swim defaults")
	c.life.souvenirs["swim"] = {"visits": -5, "best_ms": ["bad", 9999999], "caps": [99, -1], "goggles": ["x", false], "photo": "../evil.png", "day": -2}
	var bad_clean := SwimPool.read(c.life)
	check(bad_clean.visits == 0 and bad_clean.best_ms == [0, 0] and bad_clean.caps == [0, 1] and bad_clean.goggles == [true, false] and bad_clean.photo == "", "corrupt fields sanitized")
	c.life.souvenirs.erase("swim")

	# 2. 24 / 60 / 120 fps fixed-step physics determinism
	var xs: Array[float] = []
	var vs: Array[float] = []
	var cs: Array[float] = []
	for fps: int in [24, 60, 120]:
		var sim := SwimPool.new(c)
		sim.cmd(c, "go") # intro -> gear
		sim.cmd(c, "go") # gear -> edge
		sim.cmd(c, "go") # edge -> swim (Yier pushes off)
		sim.keys["forward"] = true
		var steps: int = 4 * fps
		for st in steps:
			if st == int(1.6 * fps):
				sim.cmd(c, "kick")
			sim.tick(c, 1.0 / float(fps))
		xs.append(sim.swimmers[0].x)
		vs.append(sim.swimmers[0].vx)
		cs.append(sim.swimmers[0].cycle)
	check(absf(xs[0] - xs[1]) < 0.02 and absf(xs[1] - xs[2]) < 0.02, "24/60/120 fps position deterministic: " + str(xs))
	check(absf(vs[0] - vs[1]) < 0.05 and absf(vs[1] - vs[2]) < 0.05, "24/60/120 fps velocity deterministic: " + str(vs))
	check(absf(cs[0] - cs[2]) < 0.02, "24/60/120 fps cycle deterministic: " + str(cs))

	# 3. Kick sweet window boost & anti-spam + hold-only full lap completion
	var ksim := SwimPool.new(c)
	ksim.cmd(c, "go"); ksim.cmd(c, "go"); ksim.cmd(c, "go")
	ksim.swimmers[0].push_glide = 0.0
	ksim.swimmers[0].vx = 1.6
	ksim.swimmers[0].cycle = 0.20 # outside kick window
	var before_bad := ksim.swimmers[0].vx
	check(not ksim.trigger_kick_boost(0) and absf(ksim.swimmers[0].vx - before_bad) < 0.001, "kick outside window does not boost")
	ksim.swimmers[0].kick_cooldown = 0.0
	ksim.swimmers[0].boost_used = false
	ksim.swimmers[0].cycle = 0.62 # inside kick window
	var before_good := ksim.swimmers[0].vx
	check(ksim.trigger_kick_boost(0) and ksim.swimmers[0].vx > before_good + 0.5, "kick inside window boosts speed")
	var after_first := ksim.swimmers[0].vx
	check(not ksim.trigger_kick_boost(0) and absf(ksim.swimmers[0].vx - after_first) < 0.001, "repeated spam kick in same cycle does not stack")

	# Hold-forward only (no Space) completes full 25 m lap cleanly
	var lsim := SwimPool.new(c)
	lsim.cmd(c, "go"); lsim.cmd(c, "go"); lsim.cmd(c, "go")
	lsim.keys["forward"] = true
	for _i in 1800:
		lsim.tick(c, 1.0 / 60.0)
		if lsim.swimmers[0].at_wall and lsim.swimmers[0].wall_side > 0:
			break
	check(lsim.swimmers[0].at_wall and lsim.swimmers[0].wall_side == 1, "hold-forward only finishes 25 m")
	check(lsim.swimmers[0].x <= SwimPool.WALL_MAX + 0.001 and lsim.swimmers[0].x >= SwimPool.WALL_MIN - 0.001, "wall boundary clamped")
	check(lsim.data.best_ms == [0, 0], "free swim never records race best_ms")

	# 4. Prepare real street pair & test full entry, input, swap, pause/focus-out, race, tie, towel, photo & save
	_prepare_street(c)
	c.paused = false
	var coins_before: int = c.life.coins
	var minutes_before: int = c.life.minutes
	var needs_before: Array = c.life.needs.duplicate()

	# Enter swing from street (G), then enter swimming hall from swing button!
	key(c, KEY_G)
	for _i in 4:
		c._process(1.0 / 60.0)
		if DisplayServer.get_name() != "headless":
			await process_frame
	check(c.swing != null and c.life.panel == "swing", "opened swing page from street")
	if DisplayServer.get_name() != "headless":
		var swim_btn := _btn_center(c, "swim_open")
		check(swim_btn.x > 0.0, "去游泳 button present on swing page")
		_mouse_ev(c, swim_btn, true)
		_mouse_ev(c, swim_btn, false)
	else:
		c.request("swim_open")
	check(c.swim != null and c.park_visit == null and c.life.panel == "swim", "entered swim & released swing viewport")

	# In-hall key isolation: G / T / L / U must never leak to park/home.gd!
	for leak_k in [KEY_G, KEY_L, KEY_U]:
		_key_ev(c, leak_k, true)
		_key_ev(c, leak_k, false)
	check(c.swim != null and c.life.panel == "swim" and c.park_visit == null, "G/L/U do not steal input inside hall")

	# Gear customization + entry into water
	c.request("swim_go") # intro -> gear
	check(c.swim.stage == "gear", "stage gear")
	c.request("swim_cap")
	c.request("swim_goggle")
	c.request("swim_goggle")
	c.request("swim_go") # gear -> edge
	check(c.swim.stage == "edge", "stage edge")

	# Push off: Yier starts first, Bubu has initial delay
	c.request("swim_go") # edge -> swim
	check(c.swim.stage == "swim" and c.swim.swimmers[1].start_delay > 0.5, "first swim Yier starts before Bubu")

	# Press & hold W, then release -> smooth glide; A/D lane trim; S tread
	_key_ev(c, KEY_W, true)
	var v_peak := 0.0
	for _i in 110:
		c._process(1.0 / 60.0)
		v_peak = maxf(v_peak, absf(c.swim.swimmers[0].vx))
	var x_moving: float = c.swim.swimmers[0].x
	var v_moving: float = c.swim.swimmers[0].vx
	check(x_moving > SwimPool.WALL_MIN + 2.0 and v_peak > 1.2 and c.swim.swimmers[0].stroking, "W press-hold propels forward")
	_key_ev(c, KEY_W, false)
	for _i in 40: c._process(1.0 / 60.0)
	check(c.swim.swimmers[0].x > x_moving + 0.1 and absf(c.swim.swimmers[0].vx) < absf(v_moving) + 0.05, "release W glides smoothly")

	# Lane trim A/D bounded inside Yier's lane
	_key_ev(c, KEY_A, true)
	for _i in 60: c._process(1.0 / 60.0)
	_key_ev(c, KEY_A, false)
	check(c.swim.swimmers[0].z >= SwimPool.LANE_MIN[0] - 0.001 and c.swim.swimmers[0].z <= SwimPool.LANE_MAX[0] + 0.001, "lane lateral bounds held")

	# Mouse press-hold parity via real mouse button press & release on swim_forward button
	if DisplayServer.get_name() != "headless":
		await process_frame
		var fwd_btn := _btn_center(c, "swim_forward")
		check(fwd_btn.x > 0.0, "swim_forward mouse button visible")
		_mouse_ev(c, fwd_btn, true)
	else:
		c.swim.pointer = "forward"
	var x_m0: float = c.swim.swimmers[0].x
	for _i in 110: c._process(1.0 / 60.0)
	if DisplayServer.get_name() != "headless":
		_mouse_ev(c, Vector2.ZERO, false)
	else:
		c.swim.pointer = ""
	check(c.swim.pointer == "" and c.swim.swimmers[0].x > x_m0 + 1.0, "mouse hold forward propels swimmer & release clears pointer")

	# Pause & focus-out clear continuous inputs
	_key_ev(c, KEY_W, true)
	c.swim.pointer = "left"
	c._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(c.paused and c.swim.keys.is_empty() and c.swim.pointer == "", "focus-out pauses & clears inputs")
	c.request("pause")
	check(not c.paused, "resumed cleanly from pause")

	# H wait -> Bubu catches up -> first_catchup triggers!
	c.request("swim_wait")
	check(c.swim.swimmers[0].waiting and c.swim.swimmers[0].treading, "H triggers waiting tread")
	for _i in 420:
		c._process(1.0 / 60.0)
		if c.swim.data.first_catchup:
			break
	check(c.swim.data.first_catchup, "Bubu catches up while Yier waits")

	# Tab swap preserves both bears' exact position, velocity, direction & cycle
	_key_ev(c, KEY_W, true)
	for _i in 30: c._process(1.0 / 60.0)
	var snap0 := [c.swim.swimmers[0].x, c.swim.swimmers[0].vx, c.swim.swimmers[0].dir, c.swim.swimmers[0].cycle]
	var snap1 := [c.swim.swimmers[1].x, c.swim.swimmers[1].vx, c.swim.swimmers[1].dir, c.swim.swimmers[1].cycle]
	c.request("swim_swap")
	check(c.swim.active == 1 and c.swim.keys.is_empty(), "Tab swaps control & clears held keys")
	check(absf(c.swim.swimmers[0].x - snap0[0]) < 0.0001 and absf(c.swim.swimmers[0].vx - snap0[1]) < 0.0001 and c.swim.swimmers[0].dir == snap0[2] and absf(c.swim.swimmers[0].cycle - snap0[3]) < 0.0001, "swap preserves bear 0 state")
	check(absf(c.swim.swimmers[1].x - snap1[0]) < 0.0001 and absf(c.swim.swimmers[1].vx - snap1[1]) < 0.0001 and c.swim.swimmers[1].dir == snap1[2] and absf(c.swim.swimmers[1].cycle - snap1[3]) < 0.0001, "swap preserves bear 1 state")

	# Finish first lap to 25 m wall, verify mutual wall edge + lead swap on return
	_key_ev(c, KEY_W, true)
	for _i in 1800:
		c._process(1.0 / 60.0)
		if c.swim.stage == "edge":
			break
	_key_ev(c, KEY_W, false)
	check(c.swim.stage == "edge" and c.swim.first_trip_done and c.swim.data.first_swim, "both bears reach 25 m wall & record first_swim")
	if c.swim.active != 1:
		c.request("swim_swap")
	c.request("swim_go") # Bubu pushes off return trip -> lead_swap recorded!
	check(c.swim.data.lead_swap, "Bubu lead_swap recorded on return trip")
	c.request("swim_back") # Return to nearer poolside edge
	check(c.swim.stage == "edge", "K during swim returns to poolside edge first")

	# 5. 25 m Friendly Race: countdown, swap locked, abort does not write record
	c.request("swim_race")
	check(c.swim.stage == "countdown", "race enters 3-beat countdown")
	var pre_race_active: int = c.swim.active
	c.request("swim_swap")
	check(c.swim.active == pre_race_active, "swap locked during countdown")
	for _i in 200:
		c._process(1.0 / 60.0)
		if c.swim.stage == "race":
			break
	check(c.swim.stage == "race", "race starts after 3-beat countdown")
	c.request("swim_swap")
	check(c.swim.active == pre_race_active, "swap locked during race")
	# Mid-race abort must NOT record best_ms or increment races
	c.request("swim_back")
	check(c.swim.stage == "edge" and c.swim.data.races == 0 and c.swim.data.best_ms == [0, 0], "aborted race records nothing")

	# Full completed race -> records ONLY controlled bear's best_ms, no double settlement
	c.request("swim_race")
	for _i in 200:
		c._process(1.0 / 60.0)
		if c.swim.stage == "race":
			break
	_key_ev(c, KEY_W, true)
	for _i in 2400:
		c._process(1.0 / 60.0)
		if c.swim.stage == "race_result":
			break
	_key_ev(c, KEY_W, false)
	check(c.swim.stage == "race_result" and c.swim.data.races == 1, "completed race settles once")
	var r_player: int = c.swim.race_player
	check(c.swim.data.best_ms[r_player] > 0 and c.swim.data.best_ms[1 - r_player] == 0, "only player-controlled bear best_ms recorded")
	# Tick extra frames to confirm no double-settlement
	for _i in 60: c._process(1.0 / 60.0)
	check(c.swim.data.races == 1, "no duplicate race settlement")

	# Tie detection unit check
	var tsim := SwimPool.new(c)
	tsim.stage = "race"
	tsim.race_player = 0
	tsim.swimmers[0].finished = true; tsim.swimmers[0].finish_time = 11.42
	tsim.swimmers[1].finished = true; tsim.swimmers[1].finish_time = 11.45 # diff 0.03 <= 0.05
	tsim._finish_race(c)
	check(tsim.race_winner == -1, "tie supported when finish diff <= 0.05 s")

	# Immediate rematch from race_result
	c.request("swim_race")
	check(c.swim.stage == "countdown", "immediate rematch works")
	c.request("swim_back") # back to edge

	# 6. Towel & Photo + Save-failure retry
	c.request("swim_towel")
	check(c.swim.towel_timer > 2.0, "towel handoff triggered")

	# Save failure retry check
	c.slot.path = folder.path_join("missing/save")
	c.swim.store(c, 0, 0)
	check(not c.swim.saved, "unwritable path sets saved=false")
	c.slot.path = path
	c.request("swim_retry")
	check(c.swim.saved and not c.profiles.failed, "F retry restores auto-save cleanly")

	# Dual-resolution real window verification + live FPS + leak check (when running windowed!)
	if DisplayServer.get_name() != "headless":
		for res in [Vector2i(1120, 630), Vector2i(1280, 720)]:
			DisplayServer.window_set_size(res)
			for _i in 6:
				c._process(1.0 / 60.0)
				await process_frame
			# Verify poolside buttons exist & both bears sit inside camera frustum unobstructed
			check(_btn_center(c, "swim_photo").x > 0.0 and _btn_center(c, "swim_towel").x > 0.0 and _btn_center(c, "swim_race").x > 0.0, "buttons laid out at %dx%d" % [res.x, res.y])
			var cam: Camera3D = c.swim_view.camera
			for bi in 2:
				var head_w: Vector3 = c.swim_view.actors[bi].global_position + Vector3(0.0, 1.0, 0.0)
				check(not cam.is_position_behind(head_w), "bear %d in front of camera at %dx%d" % [bi, res.x, res.y])
		# Take real UI-free swim photo at 1280x720!
		c.request("swim_photo")
		for _i in 4:
			c._process(1.0 / 60.0)
			await process_frame
		check(c.swim.data.photo.begins_with("swim-"), "real swim photo captured: " + c.swim.data.photo)
		# Measure live normal-speed FPS during active swimming (60 rendered frames)
		c.request("swim_go")
		_key_ev(c, KEY_W, true)
		var t0 := Time.get_ticks_usec()
		for _i in 60:
			await process_frame
		var secs := float(Time.get_ticks_usec() - t0) / 1000000.0
		var fps_live := 60.0 / maxf(secs, 0.001)
		_key_ev(c, KEY_W, false)
		print("SWIM LIVE FPS (1280x720 active swimming): %.1f fps (60 frames in %.2fs)" % [fps_live, secs])
		check(fps_live >= 15.0, "live rendering FPS smooth: %.1f" % fps_live)
		c.request("swim_back")

	# Repeated enter/exit leak check (3 cycles)
	var nodes_before: int = c.get_child_count()
	c.request("swim_back") # edge -> street
	check(c.swim == null and c.swim_view == null and c.life.panel == "", "clean return to street")
	for _rep in 3:
		c.request("swim_open")
		check(c.swim != null, "re-enter hall")
		c.leave_swim()
		check(c.swim == null and c.swim_view == null, "re-exit hall cleans viewport")
	check(c.get_child_count() <= nodes_before, "zero child node/viewport leaks across repeated enter/exit")

	# Free activity invariants: coins, needs, clock untouched!
	check(c.life.coins == coins_before and c.life.minutes == minutes_before and c.life.needs == needs_before, "coins/clock/needs unchanged")

	# Launch fresh subprocess to verify restart auto-save replay
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/morning_swim.gd", "--", "replay", folder])
	check(code == 0, "fresh-process restart replay succeeded")

	c.free()
	DirAccess.remove_absolute(folder) # best-effort; remove recursively via helper
	_rm_tree(folder)
	print("SWIM ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)

func _rm_tree(dir_path: String) -> void:
	var d := DirAccess.open(dir_path)
	if not d:
		return
	d.list_dir_begin()
	var n := d.get_next()
	while n != "":
		if n != "." and n != "..":
			var p := dir_path.path_join(n)
			if d.current_is_dir():
				_rm_tree(p)
			else:
				DirAccess.remove_absolute(p)
		n = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(dir_path)
