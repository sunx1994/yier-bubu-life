extends RefCounted
## Presentation-only facing, gait frames and idle glances for Bubu.
## Movement, collision and hug timing stay in home.gd.

var shown_dir := 0
var shown_right := false
var pending_dir := 0
var pending_right := false
var pending_at := -1.0
var primed := false
var last_walk := "front"

func observe(c) -> void:
	if not c.stepping:
		pending_at = -1.0
		primed = false
		return
	var dir: int = c.direction
	var right: bool = c.right
	if not primed:
		shown_dir = dir
		shown_right = right
		primed = true
		pending_at = -1.0
		return
	if dir == shown_dir and (dir != 0 or right == shown_right):
		pending_at = -1.0
		return
	if pending_at < 0.0 or pending_dir != dir or pending_right != right:
		pending_dir = dir
		pending_right = right
		pending_at = c.elapsed
		return
	if c.elapsed - pending_at >= 0.07:
		shown_dir = dir
		shown_right = right
		pending_at = -1.0

func walk_key(c) -> String:
	var step := int(c.stride) % 8
	if shown_dir == 0:
		return "walk" + str(step)
	return ("back" if shown_dir < 0 else "down") + str(int(step / 2))

func sample(c) -> Dictionary:
	observe(c)
	var bob := 1.14 * sin(c.elapsed * 3.2 + 1.48)
	var flip := false
	var frame := "blink" if fmod(c.elapsed + 0.38, 3.54) < 0.115 else "front"
	if c.stepping:
		frame = walk_key(c)
		last_walk = frame
		flip = shown_dir == 0 and shown_right
		bob = -2.6 * absf(sin(c.stride * PI / 4.0))
	elif c.lead_bubu and c.switched > 0.5:
		var look := roundi(4.0 * sin(PI * (c.switched - 0.5) / 0.75))
		if look > 0:
			frame = "look" + str(look)
	elif frame == "front":
		var glance := fmod(c.elapsed + 1.72, 5.8)
		if glance < 0.26:
			frame = "look1" if glance < 0.13 else "look2"
	return {"frame": frame, "flip": flip, "bob": bob}

func shadow_size(c) -> Vector2:
	if not c.stepping:
		return Vector2(92, 23)
	var lift := absf(sin(c.stride * PI / 4.0))
	return Vector2(92.0 - 5.0 * lift, 23.0 - 1.4 * lift)
