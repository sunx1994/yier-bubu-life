extends RefCounted
## Orthographic actors from art_src/diner_people.py, in unscaled room pixels.
## Each row uses the same projected floor scale as the original visitors.
const SCALE:=.775
const PX:=68.*SCALE
const TURN:=[0.,44.,75.,104.,116.]
const EXTENSION:=[.815,.865,.92,.96,1.04]

# One frame per beat, with extra time on the bite, the swallow and the pause.
const MOTIONS:={
	"wait":[0,0,0,0,1,1,1,0,0,2,0,3,3,0,0,0,0,1,0,0],
	"eat":[4,4,5,5,6,7,8,8,9,10,11,10,11,11,10,4],
	"sip":[12,12,13,14,15,16,16,16,15,14,13,12,12,12,12],
	"read":[17,17,17,17,19,19,17,17,17,18,18,17,17,17],
	"listen":[20,20,21,22,22,21,20,20,21,22,22,21],
	"watch":[23,23,23,23,23,23,0,0,23,23,23,23,23,23]}
const FPS:={"wait":4.7,"eat":7.9,"sip":6.8,"read":4.5,"listen":5.4,"watch":4.}

static func waiter(c,p:Vector2,dir:Vector2,phase:float,reach:float,loaded:bool)->Vector2:
	# The last view turns the shoulders to carry the platter on one side,
	# so the back of the head never hides a dish on the way to a table.
	var row:=clampi(roundi(absf(dir.angle_to(Vector2.DOWN))*4./PI),0,4)
	var mirror:=-1. if dir.x<-.045 else 1.
	var offer:=clampi(roundi(reach*4.),0,4)
	var pose:=8+offer if phase<0. or offer>0 else int(phase)%8
	var uv:=Rect2(pose*212,row*208,212,208)
	c.shadow(p,56,15,.35)
	c.local_frame(p,0.,Vector2(mirror*SCALE,SCALE))
	c.draw_texture_rect_region(c.tex("diner/waiter"),Rect2(-73,-165,212,208),uv)
	c.local_frame()
	# Match the 40° camera and the tray distance in each 3D pose. Stepping
	# changes the shoulders and legs, while the tray stays at a fixed height.
	var angle:=deg_to_rad(TURN[row])
	var radius:float=EXTENSION[row]+.335*offer*.25
	var height:=1.204-.044*offer*.25
	var tray:=p+PX*Vector2(mirror*radius*sin(angle),.643*radius*cos(angle)-.766*height)
	if loaded: c.shadow(tray,36,19,.43)
	return tray-Vector2(0,4)

static func seated(c,p:Vector2,look:int,right:bool,style:String,t:float)->void:
	var variant:=posmod(look,5)
	if style not in MOTIONS: style="wait"
	var beats:Array=MOTIONS[style]
	var offset:=variant*3 if style in ["wait","read","listen","watch"] else 0
	var tempo:float=FPS[style]*(.94+.034*variant)
	var pose:int=beats[(int(maxf(0.,t)*tempo)+offset)%beats.size()]
	var uv:=Rect2(pose%12*164,(variant*2+pose/12)*184,164,184)
	var bob:=.65*sin(t*3.+variant)
	c.local_frame(p+Vector2(0,bob),0.,Vector2(-SCALE if right else SCALE,SCALE))
	c.draw_texture_rect_region(c.tex("diner/sitting"),Rect2(-90,-153,164,184),uv)
	c.local_frame()
