extends "res://scripts/morning/nest/view.gd"
## Same projection as Flat. Overscan adds floor without moving any action targets.
const Front = preload("res://scripts/morning/terrace/regions.gd")
const CANVAS := Rect2(-48,-50,1600,900)
const OVERVIEW := Transform2D(0.,Vector2(.83,.83),0.,Vector2(12,-8))
# Table, sink, bath, sofa, coffee, TV, desks, bed, leaves, tea, tree, rail,
# laundry, book bench and the two plants moved with the front wall.
const LINES := [3.36,5.72,6.3,4.12,6.02,8.98,7.39,2.98,4.54,3.45,6.28,9.45,9.26,9.38,9.01,9.04]
var expanded := false
var close := false
var camera := Transform2D.IDENTITY

func setup(l) -> void:
	var enabled:bool = l.souvenirs.get("terrace") is bool and l.souvenirs.terrace
	if enabled!=expanded:
		close = false
		expanded = enabled
		camera = OVERVIEW if enabled else Transform2D.IDENTITY
	var swapped := swapped_spots(l)
	var state := 16*int(expanded)+int(l.shelf)+2*int(l.lamp)+4*int(l.plant)+8*int(swapped)
	var plan := Plan.new(expanded)
	var restored := plan.restored(l)
	if state==signature and positions==restored: return
	signature = state
	positions = restored
	plan.install(self,Plan.bought(l),positions,swapped)

func track(c,dt:float) -> void:
	if not expanded: return
	var target := OVERVIEW
	if close and c.together():
		var point := screen(c.bubu if c.lead_bubu else c.room_pos)
		var z := 1.18
		var offset := (Vector2(640,421)-point*z).clamp(Vector2(1280,720)-CANVAS.end*z,-CANVAS.position*z)
		target = Transform2D(0.,Vector2.ONE*z,0.,offset)
	camera = camera.interpolate_with(target,1.-exp(-7.5*dt))

func click_floor(p:Vector2) -> Vector2:
	return super.click_floor(camera.affine_inverse()*p)

func focus_bounds(origin:Vector2,zoom:float) -> Vector2:
	if not expanded: return super.focus_bounds(origin,zoom)
	return origin.clamp(Vector2(1280,720)-CANVAS.end*zoom,-CANVAS.position*zoom)

func room_canvas() -> Rect2:
	return CANVAS if expanded else super.room_canvas()

func backdrop(c,night:bool,tint:=Color.WHITE) -> void:
	if not expanded:
		super.backdrop(c,night,tint)
		return
	c.frame_backdrop()
	c.draw_texture_rect(c.tex("morning/terrace/night" if night else "morning/terrace/day"),CANVAS,false,tint)

func foreground(c,base:String) -> void:
	if not expanded:
		super.foreground(c,base)
		return
	var atlas = c.tex("morning/terrace/"+base.get_file()+"_front")
	for i in Front.ITEMS.size():
		if c.room_pos.y>=LINES[i] or (i==7 and c.animation in ["wake","sleep","snooze"]): continue
		var layer:Array = Front.ITEMS[i]
		var r:Rect2 = layer[0]
		c.draw_texture_rect_region(atlas,Rect2(r.position/ATLAS_SCALE+CANVAS.position,r.size/ATLAS_SCALE),Rect2(layer[1],r.size))

func furnishing(c,id:String,night:bool,swapped:bool) -> void:
	super.furnishing(c,id,night,swapped)
	if not positions.has(id): return
	# Reuse the original foreground masks inside the item's bounds only. A shelf
	# behind the couch should disappear behind its backrest in both previews and play.
	var p:Vector2 = positions[id]
	var bounds := Board.bounds(id,screen(p)).grow(6.)
	var layers := Front.ITEMS if expanded else Mask.ITEMS
	var depths := LINES if expanded else DEPTHS
	var origin := CANVAS.position if expanded else Vector2.ZERO
	var base := "morning/terrace/" if expanded else "flat/"
	for i in layers.size():
		if p.y>=depths[i]: continue
		var r:Rect2 = layers[i][0]
		var dst := Rect2(r.position/ATLAS_SCALE+origin,r.size/ATLAS_SCALE)
		var overlap := bounds.intersection(dst)
		if not overlap.has_area(): continue
		var src := Rect2(layers[i][1]+(overlap.position-dst.position)*ATLAS_SCALE,overlap.size*ATLAS_SCALE)
		c.draw_texture_rect_region(c.tex(base+("night_front" if night else "day_front")),overlap,src)
		if i==3 and (c.draft.placed(c.life,"sofa") if c.draft and c.draft.page!="inspect" and not c.draft.editor.comparing else c.life.sofa):
			super.furnishing(c,"sofa",night,swapped)

func frame_at(spot:String) -> Vector2:
	return Vector2(604,526) if expanded and spot=="tv" else super.frame_at(spot)

func toy_at(spot:String) -> Vector2:
	return Vector2(1023,397) if expanded and spot=="desk" else super.toy_at(spot)

func frame_hit(spot:String) -> Rect2:
	return camera*super.frame_hit(spot)

func in_front(spot:String,y:float) -> bool:
	return y>=8.69 if expanded and spot=="tv" else super.in_front(spot,y)

func draw(c) -> void:
	if expanded: c.house_view(true)
	super.draw(c)
	if expanded: c.house_view(false)

func marker(c,id:String) -> Vector2:
	if expanded and id=="fridge": return Vector2(195,150)
	return super.marker(c,id)

func prompts(c) -> void:
	if expanded and c.phase!=c.Phase.FREE: c.house_view(false)
	super.prompts(c)

func controls(c) -> void:
	if expanded: c.house_view(false)
	super.controls(c)
	if expanded: c.house_view(true)

func header(c) -> void:
	if expanded and c.free_to_read() and c.note_time<=0:
		var p:Vector2 = c.bubu if c.lead_bubu else c.room_pos
		if p.x>16.1:
			banner(c,"阳台","晚风吹过来，橘子树也香了" if night_light(c.life) else "晒晒太阳，吹吹风","home")
			return
		if p.x>10.7 and p.y>5:
			banner(c,"书房","一人一张椅子，共用一盏灯","book")
			return
	super.header(c)
