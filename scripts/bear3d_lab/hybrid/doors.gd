extends RefCounted
## Return an original shop ID or "mall" for a reachable entrance.
## Keep these matches separate from delivery destinations and from 2D pixels.
const Catalog = preload("res://scripts/shop_catalog.gd")
## Curb spots sit on the existing asphalt, east of centre so they do not
## steal home, cafe, office or scooter boarding.
const SPOTS := {
	"cloth": Vector3(2.2, 0.0, 8.2),
	"mall": Vector3(2.2, 0.0, -8.6),
}
const REACH := 1.55
const ORDER := ["cloth", "mall"]

static func nearby(day) -> String:
	if day.inside or day.mounted or day.lead() != day.yier:
		return ""
	if day.at_place(day.yier, "office") or day.at_place(day.yier, "home"):
		return ""
	if day.at_place(day.yier, "cafe"):
		return "cafe"
	for id in ORDER:
		if at_curb(day, id):
			return id
	return ""

static func at_curb(day, id: String) -> bool:
	return SPOTS.has(id) and day.yier.pos.distance_to(SPOTS[id]) <= REACH

static func title(id: String) -> String:
	return "松果商场" if id == "mall" else Catalog.TITLES.get(id, "")
