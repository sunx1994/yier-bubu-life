extends RefCounted
## All actors use the same orthographic floor and camera, including the
## plate during the transfer from stove to tray and from tray to table.
const Chef=preload("res://scripts/chef.gd")
const People=preload("res://scripts/diner_people.gd")
const Specialty=preload("res://scripts/specialty.gd")
const Plan=preload("res://scripts/hq.gd")
const Dining=preload("res://scripts/dining.gd")

static func focus(c,d) -> void:
	var blend:=1.
	var center:=Vector2(928,429)
	var zoom:=2.1
	if c.animation=="table":
		blend=smoothstep(0.,.86,d.player_time)
		var progress:float=d.fraction()
		var pan:=smoothstep(.56,.91,progress)
		center=Vector2(663,235).lerp(center,pan)
		zoom-=.4*sin(pan*PI)
		if d.chef!=d.player_job and d.tray!=d.player_job:
			center=Vector2(738,314)
			zoom=1.46
		elif d.chef==d.player_job:
			var open:=smoothstep(0.,.17,d.chef.fraction())
			center=Vector2(738,314).lerp(center,open)
			zoom=lerpf(1.46,zoom,open)
	elif c.animation=="meal": blend=smoothstep(0.,.89,c.timer)
	else: return
	var scale:=lerpf(1.,zoom,blend)
	c.lens=Transform2D(0.,Vector2.ONE*scale,0.,center.lerp(Vector2(640,347),blend)-center*scale)
	c.local_frame()

static func kitchen(c,d,clock:float) -> void:
	var slot:int=d.chef.slot if d.chef!=null else 0
	var t:float=d.chef.fraction() if d.chef!=null else -1.
	Chef.kitchen(c,Plan.screen(Dining.STOVE),slot,t,clock)

static func plate_at(player:bool,chair:int) -> Vector2:
	var table:=Vector2(16.375,Dining.PLAYER_Y if player else Dining.GUEST_Y)
	return Plan.screen(table)+Vector2(-20 if chair==0 else 20,-44)

static func waiter(c,d,crowd) -> void:
	var walk:bool=d.phase in ["deliver","return"]
	var lift:=smoothstep(0.,Dining.LIFT_TIME,d.seconds) if d.phase=="pickup" else 1.
	var put:=smoothstep(.12,Dining.LOWER_TIME,d.seconds) if d.phase=="present" else 0.
	var stretch:=maxf(1.-lift,put)
	var point:=People.waiter(c,Plan.screen(d.staff_pos),d.facing,d.step if walk else -1.,stretch,d.tray!=null)
	if d.tray==null: return
	var at:Vector2=(Plan.screen(Dining.STOVE)+Chef.PASS).lerp(point,lift)
	at=at.lerp(plate_at(d.tray.customer==null,d.tray.chair),put)
	at.y-=9.*(sin(put*PI)+sin(lift*PI))
	Chef.dish(c,at,d.tray.slot,lerpf(42.,35.,lift)+4.*put)
	if d.tray.slot!=2: crowd.steam(c,at-Vector2(0,6),.6)

static func serve_dish(c,s,slot:int,at:Vector2,fraction:float) -> void:
	# The last bite leaves the saucer visible until the diner gets up.
	var amount:=1.-smoothstep(.75,.956,fraction)
	c.shadow(at+Vector2(0,5),46,22,.29)
	c.local_frame(at,0.,Vector2(1.,.66))
	c.draw_circle(Vector2.ZERO,19.,Color("d6b897"),true,-1.,true)
	c.draw_circle(Vector2.UP*2.,19.,Color("fff8e5"),true,-1.,true)
	c.draw_arc(Vector2.UP*2.,15.,0.,TAU,36,Color("efdfc8"),1.1,true)
	c.local_frame()
	if amount<=0.: return
	var hot:=false
	if s.kind=="restaurant":
		Chef.dish(c,at-Vector2(0,4),slot,37.*amount)
		hot=slot!=2
	elif s.kind=="cafe" and slot==0:
		s.crowd.prop(c,2,at-Vector2(0,6),49.*amount)
	else:
		Specialty.item(c,s,slot,at-Vector2(0,6),58.*amount)
		hot=s.kind=="snackbar" and slot!=1
	if hot: s.crowd.steam(c,at-Vector2(0,11),.51*amount)

static func patron(c,s,g,p:Vector2) -> void:
	var id:int=(g.id+s.crowd.look_offset)%5
	var style:="wait"
	var right:bool=g.chair==0 or s.kind=="cinema"
	if g.stage=="eat":
		match s.kind:
			"books": style="read"
			"record": style="listen"
			"gallery","cinema": style="watch"
			_:
				var drink:bool=(s.kind=="cafe" and g.shelf==0) or (s.kind=="snackbar" and g.shelf==1)
				style="sip" if drink else "eat"
	People.seated(c,p,id,right,style,g.at_table)
	if style=="eat": serve_dish(c,s,g.shelf,plate_at(false,g.chair),g.at_table/g.stay)
	elif style=="watch": Specialty.item(c,s,g.shelf,p+Vector2(18 if right else -18,-39),52.)

static func player_meal(c,s,anchor:Vector2) -> void:
	var t:float=clampf(1.-c.timer/c.duration,0.,.9999)
	var item:String=s.selected_id(c.life)
	var key:String=c.motion_key("coffee" if item in ["coffee","milktea"] else "bread")
	if item=="coffee":
		c.bear_frame("staff/sip_"+key.get_file(),anchor,116.,.9375,true,0.,Color.WHITE,key)
	elif item=="milktea": c.bear_frame(key,anchor,116.,.9375,true)
	else:
		var frame:=mini(int(fmod(t*2.,1.)*20.),19)
		c.bear_frame("diner/bite_%02d"%frame,anchor,116.,.9375,true,0.,Color.WHITE,"motion/bread/%02d"%frame)
		serve_dish(c,s,s.selection(c.life),plate_at(true,0),t)
