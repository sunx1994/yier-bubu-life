extends SceneTree
## Wall-clock cost of a 155-minute jump plus a short real-time sample.
## Do not pass --fixed-fps. Write a log after --.
const Scene = preload("res://bear3d_phase6.tscn")
var p
var output := ""
var lines: PackedStringArray = []

func _initialize() -> void:
	run.call_deferred()

func log_line(text: String) -> void:
	print(text)
	lines.append(text)

func run() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
		push_error("Need a window and -- /absolute/log")
		quit(1)
		return
	output = OS.get_cmdline_user_args()[0]
	p = Scene.instantiate()
	root.add_child(p)
	var temp := ProjectSettings.globalize_path("user://test_06p_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	p.slot.directory = temp
	await process_frame
	await process_frame
	p.life.assign_work()
	p.life.toggle_meeting()
	p.life.switch_lead()
	p.life.accept_order("pine_01")
	log_line("Godot 4.8  renderer=Compatibility  vsync=%s" % DisplayServer.window_get_vsync_mode())
	log_line("adapter=%s  px=%s" % [RenderingServer.get_video_adapter_name(), root.size])
	var t0 := Time.get_ticks_usec()
	p.life.advance_minutes(155)
	var jump_ms := (Time.get_ticks_usec() - t0) / 1000.0
	log_line("advance_minutes(155)  wall=%.1fms  time=%s  yier=%s/%d  bubu=%s/%d" % [
		jump_ms, p.life.time_text(), p.life.yier.activity, p.life.yier.income, p.life.bubu.activity, p.life.bubu.income])
	p._start(p.life)
	var fps_min := 1000.0
	var fps_sum := 0.0
	var msec_max := 0.0
	var n := 0
	for i in 90:
		await process_frame
	for i in 180:
		await process_frame
		var fps := float(Performance.get_monitor(Performance.TIME_FPS))
		var msec := float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0
		fps_min = minf(fps_min, fps)
		fps_sum += fps
		msec_max = maxf(msec_max, msec)
		n += 1
	log_line("realtime 180f  avg=%.1f  min=%.1f  peak=%.2fms%s" % [
		fps_sum / float(n), fps_min, msec_max, "" if fps_min >= 30.0 else "  BELOW_30"])
	DirAccess.remove_absolute(temp.path_join(p.slot.FILENAME))
	DirAccess.remove_absolute(temp)
	var f := FileAccess.open(output, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")
		f.close()
		print("WROTE ", output)
	quit(0)
