extends "res://scripts/canvas.gd"
## One clean 16:9 exposure. Uses the same pair frames and the actual prize
## from the machine. Neither the countdown nor the album UI enters the image.
var claw
var index := -1
var left := false
var pose := 0

var daily := preload("res://scripts/morning/closet/daily.gd").new()

func _ready() -> void:
	setup_canvas()

func balloon(at:Vector2,colour:Color,r:float) -> void:
	draw_line(at,at+Vector2(-24,535),Color("fff2cc"),3.,true)
	draw_colored_polygon(PackedVector2Array([at+Vector2(0,r),at+Vector2(-10,r+24),at+Vector2(10,r+24)]),colour)
	local_frame(at,-.13,Vector2(.9,1.08))
	draw_circle(Vector2.ZERO,r,colour,true,-1.,true)
	draw_arc(Vector2.ZERO,r*.76,3.68,4.41,22,Color("ffffff99"),10.,true)
	local_frame()

func _draw() -> void:
	draw_rect(SCREEN,Color("f8ac96"))
	for i in 16:
		draw_rect(Rect2(80*i,0,36,720),Color("ffc2a640"))
	box(Rect2(189,30,902,960),378,Color("ffe4b9"),Color("fff5df"),16.)
	box(Rect2(224,62,832,950),361,Color("ffceab"),Color("fbbb93"),4.)
	for side in [-1,1]:
		var x:int = 640+side*516
		balloon(Vector2(x,235),Color("fac467"),83.)
		balloon(Vector2(x+side*78,151),Color("8bceca"),91.)
		balloon(Vector2(x+side*62,322),Color("ed8886"),76.)
		for i in 4:
			claw._star(self,Vector2(x-side*(92+i*76),136-20*i),18.-i*2,CREAM)
	draw_rect(Rect2(0,550,1280,170),Color("e99379"))
	box(Rect2(-19,537,1320,51),25,Color("ffbc91"),Color("ffdfad"),5.)
	shadow(Vector2(640,598),991,145,.44)
	daily.frame(self,"morning/night/sofa%02d"%pose,Rect2(107,104,1066,533))
	icon("heart",Vector2(641,86),1.6)
	if index>=0:
		if claw.velvet==null: claw.velvet = claw._make_velvet()
		lens = Transform2D(0.,Vector2.ONE*1.82,0.,Vector2(510 if left else 770,513))
		claw._plush(self,index,Vector2.ZERO,-.12 if left else .12)
		lens = Transform2D.IDENTITY
		local_frame()
	for i in 7:
		var q := Vector2(43+i*197,43+56*sin((i+1)*PI/8.))
		if i==3: continue
		disk(q,7.,CREAM,Color("fff4c16a"),8)
