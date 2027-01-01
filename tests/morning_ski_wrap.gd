extends "res://tests/morning_ski.gd"
## AK wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const Piste = preload("res://scripts/morning/ski/piste.gd")

var player_marks := {}

func player_files() -> Array:
	var root_dir := OS.get_user_data_dir()
	return [
		root_dir.path_join("bear_pair_day_v1.bin"),
		root_dir.path_join("bear_day_v1.cfg"),
		root_dir.path_join("morning/river")
	]

func mark_player() -> void:
	player_marks.clear()
	for path_name in player_files():
		if FileAccess.file_exists(path_name):
			player_marks[path_name] = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			player_marks[path_name] = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			player_marks[path_name] = ["missing"]

func player_untouched() -> void:
	for path_name in player_files():
		var now
		if FileAccess.file_exists(path_name):
			now = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			now = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			now = ["missing"]
		check(now == player_marks.get(path_name), "player data untouched " + path_name.get_file())

func boot():
	var c = isolated()
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	return c

func street_ready(c) -> void:
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	tick(c, 30)
	check(c.can_depart(), "street can depart")

func wait_visit(c) -> bool:
	for i in 480:
		if c.atlas and c.atlas.mode == "visit" and c.atlas.age >= .3:
			return true
		tick(c, 1)
	check(false, "summit arrival timeout")
	return false

func enter_summit(c) -> bool:
	enter_map(c)
	key(c, KEY_1)
	tick(c, 24)
	key(c, KEY_E)
	check(c.atlas != null and c.atlas.mode in ["travel", "visit"], "depart to white fir")
	if c.atlas.mode == "travel":
		key(c, KEY_R)
		check(c.ski == null, "cannot enter ski during cable car")
	return wait_visit(c)

func steer_descend(c, target_nuts := false, slow := false) -> bool:
	var s = c.ski
	if not s or s.mode != "ski":
		return false
	s.held[KEY_W] = true
	if not target_nuts and not slow:
		s.held[KEY_SHIFT] = true
	for j in 7200:
		if s.mode != "ski":
			break
		var r = s.riders[s.lead]
		var goal: float = s.center(r.d + r.speed * .32)
		if target_nuts and s.collected.size() < 3:
			var picked := false
			for idx in s.nuts.size():
				if s.collected.has(idx):
					continue
				var nut: Vector2 = s.nuts[idx]
				if nut.y > r.d - .2:
					goal = nut.x
					picked = true
					break
			if not picked:
				goal = s.center(r.d + r.speed * .32)
		else:
			for rock in s.rocks:
				var rem: float = rock.y - r.d
				if rem > -.5 and rem < r.speed * .7 + 2.5:
					var mid: float = s.center(rock.y)
					if rock.x < 0.:
						goal = maxf(goal, mid + rock.x + 2.4)
					else:
						goal = minf(goal, mid + rock.x - 2.4)
		var err: float = goal - r.x - r.vx * .28
		s.held.erase(KEY_A)
		s.held.erase(KEY_D)
		if absf(err) > .14:
			s.held[KEY_D if err > 0. else KEY_A] = true
		if slow:
			s.held.erase(KEY_SHIFT)
			if r.speed > 7.5:
				s.held.erase(KEY_W)
				s.held[KEY_S] = true
			else:
				s.held.erase(KEY_S)
				s.held[KEY_W] = true
		elif target_nuts and s.collected.size() < 3:
			if r.speed > 10.5:
				s.held.erase(KEY_W)
			else:
				s.held[KEY_W] = true
		else:
			s.held[KEY_W] = true
			s.held[KEY_SHIFT] = true
		tick(c, 1)
	s.stop_keys()
	return s.mode == "result"

func make_aj_copy(src: String, dst: String) -> bool:
	var err := DirAccess.copy_absolute(src, dst)
	check(err == OK and FileAccess.file_exists(dst), "copy AJ save " + dst.get_file())
	return err == OK

func spawn_verify(save_file: String, kind: String, photo_name: String) -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_ski_wrap.gd", "--", "verify-save", save_file, folder, kind, photo_name
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process " + kind)

func verify_save(save_file: String, kind: String, photo_name: String) -> void:
	var c = isolated()
	c.slot.source = save_file
	var ok: bool = c.slot.read_into(c)
	check(ok, kind + " readable in new process")
	if not ok:
		c.free()
		return
	var rec = Run.new(c.life).records
	check(c.life.place == "street" and rec.best.max() > 0, kind + " keeps ski best on street")
	var row = Run.Journal.clean(c.life).days.get(c.life.day, {}).get("ski", [])
	check(row.size() == 4 and row[3] == photo_name, kind + " keeps ski diary photo")
	c.memories.browse(folder)
	check(photo_name in c.memories.names and RIVER in c.memories.names, kind + " album keeps ski and old photo")
	check(c.memories.location(photo_name) == "白杉滑雪场", kind + " album ski place label")
	c.free()

func entries_and_aj_copies() -> void:
	# Build a genuine AJ weekend save (has worldtrip, no ski) and copy it.
	var aj_wk := folder.path_join("aj_weekend.bin")
	path = aj_wk
	var c = saturday_pair()
	street_ready(c)
	enter_map(c)
	key(c, KEY_2)
	tick(c, 24)
	key(c, KEY_E)
	if wait_visit(c):
		key(c, KEY_E)
	key(c, KEY_K)
	tick(c, 28)
	key(c, KEY_K)
	check(c.life.souvenirs.has("worldtrip") and not c.life.souvenirs.has("ski"), "genuine AJ weekend state")
	check(c.slot.write(c), "write AJ weekend save")
	c.free()

	var wk_copy := folder.path_join("aj_weekend_copy.bin")
	make_aj_copy(aj_wk, wk_copy)
	path = wk_copy
	c = boot()
	check(c.life.day == 6 and c.life.souvenirs.has("worldtrip") and not c.life.souvenirs.has("ski"), "load AJ weekend copy")
	var coins0: int = c.life.coins
	var other0: int = c.shift.money
	var clock0: int = c.life.minutes
	if enter_summit(c):
		check(c.life.coins == coins0 - 8 and c.life.minutes == clock0 + 110 and c.shift.money == other0, "weekend white fir fare")
		# Route A: flag first, then ski.
		key(c, KEY_E)
		check(c.atlas.complete and c.atlas.data.stamps[0] == 6, "flag before ski")
		key(c, KEY_R)
		check(c.ski != null and c.ski.mode == "lobby", "enter ski after flag")
		key(c, KEY_E)
		check(steer_descend(c), "finish free run after flag")
		key(c, KEY_K)
		key(c, KEY_K)
		check(c.ski == null and c.atlas.mode == "visit" and c.atlas.complete, "back to flagged summit")
		# Return to map and re-enter White Fir same day -> free.
		key(c, KEY_K)
		tick(c, 28)
		key(c, KEY_1)
		key(c, KEY_E)
		check(c.atlas.mode == "visit" and c.life.coins == coins0 - 8 and c.life.minutes == clock0 + 110, "same-day revisit free")
		key(c, KEY_R)
		check(c.ski != null, "re-enter ski on same-day revisit")
		key(c, KEY_K)
		key(c, KEY_K)
		tick(c, 28)
	key(c, KEY_K)
	# Home handbook is read-only.
	c.request("guide")
	tick(c, 1200)
	check(c.life.place == "night" and c.travel_book(), "weekend home handbook ready")
	key(c, KEY_F12)
	tick(c, 24)
	check(c.atlas != null and c.atlas.home and c.atlas.mode == "map", "home F12 read-only")
	var book_coins: int = c.life.coins
	var book_clock: int = c.life.minutes
	key(c, KEY_1)
	key(c, KEY_E)
	key(c, KEY_R)
	check(c.atlas.mode == "map" and c.ski == null and c.life.coins == book_coins and c.life.minutes == book_clock, "home cannot buy or ski")
	key(c, KEY_K)
	c.free()

	# Monday leave pair from an AJ-era Monday morning copy (no ski).
	var aj_mon := folder.path_join("aj_monday.bin")
	path = aj_mon
	c = morning(1)
	c.slot.path = aj_mon
	c.album = folder
	check(not c.life.souvenirs.has("ski") and c.slot.write(c), "write AJ Monday save")
	c.free()

	var mon_copy := folder.path_join("aj_monday_copy.bin")
	make_aj_copy(aj_mon, mon_copy)
	path = mon_copy
	c = boot()
	key(c, KEY_Q)
	key(c, KEY_2)
	key(c, KEY_E)
	depart(c)
	tick(c, 30)
	check(c.life.flags.has("pair_leave") and c.can_depart(), "Monday leave pair can depart")
	coins0 = c.life.coins
	clock0 = c.life.minutes
	if enter_summit(c):
		# Route B: ski first, then flag.
		key(c, KEY_R)
		check(c.ski != null and c.ski.mode == "lobby", "Monday enter ski before flag")
		key(c, KEY_E)
		check(steer_descend(c), "Monday finish ski")
		key(c, KEY_K)
		key(c, KEY_K)
		tick(c, 20)
		check(c.ski == null and c.atlas.mode == "visit" and not c.atlas.complete, "summit unflagged after ski")
		key(c, KEY_E)
		check(c.atlas.complete and c.atlas.data.stamps[0] == 1, "Monday flag after ski")
		key(c, KEY_K)
		tick(c, 28)
		key(c, KEY_1)
		key(c, KEY_E)
		check(c.atlas.mode == "visit" and c.life.coins == coins0 - 8 and c.life.minutes == clock0 + 110, "Monday same-day revisit free")
		key(c, KEY_K)
		tick(c, 28)
	key(c, KEY_K)
	c.free()

	# Solo exit cannot enter map or ski.
	path = folder.path_join("solo.bin")
	c = morning(1)
	c.slot.path = path
	depart(c, "leave_alone")
	tick(c, 30)
	check(not c.on_date() and not c.can_depart(), "solo street cannot depart")
	key(c, KEY_F12)
	key(c, KEY_R)
	check(c.atlas == null and c.ski == null, "solo blocks F12 and R")
	c.free()

func count_piste_instances(p: Node) -> int:
	var total := 0
	for child in p.get_children():
		if child is MultiMeshInstance3D and child.multimesh:
			total += child.multimesh.instance_count
	return total

func racing_and_mechanics() -> void:
	path = folder.path_join("mech.bin")
	var c = saturday_pair()
	street_ready(c)

	# Wax only affects free ski, never racing.
	for is_race in [false, true]:
		var dists := []
		var speeds := []
		for waxed in [false, true]:
			var sim = Run.new(c.life)
			sim.select_course(1)
			sim.race = is_race
			sim.wax = waxed
			sim.begin()
			sim.held[KEY_W] = true
			for f in 600:
				sim.tick(c, 1. / 60.)
			dists.append(sim.riders[0].d)
			speeds.append(sim.riders[0].speed)
		if not is_race:
			check(dists[1] > dists[0] + .5 and speeds[1] > speeds[0] + .1, "wax boosts free ski")
		else:
			check(absf(dists[1] - dists[0]) < .0001 and absf(speeds[1] - speeds[0]) < .0001, "wax does not affect racing")

	# Guide markers geometry count differs when guide is on vs off.
	var sim_off = Run.new(c.life)
	sim_off.select_course(0)
	sim_off.guide = false
	var p_off := Piste.new()
	p_off.slope(sim_off)
	var n_off := count_piste_instances(p_off)
	p_off.free()

	var sim_on = Run.new(c.life)
	sim_on.select_course(0)
	sim_on.guide = true
	var p_on := Piste.new()
	p_on.slope(sim_on)
	var n_on := count_piste_instances(p_on)
	p_on.free()
	check(n_on > n_off + 30, "guide toggle adds mint turn markers")

	if not enter_summit(c):
		c.free()
		return
	key(c, KEY_R)
	var s = c.ski
	check(s != null and s.mode == "lobby", "enter ski lobby for mechanics")
	if not s:
		c.free()
		return

	# Coach guide talk on/off + revisit greeting.
	c.request("ski_npc0")
	check(s.guide and s.hint.contains("薄荷绿"), "coach enables guide")
	c.request("ski_npc0")
	check(not s.guide and s.hint.contains("又见面啦") and s.hint.contains("收好"), "coach disables guide on revisit")
	c.request("ski_npc0")
	check(s.guide, "coach re-enables guide")

	# Wax talk.
	c.request("ski_npc3")
	check(s.wax and s.hint.contains("自由滑"), "wax talk")

	# Quest: help Paopao collect 3 pinecones, finish, then revisit.
	c.request("ski_npc2")
	check(s.quest and s.records.helped == 0 and s.hint.contains("三颗松果"), "Paopao quest initial prompt")
	key(c, KEY_1)
	if s.race:
		key(c, KEY_R)
	key(c, KEY_E)
	check(steer_descend(c, true, false), "finish pinecone quest run")
	check(s.collected.size() >= 3 and s.records.helped == 1, "helped Paopao collect 3 pinecones")
	key(c, KEY_K)
	c.request("ski_npc2")
	check(s.hint.contains("上次的松果还在我口袋里"), "Paopao revisit remembers pinecones")

	# Pause, focus-out key release, and mid-run quit without recording.
	var snap_rec: Dictionary = s.records.duplicate(true)
	key(c, KEY_1)
	if not s.race:
		key(c, KEY_R)
	key(c, KEY_E)
	tick(c, 210)
	s.held[KEY_W] = true
	s.held[KEY_D] = true
	s.held[KEY_SHIFT] = true
	s.jump = true
	c.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	check(s.held.is_empty() and not s.jump, "window focus out releases ski keys")
	s.held[KEY_W] = true
	s.jump = true
	c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(s.held.is_empty() and not s.jump, "app focus out releases ski keys")
	s.held[KEY_W] = true
	tick(c, 40)
	var before_pause_d: float = s.riders[s.lead].d
	var before_pause_clock: float = s.clock
	key(c, KEY_PAUSE)
	tick(c, 90)
	check(c.paused and s.held.is_empty() and s.riders[s.lead].d == before_pause_d and s.clock == before_pause_clock, "pause freezes run and clears keys")
	key(c, KEY_PAUSE)
	check(not c.paused, "resume after pause")
	key(c, KEY_K)
	check(s.mode == "lobby" and s.records == snap_rec, "mid-run quit leaves records untouched")

	# All 3 courses x both bears racing, plus restart (再来一局), course switch, slower retry.
	for course_idx in 3:
		key(c, KEY_1 + course_idx)
		check(s.course == course_idx, "switch course " + str(course_idx))
		for bear in 2:
			if s.lead != bear:
				key(c, KEY_TAB)
			check(s.lead == bear, "pick racer " + str(bear))
			if not s.race:
				key(c, KEY_R)
			key(c, KEY_E)
			key(c, KEY_TAB)
			check(s.lead == bear, "cannot swap bear in race")
			check(steer_descend(c, false, false), "race finish c%d b%d" % [course_idx, bear])
			var slot_idx := course_idx * 2 + bear
			var fast_ms: int = s.records.best[slot_idx]
			check(fast_ms > 0 and s.improved, "recorded personal best c%d b%d" % [course_idx, bear])
			if course_idx == 0 and bear == 0:
				# Replay via E (再来一局) and post a slower time -> best kept.
				var wins_before: int = s.records.wins[0]
				key(c, KEY_E)
				check(s.mode == "ski" and s.clock == 0. and s.riders[0].d == 0. and s.collected.is_empty(), "replay resets run")
				check(steer_descend(c, false, true), "finish slower retry")
				check(not s.improved and s.records.best[0] == fast_ms, "slower retry keeps faster best")
				check(s.rank >= 2 and s.records.wins[0] == wins_before, "non-first retry does not add win")
			key(c, KEY_K)
			check(s.mode == "lobby", "back to lobby after race c%d b%d" % [course_idx, bear])

	for slot_idx in 6:
		check(s.records.best[slot_idx] > 0, "independent best slot " + str(slot_idx))
	check(s.records.wins[0] + s.records.wins[1] + s.records.wins[2] >= 1, "shared wins accumulated")
	# Fox revisit greeting after winning.
	c.request("ski_npc1")
	check(s.hint.contains("上次的冠军"), "fox greets winner on revisit")

	# Back to street and verify classic save/scene untouched.
	key(c, KEY_K)
	key(c, KEY_K)
	tick(c, 28)
	key(c, KEY_K)
	c.free()

	var classic = fresh(true)
	classic.save_path = folder.path_join("classic.cfg")
	var before_classic := take(classic)
	key(classic, KEY_F12)
	key(classic, KEY_R)
	check(take(classic) == before_classic and not classic.has_method("route_checkpoint"), "classic unaffected by F12 and R")
	classic.free()

func set_window(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)

func buttons_apart(c, ids: Array, why: String) -> void:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var rects: Array = []
	for id in ids:
		var at := button_center(c, id)
		check(at.is_finite(), why + " has " + id)
		for b in c.buttons:
			if b.id == id:
				rects.append(b.rect)
				check(b.rect.position.x >= 0 and b.rect.end.x <= 1280 and b.rect.position.y >= 0 and b.rect.end.y <= 720, why + " " + id + " on canvas")
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			check(not rects[i].intersects(rects[j]), why + " buttons stay apart")

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func wait_vista_ready(c, mode_name: String) -> void:
	c.testing = false
	c.set_process(true)
	for i in 480:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		var ready := false
		if c.ski:
			ready = c.vista != null and c.ski.mode == mode_name and c.ski.age >= .55
		else:
			ready = c.vista != null and c.atlas != null and c.atlas.mode == mode_name and c.atlas.age >= .5
		if ready:
			var image: Image = c.vista.get_texture().get_image()
			if image and image.get_pixel(640, 360).v > .12:
				return

func live_ski_photos() -> Array:
	var found: Array = []
	for file in DirAccess.get_files_at(folder):
		if file.begins_with("ski-") and file.ends_with(".png"):
			found.append(file)
	return found

func click_1120_flow() -> Dictionary:
	var result := {"save": "", "photo": ""}
	if not graphical:
		return result
	var size := Vector2i(1120, 630)
	set_window(size)
	put_photo(RIVER, Color("7aa0b8"))
	path = folder.path_join("click-1120.bin")
	var c = saturday_pair()
	c.slot.path = path
	c.album = folder
	c.memories.restore(folder)
	street_ready(c)

	if not await click_need(c, "world_open", "1120 click world_open"):
		c.free()
		return result
	for n in 30:
		if c.atlas and c.atlas.age >= .32:
			break
		tick(c, 1)
		await process_frame
	if not await click_need(c, "world_go", "1120 click depart summit"):
		c.free()
		return result
	await wait_vista_ready(c, "visit")
	await buttons_apart(c, ["world_ski", "world_view", "world_back"], "1120 summit")
	if not await click_need(c, "world_ski", "1120 click enter ski"):
		c.free()
		return result
	await wait_vista_ready(c, "lobby")
	await buttons_apart(c, ["ski_npc0", "ski_npc1", "ski_npc2", "ski_npc3", "ski_race", "ski_swap", "ski_0", "ski_1", "ski_2", "ski_go", "ski_back"], "1120 ski lobby")
	await shot(c, "lobby-1120x630", size)

	# Course 1 (forest, ramp at 112m): test click swap, jump, ramp launch, back to lobby.
	await click_need(c, "ski_1", "1120 pick forest")
	await click_need(c, "ski_go", "1120 start forest free run")
	for n in 100:
		if c.ski and c.ski.countdown <= 0.:
			break
		tick(c, 1)
		await process_frame
	await buttons_apart(c, ["ski_swap", "ski_view", "ski_jump", "ski_snap", "ski_back"], "1120 ski hud")
	await click_need(c, "ski_swap", "1120 click swap bear")
	check(c.ski.lead == 1, "1120 swap bear to Bubu")
	var pre_jump: int = c.ski.riders[1].launches
	await click_need(c, "ski_jump", "1120 click jump")
	tick(c, 4)
	check(c.ski.riders[1].launches > pre_jump, "1120 jump button launches")

	# Ski past 112m ramp and check ramp launch.
	var saw_ramp_air := false
	var before_ramp_launches: int = c.ski.riders[1].launches
	c.ski.held[KEY_W] = true
	c.ski.held[KEY_SHIFT] = true
	for j in 2400:
		var r = c.ski.riders[1]
		if r.d > 125. or c.ski.mode != "ski":
			break
		if r.d > 108. and r.d < 124. and r.air:
			saw_ramp_air = true
		var goal: float = c.ski.center(r.d + r.speed * .32)
		for rock in c.ski.rocks:
			var rem: float = rock.y - r.d
			if rem > -.5 and rem < r.speed * .7 + 2.5:
				var mid: float = c.ski.center(rock.y)
				if rock.x < 0.:
					goal = maxf(goal, mid + rock.x + 2.4)
				else:
					goal = minf(goal, mid + rock.x - 2.4)
		var err: float = goal - r.x - r.vx * .28
		c.ski.held.erase(KEY_A)
		c.ski.held.erase(KEY_D)
		if absf(err) > .14:
			c.ski.held[KEY_D if err > 0. else KEY_A] = true
		tick(c, 1)
		if j % 20 == 0:
			await process_frame
	c.ski.stop_keys()
	check(saw_ramp_air and c.ski.riders[1].launches > before_ramp_launches, "1120 ramp launch on forest")
	await shot(c, "slope-1120x630", size)

	await click_need(c, "ski_back", "1120 click back to lobby")
	check(c.ski.mode == "lobby", "1120 returned to lobby")

	# Race course 0 to finish, take finish photo, return to street and save manual + auto.
	await click_need(c, "ski_0", "1120 pick bunny slope")
	await click_need(c, "ski_race", "1120 toggle race")
	await click_need(c, "ski_go", "1120 start race")
	c.set_process(false)
	check(steer_descend(c, false, false), "1120 finish race")
	await wait_vista_ready(c, "result")
	await buttons_apart(c, ["ski_go", "ski_snap", "ski_back"], "1120 result")
	var before_photos := live_ski_photos()
	await click_need(c, "ski_snap", "1120 click finish photo")
	var photo := ""
	for n in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		for f in live_ski_photos():
			if f not in before_photos:
				photo = f
		if photo != "":
			break
	check(photo != "", "1120 saved finish ski photo")
	if photo != "":
		var img := Image.new()
		check(img.load(folder.path_join(photo)) == OK and img.get_size() == Vector2i(1280, 720) and img.get_pixel(640, 360).v > .12, "1120 ski photo lit")
		await shot(c, "result-1120x630", size)

	await click_need(c, "ski_back", "1120 result back to lobby")
	await click_need(c, "ski_back", "1120 lobby back to summit")
	await wait_vista_ready(c, "visit")
	await click_need(c, "world_back", "1120 summit back to map")
	await click_need(c, "world_back", "1120 map back to street")
	check(c.atlas == null and c.ski == null and c.life.place == "street", "1120 back on street")
	key(c, KEY_F2)
	check(c.slot.last_ok and FileAccess.file_exists(path) and FileAccess.file_exists(path + ".auto"), "1120 manual and auto saves written")
	result.save = path
	result.photo = photo
	c.free()
	return result

func diary_album_frame_damage(save_file: String, photo_name: String) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(photo_name)):
		put_photo(photo_name, Color("84b8d8"))
	check(album._valid(photo_name) and album.location(photo_name) == "白杉滑雪场", "ski album place")
	check(Catalogue.location(photo_name).begins_with("白杉滑雪场"), "ski double-frame label")

	# Restart in new processes for both manual and auto checkpoints.
	spawn_verify(save_file, "manual", photo_name)
	spawn_verify(save_file + ".auto", "auto", photo_name)

	# Verify diary, album star, double frame, then damaged photo degradation.
	path = save_file
	var c = isolated()
	c.slot.source = save_file
	check(c.slot.read_into(c), "reload manual for home checks")
	c.request("guide")
	tick(c, 1200)
	check(c.life.place == "night", "home for ski diary and frame")
	c.memories.restore(folder)

	# Diary with intact photo.
	key(c, KEY_J)
	tick(c, 8)
	for i in 8:
		if c.diary.kind == "ski":
			break
		key(c, KEY_TAB)
		tick(c, 2)
	check(c.diary.kind == "ski" and c.diary.photo != null and str(c.diary.words[0]) == "白杉雪山滑雪记", "diary shows ski photo and text")
	var kept_words: Array = c.diary.words.duplicate()
	key(c, KEY_ESCAPE)
	tick(c, 4)

	# Album star + old photo preserved.
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(RIVER in c.memories.names and photo_name in c.memories.names, "album lists old and ski photo")
	for j in 32:
		if c.memories.current() == photo_name:
			break
		c.request("album_next")
	c.request("album_star")
	check(c.memories.stars.has(photo_name), "star ski photo")
	key(c, KEY_P)

	# Double frame with ski photo and old river photo.
	act(c, "nest_open")
	check(c.draft != null, "nest opens for ski double frame")
	if c.draft:
		c.request("nest_photos")
		cycle_pair(c, 0, photo_name)
		cycle_pair(c, 1, RIVER)
		if c.draft.pair == [RIVER, photo_name]:
			c.request("nest_reverse")
		check(c.draft.pair == [photo_name, RIVER], "double frame pairs ski and old photo")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.life.souvenirs.get("nest", {}).get("pair", []) == [photo_name, RIVER], "double frame saved")

	# Corrupt ski photo -> album drops it, old photo stays, diary degrades gracefully keeping text.
	var bad := FileAccess.open(folder.path_join(photo_name), FileAccess.WRITE)
	check(bad != null, "corrupt ski photo fixture")
	if bad:
		bad.store_string("not-a-valid-png-".repeat(8))
		bad.close()
	c.memories.browse(folder)
	check(c.memories._load_photo(photo_name, false) == null, "corrupt ski photo fails load")
	for i in 32:
		if photo_name not in c.memories.names:
			break
		c.memories.turn(1)
	check(photo_name not in c.memories.names and RIVER in c.memories.names, "corrupt ski photo dropped, old photo intact")

	key(c, KEY_J)
	tick(c, 8)
	for i in 8:
		if c.diary.kind == "ski":
			break
		key(c, KEY_TAB)
		tick(c, 2)
	check(c.diary.kind == "ski" and c.diary.photo == null and c.diary.words == kept_words, "corrupt photo degrades diary keeping text")
	key(c, KEY_ESCAPE)
	c.free()

func prepare_headless_save() -> Dictionary:
	put_photo(RIVER, Color("7aa0b8"))
	var photo := "ski-2027-01-01T12-00-00-1-d6-m580.png"
	put_photo(photo, Color("84b8d8"))
	path = folder.path_join("headless-finish.bin")
	var c = saturday_pair()
	c.slot.path = path
	c.album = folder
	street_ready(c)
	if enter_summit(c):
		key(c, KEY_R)
		key(c, KEY_1)
		key(c, KEY_R)
		key(c, KEY_E)
		check(steer_descend(c, false, false), "headless finish race for save")
		c.ski.last_photo = photo
		c.ski.diary(c)
		c.ski.save(c)
		key(c, KEY_K)
		key(c, KEY_K)
		key(c, KEY_K)
		tick(c, 28)
	key(c, KEY_K)
	key(c, KEY_F2)
	check(c.slot.last_ok and FileAccess.file_exists(path) and FileAccess.file_exists(path + ".auto"), "headless manual and auto saves written")
	c.free()
	return {"save": path, "photo": photo}

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 5 and args[0] == "verify-save":
		folder = args[2]
		path = args[1]
		verify_save(args[1], args[3], args[4])
		print("SKI RESTORE ", args[3], " ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	mark_player()
	folder = OS.get_temp_dir().path_join("ski-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	entries_and_aj_copies()
	racing_and_mechanics()
	var saved := await click_1120_flow() if graphical else prepare_headless_save()
	if saved.save != "" and saved.photo != "":
		diary_album_frame_damage(saved.save, saved.photo)
	else:
		check(false, "missing finish save or photo")
	player_untouched()

	print("SKI WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
