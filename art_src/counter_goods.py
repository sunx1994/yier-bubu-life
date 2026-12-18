"""Blender -b --factory-startup -P art_src/counter_goods.py. 100px squares."""
from pathlib import Path
import sys
from math import pi,sin,cos
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shopkeepers import node,globe,cyl,limb,camera,render,cream,dark,group
import shopkeepers as studio
from hq import b
camera(400,400,89)
group('Cups and merchandise')
def block(p,loc,dims,c):
    o=b.box(*loc,*dims,c,.021)
    o.parent=p
def loop(p,x,y,z,r,c):
    last=None
    for j in range(15):
        a=j*2*pi/14
        q=(x+cos(a)*r,y,z+sin(a)*r)
        if last: limb(p,last,q,.024,c)
        last=q
for n in range(16):
    p=node(str(n),studio.right*(n%4*100-150)+studio.up*(150-n//4*100))
    if n<3:
        cyl(p,(0,0,-.055),.168,.305,cream,14)
        cyl(p,(0,0,-.053),.19,.139,'267571',11)
        globe(p,(0,-.201,-.035),(.05,.013,.049),cream)
        loop(p,.234,0,-.028,.094,'22645c')
        cyl(p,(0,0,.102),.212,.016,['c5a588','613722','b16533'][n])
        if n==2:
            for j in [-1,1]:
                globe(p,(.036*j,.01,.111),(.058,.093,.009),cream,(0,0,-j*.72))
    elif n==3:
        cyl(p,(0,0,0),.163,.4,'8eabb3',13)
        cyl(p,(0,0,.201),.186,.017,cream)
        loop(p,-.196,0,.045,.098,'6d8f96')
        globe(p,(.183,0,.172),(.09,.073,.049),'adc7c6')
    elif n in [4,5]:
        for y in [.08,-.08]:loop(p,0,y,.185,.13,dark)
        block(p,(0,0,-.067),(.494,.261,.488),['d7964d','298880'][n-4])
        block(p,(0,-.131,-.072),(.385,.015,.32),['edb664','40a098'][n-4])
        globe(p,(0,-.148,-.054),(.094,.019,.094),cream)
    elif n==6:
        for j in range(2):
            block(p,(0,0,j*.108-.05),(.5,.336,.1),'b64c46' if j else '33696b')
            block(p,(.02,-.01,j*.108-.05),(.49,.343,.059),cream)
    elif n==7:
        block(p,(0,0,0),(.51,.122,.323),'ffb547')
        block(p,(.11,-.063,0),(.036,.012,.32),cream)
        globe(p,(-.087,-.073,0),(.074,.021,.076),cream)
    elif n==8:
        cyl(p,(0,0,0),.282,.048,dark,10,(pi/2,0,0));globe(p,(0,-.028,0),(.115,.021,.115),'f5866e')
    elif n==9:
        cyl(p,(0,0,-.12),.108,.329,'e7ba69',16)
        for j in [-1,0,1]:
            limb(p,(0,0,-.18),(.155*j,.01,.154-.06*abs(j)),.027,'458150')
            globe(p,(.155*j,.01,.154-.06*abs(j)),(.125,.123,.126),'f59483' if j else 'f3ba4c')
    elif n==10:
        cyl(p,(0,0,-.015),.25,.307,'cb513c',12);cyl(p,(0,0,.148),.31,.047,cream)
        globe(p,(0,0,.156),(.28,.27,.095),'f4b95d')
        for i in range(4):globe(p,(.12*sin(i*1.57),.12*cos(i*1.57),.243),(.066,.067,.059),'47905a')
    elif n==11:
        cyl(p,(0,0,-.017),.132,.428,'bb7449',13);cyl(p,(0,0,.217),.18,.065,cream)
        cyl(p,(.072,0,.322),.024,.21,'9b3738')
    elif n==12:
        block(p,(0,0,-.03),(.457,.317,.25),'e48a70')
        block(p,(0,0,.071),(.472,.324,.12),cream)
        globe(p,(0,0,.181),(.107,.101,.097),'cf4431')
    elif n==13:
        globe(p,(0,0,0),(.298,.196,.191),'c37c39')
        for j in [-1,0,1]:globe(p,(j*.106,-.098,.12),(.022,.08,.081),cream,(0,.2,0))
    elif n==14:
        globe(p,(0,0,0),(.235,.196,.234),'4d8e98')
        cyl(p,(0,-.057,-.102),.323,.053,'386070')
    else:
        block(p,(0,0,0),(.412,.199,.447),'93c8a2')
        block(p,(0,-.1,0),(.42,.035,.117),cream)
render('goods')
