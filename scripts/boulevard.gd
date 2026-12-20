extends RefCounted
## Road and pavement share one projected coordinate system. The grid only contains
## static obstacles. Moving vehicles still have priority at each physical step.
const Road = preload("res://scripts/traffic.gd")
const TILE := 20
const WEST := -2460
const EAST := 4380
const MAIN_EAST := 2780
const TOP := -704
const BOTTOM := 1304
const BLOCKS := [
	Rect2(205,734,280,143),Rect2(-2355,734,280,143),Rect2(-840,734,300,143),
	Rect2(1698,728,300,151)
]
var grid:=AStarGrid2D.new()
var path:=PackedVector2Array()
var cursor:=0

static func open(p:Vector2) -> bool:
	if p.x<WEST or p.x>EAST or p.y<TOP or p.y>BOTTOM: return false
	if p.x>MAIN_EAST: return p.y<=-385
	var dx:=absf(absf(p.x)-1280.)
	if p.y < 320:
		return p.y<=-385 or (dx>=141 and dx<=195)
	if Road.in_road(p.y): return Road.on_zebra(p.x)
	if p.y>=Road.SOUTH and p.y<886:
		if dx<141: return false
		for r in BLOCKS:
			if r.has_point(p): return false
	if p.y>1092 and p.y<1162:
		var u:=fposmod(p.x,2560.)
		for x in [120,698,1272,1729,2332,2760]:
			if absf(u-x)<146: return false
	return true

func build() -> void:
	if grid.region.size.x!=0: return
	grid.region=Rect2i(-123,-35,343,101)
	grid.cell_size=Vector2.ONE*TILE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for i in range(grid.region.position.x,grid.region.end.x):
		for j in range(grid.region.position.y,grid.region.end.y):
			var pos:=Vector2(i,j)*TILE
			# Navigate each zebra in a straight line so an approaching car
			# never blocks a pedestrian who needs to sidestep in a lane.
			if not open(pos) or (Road.in_road(pos.y) and absf(absf(pos.x)-1280.)!=180):
				grid.set_point_solid(Vector2i(i,j))

func nearest(p:Vector2) -> Vector2i:
	var center:=Vector2i((p/TILE).round())
	var best:=center
	var gap:=INF
	for radius in range(0,22):
		if radius*TILE>gap+TILE: break
		for i in range(-radius,radius+1):
			for j in range(-radius,radius+1):
				if maxi(absi(i),absi(j))!=radius: continue
				var cell:=center+Vector2i(i,j)
				if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell): continue
				var cost:=p.distance_to(Vector2(cell)*TILE)
				if cost<gap:
					gap=cost
					best=cell
	return best

func snap(p:Vector2) -> Vector2:
	var point:=p.clamp(Vector2(WEST,TOP),Vector2(EAST,BOTTOM))
	if open(point): return point
	build()
	return Vector2(nearest(point))*TILE

func plan(p:Vector2,goal:Vector2) -> Vector2:
	build()
	path.clear()
	cursor=0
	goal.y=Road.pavement(goal.y)
	goal=snap(goal)
	# Keep the original kerb path straight, even with 20px grid rounding.
	if p.y>=320 and p.y<=340 and goal.y>=320 and goal.y<=340:
		path.append(goal)
		return goal
	var points:=grid.get_point_path(nearest(p),nearest(goal))
	for i in points.size():
		if i>0 and i+1<points.size() and points[i]-points[i-1]==points[i+1]-points[i]: continue
		path.append(points[i])
	if path.is_empty(): return p
	if path[-1]!=goal: path.append(goal)
	return goal

func aim(p:Vector2) -> Vector2:
	while cursor<path.size()-1 and p.distance_to(path[cursor])<.05: cursor+=1
	return path[cursor] if cursor<path.size() else p

func move(traffic,p:Vector2,delta:Vector2) -> Vector2:
	var count:=maxi(1,ceili(delta.length()/7.))
	var step:=delta/count
	var goal:=p+delta
	for i in count:
		var x:=Vector2(goal.x if i==count-1 else p.x+step.x,p.y)
		if open(x) and not traffic.occupied(x): p=x
		var y:=Vector2(p.x,goal.y if i==count-1 else p.y+step.y)
		if open(y) and not traffic.occupied(y): p=y
	return p
