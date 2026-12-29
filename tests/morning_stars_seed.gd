extends "res://tests/morning_day_edges.gd"
## Use the independent week from morning_diary_play (prepare). No day override.
const Week = preload("res://tests/diary_week.gd")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2:
		quit(2)
		return
	var c = trial()
	c.slot.path = args[0]
	key(c,KEY_F3)
	var l = c.life
	check(l.day==7 and l.place=="night","need Sunday home after cafe")
	Week.apply(c,"log_open log_read log_star log_close log_close")
	check(c.Journal.book(l).marks.get(7,{}).get("cafe")=="star","real cafe star")
	if not failures:
		for n in range(7,14):
			Week.apply(c,"night_bed night_tuck next")
			print("Day ",l.day," ",l.place," ",l.clock()," ",l.coins)
			check(l.day==n+1 and l.place=="bed","next morning")
			if failures or n==13: break
			Week.apply(c,"wake_pair wash out leave_pair")
			if n==12:
				Week.apply(c,"sat_home")
			else:
				Week.apply(c,"guide lift work meeting lunch work director team work leave")
				if c.friday.scene=="invite": Week.apply(c,"fri_no")
				Week.apply(c,"guide")
			check(l.place=="night","home after outing")
			if failures:
				print(l.place," ",l.flags," ",c.note," ",l.panel)
				break
	if not failures:
		c.slot.path = args[1]
		check(not c.slot.exists() and c.slot.write(c),"new Sunday checkpoint")
	c.free()
	print("STARS SEED ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
