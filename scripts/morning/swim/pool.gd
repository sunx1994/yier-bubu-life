extends RefCounted
## Pure fixed-step swimming physics, breaststroke cadence, partner AI,
## 25 m friendly race timing, and safe save/diary serialization for AN.1.
## All spatial units are metres; time is seconds. Strictly decoupled from 3D visuals.

const Diary = preload("res://scripts/morning/diary/journal.gd")
const BEARS := ["一二", "布布"]
const CAP_NAMES := ["珊瑚红", "薄荷绿", "晴空蓝", "柠檬黄"]
const CAP_HEX := ["f0656a", "56c7a8", "5aa4ec", "f5c556"]
const GOGGLE_HEX := ["ffe1e3", "d6fff2", "d9f0ff", "fff4c4"]

const DT := 1.0 / 120.0
const POOL_LEN := 25.0
const WALL_MIN := 0.75    # 0 m touch wall (shallow end)
const WALL_MAX := 24.25   # 25 m touch wall (deep end)
const COURSE_LEN := WALL_MAX - WALL_MIN
const LANE_Z := [-1.15, 1.15]
const LANE_MIN := [-2.02, 0.36]
const LANE_MAX := [-0.36, 2.02]

const CYCLE_RATE := 0.84  # ~1.19 s per full breaststroke cycle
const KICK_WIN_A := 0.46  # Space-tap sweet window start (legs cocked -> kick)
const KICK_WIN_B := 0.84  # Space-tap sweet window end
const PUSH_SPEED := 3.25  # Wall push-off burst (m/s)
const MAX_SPEED := 3.95
const TIE_EPS := 0.05     # <= 0.05 s difference counts as a tie

const BASE := {
	"visits": 0,
	"first_swim": false,
	"first_catchup": false,
	"lead_swap": false,
	"best_ms": [0, 0],
	"races": 0,
	"caps": [0, 1],
	"goggles": [true, true],
	"photo": "",
	"day": 0,
}

class Swimmer:
	var idx := 0
	var x := WALL_MIN
	var z := -1.15
	var vx := 0.0
	var vz := 0.0
	var dir := 1          # +1 towards 25m wall, -1 towards 0m wall
	var cycle := 0.0      # [0, 1): 0..0.30 pull, 0.30..0.56 recover, 0.56..0.80 kick, 0.80..1.0 glide
	var in_water := false
	var at_wall := true
	var wall_side := -1   # -1 = 0m wall, +1 = 25m wall
	var stroking := false
	var treading := false
	var waiting := false
	var push_glide := 0.0 # Remaining streamline glide time after wall push-off
	var boost_timer := 0.0
	var boost_used := false
	var kick_cooldown := 0.0
	var stroke_count := 0
	var activity := 0.0   # Smoothed water ripple strength 0..1.5
	var finished := false
	var finish_time := 0.0
	var start_delay := 0.0 # Initial hesitation for Bubu's first swim

	func _init(i: int) -> void:
		idx = i
		z = LANE_Z[i]

	func meters() -> float:
		return clampf((x - WALL_MIN) / COURSE_LEN * POOL_LEN, 0.0, POOL_LEN)

	func progress_from(start_side: int) -> float:
		var m := meters()
		return m if start_side < 0 else (POOL_LEN - m)

var data: Dictionary
var swimmers: Array[Swimmer] = []
var stage := "intro"      # intro | gear | edge | swim | countdown | race | race_result
var active := 0           # Controlled bear: 0=Yier, 1=Bubu
var view := 0             # 0=elevated dual-lane, 1=waterline close follow
var gear_who := 0         # Which bear is being customized in gear stage
var race_start_side := -1 # -1 = 0m->25m, +1 = 25m->0m
var race_player := 0      # Which bear was controlled during the race
var race_clock := 0.0
var race_countdown := 0.0
var race_winner := -2     # -2=none, -1=tie, 0=Yier, 1=Bubu
var race_improved := false
var towel_timer := 0.0
var towel_giver := 0
var first_trip_done := false
var first_catchup_done := false
var return_prompted := false
var keys := {}            # Active directional keys: forward, back, left, right
var pointer := ""         # Active mouse hold command
var accumulator := 0.0
var elapsed := 0.0
var speech := ""
var speech_timer := 0.0
var saved := true
var photo_ready := 0.0
var cue_queue: Array[String] = []
var ripple_events: Array = [] # [[who, x, z, strength]]

static func read(l) -> Dictionary:
	var d := BASE.duplicate(true)
	var raw = l.souvenirs.get("swim")
	if not raw is Dictionary:
		return d
	for k in ["visits", "races"]:
		var v = raw.get(k)
		if v is int and v >= 0 and v <= 1000000:
			d[k] = v
	for k in ["first_swim", "first_catchup", "lead_swap"]:
		if raw.get(k) is bool:
			d[k] = raw[k]
	var best = raw.get("best_ms")
	if best is Array and best.size() == 2:
		for i in 2:
			if best[i] is int and best[i] >= 0 and best[i] <= 600000:
				d.best_ms[i] = best[i]
	var caps = raw.get("caps")
	if caps is Array and caps.size() == 2:
		for i in 2:
			if caps[i] is int and caps[i] >= 0 and caps[i] < CAP_NAMES.size():
				d.caps[i] = caps[i]
	var gog = raw.get("goggles")
	if gog is Array and gog.size() == 2:
		for i in 2:
			if gog[i] is bool:
				d.goggles[i] = gog[i]
	var day_val = raw.get("day")
	if day_val is int and day_val > 0 and day_val <= l.day:
		d.day = day_val
		d.photo = Diary.filename(raw.get("photo"), "swim", d.day)
	return d

func _init(c) -> void:
	data = read(c.life)
	active = int(c.bubu_first())
	if not data.first_swim:
		# First visit opens with Yier taking the lead so Bubu hesitates half a beat at the edge.
		active = 0
	for i in 2:
		swimmers.append(Swimmer.new(i))
	if data.visits > 0:
		say("布布    又来松果游泳馆啦！今天水温刚刚好，换上泳装下水吧。")
	else:
		say("一二    布布，陪我游一趟吧！今天馆里人不多，水好清澈。")

func say(text: String, duration := 3.4) -> void:
	speech = text
	speech_timer = duration

func halt() -> void:
	keys.clear()
	pointer = ""

func _cue(name: String) -> void:
	cue_queue.append(name)

func _ripple(who: int, x: float, z: float, strength := 1.0) -> void:
	ripple_events.append([who, x, z, strength])

func store(c, diary_mode := -1, diary_ms := 0) -> void:
	var l = c.life
	data.day = l.day
	l.souvenirs.swim = data.duplicate(true)
	if diary_mode >= 0:
		# Diary entry: [who(0/1), mode(0=free,1=race,2=photo), best_or_ms(int), photo?]
		var entry := [active, diary_mode, clampi(diary_ms, 0, 600000)]
		if data.photo != "":
			entry.append(data.photo)
		Diary.note(l, l.day, "swim", entry)
	saved = c.swim_checkpoint()

func _enter_water(first_entry: bool) -> void:
	stage = "edge"
	for i in 2:
		var sw := swimmers[i]
		sw.in_water = true
		sw.at_wall = true
		sw.wall_side = -1
		sw.x = WALL_MIN
		sw.z = LANE_Z[i]
		sw.vx = 0.0
		sw.vz = 0.0
		sw.dir = 1
		sw.cycle = 0.0
		sw.stroking = false
		sw.treading = false
		sw.waiting = false
		sw.push_glide = 0.0
		sw.boost_timer = 0.0
		sw.boost_used = false
		sw.start_delay = 1.65 if (first_entry and i == 1 and not data.first_swim) else 0.0
		sw.activity = 0.35
	_cue("foam")
	if first_entry:
		data.visits += 1
		say("一二    水好舒服呀！按 E 蹬壁出发，W 往前游，空格在蹬腿时轻点能滑更远。")

func push_off(i: int, is_race := false) -> void:
	var sw := swimmers[i]
	if not sw.at_wall:
		return
	sw.at_wall = false
	sw.dir = 1 if sw.wall_side < 0 else -1
	sw.vx = sw.dir * PUSH_SPEED
	sw.vz = 0.0
	sw.push_glide = 0.62
	sw.cycle = 0.78
	sw.boost_used = true
	sw.stroking = false
	sw.treading = false
	sw.waiting = false
	sw.activity = 1.35
	_ripple(i, sw.x, sw.z, 1.35)
	if not is_race:
		_cue("foam")

func trigger_kick_boost(i: int) -> bool:
	var sw := swimmers[i]
	if sw.at_wall or sw.waiting or sw.treading or sw.kick_cooldown > 0.0:
		return false
	if sw.cycle >= KICK_WIN_A and sw.cycle <= KICK_WIN_B and not sw.boost_used:
		sw.boost_used = true
		sw.boost_timer = 0.42
		sw.vx += sw.dir * 0.88
		sw.vx = clampf(sw.vx, -MAX_SPEED, MAX_SPEED)
		sw.activity = 1.45
		_ripple(i, sw.x - sw.dir * 0.35, sw.z, 1.3)
		_cue("pop")
		return true
	# Spamming outside the kick window sets a short cooldown and never stacks speed.
	sw.kick_cooldown = 0.28
	return false

func start_race(c) -> void:
	halt()
	var side := swimmers[active].wall_side if swimmers[active].at_wall else (-1 if swimmers[active].meters() < POOL_LEN * 0.5 else 1)
	race_start_side = side
	race_player = active
	race_clock = 0.0
	race_countdown = 3.0
	race_winner = -2
	race_improved = false
	stage = "countdown"
	for i in 2:
		var sw := swimmers[i]
		sw.in_water = true
		sw.at_wall = true
		sw.wall_side = side
		sw.x = WALL_MIN if side < 0 else WALL_MAX
		sw.z = LANE_Z[i]
		sw.vx = 0.0
		sw.vz = 0.0
		sw.dir = 1 if side < 0 else -1
		sw.cycle = 0.0
		sw.stroking = false
		sw.treading = false
		sw.waiting = false
		sw.push_glide = 0.0
		sw.boost_timer = 0.0
		sw.boost_used = false
		sw.finished = false
		sw.finish_time = 0.0
		sw.start_delay = 0.0
		sw.activity = 0.4
	_cue("tap")
	say("25 米友谊赛准备！三拍倒数后一起蹬壁出发，加油！")

func cmd(c, id: String) -> void:
	if id == "retry" and not saved:
		store(c)
		return
	if id == "view":
		view = 1 - view
		_cue("tap")
		return
	if id == "back":
		if stage in ["countdown", "race", "race_result"]:
			# Abort or leave race cleanly back to poolside edge without recording unfinished time.
			halt()
			var back_side := race_start_side if stage != "race_result" else -race_start_side
			for i in 2:
				var sw := swimmers[i]
				sw.at_wall = true
				sw.wall_side = back_side
				sw.x = WALL_MIN if back_side < 0 else WALL_MAX
				sw.z = LANE_Z[i]
				sw.vx = 0.0
				sw.vz = 0.0
				sw.dir = 1 if back_side < 0 else -1
				sw.waiting = false
				sw.treading = false
				sw.finished = false
			stage = "edge"
			say("先回池边歇一会儿，想再比随时按 R。")
			_cue("tap")
			return
		if stage == "swim":
			# Return smoothly to the nearer poolside wall first before leaving the hall.
			halt()
			var side := -1 if swimmers[active].meters() < POOL_LEN * 0.5 else 1
			for i in 2:
				var sw := swimmers[i]
				sw.at_wall = true
				sw.wall_side = side
				sw.x = WALL_MIN if side < 0 else WALL_MAX
				sw.z = LANE_Z[i]
				sw.vx = 0.0
				sw.vz = 0.0
				sw.dir = 1 if side < 0 else -1
				sw.waiting = false
				sw.treading = false
			stage = "edge"
			say("游回池边啦。可以递毛巾、合影，再按 K 回街上。")
			_cue("tap")
			return
		c.leave_swim()
		return
	if id == "photo":
		if stage in ["intro", "gear", "countdown", "race"]:
			say("下水并肩或靠在池边时再合影吧。")
			return
		if photo_ready > 0.0 or not c.swim_view:
			return
		if absf(swimmers[0].x - swimmers[1].x) > 4.2:
			say("两只熊靠得再近一点，一起入框拍照更好看！")
			return
		if c.swim_view.photo(c):
			data.photo = c.swim_view.saved_basename
			photo_ready = 1.0
			store(c, 2, 0)
			_cue("stamp")
			say("游泳馆合影收进双熊相册和日记啦！")
		else:
			say("合影没存好，请检查相册目录。")
		return
	match stage:
		"intro":
			if id == "go":
				stage = "gear"
				gear_who = 0
				_cue("tap")
				say("池畔挑一顶喜欢的泳帽和护目镜吧！离场会自动换回原穿搭。")
		"gear":
			if id == "who" or id == "swap":
				gear_who = 1 - gear_who
				_cue("tap")
			elif id == "cap":
				data.caps[gear_who] = (data.caps[gear_who] + 1) % CAP_NAMES.size()
				_cue("tap")
				say("%s换上了%s泳帽！" % [BEARS[gear_who], CAP_NAMES[data.caps[gear_who]]])
			elif id == "goggle":
				data.goggles[gear_who] = not data.goggles[gear_who]
				_cue("tap")
				say("%s%s了护目镜。" % [BEARS[gear_who], "戴上" if data.goggles[gear_who] else "摘下"])
			elif id == "go":
				_enter_water(true)
		"edge":
			if id == "swap":
				halt()
				active = 1 - active
				_cue("tap")
				if first_trip_done and not data.lead_swap and active == 1:
					data.lead_swap = true
					store(c, 0, 0)
					say("布布    嘿嘿，回程就交给我带你游回去吧！")
				else:
					say("换%s来领游！" % BEARS[active])
			elif id == "towel":
				towel_timer = 2.6
				towel_giver = active
				_cue("pop")
				var other := 1 - active
				say("%s递来一条暖呼呼的卷毛巾给%s擦水珠，好贴心呀！" % [BEARS[active], BEARS[other]])
			elif id == "race":
				start_race(c)
			elif id == "go":
				stage = "swim"
				push_off(active)
				var partner := swimmers[1 - active]
				if partner.at_wall and partner.start_delay <= 0.0:
					partner.start_delay = 0.24
				if first_trip_done and active == 1 and not data.lead_swap:
					data.lead_swap = true
					store(c, 0, 0)
					say("布布    换我领游回程，一二跟紧我呀！")
				elif not data.first_swim and active == 0:
					say("一二    我先蹬壁游出去啦！布布，水里一点也不凉！")
				else:
					say("%s蹬壁出发啦！" % BEARS[active])
		"swim":
			if id == "swap":
				halt()
				active = 1 - active
				if swimmers[active].at_wall and swimmers[1 - active].at_wall:
					stage = "edge"
				# Keep exact positions, directions, velocities & stroke phases untouched!
				if first_trip_done and not data.lead_swap and active == 1:
					data.lead_swap = true
					store(c, 0, 0)
					say("布布    嘿嘿，回程就交给我带你游回去吧！")
				else:
					say("换%s来游啦！" % BEARS[active])
				_cue("tap")
			elif id == "wait":
				var sw := swimmers[active]
				if not sw.at_wall:
					sw.waiting = not sw.waiting
					sw.treading = sw.waiting
					if sw.waiting:
						halt()
						_cue("pop")
						say("%s翻身踩水挥挥手：等等%s，一起游吧！" % [BEARS[active], BEARS[1 - active]])
					else:
						say("好嘞，继续往前游！")
			elif id == "go":
				var sw := swimmers[active]
				if sw.at_wall:
					push_off(active)
					if sw.wall_side > 0 and active == 1 and not data.lead_swap:
						data.lead_swap = true
						store(c, 0, 0)
						say("布布    换我领游回程，一二跟紧我呀！")
					else:
						say("%s漂亮地蹬壁转身！" % BEARS[active])
			elif id == "kick":
				if trigger_kick_boost(active):
					say("漂亮蹬夹！顺势多滑出了一大段！", 1.5)
			elif id == "race":
				start_race(c)
			elif id == "towel":
				if swimmers[active].at_wall:
					towel_timer = 2.6
					towel_giver = active
					_cue("pop")
					say("%s把池边的卷毛巾递给%s擦水珠！" % [BEARS[active], BEARS[1 - active]])
		"countdown":
			if id == "swap":
				say("比赛进行中，游完这趟再换手呀！", 1.8)
				_cue("no")
		"race":
			if id == "swap":
				say("比赛进行中，游完这趟再换手呀！", 1.8)
				_cue("no")
			elif id == "kick":
				trigger_kick_boost(race_player)
		"race_result":
			if id == "race":
				start_race(c)
			elif id == "go":
				stage = "edge"
				_cue("tap")
				say("回到池边啦，可以继续自由游、换手或合影！")
			elif id == "swap":
				halt()
				active = 1 - active
				_cue("tap")
				say("下一局换操控%s！" % BEARS[active])
			elif id == "towel":
				towel_timer = 2.6
				towel_giver = active
				_cue("pop")
				say("%s递来一条卷毛巾：游得真痛快！" % BEARS[active])

func _player_input() -> Dictionary:
	var fwd: bool = ("forward" in keys) or (pointer == "forward")
	var back: bool = ("back" in keys) or (pointer == "back")
	var left: bool = ("left" in keys) or (pointer == "left")
	var right: bool = ("right" in keys) or (pointer == "right")
	return {"fwd": fwd, "back": back, "left": left, "right": right}

func _advance_swimmer(sw: Swimmer, dt: float, want_fwd: bool, want_brake: bool, lat: float, is_ai: bool, is_race: bool) -> void:
	sw.kick_cooldown = maxf(0.0, sw.kick_cooldown - dt)
	sw.boost_timer = maxf(0.0, sw.boost_timer - dt)
	if sw.at_wall:
		sw.vx = 0.0
		sw.vz = 0.0
		sw.stroking = false
		sw.treading = false
		sw.activity = move_toward(sw.activity, 0.22, dt * 1.4)
		return
	if sw.push_glide > 0.0:
		sw.push_glide = maxf(0.0, sw.push_glide - dt)
		sw.vx *= exp(-dt * 1.05)
		sw.stroking = false
		sw.treading = false
		sw.activity = move_toward(sw.activity, 0.95, dt * 2.0)
	elif sw.waiting or want_brake:
		sw.stroking = false
		sw.treading = true
		sw.vx *= exp(-dt * 4.8)
		if absf(sw.vx) < 0.04:
			sw.vx = 0.0
		sw.cycle = fmod(sw.cycle + dt * 0.95, 1.0)
		sw.activity = move_toward(sw.activity, 0.45, dt * 2.5)
	elif want_fwd:
		sw.stroking = true
		sw.treading = false
		var prev_c := sw.cycle
		var rate := CYCLE_RATE * (1.03 if is_race else 1.0)
		sw.cycle = fmod(sw.cycle + dt * rate, 1.0)
		if sw.cycle < prev_c:
			sw.boost_used = false
			sw.stroke_count += 1
		# Breaststroke propulsion curve:
		# 0.00..0.30 arm outsweep (moderate pull)
		# 0.30..0.56 recovery (slight form drag)
		# 0.56..0.80 whip kick (strongest forward surge!)
		# 0.80..1.00 streamline glide (lowest drag)
		var thrust := 0.0
		var drag := 1.45
		if sw.cycle < 0.30:
			thrust = 3.60 * sin((sw.cycle / 0.30) * PI)
			drag = 1.35
			if prev_c < 0.08 and sw.cycle >= 0.08:
				_ripple(sw.idx, sw.x + sw.dir * 0.45, sw.z, 0.95)
		elif sw.cycle < 0.56:
			thrust = 0.35
			drag = 1.70
		elif sw.cycle < 0.80:
			var ku := (sw.cycle - 0.56) / 0.24
			thrust = 7.80 * sin(ku * PI)
			drag = 1.10
			if prev_c < 0.62 and sw.cycle >= 0.62:
				_ripple(sw.idx, sw.x - sw.dir * 0.42, sw.z, 1.15)
				if not is_ai:
					_cue("foam")
		else:
			thrust = 0.55
			drag = 0.68
		if is_ai and is_race:
			# Fair competitive opponent pace (~13.8-14.6 s for 25 m): beatable by well-timed kicks,
			# challenging if player only holds W lazily; zero rubber-banding!
			var pace := 0.97 + 0.05 * sin(race_clock * 1.4 + sw.idx * 2.1)
			thrust *= pace
		sw.vx += sw.dir * thrust * dt
		sw.vx *= exp(-dt * drag)
		sw.activity = move_toward(sw.activity, 0.78 + 0.45 * clampf(thrust / 4.5, 0.0, 1.0), dt * 4.5)
	else:
		# Smooth coasting glide when forward key is released -> naturally settles into gentle treading
		sw.stroking = false
		var speed := absf(sw.vx)
		sw.vx *= exp(-dt * (1.35 if speed > 0.65 else 2.25))
		if absf(sw.vx) < 0.035:
			sw.vx = 0.0
			sw.treading = true
		sw.activity = move_toward(sw.activity, clampf(speed * 0.45, 0.14, 0.85), dt * 1.8)

	# Lateral adjustment within swimmer's own lane
	var target_vz := lat * 1.18
	sw.vz = move_toward(sw.vz, target_vz, dt * 6.0)
	sw.x += sw.vx * dt
	sw.z = clampf(sw.z + sw.vz * dt, LANE_MIN[sw.idx], LANE_MAX[sw.idx])

	# Pool wall boundaries & touch detection
	if sw.x <= WALL_MIN:
		sw.x = WALL_MIN
		sw.vx = 0.0
		sw.at_wall = true
		sw.wall_side = -1
		sw.dir = 1
		sw.waiting = false
		sw.treading = false
		sw.stroking = false
	elif sw.x >= WALL_MAX:
		sw.x = WALL_MAX
		sw.vx = 0.0
		sw.at_wall = true
		sw.wall_side = 1
		sw.dir = -1
		sw.waiting = false
		sw.treading = false
		sw.stroking = false

func _partner_step(c, dt: float) -> void:
	var pi := 1 - active
	var me := swimmers[active]
	var partner := swimmers[pi]
	if partner.start_delay > 0.0:
		partner.start_delay = maxf(0.0, partner.start_delay - dt)
		if partner.start_delay <= 0.0 and partner.at_wall and stage == "swim":
			push_off(pi)
			if not data.first_swim and pi == 1:
				say("布布    呀，等等我呀一二！我也蹬壁游过来啦！")
		return
	if partner.at_wall:
		# If player pushed off from the same wall or is heading away, partner joins in!
		if not me.at_wall and me.dir == partner.dir:
			push_off(pi)
		elif me.at_wall and me.wall_side != partner.wall_side:
			push_off(pi)
		return
	# Follow same heading as active bear (or swim to meet player if player turned around)
	var gap := (me.x - partner.x) * partner.dir
	var want_fwd := true
	var want_brake := false
	if me.waiting:
		# Player called "wait for me": partner swims briskly to catch up, then treads beside!
		if absf(me.x - partner.x) > 1.15:
			partner.dir = 1 if me.x > partner.x else -1
			want_fwd = true
		else:
			want_fwd = false
			want_brake = true
			me.waiting = false
			if not first_catchup_done:
				first_catchup_done = true
				if not data.first_catchup:
					data.first_catchup = true
					store(c, 0, 0)
				_cue("pop")
				say("布布    呼——追上你啦！谢谢你等我，我们并排一起游吧！")
			else:
				say("%s游到身边啦，一起并排继续游！" % BEARS[pi])
	elif me.at_wall:
		# Head straight to touch the same wall side as player
		partner.dir = 1 if me.wall_side > 0 else -1
		want_fwd = true
	else:
		partner.dir = me.dir
		if gap < -1.8:
			# Partner got noticeably ahead (especially Bubu leading on return trip) -> gently wait!
			want_fwd = false
			want_brake = true
			if not partner.waiting:
				partner.waiting = true
				if pi == 1 and first_trip_done:
					say("布布    回头看一眼——一二慢慢来，我在前面踩水等你哦！", 2.6)
		elif gap < -0.6:
			want_fwd = false
		else:
			partner.waiting = false
			want_fwd = true
	var lat_err: float = float(LANE_Z[pi]) - partner.z
	var lat := clampf(lat_err * 1.4, -0.5, 0.5)
	_advance_swimmer(partner, dt, want_fwd, want_brake, lat, true, false)

func _fixed_step(c, dt: float) -> void:
	if stage == "countdown":
		var prev_sec := ceili(race_countdown)
		race_countdown = maxf(0.0, race_countdown - dt)
		var cur_sec := ceili(race_countdown)
		if cur_sec < prev_sec and cur_sec > 0:
			_cue("tap")
		if race_countdown <= 0.0:
			stage = "race"
			race_clock = 0.0
			for i in 2:
				push_off(i, true)
			_cue("start")
			say("出发！按住 W 游动，蹬腿绿区轻点空格滑得更远！")
		return
	if stage == "race":
		race_clock += dt
		var inp := _player_input()
		var lat := (-1.0 if inp.left else 0.0) + (1.0 if inp.right else 0.0)
		for i in 2:
			var sw := swimmers[i]
			if sw.finished:
				_advance_swimmer(sw, dt, false, true, 0.0, true, true)
				continue
			var was_wall := sw.at_wall
			if i == race_player:
				_advance_swimmer(sw, dt, inp.fwd, inp.back, lat, false, true)
			else:
				var ai_lat := clampf((LANE_Z[i] - sw.z) * 1.5, -0.4, 0.4)
				_advance_swimmer(sw, dt, true, false, ai_lat, true, true)
				# AI occasionally gets a natural good kick timing (never cheating or rubber-banding)
				if sw.cycle >= 0.60 and sw.cycle <= 0.64 and not sw.boost_used and (sw.stroke_count % 3 == 1):
					trigger_kick_boost(i)
			var reached_target := sw.at_wall and not was_wall and sw.wall_side == -race_start_side
			if reached_target:
				sw.finished = true
				sw.finish_time = race_clock
				_cue("done" if i == race_player else "pop")
		if swimmers[0].finished and swimmers[1].finished:
			_finish_race(c)
		return
	if stage == "swim":
		var inp := _player_input()
		var me := swimmers[active]
		var lat := (-1.0 if inp.left else 0.0) + (1.0 if inp.right else 0.0)
		if inp.fwd and me.waiting:
			me.waiting = false
		_advance_swimmer(me, dt, inp.fwd, inp.back, lat, false, false)
		_partner_step(c, dt)
		# Check mutual wall touch after first 25 m lap!
		if swimmers[0].at_wall and swimmers[1].at_wall and swimmers[0].wall_side == swimmers[1].wall_side:
			stage = "edge"
			if swimmers[0].wall_side > 0 and not first_trip_done:
				first_trip_done = true
				if not data.first_swim:
					data.first_swim = true
					store(c, 0, 0)
				if not return_prompted:
					return_prompted = true
					_cue("done")
					say("布布    并肩触壁啦！回去这趟，换我带你呀？（按 Tab 换手，或按 E 蹬壁转身）", 4.5)
			else:
				say("双熊并肩靠在池边啦！可按 E 转身再游、T 递毛巾、R 友谊赛或 C 合影。")
		return
	# Edge / intro / gear / race_result: gentle idle water activity decay
	for sw in swimmers:
		sw.activity = move_toward(sw.activity, 0.2 if sw.in_water else 0.0, dt * 1.2)

func _finish_race(c) -> void:
	stage = "race_result"
	halt()
	var t0 := swimmers[0].finish_time
	var t1 := swimmers[1].finish_time
	if absf(t0 - t1) <= TIE_EPS:
		race_winner = -1
	elif t0 < t1:
		race_winner = 0
	else:
		race_winner = 1
	data.races += 1
	var p_ms := int(round(swimmers[race_player].finish_time * 1000.0))
	var old_best: int = data.best_ms[race_player]
	race_improved = old_best == 0 or p_ms < old_best
	if race_improved:
		data.best_ms[race_player] = p_ms
	if not data.first_swim:
		data.first_swim = true
	store(c, 1, p_ms)
	_cue("done")
	if race_winner == -1:
		say("哇！两只熊同时触壁平局（%.2f 秒）！默契满分！" % swimmers[race_player].finish_time, 5.0)
	elif race_winner == race_player:
		say("%s先触壁赢啦（%.2f 秒 vs %.2f 秒）！%s" % [BEARS[race_player], swimmers[race_player].finish_time, swimmers[1 - race_player].finish_time, "刷新个人最好成绩！" if race_improved else "游得真漂亮！"], 5.0)
	else:
		say("这局是%s先触壁（%.2f 秒 vs %.2f 秒）！要不要按 R 立刻再来一局？" % [BEARS[1 - race_player], swimmers[1 - race_player].finish_time, swimmers[race_player].finish_time], 5.0)

func tick(c, dt: float) -> void:
	elapsed += dt
	speech_timer = maxf(0.0, speech_timer - dt)
	photo_ready = maxf(0.0, photo_ready - dt)
	towel_timer = maxf(0.0, towel_timer - dt)
	accumulator = minf(accumulator + dt, 0.25)
	while accumulator >= DT:
		accumulator -= DT
		_fixed_step(c, DT)
	while not cue_queue.is_empty():
		var name: String = cue_queue.pop_front()
		c.play_cue(name)

func hint_text() -> String:
	if not saved:
		return "自动存档失败，按 F 重试，或离开游泳馆后手动保存。"
	if speech_timer > 0.0 and speech != "":
		return speech
	match stage:
		"intro": return "一二    布布，陪我游一趟吧！今天水好清澈，先去池边换泳帽吗？"
		"gear": return "点击挑选泳帽颜色与护目镜，准备好就按 E 下水！"
		"edge": return "靠在池边吹吹风：E 蹬壁出发 · R 25米友谊赛 · T 递毛巾 · C 一起合影"
		"swim":
			var sw := swimmers[active]
			if sw.waiting:
				return "%s正在踩水等%s游过来……" % [BEARS[active], BEARS[1 - active]]
			if sw.at_wall:
				return "已扶住池边！按 E 蹬壁转身，或等另一只熊游过来一起休息。"
			return "W 蛙泳推进 · A/D 泳道微调 · S 踩水 · 空格蹬腿滑行 · H 等一下 · Tab 换手"
		"countdown": return "各就各位…… %d！" % maxi(1, ceili(race_countdown))
		"race": return "25 米友谊赛进行中！W 持续游，蹬腿绿区轻点空格滑更远（赛中暂锁换手）"
		"race_result": return "友谊赛结束！按 R 立刻再来一局，E 回池边，C 合影留念。"
	return ""
