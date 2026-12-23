extends SceneTree
## godot --headless --path . --script tests/dates.gd
## Content-only weekend dates. Does not open the player's save or start a meetup.
const Life = preload("res://scripts/life.gd")
const Phone = preload("res://scripts/phone.gd")
const Dates = preload("res://scripts/dates.gd")
const Catalog = preload("res://scripts/shop_catalog.gd")
const City = preload("res://scripts/transit.gd")
const DateMeet = preload("res://scripts/date_meet.gd")
const Social = preload("res://scripts/colleagues.gd")
var failures := 0

func _initialize() -> void:
	catalog()
	delivery()
	replies()
	memory()
	meetup()
	print("Colleague dates: ", failures, " failures.")
	quit(1 if failures else 0)

func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failures += 1

func friend(contact: int, day := 5) -> Life:
	var l := Life.new()
	l.phone_preview = true
	l.day = day
	l.place = "office"
	l.work = 3
	l.minutes = 1050
	l.bonds[str(contact)] = Life.Colleagues.FRIEND
	l.bonds[str(Phone.LIN_MO)] = Life.Colleagues.FRIEND
	return l

func reload(l, legacy := false) -> Life:
	var path := "user://dates-test-%d.cfg" % Time.get_ticks_usec()
	check(l.store_game(path), "write private date fixture")
	if legacy:
		var cfg := ConfigFile.new()
		check(cfg.load(path) == OK, "reload fixture")
		cfg.erase_section_key("game", "phone")
		check(cfg.save(path) == OK, "write pre-date save")
	var restored := Life.new()
	restored.load_game(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return restored

func catalog() -> void:
	var seen_text := {}
	var seen_talk := {}
	check(Phone.LIN_MO not in Dates.CONTACTS, "Lin Mo stays on the live sample")
	check(Dates.CONTACTS.size() == 5, "five colleagues")
	for contact in Dates.CONTACTS:
		var name: String = Life.Colleagues.PEOPLE[contact][0]
		var shops := {}
		check(Dates.invites(contact).size() == 3, name + " needs three invitations")
		check(Dates.talks(contact).size() == 5, name + " needs five talks")
		for i in Dates.invites(contact).size():
			var invite: Dictionary = Dates.invites(contact)[i]
			check(invite.shop in Dates.SCENES and Dates.known_shop(invite.shop), name + " unknown scene " + str(invite.shop))
			check(invite.shop in Catalog.TITLES or invite.shop in City.HIGHLIGHTS or invite.shop == "photo", name + " scene not in world " + invite.shop)
			check(not shops.has(invite.shop), name + " repeated shop " + invite.shop)
			shops[invite.shop] = true
			check(invite.minute >= 9 * 60 and invite.minute <= 18 * 60, name + " invitation outside daytime")
			check(str(invite.place).length() >= 3 and str(invite.activity).length() >= 3, name + " empty place")
			check(str(invite.text).contains("？") or str(invite.text).contains("?"), name + " invitation is not a question")
			check(str(invite.text).length() <= 64, name + " invitation too long")
			check(not seen_text.has(invite.text), "duplicated invitation")
			seen_text[invite.text] = true
			var record := Dates.compose(contact, i, 5, 1050)
			check(record.contact == contact and record.day == 6 and record.status == "pending", name + " compose fields")
			check(record.place == invite.place and record.activity == invite.activity and record.minute == invite.minute, name + " compose scene")
			check(Dates.owns(record) and Dates.scene(record) == invite.shop, name + " scene lookup")
			check(Phone.restore(record) == record, name + " restore catalogue record")
		var ids: Array = []
		for entry in Dates.talks(contact):
			ids.append(entry.get("id", ""))
			if entry.id == "reply":
				for choice in ["accept", "decline", "later"]:
					check(str(entry[choice]).length() >= 6 and str(entry[choice]).length() <= 28, name + " reply length")
					check(not seen_talk.has(entry[choice]), "duplicated reply")
					seen_talk[entry[choice]] = true
			elif entry.id == "monday":
				check(entry.kept != entry.missed and str(entry.kept).length() >= 8 and str(entry.missed).length() >= 8, name + " endings")
				check(Dates.ending(contact, true) == entry.kept and Dates.ending(contact, false) == entry.missed, name + " ending helper")
				check(not seen_talk.has(entry.kept) and not seen_talk.has(entry.missed), "duplicated ending")
				seen_talk[entry.kept] = true
				seen_talk[entry.missed] = true
			else:
				check(str(entry.get("line", "")).length() >= 6 and str(entry.line).length() <= 28, name + " " + entry.id + " length")
				check(not seen_talk.has(entry.line), "duplicated talk")
				seen_talk[entry.line] = true
		check(ids == Dates.TALK_IDS, name + " talk order")
	var forged := Dates.compose(0, 0, 5, 1050)
	forged.text = "不是目录里的邀请"
	check(Phone.restore(forged).is_empty(), "reject unknown copy")
	check(Dates.compose(0, 3, 5, 1050).is_empty() and Dates.compose(4, 1, 5, 1050).is_empty(), "no extra slots")
	var movie := Dates.compose(4, 0, 5, 1050)
	check(movie.place == "松果商场一楼" and movie.activity == "看电影" and Dates.scene(movie) == "cinema", "Lin Mo movie invite")

func delivery() -> void:
	var preview := friend(0)
	preview.execute("work")
	check(Phone.deliver(preview) and preview.phone.contact == Phone.LIN_MO, "live delivery stays Lin Mo")
	check(not Dates.offer(preview, 0, 0), "no second message")
	var baker := friend(0)
	check(Dates.offer(baker, 0, 0) and baker.phone.contact == 0 and baker.phone.activity == "挑蜂蜜蛋糕", "Xiaoman bakery")
	check(not Dates.offer(baker, 1, 0), "one invitation at a time")
	var closed := friend(1)
	closed.phone_preview = false
	check(not Dates.offer(closed, 1, 1), "preview gate")
	var stranger := friend(2)
	stranger.bonds[str(2)] = Life.Colleagues.FRIEND - 1
	check(not Dates.offer(stranger, 2, 0), "friendship gate")
	var job := friend(5)
	job.job = 0
	check(Dates.offer(job, 5, 2) and job.phone.contact == 5, "Xiao Yu after admin post")
	job.flags.next_job = 2
	job.new_day()
	check(job.job == 2 and job.phone.contact == 5 and Dates.owns(job.phone), "transfer keeps contact")

func replies() -> void:
	for contact in Dates.CONTACTS:
		var name: String = Life.Colleagues.PEOPLE[contact][0]
		var l = friend(contact)
		check(Dates.offer(l, contact, 0), name + " offer")
		var before := [l.coins, l.minutes, l.needs.duplicate(), l.bonds.duplicate(), l.flags.duplicate()]
		Phone.read_message(l)
		check(Phone.reply(l, "later") and l.phone.status == "pending", name + " postpone")
		check(Phone.reply(l, "accept") and l.phone.status == "accepted", name + " accept after later")
		check(not Phone.reply(l, "accept") and not Phone.reply(l, "decline"), name + " single reply")
		check(before == [l.coins, l.minutes, l.needs, l.bonds, l.flags], name + " no fare or bond")
		var saved = reload(l)
		check(saved.phone == l.phone and saved.phone.contact == contact, name + " persist accept")
		var no = friend(contact)
		Dates.offer(no, contact, 1)
		Phone.reply(no, "decline")
		var declined = reload(no)
		check(declined.phone.status == "declined" and Dates.followup(declined) == "", name + " decline waits")
		declined.new_day()
		check(Dates.followup(declined) == "", name + " silent on Saturday")
		declined.new_day()
		check(Dates.followup(declined) == "", name + " declined has no Monday visit")
		saved.new_day()
		saved.new_day()
		check(Dates.followup(saved) == Dates.ending(contact, false), name + " accepted without going is missed")
		saved.phone.kept = true
		check(Dates.followup(saved) == Dates.ending(contact, true), name + " kept ending")
	var late = friend(3)
	Dates.offer(late, 3, 2)
	late.new_day()
	late.minutes = late.phone.minute + 1
	check(not Phone.can_reply(late) and not Phone.reply(late, "accept"), "expired invitation")

func memory() -> void:
	var outing = friend(1)
	Dates.offer(outing, 1, 0)
	outing.new_day()
	outing.flags.outing_done = true
	check(Phone.conflict(outing) and not Phone.reply(outing, "accept"), "busy outing")
	outing.flags.erase("outing_done")
	outing.flags.partner = 2
	check(Phone.conflict(outing) and not Phone.reply(outing, "accept"), "other companion")
	outing.flags.partner = 1
	outing.flags.ticket = 0
	outing.flags.cinema = true
	check(not Phone.conflict(outing) and Phone.reply(outing, "accept"), "movie flags ignore duck date")
	var movie = friend(2)
	Dates.offer(movie, 2, 1)
	movie.new_day()
	movie.flags.ticket = 0
	check(Dates.scene(movie.phone) == "cinema" and Phone.conflict(movie), "cinema still conflicts")
	var cake = friend(0)
	Dates.offer(cake, 0, 0)
	cake.new_day()
	cake.flags.bakery = true
	check(Phone.conflict(cake) and not Phone.reply(cake, "accept"), "already baked")
	var photo = friend(1)
	Dates.offer(photo, 1, 2)
	photo.new_day()
	photo.flags.mall_photo = true
	check(Phone.conflict(photo), "same-day photo")
	var old = friend(5)
	old.coat = true
	old.job = 1
	Dates.offer(old, 5, 0)
	var legacy = reload(old, true)
	check(legacy.phone.is_empty() and legacy.coat and legacy.job == 1 and legacy.bonds == old.bonds, "legacy save")
	legacy.phone_preview = true
	check(Dates.offer(legacy, 5, 0) and legacy.phone.contact == 5, "catch up once")
	var lin := friend(4)
	lin.execute("work")
	Phone.deliver(lin)
	check(lin.phone.contact == Phone.LIN_MO and lin.phone.activity == "看电影", "Lin Mo sample")
	lin.new_day()
	lin.flags.ticket = 1
	check(Phone.conflict(lin), "Lin Mo movie conflict")

func meetup() -> void:
	var l = friend(4)
	Phone.deliver(l)
	Phone.reply(l, "accept")
	l.execute("leave")
	l.new_day()
	check(l.day == 6 and DateMeet.early(l) and not DateMeet.waiting(l), "Saturday morning is early")
	var energy: int = l.needs[1]
	check(DateMeet.wait_here(l) != "" and l.minutes == 14 * 60 and l.needs[1] == energy - 1, "wait jumps to 14:00")
	check(DateMeet.waiting(l) and not l.phone.get("left", false), "NPC waiting at 14:00")
	l.change(0, 31, [0, 0, 0, 0, 0])
	check(l.phone.get("left", false) and l.flags.has("date_left") and not DateMeet.waiting(l), "left after 30 minutes")
	var show = friend(4)
	Phone.deliver(show)
	Phone.reply(show, "accept")
	show.new_day()
	show.minutes = 14 * 60
	show.phone.met = true
	show.flags.partner = 4
	check(Dates.finish(show, "cafe") == false and Dates.finish(show, "cinema"), "finish matching scene")
	check(show.phone.kept and not Dates.finish(show, "cinema"), "kept once")
	var gone = reload(show)
	check(gone.phone.met and gone.phone.kept and gone.phone.contact == 4, "met and kept persist")
	gone.new_day()
	gone.new_day()
	gone.place = "office"
	gone.work = 0
	gone.flags.seat = 4
	check(Dates.due(gone, 4) and Social.response(gone, 4) == Dates.ending(4, true), "Monday kept line")
	gone.execute("topic")
	check(gone.phone.followup and not Dates.due(gone, 4), "followup once")
	check(Social.response(gone, 4) != Dates.ending(4, true), "back to ordinary talk")
	var miss = friend(4)
	Phone.deliver(miss)
	Phone.reply(miss, "accept")
	miss.new_day()
	miss.new_day()
	miss.new_day()
	miss.place = "office"
	miss.work = 0
	miss.flags.seat = 4
	check(miss.phone.get("left", false) and Social.response(miss, 4) == Dates.ending(4, false), "Monday missed line")
