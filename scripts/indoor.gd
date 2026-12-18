extends RefCounted
## The home and office share collision, diagonal checks, route simplification
## and keyboard steering. All obstacles are expanded to allow for paw width.
const GRID := 8
const SPEED := 3.94
var grid := AStarGrid2D.new()
var route := PackedVector2Array()
var cursor := 0
var steering_angle := 0.0

func build_grid(size: Vector2i, yaw: float, area: Rect2, blocks: Array) -> void:
	steering_angle = yaw
	clear()
	grid.region = Rect2i(Vector2i.ZERO, size * GRID + Vector2i.ONE)
	grid.cell_size=Vector2.ONE/GRID
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var p := Vector2(x,y)/GRID
			var blocked := not area.has_point(p)
			for rect in blocks:
				if rect.has_point(p):
					blocked=true
					break
			grid.set_point_solid(Vector2i(x,y),blocked)

func cell(p: Vector2) -> Vector2i:
	return Vector2i((p*GRID).round())

func can_stand(p: Vector2) -> bool:
	var id := cell(p)
	return grid.is_in_boundsv(id) and not grid.is_point_solid(id)

func nearest(p: Vector2) -> Vector2i:
	var at := cell(p)
	if can_stand(p): return at
	var dist := INF
	var best := Vector2i.ZERO
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var v := Vector2i(x,y)
			var d := v.distance_squared_to(at)
			if d<dist and not grid.is_point_solid(v):
				dist=d
				best=v
	return best

func clear() -> void:
	route.clear()
	cursor=0

func plan(start: Vector2, end: Vector2) -> bool:
	clear()
	var way := grid.get_point_path(nearest(start),nearest(end))
	if way.is_empty(): return false
	# Remove collinear points. Keep the corners so a shortcut never crosses a wall.
	for i in way.size():
		if i>0 and i+1<way.size() and way[i]-way[i-1]==way[i+1]-way[i]: continue
		route.push_back(way[i])
	if route.size()>1 and route[0].distance_to(start)<.03: cursor=1
	return true

func manual(p: Vector2, direction: Vector2, dt: float) -> Vector2:
	var step := direction.normalized().rotated(-steering_angle)*SPEED*dt
	var count := maxi(1,ceili(step.length()*GRID*2))
	step/=count
	for i in count:
		if can_stand(p+Vector2(step.x,0)): p.x+=step.x
		if can_stand(p+Vector2(0,step.y)): p.y+=step.y
	return p

func advance(p: Vector2, dt: float) -> Vector2:
	var remaining := SPEED*dt
	while cursor<route.size() and remaining>0:
		var goal := route[cursor]
		var d := p.distance_to(goal)
		if d>remaining: return p.move_toward(goal,remaining)
		p=goal
		remaining-=d
		cursor+=1
	return p

