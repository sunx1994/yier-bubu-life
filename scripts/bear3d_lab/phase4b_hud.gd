extends "res://scripts/bear3d_lab/phase4_hud.gd"
## Car instruments. Same layout as the scooter HUD, with a two-bear board hint.

func build(host) -> void:
	super.build(host)
	var trip: Control = root.get_child(0)
	var heading: Label = trip.get_child(0)
	heading.text = "松果小镇   /   04.b"

func refresh(host) -> void:
	super.refresh(host)
	if host.riders != null or host.notice_time > 0 or host.drive == null:
		return
	var lead_ok: bool = host.drive.can_board(host.controller.lead().position, host.board_distance)
	var mate_ok: bool = host.drive.can_board(host.controller.partner().position, 4.8)
	if lead_ok and not mate_ok:
		tip.text = "等另一只熊走近再一起上车"
		tip.get_parent().visible = true
	elif "靠近上车" in tip.text and not (lead_ok and mate_ok):
		tip.text = ""
		tip.get_parent().visible = false
