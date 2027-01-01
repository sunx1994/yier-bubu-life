extends "res://scripts/phone_view.gd"
## Keep chat, calendar, modal input and their back stack on the original phone.

func home(c) -> void:
	super.home(c)
	if c.has_method("open_studio") and c.life.place in ["home","night"]:
		for i in 2:
			var tile := Rect2(439+114*i,303,109,46)
			var active:bool = c.hit(tile,"phone_album" if i==0 else "phone_studio")
			c.box(tile,16,Color("ffda90") if active else PAPER,Color("c89b6c"),2,3)
			c.text_at("双熊相册" if i==0 else "放映间",tile.get_center()-Vector2(13,0),16)
			keycap(c,tile.get_center()+Vector2(36,0),str(3 if i==0 else 5))
		return
	var r := Rect2(451,305,211,43)
	var hot:bool = c.hit(r,"phone_album")
	c.box(r,21,Color("ffda90") if hot else PAPER,Color("c89b6c"),2,3)
	c.icon("heart",Vector2(477,327),.79)
	c.text_at("双熊相册",Vector2(551,326),20)
	keycap(c,Vector2(635,326),"3")

func key(c,k:Key) -> void:
	if page=="home" and k==KEY_5: command(c,"phone_studio")
	elif page=="home" and k==KEY_3: command(c,"phone_album")
	elif page=="album" and k in [KEY_LEFT,KEY_RIGHT]:
		command(c,"album_prev" if k==KEY_LEFT else "album_next")
	else: super.key(c,k)

func command(c,id:String) -> void:
	if page=="home" and id=="phone_studio" and c.has_method("open_studio") and c.life.place in ["home","night"]:
		command(c,"phone_close")
		c.open_studio()
		return
	if page=="home" and id in ["phone_album","frame_album"]:
		navigate("album")
		c.memories.browse(c.album,id=="frame_album")
	elif page=="album" and id.begins_with("album_"):
		c.memories.apply(id)
	else:
		var viewing := page=="album"
		super.command(c,id)
		if viewing and page!="album": c.memories.picture = null
		return
	c.buttons.clear()
	c.play_cue("tap")
	c.queue_redraw()

func draw(c) -> void:
	if page!="album":
		super.draw(c)
		return
	var book = c.memories
	c.dim()
	c.box(Rect2(126,58,1028,600),39,Color("bf7848"),c.INK,3,12)
	c.box(Rect2(126,51,1028,600),39,Color("f6e6cd"),c.INK,3)
	c.box(Rect2(133,58,1014,586),34,Color.TRANSPARENT,PAPER,2)
	nav_button(c,Vector2(184,107),"phone_back","left")
	c.text_at("双熊相册",Vector2(229,105),28,c.INK,0)
	c.chip(Vector2(950,105),"album_filter","查看全部" if book.only_stars else "只看收藏","heart",book.only_stars,false)
	nav_button(c,Vector2(1095,107),"phone_close","close")
	c.draw_line(Vector2(163,149),Vector2(1117,149),Color("dabd97"),2,true)
	if not book.picture:
		c.flat.portrait(c,false,Vector2(594,319),48)
		c.flat.portrait(c,true,Vector2(686,319),48)
		c.icon("heart",Vector2(640,262),.95)
		c.text_at("还没有收藏" if book.only_stars else "把第一张合影带回家吧",Vector2(640,420),26)
		c.text_at("点「查看全部」，再选一张合影收藏" if book.only_stars else "周末一起去商场三楼拍照，或下班在河边按 C 合影",Vector2(640,465),19,MUTED)
		if book.only_stars:
			c.text_at("收藏过的合影会出现在这里",Vector2(640,498),17,MUTED)
		return
	# A 16:9 print, kept at the same composition as the camera view.
	c.box(Rect2(167,180,700,434),9,PAPER,Color("debf97"),1,6)
	c.draw_texture_rect(book.picture,Rect2(181,194,672,378),false)
	for left in [true,false]:
		c.local_frame(Vector2(208 if left else 826,191),-.34 if left else .34)
		c.box(Rect2(-44,-10,88,20),2,Color("ffd88fdb"))
		c.local_frame()
	c.text_at(book.caption(),Vector2(203,592),18,MUTED,0)
	c.text_at("第 %d 张  ·  共 %d 张"%[book.index+1,book.names.size()],Vector2(792,592),17,MUTED,1,true)
	if book.names.size()>1:
		nav_button(c,Vector2(198,383),"album_prev","left")
		nav_button(c,Vector2(836,383),"album_next","right")
		c.text_at("左右键翻页",Vector2(517,592),15,MUTED)
	c.flat.portrait(c,false,Vector2(972,241),35)
	c.flat.portrait(c,true,Vector2(1037,241),35)
	c.icon("heart",Vector2(1005,199),.78)
	c.text_at(preload("res://scripts/morning/memory/album.gd").location(book.current()),Vector2(1005,315),27)
	c.text_at("一二  和  布布",Vector2(1005,353),18,MUTED)
	var pinned:bool = book.current()==book.framed
	var liked:bool = book.current() in book.stars
	c.chip(Vector2(1005,420),"album_star","已收藏" if liked else "收藏","heart",liked,false)
	var label := "从相框取下" if pinned else ("换这张" if book.framed!="" else "放进相框")
	c.cta(Rect2(904,473,202,56),label,"album_frame","",pinned,21)
	var tip:String = book.notice
	if tip=="":
		if pinned: tip = "这张在客厅窗边"
		elif book.framed!="": tip = "换上后，原来那张还在相册"
		elif liked: tip = "再点一次可以取消收藏"
		else: tip = "收藏后可用「只看收藏」"
	c.text_at(tip,Vector2(1005,573),16,GREEN)
