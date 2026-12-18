extends Node2D
## Shared 1280 × 720 drawing primitives for the paper HUD and baked scene layers.

const INK := Color("553c31")
const CREAM := Color("fff8e9")
const FAINT := Color("997962")
const TEAL := Color("29867b")
const GOLD := Color("ffbf49")
const PALETTE := [Color("fc8455"),Color("ffbd32"),Color("51b9e4"),Color("56bf97"),Color("f58096")]
const SCREEN := Rect2(0, 0, 1280, 720)
var face := SystemFont.new()
var latin := SystemFont.new()
var textures := {}
var styles := {}
var shade_tex := GradientTexture2D.new()
var mouse := Vector2(-1, -1)
var buttons: Array[Dictionary] = []

func setup_canvas() -> void:
	face.font_names = ["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC", "WenQuanYi Zen Hei"]
	face.font_weight = 650
	face.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	latin.font_names = ["Avenir Next", "Nunito", "Helvetica Neue", "Arial"]
	latin.font_weight = 750
	shade_tex.width = 192
	shade_tex.height = 96
	shade_tex.gradient = Gradient.new()
	shade_tex.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.76), Color(1,1,1,0.0)])
	shade_tex.gradient.offsets = PackedFloat32Array([0.0,0.47,1.0])
	shade_tex.fill = GradientTexture2D.FILL_RADIAL
	shade_tex.fill_from = Vector2(0.5,0.5)
	shade_tex.fill_to = Vector2(1,0.5)

func tex(key: String) -> Texture2D:
	if not textures.has(key):
		var path := "res://assets/" + key + (".jpg" if key.begins_with("clips/") else ".png")
		if not ResourceLoader.exists(path):
			push_error("Missing image " + path)
			textures[key] = load("res://assets/icon.svg")
		else:
			textures[key] = load(path)
	return textures[key]

var lens:=Transform2D.IDENTITY

func local_frame(anchor:=Vector2.ZERO,rot:=0.,size:=Vector2.ONE) -> void:
	draw_set_transform_matrix(lens*Transform2D(rot,size,0.,anchor))

func image_at(key: String, anchor: Vector2, side: float, foot := 0.9375, flip := false, rot := 0.0, tint := Color.WHITE) -> void:
	local_frame(anchor, rot, Vector2(-1 if flip else 1, 1))
	draw_texture_rect(tex(key), Rect2(-side*0.5, -side*foot, side, side), false, tint)
	local_frame(Vector2.ZERO)

func shadow(center: Vector2, w: float, h: float, opacity := 0.32) -> void:
	draw_texture_rect(shade_tex, Rect2(center-Vector2(w,h)*0.5, Vector2(w,h)), false, Color(0.18,0.11,0.12,opacity))

func box(r: Rect2, radius: int, col: Color, outline := Color.TRANSPARENT, thickness := 0, depth := 0) -> void:
	var key := [radius,col,outline,thickness,depth]
	if not styles.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = col
		style.border_color = outline
		style.set_border_width_all(thickness)
		style.set_corner_radius_all(radius)
		style.corner_detail = 10
		if depth > 0:
			style.shadow_size = depth
			style.shadow_offset = Vector2(0, depth * 0.62)
			style.shadow_color = Color(0.16,0.09,0.05,0.26)
		styles[key] = style
	draw_style_box(styles[key], r)

func paper(r: Rect2, radius := 24, col := CREAM) -> void:
	box(Rect2(r.position+Vector2(0,3),r.size), radius, Color("d5bca3"), Color("674b3d"), 2, 7)
	box(r, radius, col, Color("674b3d"), 2)
	box(r.grow(-3.5), radius-3, Color.TRANSPARENT, Color("ffffffd4"), 2)

func text_at(t: String, pos: Vector2, size: int, col := INK, align := HORIZONTAL_ALIGNMENT_CENTER, numbers := false) -> void:
	var ft := latin if numbers else face
	var w := ft.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := 0.0 if align == HORIZONTAL_ALIGNMENT_LEFT else (w if align == HORIZONTAL_ALIGNMENT_RIGHT else w * 0.5)
	var y := (ft.get_ascent(size) - ft.get_descent(size))*0.5
	draw_string(ft, (pos + Vector2(-x,y)).round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func stroke(points: Array, col: Color, thickness := 2.5) -> void:
	draw_polyline(PackedVector2Array(points),col,thickness,true)
	draw_circle(points[0], thickness*0.5, col, true, -1, true)
	draw_circle(points[-1], thickness*0.5, col, true, -1, true)

func polygon(points: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), col)

func disk(center: Vector2, radius: float, col: Color, edge := INK, weight := 2.3) -> void:
	draw_circle(center,radius,col,true,-1,true)
	draw_circle(center,radius,edge,false,weight,true)

func icon(id: String, pos: Vector2, scale_factor := 1.0, ink := INK) -> void:
	local_frame(pos, 0, Vector2.ONE*scale_factor)
	var o := Vector2.ZERO
	match id:
		"sun":
			for i in 8:
				var ray := Vector2.RIGHT.rotated(TAU*i/8)
				stroke([ray*15,ray*18], Color("d48525"), 3.2)
			disk(o,11.4,GOLD, Color("bb6726"),2)
			draw_arc(o,7.4,3.52,4.6,14,CREAM,2.2,true)
		"moon":
			draw_circle(o,15,Color("ffbd52"),true,-1,true)
			draw_circle(Vector2(7,-6),13,CREAM,true,-1,true)
			disk(Vector2(9,-3),2.2,GOLD,GOLD,1)
		"coin":
			disk(o,15,Color("ffb936"),Color("a36326"),2)
			disk(o,10.8,Color("ffc439"),Color("ffe695"),2)
			stroke([Vector2(0,-5),Vector2(0,5)],Color("b97620"),4)
		"food":
			disk(Vector2(-2,1),11,Color("fff7d2"),ink,2)
			box(Rect2(-15,-3,30,16),8,PALETTE[0],ink,2)
			stroke([Vector2(-11,-2),Vector2(10,-2)],ink,2)
			stroke([Vector2(3,-6),Vector2(12,-14)],ink,2.5)
			stroke([Vector2(-6,14),Vector2(6,14)],ink,2.5)
		"energy":
			var points := [Vector2(3,-15), Vector2(-10,2), Vector2(-2,2),Vector2(-4,15),Vector2(11,-4),Vector2(3,-4),Vector2(3,-15)]
			polygon(points,PALETTE[1])
			stroke(points,ink,2.2)
		"clean":
			disk(Vector2(0,3),10.6,PALETTE[2],ink,2)
			polygon([Vector2(-10,0),Vector2(0,-14),Vector2(10,0)],PALETTE[2])
			stroke([Vector2(-10,-1),Vector2(0,-14),Vector2(10,-1)],ink,2)
			draw_arc(Vector2(0,3),6,2.1,3.3,12,Color.WHITE,2,true)
		"social":
			box(Rect2(-13,-11,27,21),8,PALETTE[3],ink,2)
			polygon([Vector2(-9,7),Vector2(-9,14),Vector2(-1,7)],PALETTE[3])
			stroke([Vector2(-9,8),Vector2(-9,14),Vector2(-1,9)],ink,2)
			for i in [-6,0,6]: draw_circle(Vector2(i,-1),1.55,ink,true,-1,true)
		"heart":
			var shape := []
			for i in range(41):
				var a := TAU*i/40.0
				shape.append(Vector2(13*pow(sin(a),3),-10*cos(a)+4*cos(2*a)+1.7*cos(3*a)+cos(4*a)-1))
			polygon(shape,PALETTE[4])
			stroke(shape,ink,2.1)
		"pause":
			for x in [-5,5]: stroke([Vector2(x,-8), Vector2(x,8)],ink,5)
		"sound","mute":
			polygon([Vector2(-13,-4),Vector2(-8,-4),Vector2(0,-11),Vector2(0,11),Vector2(-8,4),Vector2(-13,4)],ink)
			if id == "sound":
				for r in [7,12]: draw_arc(Vector2(-1,0),r,-0.9,0.9,16,ink,2.6,true)
			else:
				for side in [-1,1]: stroke([Vector2(5,side*4),Vector2(13,-side*4)],ink,2.5)
		"cup":
			draw_arc(Vector2(10,2),5,-PI/2,PI/2,12,ink,2.4,true)
			box(Rect2(-11,-3,22,15),6,Color("ebbd86"),ink,2)
			for x in [-5,2]: stroke([Vector2(x,-7),Vector2(x+2,-11)],ink,2)
			stroke([Vector2(-12,13),Vector2(12,13)],ink,2)
		"clock":
			disk(o,12,Color("fff6de"),ink,2.4)
			stroke([Vector2(0,-7),o,Vector2(5,3)],ink,2.6)
			for x in [-1,1]: stroke([Vector2(7*x,-14),Vector2(13*x,-9)],ink,3.6)
		"book":
			for side in [-1,1]:
				var pts := [o+Vector2(0,-9),Vector2(side*14,-12),Vector2(side*14,9),Vector2(0,12),Vector2(0,-9)]
				polygon(pts,Color("9bd3be"))
				stroke(pts,ink,2.3)
				stroke([Vector2(side*4,-3),Vector2(side*10,-4)],ink,1.4)
		"pc":
			box(Rect2(-14,-12,28,20),4,Color("84c6de"),ink,2)
			stroke([Vector2(-8,1),Vector2(-2,-6)],Color("bceaf1"),2.2)
			stroke([Vector2(0,8),Vector2(0,12)],ink,3)
			stroke([Vector2(-7,13),Vector2(7,13)],ink,2.5)
		"left","right":
			var sign_x := 1 if id == "right" else -1
			stroke([Vector2(-12*sign_x,0), Vector2(11*sign_x,0)],ink,3.4)
			stroke([Vector2(3*sign_x,-8),Vector2(11*sign_x,0),Vector2(3*sign_x,8)],ink,3.4)
		"home":
			box(Rect2(-11,-3,22,16),3,Color("e9bc80"),ink,2)
			var roof := [Vector2(-15,-2),Vector2(0,-14),Vector2(15,-2),Vector2(-15,-2)]
			polygon(roof,PALETTE[0])
			stroke(roof,ink,2)
			box(Rect2(-3,4,6,9),1,ink)
		"close":
			for x in [-1,1]: stroke([Vector2(x*7,-7),Vector2(-x*7,7)],ink,3)
	local_frame(Vector2.ZERO)

func hit(r: Rect2, id: String) -> bool:
	buttons.append({"rect":r,"id":id})
	return r.has_point(mouse)

func button_id(pos: Vector2) -> String:
	for i in range(buttons.size()-1,-1,-1):
		if buttons[i].rect.has_point(pos): return buttons[i].id
	return ""

func chip(pos: Vector2, id: String, title: String, symbol: String, accent := false, tail := true) -> void:
	var w := 64.0 + face.get_string_size(title,0,-1,19).x
	var r := Rect2(pos.x-w*0.5, pos.y-21, w,42)
	var hot := hit(r,id)
	if hot: r.position.y -= 3
	var c := Color("fffad9") if hot or accent else CREAM
	box(r,21,c,INK,2,5)
	var p := r.get_center()
	if tail:
		var a := p+Vector2(-8,20)
		var b := p+Vector2(0,28)
		var d := p+Vector2(8,20)
		polygon([a+Vector2.UP*2,b,d+Vector2.UP*2],c)
		stroke([a,b,d],INK,2)
	icon(symbol,Vector2(r.position.x+25,p.y),0.79)
	text_at(title,Vector2(r.position.x+44,p.y-1),19,INK,HORIZONTAL_ALIGNMENT_LEFT)

func cta(r: Rect2, title: String, id: String, key := "", secondary := false, size := 22) -> void:
	var hot := hit(r,id)
	var bg := Color("f6e8d4") if secondary else Color("ffbc57")
	var rim := Color("d3b99d") if secondary else Color("df803c")
	if hot:
		r.position.y -= 2
		bg = Color("ffefcf") if secondary else Color("ffce6c")
	box(Rect2(r.position+Vector2(0,4),r.size), mini(24,int(r.size.y/2)),rim,INK,2,6)
	box(r,mini(24,int(r.size.y/2)),bg,INK,2)
	box(r.grow(-3),mini(21,int(r.size.y/2)-3),Color.TRANSPARENT,Color("fff9d470"),2)
	var p := r.get_center()
	if key != "":
		p.x += 19
		var k := r.position+Vector2(34,r.size.y*0.5)
		box(Rect2(k-Vector2(16,16),Vector2(32,32)),9,CREAM,Color("aa6a31"),2)
		text_at(key,k,20,INK,HORIZONTAL_ALIGNMENT_CENTER,true)
	text_at(title,p-Vector2(0,1),size,INK)
