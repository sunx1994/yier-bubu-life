"""Three shared workbenches viewed from the back of the monitors.

Coordinates are the same as the walkable floor.  Each pod has a chair pass
behind the employee sprites and a desk pass in front of them.
"""
from math import cos, sin, pi

PODS = (3.25, 10.0, 16.75)
# Seat fabric, rail, lining, inset rug, binding.
PALETTES = (
    ('356367', '429e92', 'b4e1c8', 'b8d1bf', '79aa99'),
    ('894e46', 'e4764e', 'ffd6ac', 'edc5a8', 'd69272'),
    ('3e5073', '527eb2', 'bed6f5', 'b9cedd', '809db8'),
)
INK = '313945'
PAPER = 'fff6dc'
OAK = 'e7ba85'
WHITE = 'fff9ef'
TOP = .84


def chair(a, x, fabric, rail):
    y = 7.28
    for i in range(5):
        t = (2*i+.5)*pi/5
        p = (x+.318*cos(t), y+.318*sin(t), .108)
        a.R((x,y,.218), p, .034, INK)
        a.S(*p, .053, .053, .066, INK)
    a.T(x, y, .295, .073, .235, '596372')
    a.B(x, y, .435, .73, .69, .135, fabric, .065)
    a.B(x, y-.35, .77, .77, .154, .65, fabric, .076, (-.133,0,0))
    a.B(x, y-.265, .818, .663, .10, .436, rail, .049, (-.133,0,0))
    for side in (-1,1):
        sx = x+side*.39
        a.R((sx,y-.03,.43), (sx,y-.03,.67), .029, INK)
        a.B(sx, y, .67, .097, .415, .077, INK, .037)


def bench(a, x, rail, lining):
    # An inset plinth, timber drawer pedestals and a two-colour privacy panel.
    for dx in (-2.41, 2.41):
        a.B(x+dx,8.35,.097,.47,.70,.144,INK)
        a.B(x+dx,8.35,.42,.545,.78,.61,'b6825b',.039)
        for z in (.27,.557):
            a.B(x+dx,8.738,z,.51,.074,.263,OAK,.021)
            a.B(x+dx,8.786,z+.025,.161,.045,.034,'91664b',.015)
    a.B(x,8.684,.438,4.32,.109,.543,rail,.036)
    a.B(x,8.739,.493,4.239,.049,.339,lining,.021)
    a.B(x,8.35,.767,5.52,.97,.146,OAK,.059)
    for dx in (-.915,.915):
        a.B(x+dx,8.33,.39,.091,.76,.633,'c18f66')
        a.B(x+dx,8.34,1.026,.074,.86,.415,WHITE,.033)
        a.B(x+dx,8.34,1.207,.085,.866,.10,rail,.039)
    for side in (-1,1):
        a.B(x+2.707*side,8.35,.999,.089,.952,.369,rail,.036)
    for dx in (-1.83,0,1.83):
        # Slim card clips in the team colour.
        a.B(x+dx,8.839,.757,.44,.042,.115,rail,.019)
        a.B(x+dx,8.863,.759,.28,.015,.056,PAPER,.005)


def computer(a, x, rail, lining, laptop):
    # Keyboard near the employee. The viewer sees the reverse of the display.
    if laptop:
        a.B(x,8.235,.881,.823,.508,.075,INK,.034)
        a.B(x,8.528,1.133,.857,.077,.517,'45556a',.036,(.17,0,0))
        a.B(x,8.491,1.129,.804,.021,.463,'8abed7',.01,(.17,0,0))
        a.S(x,8.576,1.148,.063,.013,.053,'dbe5e7',(.17,0,0))
        for j in range(3):
            a.B(x,8.187+j*.077,.923,.674,.046,.012,'748395',.005)
    else:
        a.B(x,8.579,.872,.415,.237,.061,'616f79',.029)
        a.T(x,8.58,1.015,.048,.262,'82949a')
        a.B(x,8.537,1.205,.962,.111,.524,'3e4857',.054)
        a.B(x,8.593,1.208,.847,.073,.419,'526071',.036)
        a.B(x,8.634,1.229,.128,.021,.041,lining,.009)
        a.B(x,8.625,1.028,.137,.048,.192,'8997a4',.015)
        a.B(x,8.138,.87,.681,.218,.054,WHITE,.021)
        for j in range(2):
            a.B(x,8.096+j*.085,.901,.586,.047,.012,'a1aaba',.005)
    a.B(x+.533,8.138,.854,.273,.311,.024,rail,.01)
    a.S(x+.54,8.141,.901,.079,.102,.062,WHITE)


def cup(a, x, y, color):
    a.T(x,y,.948,.102,.216,color,11)
    a.T(x,y,1.055,.091,.014,'5d4030')
    a.S(x+.115,y,.958,.061,.035,.072,color)


def pencil_pot(a, x, y, color, brushes=False):
    a.T(x,y,.959,.105,.238,color,11)
    a.T(x,y,1.074,.116,.024,PAPER)
    for i,paint in enumerate(('d9534d','ffbd4e','6fc6b8','52729b')):
        end = (x-.137+i*.09,y+(.048 if i%2 else -.04),1.293+i%3*.039)
        a.R((x,y,.96),end,.019,paint)
        if brushes:
            a.S(*end,.038,.041,.069,'6f4838')


def notebooks(a, x, y, colors):
    for j,col in enumerate(colors):
        tilt = (0,0,.09 if j%2 else -.06)
        z = TOP+j*.083
        a.B(x,y,z+.037,.423,.309,.067,PAPER,.014,tilt)
        a.B(x,y,z+.073,.44,.328,.02,col,.009,tilt)
    a.B(x,y,z+.089,.193,.084,.013,WHITE,.005,tilt)


def trays(a, x):
    for i in range(2):
        z = .875+.157*i
        a.B(x,8.507,z,.407,.43,.07,'bc7858')
        a.B(x,8.52,z+.066,.351,.357,.074,WHITE)
        for side in (-1,1):
            a.B(x+.191*side,8.507,z+.058,.035,.414,.132,'bc7858',.009)
    a.B(x+.05,8.52,1.145,.226,.147,.02,'ffca5a',.008,(0,0,.17))


def props(a, dept, seat, x, rail, lining):
    # Station-specific desk clutter also distinguishes the three departments.
    if dept == 0:
        if seat == 0:
            a.plant(x-.596,8.442,TOP,.79)
            trays(a,x+.606)
        elif seat == 1:
            cup(a,x-.603,8.152,WHITE)
            pencil_pot(a,x+.606,8.59,rail)
        else:
            a.books(x-.738,8.55,TOP,3)
            cup(a,x+.547,8.492,lining)
    elif dept == 1:
        if seat == 0:
            pencil_pot(a,x-.59,8.51,rail,True)
            cup(a,x+.53,8.57,WHITE)
        elif seat == 1:
            for i,col in enumerate(('b8554b','fdb64a','84bfa2','6286bb')):
                a.B(x-.623,8.262+i*.078,.854+i*.014,.332,.188,.028,col,.013,(0,0,-.12))
            a.plant(x+.571,8.591,TOP,.67)
        else:
            notebooks(a,x-.608,8.265,('3b7782','e99b57'))
            pencil_pot(a,x+.58,8.545,'499b9b',True)
    else:
        if seat == 0:
            a.books(x-.751,8.535,TOP,4)
            pencil_pot(a,x+.587,8.567,rail)
        elif seat == 1:
            cup(a,x-.604,8.247,lining)
            notebooks(a,x+.59,8.53,('a56056','50799b','d79957'))
        else:
            notebooks(a,x-.606,8.397,('598785','e58260'))
            a.plant(x+.576,8.539,TOP,.748)


def desks(a):
    for dept, center in enumerate(PODS):
        fabric,rail,lining,rug,binding = PALETTES[dept]
        a.group('Seats%d' % dept)
        a.B(center,7.78,.015,5.59,2.56,.03,binding,.013)
        a.B(center,7.78,.031,5.451,2.423,.012,rug,.005)
        for dx in (-1.83,0,1.83):
            chair(a,center+dx,fabric,rail)
        a.group('Desks%d' % dept)
        bench(a,center,rail,lining)
        for seat,dx in enumerate((-1.83,0,1.83)):
            x = center+dx
            laptop = seat == 1 or (dept,seat) in ((0,2),(2,0))
            computer(a,x,rail,lining,laptop)
            props(a,dept,seat,x,rail,lining)
