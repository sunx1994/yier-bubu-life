extends "res://scripts/morning/clawmachine/home.gd"
## AN.1 Pine Swimming Hall controller.
## Handles independent key press & release, mouse hold & release, pause/focus-out
## input clearing, clean viewport handoff from swing page without overlap, and safe exit.

const SwimPool = preload("res://scripts/morning/swim/pool.gd")
const SwimUI = preload("res://scripts/morning/swim/panel.gd")

const SWIM_HOLD_KEYS := {
	KEY_W: "forward", KEY_UP: "forward",
	KEY_S: "back", KEY_DOWN: "back",
	KEY_A: "left", KEY_LEFT: "left",
	KEY_D: "right", KEY_RIGHT: "right",
}
const SWIM_TAP_KEYS := {
	KEY_E: "go", KEY_ENTER: "go",
	KEY_SPACE: "kick",
	KEY_H: "wait",
	KEY_TAB: "swap",
	KEY_V: "view",
	KEY_R: "race",
	KEY_T: "towel",
	KEY_C: "photo",
	KEY_F: "retry",
	KEY_1: "cap",
	KEY_2: "goggle",
	KEY_ESCAPE: "back", KEY_K: "back",
}
const SWIM_HOLD_BTNS := {
	"swim_forward": "forward",
	"swim_back_slow": "back",
	"swim_left": "left",
	"swim_right": "right",
}

var swim: SwimPool
var swim_view

func swim_checkpoint() -> bool:
	return true

func can_swim() -> bool:
	if swim != null or paused:
		return false
	if park_visit != null and life.panel == "swing" and park_intro >= 2 and on_date():
		return true
	return can_swing()

func enter_swim() -> void:
	if not can_swim():
		return
	# Release park swing viewport first so viewports never overlap or leak!
	if park_visit:
		park_visit.free()
		park_visit = null
	swim = SwimPool.new(self)
	life.panel = "swim"
	if DisplayServer.get_name() != "headless":
		var scene = load("res://scripts/morning/swim/visit.gd")
		if not scene or not scene.can_instantiate():
			leave_swim()
			return
		swim_view = scene.new()
		add_child(swim_view)
		swim_view.build(self, swim)
	buttons.clear()
	play_cue("pop")
	queue_redraw()

func leave_swim() -> void:
	if swim:
		swim.halt()
	if swim_view:
		swim_view.free()
	swim_view = null
	swim = null
	life.panel = ""
	wait_release = true
	releasing = axes() != Vector2.ZERO
	buttons.clear()
	play_cue("tap")
	queue_redraw()

func request(id: String) -> void:
	if not swim:
		if id == "swim_open":
			enter_swim()
		else:
			super.request(id)
		return
	if id == "pause":
		swim.halt()
		interact("pause")
		return
	if not paused and id.begins_with("swim_"):
		swim.cmd(self, id.trim_prefix("swim_"))
		buttons.clear()
		queue_redraw()

func _notification(what: int) -> void:
	super._notification(what)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and swim and not paused:
		request("pause")

func _input(e: InputEvent) -> void:
	var key_ev: bool = e is InputEventKey and not e.echo
	var mouse_ev: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if mouse_ev and e.pressed else ""
	if not swim:
		if id == "swim_open" and can_swim():
			enter_swim()
			return
		super._input(e)
		return
	if activity_paused(e):
		return
	# Inside swimming hall: intercept all key presses AND releases so park/home.gd never steals G/T/L/U!
	if key_ev:
		if e.keycode in SWIM_HOLD_KEYS:
			var act: String = SWIM_HOLD_KEYS[e.keycode]
			if e.pressed:
				swim.keys[act] = true
			else:
				swim.keys.erase(act)
			return
		if e.pressed and e.keycode in SWIM_TAP_KEYS:
			request("swim_" + SWIM_TAP_KEYS[e.keycode])
		return
	if mouse_ev:
		if not e.pressed:
			swim.pointer = ""
			return
		if id in SWIM_HOLD_BTNS:
			swim.pointer = SWIM_HOLD_BTNS[id]
			return
		if id != "":
			request(id)
		return

func _process(delta: float) -> void:
	if not swim:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		var dt := minf(delta, 0.1)
		swim.tick(self, dt)
		if swim_view:
			swim_view.refresh(dt)
	queue_redraw()

func _draw() -> void:
	if not swim:
		super._draw()
		return
	buttons.clear()
	if swim_view:
		SwimUI.draw(self, swim, swim_view)
	draw_activity_pause()
