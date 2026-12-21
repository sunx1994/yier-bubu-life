from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
from mathutils.bvhtree import BVHTree
def smooth(o,l=1):
    md=o.modifiers.new('Stuffing • smooth','SUBSURF')
    md.levels=l;md.render_levels=l
    bpy.context.view_layer.objects.active=o
    bpy.ops.object.modifier_apply(modifier=md.name)
def gauss(x,r):return exp(-(x/r)**2)
def shape(u,controls):
    # C2 cubic section interpolation. Reflect end rings at the poles.
    knots=[(-controls[1][0],-controls[1][1],controls[1][2])]+controls+[(-controls[-2][0],-controls[-2][1],controls[-2][2])]
    t=min(.9999999,max(.0000001,u))*(len(controls)-1)
    j=int(t);d=t-j
    weights=((1-d)**3,3*d**3-6*d*d+4,-3*d**3+3*d*d+3*d+1,d**3)
    return tuple(sum(knots[j+n][k]*weights[n] for n in range(4))/6 for k in range(3))
head=O['Creamy cheeks']
# Radius across, depth and height from crown through the two low cheek pads to the chin.
profile=[(0,0,.92),(.357,.31,.881),(.638,.557,.754),(.843,.72,.578),(.991,.835,.356),(1.066,.895,.114),(1.068,.916,-.084),(1.036,.902,-.224),(1.053,.881,-.344),(1.043,.832,-.484),(.984,.755,-.600),(.859,.636,-.724),(.637,.47,-.82),(.329,.239,-.873),(0,0,-.897)]
for p in head.data.vertices:
    # Preserve the original head UV sphere topology, redistribute rings for cheek and chin curvature.
    j=0 if p.index==0 else (48 if p.index==4513 else 1+(p.index-1)//96)
    a=(p.index-1)%96*2*pi/96
    w,d,z=shape(1-j/48,profile)
    if j in (0,48):w=d=0.
    cx,sy=cos(a),sin(a)
    lower=gauss(z+.44,.223)
    front=max(0,-sy)
    cheek=lower*gauss(abs(cx)-.808,.33)
    x=w*cx*(1+.065*sy**2)+.08*cx*cheek*(.75+.25*front)
    y=d*sy*(1+.07*cx**2)-.108*cheek*front**.8
    # Soft muzzle fullness, gentle eye sockets, no separate cheek spheres
    y+=front**3*(.017*gauss(abs(x)-.514,.16)*gauss(z+.23,.144)-.016*gauss(x,.36)*gauss(z+.32,.21))
    z-=.018*cheek*front
    p.co=(x,y,z)
head.data.update()
smooth(head)
surface=BVHTree.FromObject(head,bpy.context.evaluated_depsgraph_get())
def face(x,z):return surface.ray_cast(Vector((x,-2,z)),Vector((0,1,0)))[0].y
for ob in list(O['Awake'].children)+list(O['Smile'].children):
    if ob.type=='MESH':
        x,y,z=ob.location
        ob.location.y=face(x,z)-(.004 if ob.name.startswith('Bead') else .006 if ob.name=='Mouth' else .026)
    elif ob.type=='CURVE':
        for b in ob.data.splines[0].bezier_points:
            b.co.y=face(b.co.x,b.co.z)-.026
for o in O['Head'].children:
    if o.name.startswith('Chocolate ear'):
        i=1 if o.location.x>0 else -1
        o.location=(.745*i,.035,.718)
        o.rotation_euler=(.038,.30*i,.145*i)
        for p in o.data.vertices:
            x,y,z=p.co
            k=z/.232
            # Slender crescent depression in the front of the plush ear.
            fold=.057*gauss(x,.147)*gauss(z-.004,.136)*max(0,-y/.186)
            p.co=(x*1.11*(1-.028*k),y*.84+fold+.02*k*k, z*1.058-.01*(x/.229)**2)
        smooth(o)
# The body, sleeve and leg pivots carry their trim and the original flower embroidery.
suit=O['Suit']
suit.scale=(1.11,1.095,1.025)
suit.location.z=.812
top=O['Cotton top']
for p in top.data.vertices:
    x,y,z=p.co
    a=atan2(y,x)
    gather=(.013+.011*sin(a*8+.5)+.005*cos(13*a))*gauss(z+.238,.045)
    tuck=.016*gauss(z+.292,.024)
    k=1+gather-tuck
    if z<-.292:z=-.292+(z+.292)*.61
    p.co=(x*k,y*k,z)
smooth(top)
for i in (-1,1):
    arm=O['Sleeve '+str(i)]
    arm.location=(i*.463,-.038,.957)
    arm.rotation_euler=(-.305,-i*.295,-.035*i)
    arm.scale=(1.107,1.11,1.02)
    for o in arm.children:
        if o.name.startswith('Paw'):
            o.location.z=-.346
            for p in o.data.vertices:
                x,y,z=p.co;k=z/.226
                p.co=(x*(1.073-.109*k)-.019*i*k*k, y*(1.055-.092*k)-.027*k*k, z*.84+.016*k*k)
            smooth(o)
        if o.name.startswith('Short sleeve'):
            for p in o.data.vertices:
                x,y,z=p.co;k=z/.24
                g=gauss(z+.095,.053)
                p.co=(x*(1+.052*g),y*(1+.055*g),z)
            smooth(o)
    leg=O['Leg '+str(i)]
    leg.location=(i*.245,0,.447)
    leg.rotation_euler=(0,-i*.042,.102*i)
    leg.scale=(1.112,1.06,1)
    for o in leg.children:
        if o.name.startswith('Trouser'):
            for p in o.data.vertices:
                x,y,z=p.co
                g=gauss(z+.13,.051)
                q=1+.08*g-.045*gauss(z+.174,.026)+.017*cos(atan2(y,x)*7)*g
                p.co=(x*q,y*q,z*1.012)
            smooth(o)
        if o.name.startswith('Sole'):
            # Flatten the load-bearing area, soften the heel, keep a raised piping line.
            for p in o.data.vertices:
                x,y,z=p.co
                k=z/.058
                low=max(0,-k)
                p.co=(x*(1.031-.085*y/.278),y*1.02,.051*k if k>=0 else -.0615*(1-(1-low)**3.6)-.0073*(x/.179)*i)
            smooth(o)
        if o.name.startswith('Slipper'):
            for p in o.data.vertices:
                x,y,z=p.co
                p.co=(x*(1.03-.105*y/.281),y*1.012,z*1.016-.014*y/.281)
            smooth(o)
        if o.name.startswith('Toe'):
            o.location.z+=.012
            o.scale=(1.04,1.15,.87)
    for o in O['Satchel'].children:
        if o.name.startswith('Strap') and o.data.splines[0].bezier_points[0].co.x*i>0:
            for b in o.data.splines[0].bezier_points:
                w=max(0,min(1,(-b.co.y-.12)/.44))
                b.co.x*=1+.11*w;b.co.y-=.036*w
            o.data.bevel_depth=.035
bpy.context.view_layer.update()
save('work/03_shape.blend')
render('03_shape',14)
