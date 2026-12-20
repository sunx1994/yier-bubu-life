"""Restaurant pass and working chef. Blender 4.5 LTS
blender -b --factory-startup -t 2 -P art_src/diner_kitchen.py
Optional -- food, -- kitchen, -- proof. Coordinates in chef.gd are half-size.
"""
import sys, bpy
from pathlib import Path
from math import pi, tau, sin, cos, radians, sqrt
from mathutils import Vector
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base))
import shopkeepers as studio
from shopkeepers import b, node, group, globe, cyl, limb
studio.out=base.parent/'assets'/'diner'
studio.out.mkdir(parents=True,exist_ok=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
iv='fff5dc'
white='fff9ed'
red='ce4528'
gold='ffb33e'
oak='b7743e'
rose='a83f2a'
dark='39323b'
teal='256669'
greens=['4a9040','9cc942','4ea34d','b4d45e']
def box(parent,p,sz,col,bevel=.018,rot=(0,0,0)):
    o=b.box(*p,*sz,col,bevel,rot)
    o.parent=parent
    return o
def cord(parent,pts,r,col,closed=False):
    path=bpy.data.curves.new('Ribbon','CURVE')
    path.dimensions='3D'
    path.bevel_depth=r
    path.bevel_resolution=2
    path.resolution_u=2
    path.materials.append(b.material(col))
    line=path.splines.new('NURBS')
    line.points.add(len(pts)-1)
    for v,p in zip(line.points,pts): v.co=(*p,1.)
    line.order_u=3
    line.use_endpoint_u=True
    line.use_cyclic_u=closed
    o=bpy.data.objects.new('Ribbon',path)
    b.group.objects.link(o)
    o.parent=parent
    return o
def ring(parent,p,r,w,col):
    x,y,z=p
    cord(parent,[(x+r*cos(i*tau/24),y+r*sin(i*tau/24),z) for i in range(24)],w,col,True)
def tomato(parent,p,r):
    x,y,z=p
    globe(parent,p,(r,r,.96*r),'e74927')
    for j in range(4):
        a=j*pi/2
        globe(parent,(x+r*.23*cos(a),y+r*.23*sin(a),z+.94*r),(r*.52,r*.18,r*.11),'448947',(0,0,a))
def egg(parent,p,rot):
    ref=node('Jammy egg',p,parent)
    ref.rotation_euler=(.24,.062,rot)
    globe(ref,(0,0,0),(.175,.139,.082),white)
    globe(ref,(.02,0,.062),(.089,.091,.055),'ffa828')
def food(i):
    group(['Tomato noodles','Curry and rice','Garden greens'][i])
    # 192px cells, nominal diameter 1.04 at 146px per unit.
    x=192*(i-1)
    p=node('Dinnerware',studio.right*x+studio.up*(-16 if i==1 else -21))
    if i==0:
        cyl(p,(0,0,.152),.333,.29,red,15)
        ring(p,(0,0,.296),.489,.036,white)
        ring(p,(0,0,.115),.404,.014,gold)
        cyl(p,(0,0,.295),.477,.015,'c94f24')
        for k in range(4):
            noodle=[]
            for n in range(25):
                a=.6*k+n*.32
                r=.235+.076*sin(n*.45)+.018*k
                noodle.append((r*cos(a),r*sin(a),.315+.01*k+.022*sin(4*a+k)))
            cord(p,noodle,.02,'ffcd67')
        egg(p,(.128,.166,.373),.32)
        tomato(p,(-.207,.116,.383),.114)
        tomato(p,(-.312,-.016,.37),.075)
        for k in range(11):
            a=k*2.4
            x,y=.32*cos(a),.22*sin(a)
            cyl(p,(x,y,.372),.04,.033,greens[k%3],10,(.4,.2,a))
        for k in range(2):
            limb(p,(.225+k*.083,-.165,.341),(.396+k*.089,.175,.828),.018,rose)
    elif i==1:
        cyl(p,(0,0,.066),.432,.119,white,12)
        ring(p,(0,0,.132),.501,.025,white)
        ring(p,(0,0,.133),.475,.012,'4e9993')
        cyl(p,(0,0,.14),.442,.039,'bc6825')
        globe(p,(.152,.006,.173),(.259,.304,.252),white)
        for n in range(21):
            a=n*2.4
            r=.25*sqrt(n/21)
            globe(p,(.15+r*cos(a),r*sin(a),.172+sqrt(.252**2-r**2)),(.021,.036,.014),iv,(0,0,a))
        for n in range(9):
            x=-.238+.101*cos(n*2.5)
            y=.235*sin(n*2.5)
            box(p,(x,y,.188),(.125,.122,.126),['ed842e','ffcb6c','81472a'][n%3],.026,(.141,.204,n))
            globe(p,(x+.069,y+.017,.214),(.043,)*3,greens[n%3])
        tomato(p,(.135,-.292,.222),.083)
        for j in range(4): globe(p,(.161,.01,.439),(.08,.025,.019),greens[j%3],(.014,.12,j*.71))
    else:
        cyl(p,(0,0,.133),.338,.24,teal,15)
        ring(p,(0,0,.236),.484,.038,iv)
        ring(p,(0,0,.155),.46,.012,'79b6a9')
        for k in range(31):
            a=k*2.4
            r=.386*sqrt(k/31)
            x,y=r*cos(a),r*sin(a)
            globe(p,(x,y,.465-1.51*r*r),(.136,.117,.132),greens[k%4],(.29,.51,a))
        for j in range(4):
            a=j*pi*.5+.45
            tomato(p,(.265*cos(a),.264*sin(a),.45),.094)
            box(p,(.214*cos(a+.6),.214*sin(a+.6),.488),(.096,.093,.096),iv,.017,(.25,.15,a+.42))
        for j in range(2):
            a=j*2.41
            globe(p,(.065*cos(a),.062*sin(a),.596),(.111,.061,.037),greens[j],(0,-.45,a))
if not args or 'food' in args:
    studio.camera(576,192,146)
    studio.scene.cycles.samples=11
    for i in range(3): food(i)
    studio.render('dishes')

ginger='f3a967'
charcoal='25364a'
def chef(ref,x,yaw,nod,roll,w_left,w_right,eyes=True):
    body=node('Sous chef',(x,1.09,0),ref)
    head=node('Gaze',(0,-.024,1.92-.08*nod),body)
    head.rotation_euler=(-.23+.28*nod,roll,yaw)
    globe(body,(0,0,.98),(.443,.352,.545),white)
    globe(body,(0,-.188,.883),(.411,.253,.462),teal)
    globe(head,(0,0,0),(.67,.57,.58),ginger)
    for side,target in [(-1,w_left),(1,w_right)]:
        # Both serving paws are jointed to fixed shoulders and track the props.
        a=Vector((side*.339,0,1.21))
        end=Vector(target)-body.location
        elbow=(a+end)*.5+Vector((side*.159,.018,-.066))
        limb(body,a,elbow,.149,white)
        globe(body,elbow,(.15,)*3,white)
        limb(body,elbow,end,.115,white)
        limb(body,end.lerp(elbow,.44),end.lerp(elbow,.61),.13,red)
        globe(body,end,(.144,.137,.142),iv)
        globe(body,(side*.106,-.373,1.297),(.177,.112,.107),red,(0,.145*side,0))
        # Broad ears, stripe detail, cheeks and muzzle.
        cyl(head,(side*.449,0,.415),.193,.468,ginger,2,(0,.412*side,0))
        cyl(head,(side*.453,-.113,.434),.121,.325,'e8836b',1,(0,.402*side,0))
        for j in [-1,1]:
            globe(head,(.568*side,-.245,.095*j),(.066,.126,.039),'b76342',(.036,-.08,side*.343))
        x0=side*.21
        if eyes:
            globe(head,(x0,-.543,.057),(.052,.042,.073),dark)
            globe(head,(x0-.01,-.583,.078),(.015,)*3,white)
        else:
            for j in [-1,1]:
                limb(head,(x0,-.558,.078),(x0+.064*j,-.543,.041),.017,dark)
        globe(head,(side*.337,-.488,-.044),(.098,.026,.071),'f78b75',(0,0,.40*side))
        globe(head,(side*.068,-.545,-.048),(.102,.061,.095),iv)
    globe(body,(0,-.443,1.301),(.086,.059,.077),red)
    globe(head,(0,-.604,.005),(.048,.032,.034),'62272d')
    for j in [-1,0,1]:
        globe(head,(j*.124,-.468,.309-.028*abs(j)),(.046,.042,.102),'c96d41',(-.65,0,0))
    # Chef's pleated toque with a red braided band.
    cyl(head,(0,.035,.524),.387,.244,white,11)
    ring(head,(0,.035,.512),.415,.028,red)
    for j in range(7):
        a=tau*j/7
        globe(head,(.255*cos(a),.034+.21*sin(a),.742),(.258,.219,.242),white)
    globe(head,(0,.034,.796),(.375,.338,.268),white)

def counter(ref):
    box(ref,(0,.265,.091),(3.528,.943,.182),'612f26',.083)
    box(ref,(0,.249,.482),(3.724,1.036,.796),rose,.079)
    for side in [-1,1]:
        box(ref,(side*.877,-.281,.493),(1.645,.062,.652),'cc5f38',.039)
        box(ref,(side*.877,-.317,.493),(1.452,.026,.495),'ad412a',.027)
        box(ref,(side*.877,-.368,.616),(.375,.076,.065),'f3b854',.032)
    box(ref,(0,.198,.881),(3.91,1.272,.102),'d88e49',.038)
    box(ref,(0,.198,.99),(3.946,1.291,.156),'f5c887',.069)
    # Fresh herbs and an open crate of tomatoes on the left.
    box(ref,(-1.575,.146,1.139),(.516,.841,.17),'af6837',.044)
    box(ref,(-1.575,.146,1.207),(.542,.852,.072),'dc9852',.026)
    for j in range(4):
        a=j*2.4
        globe(ref,(-1.594+.125*cos(a),.315+.131*sin(a),1.393+.075*cos(a)),(.084,.083,.205),greens[j],(-.45*sin(a),.62*cos(a),a))
    for j in range(3):
        tomato(ref,(-1.576+.117*cos(j*2.1),-.004+.133*sin(j*2.1),1.323),.106)
    # Copper hob with two controls.
    box(ref,(.352,.066,1.116),(1.028,.972,.11),charcoal,.056)
    cyl(ref,(.352,.108,1.178),.417,.026,'161f2c')
    for j in range(2):
        cyl(ref,(.104+.179*j,-.327,1.181),.044,.031,'cfd4d3')
    # Two contrasting seasoning jars.
    for j in range(2):
        x=1.21+.421*j
        cyl(ref,(x,.563,1.222),.147,.312,['f5e5bb','9c5738'][j],9)
        cyl(ref,(x,.563,1.246),.15,.129,[red,'f6ca81'][j])
        cyl(ref,(x,.563,1.403),.131,.092,['c2583c','69402e'][j])
        globe(ref,(x,.563,1.468),(.05,.052,.044),gold)
    # Inset cutting board.
    box(ref,(-.724,.11,1.13),(.99,.892,.115),'a86436',.053)
    box(ref,(-.724,.11,1.186),(.912,.85,.054),'d89758',.024)
    # Ceramic service tile on the right, directly under the dish at PASS.
    cyl(ref,(1.413,-.015,1.096),.457,.053,rose)
    ring(ref,(1.413,-.015,1.12),.395,.015,gold)

def make(i,origin):
    group('Station %02d'%i)
    ref=node('Open kitchen',origin)
    counter(ref)
    chopping=4<=i<=9
    stir=12<=i<=17
    toss=18<=i<=23
    serve=24<=i<=27
    wave=i>=28
    t=(i-4)*tau/6
    # Toss arc starts and settles on the hob, no floating food between actions.
    f=(i-18)/5 if toss else 0
    tip=sin(f*pi)
    wok=node('Wok',(.352-.227*tip,.108-.169*tip,1.302+.217*tip),ref)
    wok.rotation_euler=(tip*-.611,.321*sin(f*tau),0)
    cyl(wok,(0,0,0),.29,.231,'333d48',15)
    cyl(wok,(0,0,.117),.415,.02,'172431')
    ring(wok,(0,0,.105),.418,.018,'99958c')
    limb(wok,(.257,.265,.077),(.48,.587,.249),.048,'97877a')
    limb(wok,(.444,.55,.227),(.56,.68,.297),.074,'8b5135')
    for k in range(13):
        a=2.4*k
        r=.304*sqrt((k+1)/13)
        x,y=r*cos(a),r*sin(a)
        hue=['ed7534','92c64a','efbc52','529744','fa5b38'][k%5]
        if 10<=i<26:
            jump=tip*(.225+.247*sin(a*2)**2)
            box(wok,(x-jump*.51,y+jump*.15,.182+jump),(.116,.131,.1),hue,.026,(a+jump,a*tip,a))
    if i<10 or wave:
        n=i-4 if chopping else 0
        for k in range(6):
            x=-.454-.099*k
            split=k<n
            y=.124-.277*sin(k*1.7)**2 if split else .193
            cyl(ref,(x,y,1.304),.089,.083,'ef8329' if k%2 else 'ff9f30',10,(.044,.5*pi,.63*sin(k*3) if split else 0))
        for k in range(4):
            globe(ref,(-.922+k*.119,-.176,1.273),(.136,.066,.078),greens[k],(0,.16,k*2.4))
    if chopping:
        h=(1+cos(t*3))*.5
        x=-.696-.037*(i-4)
        # Knife blade points towards the camera and follows the chopping wrist.
        kx=-.44-.081*(i-4)
        z=1.331+h*.223
        box(ref,(kx,.081,z),(.052,.566,.192),'cbd4d8',.02,(h*-.36,0,0))
        limb(ref,(kx,.247,z+.05),(kx,.577,z+.091),.059,'71392b')
        chef(ref,x,-.088,.89-.55*h,.076*sin(t),(-1.001,.19,1.425),(kx,.506,z+.083),i!=9)
    elif i in (10,11):
        x=-.665+(i-10)*.5
        chef(ref,x,.184,.71,-.085,(x-.312,.414,1.304),(x+.412,.341,1.596))
    elif stir or toss:
        theta=(i-12)*tau/6
        # The handle itself is the wrist target as the pan tilts up.
        handle=wok.location+wok.rotation_euler.to_matrix()@Vector((.517,.646,.276))
        grip=Vector((-.082-.166*cos(theta),.252+.144*sin(theta),1.758+.148*sin(theta))) if stir else Vector((-.063,.44,1.643+.201*tip))
        low=Vector((.352+.191*cos(theta),.108+.16*sin(theta),1.466)) if stir else Vector((-.312,.216,1.856+.274*tip))
        limb(ref,grip.lerp(low,-.25),low,.035,'87451d')
        globe(ref,low,(.134,.09,.054),'cf823e',(.32,.29,.153))
        chef(ref,.35,-.081+.19*sin(theta) if stir else -.29,.54+.22*cos(theta) if stir else .38-.81*tip,.082*cos(theta),grip,handle,i!=17)
    elif serve or wave:
        q=min((i-24)/3,1)
        w=(i-28) if wave else 0
        lift=[0,.207,.329,.208][w]
        lx=.396+q*.519
        rx=1.105+q*.442
        chef(ref,.43+.54*q,.07+.304*q,.654-.91*lift-.172*q,-.101*q,
             (lx,.298,1.411+.116*sin(pi*q)),(rx,.371+lift,1.421+lift),i not in [27,30])
        if serve:
            low=(.386+q*.891,.006,1.488+.221*sin(pi*q))
            limb(ref,(lx,.298,1.411+.116*sin(pi*q)),low,.035,'774324')
            globe(ref,low,(.164,.101,.073),oak)
    else:
        chef(ref,-.32+.171*sin(t),-.13+.275*sin(t),.146+.149*sin(t),.042*cos(t),
             (-.677,.454,1.359+.074*cos(t)),(.106,.526,1.42+.067*sin(t)),i!=3)

if not args or 'kitchen' in args or 'proof' in args:
    proof='proof' in args
    cols,rows=(3,2) if proof else (8,4)
    # Four rows of eight 448 × 400 cells. Render at twice native for close-ups.
    w,h=(448*cols,400*rows)
    studio.camera(w,h,106)
    studio.scene.cycles.samples=4 if not proof else 3
    for j,i in enumerate([0,4,13,21,26,30] if proof else range(32)):
        pos=studio.right*(448*(j%cols)+224-w/2)+studio.up*(h/2-400*(j//cols)-352)
        make(i,pos)
    if not proof:
        bpy.context.preferences.filepaths.save_version=0
        studio.scene.render.filepath='//../assets/diner/kitchen.png'
        bpy.ops.wm.save_as_mainfile(filepath=str(base/'diner_kitchen.blend'),compress=True)
    studio.render('kitchen_proof' if proof else 'kitchen')
