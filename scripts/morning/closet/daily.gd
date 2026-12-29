extends RefCounted
## Original sprite coordinates, including the space above the ears. Only the
## finished look enters this renderer. All motion and transforms stay in the views.
const Looks = preload("res://scripts/morning/closet/looks.gd")
const FRAMES = preload("res://scripts/morning/closet/daily_frames.gd").FRAMES
# Six variants per garment group. Slot 18 (no hat) has no image.
const BOTTOM := 6
const SHOES := 12
const HAT := 18
const BAG := 24
const PLUSH := 25
const PER_BEAR := 26
const CACHE_SIZE := 26
var pair := []
var atlases := {}
var selected_rows := {}
var last_pair := []

func sync(c) -> void:
	pair = []
	if not c.life.souvenirs.has("closet"): return
	if c.life.place in ["bed","report"] or c.animation in ["sleep","wake","snooze","wash","bath"]: return
	if c.evening.bedtime_hug or c.phase==c.Phase.BEDSIDE: return
	copy_looks(c)

func copy_looks(c) -> void:
	pair = Looks.read(c.life) if c.life.souvenirs.has("closet") else []

	if pair==[Looks.ORIGINAL,Looks.ORIGINAL]: pair = []

static func pose_key(key:String) -> String:
	if key.begins_with("motion/stride/"): return "bear/walk"+str(key.get_file().to_int())
	return key

func layers(key:String) -> Array:
	if pair.is_empty(): return []
	key = pose_key(key)
	if not FRAMES.has(key): return []
	if last_pair!=pair:
		selected_rows.clear()
		last_pair = pair.duplicate(true)
	if selected_rows.has(key): return selected_rows[key]
	var data:Array = FRAMES[key]
	var first:int = data[0][0]/PER_BEAR
	var both := key.begins_with("morning/hug") or key.begins_with("morning/night/sofa") or key.begins_with("morning/breakfast/pass")
	if not both and pair[first]==Looks.ORIGINAL: return []
	var selected := []
	for i in 2:
		if not both and i!=first: continue
		var look:Array = pair[i]
		var base := i*PER_BEAR
		# All projected pieces already have the other bear's holdouts.
		for k in [BOTTOM+look[1],look[0],SHOES+look[2]]: selected.append(base+k)
		if look[4] and look!=Looks.ORIGINAL: selected.append(base+BAG)
		selected.append(base+PLUSH)
		if look[3]: selected.append(base+HAT+look[3])
	var rows := []
	for k in selected:
		for row in data:
			if row[0]==k:
				rows.append(row)
				break
	selected_rows[key] = rows
	return rows

func draw(c,key:String,dst:Rect2,tint:=Color.WHITE) -> bool:
	var rows := layers(key)
	if rows.is_empty(): return false
	key = pose_key(key)
	if not atlases.has(key):
		var path := "res://assets/morning/daily/"+key.replace("/","-")+".png"
		if not ResourceLoader.exists(path): return false
		var tex = load(path)
		if not tex: return false
		if atlases.size()>=CACHE_SIZE: atlases.erase(atlases.keys()[0])
		atlases[key] = tex
	# Keep the stride source and full 2D resolution without loading a second walk sprite.
	var size := Vector2(320,320) if key.begins_with("bear/") else Vector2(c.tex(key).get_size())
	var factor := dst.size/size
	for row in rows:
		var uv := Rect2(row[1],row[2],row[3],row[4])
		var target := Rect2(dst.position+Vector2(row[5],row[6])*factor,uv.size*factor)
		c.draw_texture_rect_region(atlases[key],target,uv,tint)
	return true

func frame(c,key:String,dst:Rect2,tint:=Color.WHITE) -> void:
	if not draw(c,key,dst,tint): c.draw_texture_rect(c.tex(key),dst,false,tint)
