extends RefCounted
## A vehicle needs a longer camera arm than a walking bear. Cut away only
## foreground scenery along the view ray. No change to the navigation map.
var focus_radius := 0.0
var _groups: Array[Dictionary] = []

func _init(city) -> void:
	var names := ["Home", "Cafe", "Office"]
	for i in names.size():
		var nodes: Array[Node3D] = []
		for node in city.get_children():
			if node.name.begins_with(names[i]) and not ("Crosswalk" in node.name or "Bench" in node.name):
				nodes.append(node)
		_groups.append({"box": city.obstacle_boxes[i].grow(0.55), "nodes": nodes})
	for node in city.get_children():
		if node.name.begins_with("CityTree") or node.name.begins_with("CityLamp"):
			var half := 1.36 if node.name.begins_with("CityTree") else 0.24
			var box := AABB(node.position - Vector3(half,0,half), Vector3(2*half,3.1,2*half))
			_groups.append({"box": box, "nodes": [node]})

func camera_safe_position(pivot: Vector3, desired: Vector3) -> Vector3:
	desired.y = maxf(1.3, desired.y)
	for group in _groups:
		var box: AABB = group.box
		var clear := box.grow(focus_radius).intersects_segment(pivot, desired) == null
		for node in group.nodes:
			node.visible = clear
	return desired

func restore() -> void:
	for group in _groups:
		for node in group.nodes:
			node.visible = true
