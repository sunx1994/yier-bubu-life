extends RefCounted
## The chat and the calendar share this one invitation. Only the calendar
## filters on acceptance. No daily flags, tickets or rewards are written here.

const Colleagues = preload("res://scripts/colleagues.gd")
const Dates = preload("res://scripts/dates.gd")
const LIN_MO := 4
const TEXT := "周六下午两点，松果商场一楼见？我想看《云上的邮差》。这次我保证不提前猜结局。"
const INVITATION := {
	"contact": LIN_MO, "text": TEXT, "sent_day": 0, "sent_minute": 0, "read": false,
	"day": 0, "minute": 14 * 60, "place": "松果商场一楼", "activity": "看电影",
	"status": "pending", "reply": "", "reply_day": 0, "reply_minute": 0,
}
const REPLIES := {"accept": "accepted", "decline": "declined", "later": "pending"}

static func deliver(l) -> bool:
	if not l.phone_preview or not l.phone.is_empty(): return false
	# Work advances the clock in large jumps. Check the completed shift, not
	# an exact minute, so all three jobs and late finishes work the same way.
	if posmod(l.day - 1, 7) != 4 or l.work < 3: return false
	if Colleagues.score(l, LIN_MO) < Colleagues.FRIEND: return false
	l.phone = INVITATION.duplicate()
	l.phone.sent_day = l.day
	l.phone.sent_minute = l.minutes
	l.phone.day = l.day + 1
	return true

static func unread(l) -> bool:
	return not l.phone.is_empty() and not l.phone.read

static func read_message(l) -> void:
	if unread(l): l.phone.read = true

static func can_reply(l) -> bool:
	if l.phone.is_empty() or l.phone.status != "pending": return false
	return l.day < l.phone.day or (l.day == l.phone.day and l.minutes < l.phone.minute)

static func conflict(l) -> bool:
	# Today's companion and ticket expire overnight and cannot block tomorrow.
	if l.phone.is_empty() or l.day != l.phone.day: return false
	var partner := int(l.flags.get("partner", -1))
	if partner != int(l.phone.contact) and (partner >= 0 or l.flags.has("outing_done")): return true
	return Dates.busy(l)

static func reply(l, choice: String) -> bool:
	if not can_reply(l) or not REPLIES.has(choice) or l.phone.reply == choice: return false
	if choice == "accept" and conflict(l): return false
	l.phone.read = true
	l.phone.reply = choice
	l.phone.reply_day = l.day
	l.phone.reply_minute = l.minutes
	l.phone.status = REPLIES[choice]
	return true

static func expire(l) -> bool:
	return Dates.expire(l)

static func restore(record) -> Dictionary:
	if not record is Dictionary: return {}
	for field in INVITATION:
		if typeof(record.get(field)) != typeof(INVITATION[field]): return {}
	if record.contact < 0 or record.contact > 5 or record.day != record.sent_day + 1: return {}
	if record.contact != LIN_MO and not Dates.owns(record): return {}
	if record.status != ("pending" if record.reply == "" else REPLIES.get(record.reply)): return {}
	return record
