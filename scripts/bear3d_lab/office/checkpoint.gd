extends "res://scripts/bear3d_lab/kitchen/checkpoint.gd"

func _init() -> void:
	filename = "bear_office_3d_v1.bin"

func _valid_feet(c,room,feet: Vector2) -> bool:
	return room.place!="office" or (Rect2(0,0,20,10).has_point(feet) and c.hq.can_stand(feet))
