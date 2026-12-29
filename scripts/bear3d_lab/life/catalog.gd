extends RefCounted
## Data only. Order IDs are persisted, so keep them stable when adding entries.
const ORDERS := [
	{"id": "pine_01", "shop": "松果咖啡", "item": "热拿铁", "from": "cafe", "to": "office", "fee": 18, "prep": 4},
	{"id": "nut_02", "shop": "桥头糖炒栗", "item": "糖炒栗子", "from": "bridge", "to": "home", "fee": 14, "prep": 3},
	{"id": "bento_03", "shop": "家里厨房", "item": "保温便当", "from": "home", "to": "office", "fee": 16, "prep": 5},
]
const PLACES := {"home":"家", "cafe":"松果咖啡", "bridge":"滨河大桥", "office":"公司", "cloth":"服装店", "mall":"松果商场"}
const LEISURE := {"yier": "cafe", "bubu": "bridge"}
const PREFS := {
	"yier": {"habit": "09:00–17:00 坐班", "like": "松果拿铁", "idle": "空闲去咖啡店坐坐"},
	"bubu": {"habit": "按单跑腿", "like": "桥边看河", "idle": "空闲去大桥吹风"},
}

static func order(id: String) -> Dictionary:
	for item in ORDERS:
		if item.id == id:
			return item
	return {}

static func prefs(id: String) -> Dictionary:
	return PREFS.get(id, {})
