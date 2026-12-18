extends SceneTree
## Verify shift-specific work, pending transfers and the amount on the payslip.
const Life = preload("res://scripts/life.gd")
var fails := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		fails += 1
		push_error(label)

func _initialize() -> void:
	for i in 3:
		var l := Life.new()
		l.execute("join%d"%i)
		l.rank = 1
		l.execute("enter")
		check(l.job == i,"before clock-in")
		var energy: int = l.needs[1]
		for j in 3:
			if j == 1: l.execute("meeting")
			l.execute("work")
			if j == 1:
				check(l.panel=="" and l.office_task()=="director","wait for manager")
				l.execute("director")
				l.execute("take_team")
				l.execute("team")
		check(l.needs[1]==energy-3*l.work_energy()-3,"energy")
		check(l.minutes==Life.SHIFTS[i].end,"clock")
		var paid := l.total_pay()
		check(l.coins==50+paid,"payslip")
		l.execute("raise")
		check(l.total_pay()==paid and l.salary_base()==paid+8,"raise starts next shift")
		l.execute("leave")
		l.execute("join%d"%((i+1)%3))
		check(l.job==i and l.next_job()==(i+1)%3 and l.total_pay()==paid,"transfer pending")
		l.new_day()
		check(l.job==(i+1)%3 and l.xp==1 and not l.flags.has("paid"),"transfer effective")
	print("Careers checks finished with ",fails," failures.")
	quit(1 if fails else 0)
