extends RefCounted
## Mesh origins are in model bind space. Keep the hands and original animated rig.
const Looks = preload("res://scripts/morning/closet/looks.gd")
const LIBRARY = preload("res://assets/morning/closet/outfits.glb")
const PARTS := ["Top","Pants","Shoes",""]
var pieces := {}
var headdress:Node3D

func _init(actor) -> void:
	var b = actor.bear
	var rig:Skeleton3D = b.rig
	var base := LIBRARY.instantiate()
	var hooks := {}
	for source in base.find_children("*","MeshInstance3D",true,false):
		var label := String(source.name).split("_")
		var joint := label[1]
		if not hooks.has(joint):
			var hook := BoneAttachment3D.new()
			hook.bone_name = joint
			rig.add_child(hook)
			hooks[joint] = hook
			if joint=="Head": headdress = hook
		var item := MeshInstance3D.new()
		item.mesh = source.mesh
		item.material_override = b.materials.Cotton
		item.visible = false
		hooks[joint].add_child(item)
		var scale := Vector3.ONE
		if actor.actor_id=="bubu":
			scale = Vector3(1.044,1.03,1.022) if joint=="Head" else Vector3(1.073,1.03,1.089)
		item.transform = rig.get_bone_global_rest(rig.find_bone(joint)).affine_inverse()*Transform3D(Basis.from_scale(scale),Vector3.ZERO)
		if not pieces.has(label[0]): pieces[label[0]] = []
		pieces[label[0]].append(item)
	base.free()

func fit(actor,look:Array) -> void:
	var b = actor.bear
	for slot in 3:
		b.parts[PARTS[slot]].visible = look[slot]==0
	# Use the full paws with custom sleeves. The custom coat closes over the belly.
	b.parts.BareTop.visible = look[0]!=0
	b.set_slot("Pack",look[4]==1)
	b.parts.Belly.visible = false
	b.parts.Tucked.visible = false
	for group in pieces.values():
		for item in group: item.visible = false
	for i in 4:
		if look[i]==0: continue
		var key:String = Looks.STYLES[look[i]]+PARTS[i]
		for item in pieces[key]: item.visible = true

static func dress(actors:Array,l) -> Array:
	var hats := []
	var outfits := Looks.read(l)
	for i in 2:
		if outfits[i]==Looks.ORIGINAL: continue
		var tailor = new(actors[i])
		tailor.fit(actors[i],outfits[i])
		hats.append(tailor.headdress)
	return hats

