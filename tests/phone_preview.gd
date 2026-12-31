extends "res://scripts/game.gd"
## F6 in phone_preview.tscn. Continue and reset both stay in the preview slot.
func prepare_life() -> void:
	save_path = "user://phone_preview_v1.cfg"
	get_window().title = "熊熊的模拟人生 · 手机试玩（独立存档）"
	life.phone_preview = true
	life.day = 5
	life.place = "office"
	life.minutes = 15*60+15
	life.work = 2
	life.flags = {"lunch":true, "meeting":true, "team":true, "office_feet":hq.spot("work",life)}
	life.bonds[str(Life.Phone.LIN_MO)] = Life.Colleagues.FRIEND
