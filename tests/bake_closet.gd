extends SceneTree
## Optional art build, after Blender export and Godot import. Only writes the catalogue atlas.
const Studio = preload("res://scripts/morning/closet/studio.gd")
const Looks = preload("res://scripts/morning/closet/looks.gd")
const CELL := Vector2i(300,216)

func _initialize() -> void:
	bake.call_deferred()

func bake() -> void:
	if DisplayServer.get_name()=="headless":
		quit(2)
		return
	var atlas := Image.create(CELL.x*Looks.STYLES.size(),CELL.y*8,false,Image.FORMAT_RGBA8)
	var v := SubViewport.new()
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.transparent_bg = true
	v.size = CELL
	root.add_child(v)
	var stage := Node3D.new()
	v.add_child(stage)
	var lights := Studio.Atelier.LightRig.new()
	stage.add_child(lights)
	lights.build(stage)
	lights.apply("studio")
	lights.env.ambient_light_energy = .289
	var lens := Camera3D.new()
	stage.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.make_current()
	for bear in 2:
		await render_bear(bear,stage,lens,v,atlas)
	print("Closet atlas ",atlas.get_size())
	quit(atlas.save_png("res://assets/morning/closet/catalogue.png"))

func render_bear(bear:int,stage:Node3D,lens:Camera3D,v:SubViewport,atlas:Image) -> void:
	var actor := Studio.Actor.new("yier" if bear==0 else "bubu")
	stage.add_child(actor)
	var tailor := Studio.Tailor.new(actor)
	for tab in Looks.TABS.size():
		for n in Looks.LABELS[tab].size():
			if n==0 and tab>=4: continue
			var cell := Looks.cell(bear,tab,n)
			if bear==1 and cell.y<6: continue
			for item in actor.bear.parts.values(): item.visible = true
			actor.bear.set_outfit(true)
			tailor.fit(actor,Looks.ORIGINAL if tab==5 else Looks.PRESETS[n])
			if tab!=0:
				for id in actor.bear.parts:
					var show:bool = id==["","Top","Pants","Shoes","","Pack"][tab]
					if not show: actor.bear.parts[id].visible = false
				for label in tailor.pieces:
					var desired:String = Looks.STYLES[n]+["","Top","Pants","Shoes","","Pack"][tab]
					for obj in tailor.pieces[label]: obj.visible = label==desired
			var center := Vector3.UP*float([1.65,.81,.405,.178,2.96,.914][tab] if n>=4 else [1.55,.81,.405,.178,2.815,.914][tab])
			lens.size = [3.66,1.33,.95,.97,1.4,1.28][tab] if n>=4 else [3.34,1.33,.95,.97,1.4,1.28][tab]
			lens.look_at_from_position(center+Vector3(3.,[1.3,2.5,3.1,5.,4.,2.8][tab],-9. if tab==5 else 9.),center)
			for i in 3: await RenderingServer.frame_post_draw
			var src := v.get_texture().get_image()
			src.convert(Image.FORMAT_RGBA8)
			src.fix_alpha_edges()
			atlas.blit_rect(src,Rect2i(Vector2i.ZERO,CELL),cell*CELL)
	actor.free()

