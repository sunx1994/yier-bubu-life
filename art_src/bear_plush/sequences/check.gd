extends SceneTree
## godot --path . --headless --script art_src/bear_plush/sequences/check.gd
## Validate the actual imported region tables and textures, including negative hat offsets.
const World = preload("res://scripts/world.gd")
const Sheet = preload("res://scripts/sequence_regions.gd")
var errors := 0
var atlases := {}
var hidden := 0

func check(ok:bool, label:String) -> void:
	if not ok:
		errors+=1
		push_error(label)

func inspect(key:String) -> void:
	var path:="res://assets/"+key+".png"
	var tex:=load(path) as Texture2D
	check(tex!=null and tex.get_size()==Vector2(320,320),path)
	var parts:Array=Sheet.LAYERS.get(key,[])
	check(parts.size()==3,key+" missing garments")
	for n in parts.size():
		var box:Array=parts[n]
		if box.is_empty():
			check(n==1 and key.begins_with("staff/hold_back"),key+" missing layer %d"%n)
			hidden+=1
			continue
		if not atlases.has(box[0]):
			atlases[box[0]]=load("res://assets/wear/"+box[0]+".png")
		var sheet:=atlases[box[0]] as Texture2D
		var src:=Rect2(box[1],box[2],box[5],box[6])
		var dst:=Rect2(box[3],box[4],box[5],box[6])
		check(src.has_area() and sheet!=null and Rect2(Vector2.ZERO,sheet.get_size()).encloses(src),key+" sheet")
		check(Rect2(-48,-48,416,416).encloses(dst),key+" oversized cutout")

func _initialize() -> void:
	var clips:={"sitdown":14,"stretch":20,"flop":20}
	for row in World.CLIPS.values():
		if row[0]=="stride":continue
		if clips.has(row[0]):check(clips[row[0]]==row[1],row[0]+" length")
		clips[row[0]]=row[1]
	for name_ in clips:
		for i in clips[name_]:inspect("motion/%s/%02d"%[name_,i])
	for i in 20:
		inspect("staff/sip_%02d"%i)
		inspect("diner/bite_%02d"%i)
		var still:=load("res://assets/clips/wash%02d.jpg"%i) as Texture2D
		check(still!=null and still.get_size()==Vector2(808,352),"wash %d"%i)
	for pose in ["front","front_blink","idle","idle_blink","back"]:inspect("staff/hold_"+pose)
	for i in 4:
		inspect("staff/hold_reach%d"%(i+1))
		inspect("staff/hold_back%d"%i)
		inspect("staff/hold_down%d"%i)
	for i in 8:inspect("staff/hold_walk%d"%i)
	for side in ["side","front","back"]:
		for layer in ["","_coat","_scarf","_hat","_blink"]:
			if side=="back" and layer=="_blink":continue
			var bike:=load("res://assets/city/scooter_"+side+layer+".png") as Texture2D
			check(bike!=null and bike.get_size()==Vector2(448,448),side+layer)
	check(Sheet.LAYERS.size()==295 and hidden==5,"total poses and hidden back scarves")
	print("Checked ",Sheet.LAYERS.size()," poses, ",atlases.size()," atlases, 20 wash frames and 14 scooter textures. Errors ",errors)
	quit(1 if errors else 0)
