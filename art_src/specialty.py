"""Bake nine rows of 128px props using the cashier rig's lighting.
Blender -b --factory-startup -t 2 --python-exit-code 1 -P art_src/specialty.py
The first ten triples match the display order in scripts/specialty.gd.
"""
from pathlib import Path
from math import sin,cos,pi
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import shopkeepers as studio
from shopkeepers import node,group,camera,cream,dark
from hq import b
studio.out=Path(__file__).resolve().parents[1]/'assets'/'specialty'
studio.out.mkdir(exist_ok=True,parents=True)
camera(1024,1152,122)
group("Counter goods and tools")

def B(*args):
    ob=b.box(*args)
    ob.parent=p
def S(*args):
    ob=b.ball(*args)
    ob.parent=p
def T(*args):
    ob=b.tube(*args)
    ob.parent=p
def R(*args):
    ob=b.rod(*args)
    ob.parent=p
def ring(x,y,z,r,w,c,vertical=False):
    for j in range(24):
        def pt(t):
            a=t*pi/12
            return (x+cos(a)*r,y if vertical else y+r*sin(a),z+r*sin(a) if vertical else z)
        R(pt(j),pt(j+1),w,c)
def flower(x,y,z,size,c):
    for j in range(7):
        a=j*2*pi/7
        S(x+cos(a)*size*.54,y+sin(a)*size*.4,z+sin(a)*size*.33,.47*size,.38*size,.35*size,c)
    S(x,y-.035,z+.04,size*.39,size*.38,size*.35,dark if c==gold else gold)

red='de5c52';gold='fcb448';pink='fb858a';pine='24776a'
leaf='608f53';teal='59c3b5';ink='363049';steel='b9d5df';brown='ae603d'
bread='df883d';custard='f6c77a';rust='b83c30';blue='497aa4'
for i in range(72):
    p=node(str(i),studio.right*((i%8)*128-448)+studio.up*(512-(i//8)*128))
    k=i%3
    if i<3: # book with matching paper and gold spine
        color=[rust,blue,pine][k]
        B(0,0,0,.442,.568,.118,cream)
        for a in [-1,1]:B(0,0,.071*a,.466,.597,.033,color,.012)
        B(-.219,0,0,.067,.596,.16,color)
        for a in [-1,1]:
            B(-.22,.211*a,.003,.071,.032,.168,gold)
        T(.025,.044,.096,.107,.022,custard)
        B(.028,-.128,.096,.263,.034,.022,cream)
        p.rotation_euler.x=.31
    elif i<6: # LP cover
        B(0,0,0,.537,.546,.074,[ink,teal,gold][k])
        T(.013,.018,.039,.187,.017,cream)
        T(.013,.018,.052,.137,.012,[red,pine,blue][k])
        T(.013,.018,.065,.056,.012,cream)
        B(0,-.205,.045,.248,.02,.01,cream)
        p.rotation_euler.x=.3
    elif i<9: # picture print
        B(0,0,0,.55,.482,.053,cream,.01)
        B(0,0,.029,.484,.419,.017,[blue,teal,pink][k])
        T(.101,.084,.046,.067,.012,gold)
        if k<2:
            for a in [-1,1]:
                S(a*.091,-.084,.05,.15,.061,.011,pine if a==1 else cream,(0,0,-.41*a))
        else:
            for a in [-1,1]:
                S(-.04+a*.047,.086,.064,.031,.102,.013,cream,(0,0,-.09*a))
            S(-.04,-.053,.065,.123,.106,.018,cream)
            for a in [-1,1]:T(-.04+a*.046,-.052,.087,.016,.01,dark)
        p.rotation_euler.x=.31
    elif i==9: # perforated ticket
        B(0,0,0,.58,.357,.059,gold)
        for j in [-1,0,1]: B(.129,.104*j,.034,.021,.068,.02,cream)
        for j in range(4): B(.167+j*.029,.0,.038,.015,.157,.019,dark)
        T(-.091,.01,.041,.108,.011,cream)
        T(-.091,.01,.048,.074,.013,red)
        p.rotation_euler.x=.32
    elif i==10: # ticket printer
        B(0,0,-.03,.596,.411,.32,rust,.048)
        B(0,.02,.11,.585,.383,.091,cream)
        B(0,-.208,.017,.499,.051,.078,ink)
        T(.171,-.016,.169,.042,.037,teal)
        B(-.103,.008,.166,.218,.139,.021,ink)
    elif i==11:
        B(0,0,-.117,.429,.23,.069,ink)
        B(-.173,0,-.031,.103,.235,.213,ink)
        T(.109,0,.083,.056,.146,steel)
        B(0,0,.165,.526,.242,.126,red,.055,(0,-.26,0))
    elif i==12:
        S(0,0,-.056,.274,.175,.212,cream)
        S(0,0,.045,.185,.149,.211,cream)
        B(0,-.153,-.107,.199,.06,.251,ink)
        for j in range(5):S(.116*cos(j*1.8),-.145,.112+.062*sin(j*1.8),.015,.022,.025,brown)
    elif i==13:
        B(0,0,0,.522,.376,.266,teal,.089)
        B(0,0,0,.229,.404,.289,cream,.044)
        T(0,0,.152,.073,.016,pine)
    elif i==14:
        B(0,0,0,.571,.354,.437,'d79c60')
        B(0,0,0,.111,.365,.452,custard)
        B(0,-.179,-.054,.239,.025,.173,cream)
        for j in range(5): B(.033*(j-2),-.201,-.055,.021,.014,.093,dark)
    elif i==15:
        B(0,0,0,.418,.22,.495,brown,.056)
        for a in [-1,1]:
            S(.243*a,0,.031,.093,.105,.19,brown,(0,-a*.3,0))
            S(.071*a,-.11,.189,.094,.043,.053,cream,(0,-a*.37,0))
        for j in range(3):S(0,-.121,.071-.106*j,.023,.016,.024,gold)
    elif i==16:
        S(0,0,0,.273,.222,.195,blue)
        S(0,-.095,-.125,.303,.246,.05,'32406c')
        S(0,0,.179,.077,.078,.077,cream)
    elif i==17:
        S(0,0,.116,.282,.203,.124,red)
        B(-.051,-.149,-.09,.163,.108,.381,pink,.052,(0,-.154,0))
        B(.122,-.116,-.063,.115,.092,.319,red,.031,(0,-.192,0))
    elif i in [18,19,20]:
        if i==20:T(0,0,-.155,.153,.215,brown,13)
        for n in [-1,0,1]:
            x=n*.178
            z=.218-abs(n)*.095
            R((0,0,-.285),(x,0,z),.018,leaf)
            S(x*.59+.04,-.044,-.006,.054,.037,.114,leaf,(0,.63,0))
            if i!=20:flower(x,0,z,.133,[gold,red][k])
            else:S(x,-.034,z-.05,.073,.065,.192,leaf,(0,n*.419,0))
    elif i==21:
        S(0,0,0,.334,.234,.201,bread)
        for n in [-1,0,1]:S(.172*n,-.03,.183-.032*abs(n),.031,.148,.019,custard,(.11,.26*n,-.281))
    elif i==22:
        for n in range(-3,4):
            a=n*.47
            S(sin(a)*.278,cos(a)*.226-.151,.02,.103,.17-.025*abs(n),.131-.018*abs(n),bread if n%2 else custard,(0,0,-a))
    elif i==23:
        ring(0,0,-.045,.186,.11,bread)
        ring(0,0,.042,.181,.094,pink)
        for j in range(12):
            a=j*pi/6
            S(.191*cos(a),.19*sin(a),.131,.017,.037,.016,[teal,cream,gold][j%3],(0,0,a*.31))
    elif i==24 or 48<=i<56:
        # The pancake pivots about its centre of mass, exposing the browned side.
        if i>=48:
            p.rotation_euler.x=pi*(i-47)/8
            T(0,0,-.061,.284,.021,'dc8a40')
            for j in [-1,0,1]:
                S(j*.105,0,-.075,.021,.17,.011,brown,(0,0,.164))
        T(0,0,-.012,.31,.115,bread)
        T(0,0,.061,.292,.035,custard)
        for j in range(8):S(.181*cos(j*.785),.181*sin(j*.785),.09,.038,.032,.018,[leaf,red,cream][j%3])
    elif i==25:
        T(0,0,-.056,.163,.425,'e7ae71',13)
        T(0,0,.162,.224,.062,cream)
        for j in range(6):S(.138*cos(j*.61),-.156+.034*sin(j*.61),-.172+.022*(j%2),.031,.031,.031,dark)
        R((0,0,.148),(.051,.01,.364),.021,red)
    elif i==26 or 56<=i<64:
        if i>=56:p.rotation_euler.x=pi*(i-55)/8
        for y in [-.074,.073]:
            R((-.35,y,0),(.364,y,0),.021,custard)
            for j in range(4): B(-.253+j*.12,y,.019,.122,.138,.155,[red,brown,leaf,brown][j],.046)
        p.rotation_euler.z=.352
    elif i==27:
        T(0,0,-.053,.187,.342,cream,13)
        T(0,0,-.096,.213,.058,pine)
        T(0,0,.128,.237,.021,brown)
        ring(.249,0,-.03,.107,.024,pine,True)
        for j in [-1,1]: S(j*.041,0,.152,.064,.109,.012,cream,(0,0,-j*.71))
    elif i==28:
        for j in range(4):
            B(0,0,-.155+j*.091,.496,.369,.089,cream if j%2 else pink,.033)
        for j in [-1,1]:S(j*.081,0,.197,.082,.091,.121,red,(0,.409*j,0))
    elif i==29:
        B(0,0,0,.526,.529,.188,bread,.061)
        B(0,0,.092,.468,.473,.041,custard,.031)
        B(0,0,.147,.177,.144,.053,'fff284',.025,(0,0,-.315))
    elif i==30:
        T(0,0,0,.328,.041,ink)
        for r in [.185,.241,.295]:ring(0,0,.022,r,.008,'595465')
        T(0,0,.027,.117,.021,red)
        T(0,0,.046,.031,.018,cream)
        p.rotation_euler.x=.34
    elif i==31:
        for sign in [-1,1]:
            B(.284*sign,0,0,.052,.491,.073,brown)
            B(0,.246*sign,0,.611,.052,.072,brown)
            B(0,.214*sign,.034,.514,.019,.013,gold)
        p.rotation_euler.x=.31
    elif i==32:
        B(.054,0,-.085,.126,.16,.322,ink,.047,(0,-.379,0))
        B(0,0,.121,.307,.242,.193,blue,.039)
        B(-.014,-.113,.118,.233,.042,.112,ink)
        B(-.013,-.145,.121,.173,.029,.022,'ffcc7f')
    elif i==33:
        for y in [-.105,.105]:ring(0,y,.195,.143,.022,brown,True)
        B(0,0,-.058,.531,.303,.499,teal,.022)
        B(0,-.16,-.056,.443,.023,.382,pine,.011)
        flower(0,-.201,-.05,.133,gold)
    elif i==34:
        T(0,0,-.107,.101,.368,custard,23)
        for a in [-1,1]: S(a*.108,-.161,-.096,.061,.027,.178,cream,(0,a*.569,0))
    elif i==35:
        for a in [-1,1]:
            S(a*.105,0,.039,.109,.053,.102,red,(0,-a*.27,0))
            B(a*.072,0,-.082,.077,.059,.227,red,.011,(0,-a*.437,0))
        S(0,-.04,.009,.06,.066,.053,gold)
    elif i==36:
        B(0,0,0,.773,.557,.058,steel,.047)
        B(0,0,.031,.687,.496,.024,ink)
    elif i==37:
        for a in [-1,1]:
            R((-.202,0,.28),(.136+a*.071,0,-.213),.027,steel)
            S(.131+a*.082,0,-.221,.04,.065,.111,steel,(0,-.356,0))
        R((-.238,0,.315),(-.13,0,.153),.058,red)
    elif i==38:
        B(0,0,-.036,.721,.489,.169,rust,.024)
        B(0,0,.058,.754,.521,.068,ink,.031)
        for j in range(8): B((j-3.5)*.084,0,.096,.023,.454,.026,steel)
        for j in [-1,1]:S(.243*j,-.246,-.029,.036,.021,.036,gold)
    elif i==39:
        B(.111,0,-.114,.251,.292,.047,steel,.023)
        R((.041,0,-.121),(-.258,0,.256),.031,ink)
        R((-.118,0,.076),(-.26,0,.259),.053,brown)
    elif i==40:
        T(0,0,0,.381,.084,cream)
        ring(0,0,.048,.323,.011,gold)
    elif i==41:
        T(0,0,-.064,.131,.336,'de7336')
        T(0,0,.136,.111,.086,gold)
        T(0,0,.229,.071,.158,cream,4)
        T(0,0,-.067,.139,.127,cream)
    elif i==42:
        T(0,0,-.121,.162,.117,red)
        T(0,0,-.027,.164,.088,dark)
        T(0,0,.061,.072,.192,brown)
        S(0,0,.173,.131,.123,.121,red)
    elif i==43:
        B(0,0,0,.118,.526,.032,red)
        T(0,.162,.021,.041,.012,gold)
    elif i in [44,45]:
        B(0,0,0,.594,.403,.247 if i==44 else .089,'eabb8a' if i==44 else cream)
        if i==45:B(0,0,.063,.106,.408,.041,red)
    elif i==46:
        B(0,0,0,.754,.519,.02,'f9ddb2')
        for a in [-1,1]:B(.304*a,0,.013,.024,.501,.01,red)
    elif i==47:
        R((-.116,0,-.182),(.182,0,.312),.036,brown)
        R((-.106,0,-.155),(-.041,0,-.066),.054,gold)
        S(-.151,0,-.243,.052,.06,.12,red,(0,.596,0))
    elif i==64: # reusable cup before filling with tea and sealing
        T(0,0,-.056,.163,.425,cream,13)
        T(0,0,.16,.186,.012,'ac7343')
        for j in range(6):S(.138*cos(j*.61),-.156+.034*sin(j*.61),-.172+.022*(j%2),.031,.031,.031,dark)
    elif i==65: # shaker with steel lid
        T(0,0,-.056,.144,.399,teal,13)
        T(0,0,.143,.194,.052,steel)
        T(0,0,.219,.186,.124,steel,5)
        T(0,0,.301,.104,.059,ink)
        T(0,0,-.029,.182,.117,cream)
    elif i==66:
        T(0,0,-.263,.176,.066,brown)
        T(0,0,-.072,.027,.411,dark)
        T(0,0,.191,.245,.278,gold,6)
    elif i==67:
        B(0,0,0,.531,.303,.433,teal,.124)
        S(0,-.161,0,.114,.019,.105,cream)
        S(0,-.191,0,.058,.016,.053,gold)
    elif i==68:
        B(0,0,0,.522,.291,.602,brown,.018)
        for j in [-1,1]:
            B(0,-.155,.133*j,.451,.024,.212,dark)
            for u in range(4):B(-.148+.101*u,-.179,.133*j-.03,.089,.045,.164,[cream,red,teal,gold][u])
    elif i==69:
        for j in range(3):
            x=(j-1)*.188
            T(x,0,-.04,.091,.31,[gold,cream,red][j])
            T(x,0,.14,.104,.057,brown)
            T(x,0,.197,.047,.059,dark)
    else:
        # The two remaining cells hold a flower stem and a roll of gift ribbon.
        if i==70:
            R((0,0,-.273),(0,0,.164),.024,leaf)
            flower(0,0,.164,.171,gold)
        else:
            T(0,0,0,.206,.182,pink)
            for u in [-1,1]:T(0,0,.111*u,.24,.041,cream)
            T(0,0,.155,.089,.051,red)
studio.render('tools')
