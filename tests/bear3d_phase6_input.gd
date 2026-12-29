extends SceneTree
## Drive the actual input and process loop at --fixed-fps 60.
var p
var failed := 0
var total := 0

func _initialize() -> void:
	run.call_deferred()

func key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	key(code,false)

func frames(count: int) -> void:
	for i in count:
		await process_frame

func expect(ok: bool, message: String) -> void:
	total += 1
	print("INPUT6 ","PASS " if ok else "FAIL ",message)
	if not ok:
		failed += 1

func run() -> void:
	p = preload("res://bear3d_phase6.tscn").instantiate()
	root.add_child(p)
	var temp := ProjectSettings.globalize_path("user://test_input06_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	p.slot.directory = temp
	await frames(4)
	tap(KEY_1)
	tap(KEY_3)
	tap(KEY_2)
	tap(KEY_TAB)
	await frames(3)
	expect(p.life.lead_id == "bubu" and p.camera.target == p.bubu,"Tab focuses Bubu")
	expect(p.life.yier.activity=="commute" and p.life.bubu.activity=="pickup" and p.life.appointment>0,"1,3,2 schedules")
	var z: float = p.bubu.position.z
	key(KEY_W,true)
	await frames(32)
	key(KEY_W,false)
	await frames(2)
	expect(p.life.manual and p.bubu.position.z < z-0.5,"manual W")
	tap(KEY_E)
	await frames(3)
	expect(not p.life.manual and p.life.bubu.activity=="pickup","E resume")
	tap(KEY_SPACE)
	await frames(2)
	var old: int = p.life.ticks
	tap(KEY_F2)
	await frames(3)
	expect(p.paused and p.life.ticks==old and FileAccess.file_exists(temp.path_join(p.slot.FILENAME)),"pause and F2")
	tap(KEY_SPACE)
	tap(KEY_J)
	await frames(3)
	expect(p.life.yier.activity=="working" and p.life.bubu.income==18,"J covers both jobs")
	tap(KEY_SPACE)
	tap(KEY_F3)
	await frames(3)
	expect(p.life.ticks==old and p.life.bubu.income==0 and p.life.bubu.activity=="pickup","F3 restores both")
	tap(KEY_TAB)
	tap(KEY_SPACE)
	for i in 4:
		tap(KEY_J)
		await frames(2)
	expect(p.life.together and p.life.yier.income==160 and p.life.bubu.income==18,"passed meeting exactly once")
	tap(KEY_G)
	await frames(2)
	expect(not p.life.together and p.life.bubu.activity in ["stroll","break"],"G solo")
	tap(KEY_H)
	await frames(2)
	expect(not p.hud.root.visible,"H hides cards")
	DirAccess.remove_absolute(temp.path_join(p.slot.FILENAME))
	DirAccess.remove_absolute(temp)
	print("INPUT6 failures=",failed," / ",total)
	quit(1 if failed else 0)
