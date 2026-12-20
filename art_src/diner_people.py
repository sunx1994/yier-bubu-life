"""Render with Blender 4.5 -b --factory-startup -t 2 -P art_src/diner_people.py
Use -- waiter or -- sitting to regenerate just one sheet. All poses share the
same projection, scale, lights and palette as the existing store customers.
"""
from pathlib import Path
import sys
from math import cos,sin,radians,pi
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).resolve().parent))
import shopkeepers as studio
from shopkeepers import node,globe,cyl,limb,camera,render,cream,dark,group,b
studio.out=Path(__file__).resolve().parents[1]/'assets'/'diner'
studio.out.mkdir(exist_ok=True,parents=True)
bakes=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['waiter','sitting']
PIXELS=68
def anchor(w,h,nx,ny,x,y,feet_x,feet_y):
    return studio.right*(w*(x-nx/2)+feet_x)+studio.up*(h*(ny/2-y)-feet_y)
def block(parent,p,dims,col,r=(0,0,0),bevel=.016):
    o=b.box(*p,*dims,col,bevel,r)
    o.parent=parent
    return o

def cat(row,n,at):
    # The tray is always horizontal. Its projection is also used to place the
    # individual entrees in diner_people.gd. Walk and offer share a rest pose.
    time=pi*n/4
    step=sin(time) if n<8 else 0.
    lift=cos(time) if n<8 else 0.
    reach=max(0,(n-8)/4)
    bob=.042*step*step
    fur='ffbe74'
    ivory='fff3d8'
    stripe='c97642'
    vest='38505b'
    apron='fcf0d0'
    bow='b94535'
    brass='efaa46'
    yaw=[0,44,75,104,116][row]
    d=[.815,.865,.92,.96,1.04][row]+.335*reach
    # Feet pivot into the aisle, while the waiter can still look at the table.
    root=node('Paws',at)
    root.rotation_euler.z=radians(5+yaw)
    # Feet follow the actual route even while the arms hold the tray on one
    # side. The sash and tail turn halfway between the legs and shoulders.
    feet=node('Stride',(0,0,0),root)
    feet.rotation_euler.z=radians([0,45,90,135,180][row]-yaw)
    body=node('Vest',(0,-.091*reach,bob-.03*reach),root)
    waist=node('Apron strings',(0,0,0),body)
    waist.rotation_euler.z=.5*feet.rotation_euler.z
    globe(waist,(0,.036,.829),(.405,.322,.055),apron)
    for side in (-1,1):
        globe(waist,(side*.081,.357,.831),(.107,.049,.067),ivory,(0,-.19*side,0))
        limb(waist,(0,.36,.81),(.108*side,.385,.673+.026*side),.026,ivory)
    globe(waist,(0,.387,.826),(.054,.041,.06),apron)
    head=node('Tabby',(0,-.02-.083*reach,1.758-.056*reach),body)
    head.rotation_euler=(radians(-14+16*reach+1.5*lift),radians(2*step-4*reach),
            radians([0,-9,-14,14,58][row]+2*step))
    # Cinnamon tail with a cream tip.
    tail=[(0,.088,.673),(-.036,.335,.591),(-.06,.597,.541),
          (-.087,.735,.639),(-.133+.052*step,.774,.818),
          (-.186+.099*step,.731,.97)]
    for j,(p,q) in enumerate(zip(tail,tail[1:])):
        col=[fur,fur,stripe,fur,ivory][j]
        limb(waist,p,q,.086,col)
        globe(waist,q,(.087,.088,.086),col)
    globe(body,(0,0,.894),(.413,.331,.556),vest)
    globe(body,(0,-.117,.762),(.402,.284,.292),apron)
    globe(body,(0,-.279,1.119),(.181,.071,.179),ivory)
    for z in (.902,1.024):
        globe(body,(0,-.368,z),(.035,.034,.035),brass)
    globe(head,(0,0,0),(.572,.494,.513),fur)
    globe(head,(0,-.266,-.105),(.439,.251,.298),ivory)
    for side in (-1,1):
        hip=Vector((side*.179,-.056*reach,.538+bob))
        ankle=Vector((side*.179,-.19*step*side-.053*reach,.121+.123*max(0,lift*side)))
        knee=(hip+ankle)*.5+Vector((0,-.062-.058*max(0,lift*side),0))
        limb(feet,hip,knee,.132,vest)
        limb(feet,knee,ankle,.118,vest)
        globe(feet,knee,(.132,.134,.131),vest)
        globe(feet,ankle+Vector((0,-.054,-.012)),(.148,.211,.112),dark)
        globe(feet,ankle+Vector((0,-.062,-.076)),(.146,.21,.047),'885539')
        # The paws grip the underside, the shoulders swing but the plate never tips.
        a=Vector((.319*side,-.044-.091*reach,1.07+bob))
        tip=Vector((.262*side,-d+.097,1.024-.044*reach))
        elbow=(a+tip)*.5+Vector((.105*side,.022,-.19+.123*reach))
        globe(root,a,(.139,.145,.14),ivory)
        limb(root,a,elbow,.132,ivory)
        globe(root,elbow,(.13,.131,.134),ivory)
        limb(root,elbow,tip,.109,ivory)
        limb(root,elbow.lerp(tip,.59),elbow.lerp(tip,.71),.117,vest)
        globe(root,tip,(.132,.149,.125),fur)
        globe(body,(side*.113,-.353,1.229),(.14,.073,.094),bow,(0,-.21*side,0))
        # Ears and markings.
        cyl(head,(side*.355,0,.447),.204,.487,fur,1,(0,side*.337,0))
        cyl(head,(side*.362,-.116,.463),.123,.283,'ec8e80',1,(0,side*.337,0))
        x=.178*side
        if reach>.74:
            for sign in [-1,1]:
                limb(head,(x,-.483,.055),(x+.057*sign,-.481,.016),.016,dark)
        else:
            globe(head,(x,-.465,.035),(.05,.043,.062),dark)
            globe(head,(x-.009,-.503,.058),(.014,.014,.014),cream)
        globe(head,(side*.319,-.405,-.065),(.087,.032,.055),'f58880',(0,0,side*.35))
        globe(head,(side*.059,-.509,-.092),(.068,.033,.062),cream)
    globe(body,(0,-.412,1.231),(.056,.049,.062),'e35d42')
    globe(head,(0,-.532,-.043),(.051,.031,.036),dark)
    for j in [-1,0,1]:
        globe(head,(j*.117,-.39,.284+.036*abs(j)),(.038,.039,.106),stripe,(-.65,0,0))
    for j in range(2):
        for sign in (-1,1):
            globe(head,(sign*.53,.084*j,.055+j*.092),(.049,.169,.037),stripe,(.24,0,0))
    # Low lacquer tray and golden rim. The napkin makes an empty return trip visible.
    z=1.171-.044*reach
    cyl(root,(0,-d,z-.034),.478,.094,'883b30',12)
    cyl(root,(0,-d,z+.011),.49,.033,brass)
    cyl(root,(0,-d,z+.024),.45,.013,'ad543a')
    cyl(root,(0,-d,z+.033),.379,.012,'fff0ce')

if 'waiter' in bakes:
    camera(212*13,208*5,PIXELS)
    for row in range(5):
        group('Table service '+str(row+1))
        for n in range(13):
            cat(row,n,anchor(212,208,13,5,n,row,73,165))
    render('waiter')

# Keep the same visitor index, hairstyle, bag and glasses as shoppers.py.
customers=[
 ('ffcfb2','874235','ec9f42','584d68','418375'),
 ('f4c3aa','4f3342','539b9a','524755','e85d46'),
 ('bf8365','43292b','d77966','3a6686','f2bd59'),
 ('ffdcbd','8e8793','7b79ae','584249','f3af42'),
 ('efaa85','cc7139','629bc8','544678','ffe39d')]
# Body lean, head pitch, glance, tilt, eye expression. Hands are rigged to
# the fork handle and cup, keeping the bite in contact with the moving lips.
poses=[
 (0,-16,0,0,'bright'),(0,-19,20,5,'bright'),(0,-15,2,2,'shut'),(.054,-4,-8,0,'bright'),
 (.067,-2,0,0,'bright'),(.11,6,0,4,'bright'),(.075,3,0,0,'bright'),(.058,-6,7,0,'open'),
 (.023,-10,5,0,'bite'),(0,-14,4,2,'shut'),(0,-16,0,2,'chew'),(0,-20,8,-4,'shut'),
 (.037,-4,3,0,'bright'),(.04,-4,2,3,'bright'),(.057,-8,0,0,'open'),(.027,-18,0,0,'bite'),
 (0,-27,1,0,'bite'),(.032,3,2,2,'bright'),(.052,8,-4,2,'bright'),(.002,-7,4,1,'bright'),
 (0,-17,5,-8,'shut'),(.012,-10,4,0,'bright'),(0,-16,-4,8,'shut'),(0,-16,-44,-2,'open')]

def diner(i,n,at):
    skin,hair,shirt,pants,trim=customers[i]
    lean,pitch,glance,tilt,eyes=poses[n]
    yaw=-55
    root=node('Stool',at)
    root.rotation_euler.z=radians(yaw)
    body=node('Hip',(0,-lean,.784),root)
    globe(body,(0,0,.213),(.311,.235,.359),shirt)
    globe(body,(0,0,.452),(.196,.203,.094),cream)
    for side in (-1,1):
        x=side*.142
        hip=Vector((x,0,.773))
        knee=Vector((x,-.342,.726))
        toe=Vector((x,-.419,.391+.044*side*sin(n*.71)))
        limb(root,hip,knee,.119,pants)
        limb(root,knee,toe,.101,pants)
        globe(root,knee,(.118,.12,.117),pants)
        globe(root,toe+Vector((0,-.065,-.026)),(.132,.171,.106),dark)
        globe(root,toe+Vector((0,-.066,-.082)),(.13,.17,.054),cream)
    head=node('Gaze',(0,-.044-.53*lean,.879-lean*.35),body)
    head.rotation_euler=(radians(pitch),radians(tilt),radians(glance))
    globe(head,(0,0,0),(.473,.419,.448),skin)
    globe(head,(0,.073,.161),(.496,.434,.397),hair)
    for j in range(5):
        globe(head,((j-2)*.159,-.32+.026*(j-2)**2,.253+.047*cos(j+2*i)),(.15,.11,.156),hair)
    for side in (-1,1):
        globe(head,(side*.44,-.004,-.033),(.074,.081,.085),skin)
        if eyes in ('shut','bite'):
            for k in (-1,1):
                limb(head,(side*.167,-.401,-.011),(side*.167+.051*k,-.39,-.038),.013,dark)
        else:
            globe(head,(side*.167,-.397,-.024),(.034,.029,.054),dark)
        puff=.018 if eyes=='chew' else 0.
        globe(head,(side*.279,-.345,-.11),(.068+puff,.033+puff,.046+puff),'f49083')
        if i in [0,4]:
            globe(head,(side*.358,.167,.08),(.167,.165,.291),hair)
        if i==3:
            for j in range(12):
                a=j*pi/6
                da=pi/6
                limb(head,(side*.166+.117*cos(a),-.424,-.016+.097*sin(a)),(side*.166+.117*cos(a+da),-.424,-.016+.097*sin(a+da)),.012,dark)
    globe(head,(0,-.41,-.126),(.049,.022,.052 if eyes in ('bite','open') else .023),'98463f')
    if i==0:
        globe(head,(.105,.12,.556),(.186,.182,.182),hair)
        cyl(head,(.105,.12,.501),.157,.067,trim)
    elif i in (1,4):
        globe(head,(0,0,.435),(.474,.409,.18),trim)
        globe(head,(0,0,.61),(.095,.095,.097),trim)
        globe(head,(0,-.225,.354),(.418,.331,.063),trim)
    elif i==2:
        for j in range(7):
            globe(head,(.352*cos(j*.899),.218*sin(j*.899),.34),(.166,.178,.195),hair)
    if i in (1,2,4):
        globe(body,(0,.208,.222),(.261,.145,.291),trim)
        globe(body,(0,.316,.178),(.219,.063,.142),dark)
        globe(body,(0,.361,.188),(.185,.027,.092),trim)
    else:
        globe(body,(0,-.229,.304),(.118,.04,.09),trim)
        globe(body,(0,-.257,.301),(.041,.022,.041),cream)
    lip=head.location+head.rotation_euler.to_matrix()@Vector((0,-.424,-.126))
    hands={side:Vector((side*.261,-.31,.118)) for side in (-1,1)}
    if 4<=n<=11:
        # Reach over the plate, lift a bite, chew and rest the empty fork.
        tip=[(.151,-.624,.508),(.08,-.735,.46),(.109,-.734,.609),(.079,-.605,.744),
                lip,(.161,-.623,.657),(.191,-.584,.51),(.181,-.587,.495)][n-4]
        tip=Vector(tip)
        grip=tip+Vector((.212,.106,-.178 if 6<=n<=9 else -.13))
        hands[1]=grip
        limb(body,grip.lerp(tip,-.29),grip.lerp(tip,.57),.03,'bb6238')
        limb(body,grip.lerp(tip,.47),tip,.019,'aec6ca')
        for k in [-1,1]:
            limb(body,grip.lerp(tip,.72),tip+Vector((0,k*.042,.016)),.013,'cde3ea')
        if 5<=n<=8:
            globe(body,tip,(.071,.088,.071),'e87939')
            globe(body,tip+Vector((0,.014,.04)),(.051,.044,.039),'ffbf52')
    elif 12<=n<=16:
        mug=node('Cocoa',(0,-.483,.312),body)
        mug.rotation_euler.x=radians([0,0,-3,-22,-38][n-12])
        lip_touch=lip-mug.rotation_euler.to_matrix()@Vector((0,.137,.145))
        mug.location=mug.location.lerp(lip_touch,[0,.45,.84,1.,1.][n-12])
        cyl(mug,(0,0,0),.136,.276,cream,11)
        cyl(mug,(0,0,-.005),.148,.119,'329282',11)
        cyl(mug,(0,0,.143),.139,.016,'985137')
        for side in (-1,1):
            hands[side]=mug.location+Vector((side*.171,0,-.024))
    elif 17<=n<=19:
        book=node('Book',(0,-.53,.37),body)
        book.rotation_euler.x=radians(-20-4*(n-17))
        for side in (-1,1):
            block(book,(side*.154,-.034,0),(.32,.051,.394),['276367','ae5950','506fab'][i%3],(0,0,-side*.28))
            block(book,(side*.154,.001,0),(.302,.047,.365),cream,(0,0,-side*.28))
            hands[side]=Vector((side*.268,-.557,.341))
        page=node('Turn',(0,.021,0),book)
        page.rotation_euler.z=[.02,1.43,2.84][n-17]
        block(page,(.14,0,0),(.278,.013,.343),'fff6e1')
    elif 20<=n<=22:
        for side in (-1,1):
            globe(head,(side*.481,-.01,-.02),(.127,.157,.185),'433c54')
            globe(head,(side*.552,-.01,-.02),(.067,.115,.122),'e28253')
        for j in range(12):
            a=j*pi/12
            da=pi/12
            limb(head,(.536*cos(a),-.01,.689*sin(a)),(.536*cos(a+da),-.01,.689*sin(a+da)),.036,'433c54')
        hands[1]=head.location+Vector((.54,-.113,-.17))
    for side in (-1,1):
        start=Vector((side*.279,0,.336))
        end=hands[side]
        elbow=(start+end)*.5+Vector((side*.093,.024,-.127))
        globe(body,start,(.122,.124,.12),shirt)
        limb(body,start,elbow,.109,shirt)
        globe(body,elbow,(.108,.109,.106),shirt)
        limb(body,elbow,end,.086,shirt)
        globe(body,end,(.093,.101,.105),skin)

if 'sitting' in bakes:
    camera(164*12,184*10,PIXELS)
    for i in range(len(customers)):
        group('Seated visitor '+str(i+1))
        for n in range(24):
            diner(i,n,anchor(164,184,12,10,n%12,i*2+n//12,90,153))
    render('sitting')
