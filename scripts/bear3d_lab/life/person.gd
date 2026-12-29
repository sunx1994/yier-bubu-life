extends RefCounted
## The actor and camera are views. This state survives being off screen.
var id: String
var pos: Vector3
var yaw := 0.0
var stride := 0.0
var energy := 88
var fullness := 80
var income := 0
var activity := "free"
var until := 0
var leisure := ""
var assignment_day := -1
var paid_day := -1
var order_id := ""
var work_start := -1

const FIELDS := ["id", "pos", "yaw", "stride", "energy", "fullness", "income", "activity",
	"until", "leisure", "assignment_day", "paid_day", "order_id", "work_start"]

func _init(identity: String, point: Vector3) -> void:
	id = identity
	pos = point

func snapshot() -> Dictionary:
	var row := {}
	for key in FIELDS:
		row[key] = get(key)
	return row

func restore(row: Dictionary) -> bool:
	if row.get("id") != id:
		return false
	for key in FIELDS:
		if not row.has(key) or typeof(row[key]) != typeof(get(key)):
			return false
		set(key,row[key])
	return pos.is_finite() and pos.y == 0.0 and is_finite(yaw) and is_finite(stride) \
		and energy >= 0 and energy <= 100 and fullness >= 0 and fullness <= 100 and income >= 0
