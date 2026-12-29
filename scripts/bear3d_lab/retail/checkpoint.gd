extends "res://scripts/bear3d_lab/office/checkpoint.gd"
const Mall = preload("res://scripts/mall.gd")
const Store = preload("res://scripts/shops.gd")

func _init() -> void:
	filename = "bear_shops_3d_v1.bin"

# Reject invalid parent floors, item indices or positions on the detached save.
func _valid_feet(c,room,feet: Vector2) -> bool:
	if not super._valid_feet(c,room,feet): return false
	var flags: Dictionary = room.flags
	if flags.has("paid_cafe") and not _index(flags.paid_cafe): return false
	if room.place not in ["mall","store"]: return true
	if not Rect2(0,0,20,10).has_point(feet): return false
	if flags.has("mall_floor"):
		var level = flags.mall_floor
		if not level is int or level<1 or level>3: return false
		if room.place=="store" and flags.shop not in Mall.LEVELS[level-1]: return false
	if room.place=="mall": return c.mall.can_stand(feet)
	if flags.shop not in ["cloth","cafe"]: return true
	if flags.has("selection") and not _index(flags.selection): return false
	var check := Store.new()
	check.kind = flags.shop
	check.layout(room)
	return check.can_stand(feet)

func _index(value) -> bool:
	return value is int and value>=0 and value<3
