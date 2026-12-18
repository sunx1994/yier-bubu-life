"""Furnish the conference and director rooms for the shared office floor.

Coordinates are in plan units. Group names correspond to the foreground masks.
The rear conference chairs and executive chair stay behind their occupants.
"""
from math import sin, cos, pi, radians

INK = '314052'
IVORY = 'fff5df'
BRASS = 'e4ac57'
DARK = '264855'
TEAL = '478e90'
CORAL = 'e47b59'
WALNUT = '925438'


def _coffee(a, x, y, z, color=IVORY):
    a.T(x, y, z+.012, .155, .024, color)
    a.T(x, y, z+.106, .103, .174, color)
    a.T(x, y, z+.194, .086, .008, '663a29')
    a.S(x+.108, y, z+.115, .055, .03, .05, color)


def _folder(a, x, y, z, color):
    a.B(x, y, z+.021, .43, .34, .042, color, .015)
    a.B(x, y, z+.055, .419, .303, .037, IVORY, .009)
    a.B(x, y, z+.08, .436, .34, .022, color, .008)
    a.B(x+.08, y-.061, z+.095, .16, .055, .008, IVORY, .002)
    a.B(x-.15, y, z+.095, .021, .336, .008, DARK, .003)


def _clock(a, x, z, radius):
    a.T(x, .146, z, radius, .134, WALNUT, 10, (pi/2, 0, 0))
    a.T(x, .222, z, radius-.043, .026, IVORY, 10, (pi/2, 0, 0))
    for j in range(12):
        theta = 2*pi*j/12
        a.S(x+(radius-.087)*sin(theta), .243, z+(radius-.087)*cos(theta), .017, .01, .017, INK)
    for angle, length in [(-60, .52), (27, .69)]:
        theta = radians(angle)
        a.R((x,.247,z), (x+radius*length*sin(theta),.247,z+radius*length*cos(theta)), .019, INK)
    a.S(x, .26, z, .037, .026, .037, CORAL)


def _display(a):
    # Oak acoustic slats behind a wall display. The chart is raised geometry.
    x, z = 2.43, 1.66
    a.B(x, .055, 1.36, 4.19, .09, 2.56, 'b48358')
    for i in range(24):
        a.B(x-1.99+i*.173, .109, 1.36, .116, .048, 2.57, 'd8a779', .018)
    a.B(x, .176, z, 3.51, .129, 1.831, INK, .059)
    a.B(x, .244, z, 3.36, .038, 1.667, 'e6f4e8', .018)
    a.B(x-.95, .273, z+.606, 1.016, .019, .087, DARK, .003)
    a.B(x-.254, .273, z+.606, .264, .019, .087, '8abcae', .003)
    # Baseline and quarterly groups.
    a.B(x-.49, .273, z-.536, 1.977, .022, .04, '7b999a', .004)
    nodes = []
    for i, height in enumerate([.28,.43,.35,.59,.72]):
        bx = x-1.295+i*.39
        a.B(bx, .275, z-.51+height/2, .235, .023, height, ('83c3bc','459796')[i%2], .011)
        nodes.append((bx, .32, z-.38+height))
    for p, q in zip(nodes, nodes[1:]):
        a.R(p, q, .026, CORAL)
    for p in nodes:
        a.S(*p, .05, .025, .05, 'd7624d')
    # Three-colour ring and legend.
    for j in range(32):
        ang, nex = j*pi/16, (j+1)*pi/16
        def at(t):
            return (x+1.021+.306*sin(t), .286, z+.12+.306*cos(t))
        a.R(at(ang), at(nex), .078, TEAL if j<16 else (CORAL if j<23 else BRASS))
    for j, color in enumerate([TEAL, CORAL, BRASS]):
        a.B(x+.726+j*.299, .285, z-.46, .192, .038, .08, color, .01)
    a.B(x, .24, z-.978, .813, .163, .117, INK, .035)
    a.T(x, .339, z-.978, .045, .035, '84c3c2', 10, (pi/2, 0, 0))


def _visitor_chair(a, x, y, face, cloth):
    # face=1 looks towards the camera. A soft seat in a bent plywood shell.
    for side in [-1, 1]:
        for fy in [-1, 1]:
            a.R((x+side*.206,y+fy*.175,.482), (x+side*.316,y+fy*.246,.038), .039, WALNUT)
    a.B(x, y, .491, .722, .696, .115, 'be8758', .055)
    a.B(x, y, .583, .739, .669, .14, cloth, .068)
    a.B(x, y-face*.291, .802, .755, .145, .673, cloth, .07, (-face*.115,0,0))
    a.B(x, y-face*.282, 1.085, .73, .175, .175, cloth, .077)


def _oval(a, x, y, z, length, width, thick, color):
    # Rounded ends on a straight central section.
    for side in [-1,1]:
        a.T(x+side*length*.5, y, z, width*.5, thick, color)
    a.B(x,y,z,length,width,thick-.001,color,0)


def meeting(a):
    a.group('Conference')
    _display(a)
    _clock(a, 5.07, 1.976, .34)
    a.plant(5.06, .688, .008, 1.82)
    a.B(2.4, 2.37, .021, 4.286, 3.162, .031, '739e9e', .014)
    a.B(2.4, 2.37, .042, 4.192, 3.067, .016, '9ac4bf', .007)
    chairs = [1.205,2.4,3.595]
    for x in chairs:
        _visitor_chair(a, x, 1.427, 1, TEAL)
    a.group('MeetingTable')
    for i, x in enumerate(chairs):
        _visitor_chair(a, x, 3.345, -1, '619e9d' if i!=1 else '508c93')
    for x in [1.258,3.542]:
        a.T(x, 2.39, .115, .38, .133, '956345')
        a.T(x, 2.39, .483, .257, .643, 'bf8251', 9)
    _oval(a,2.4,2.39,.859,2.274,1.364,.159,'b57542')
    _oval(a,2.4,2.39,.938,2.28,1.375,.062,'edc797')
    # Speakerphone, agenda packs and fresh coffee.
    a.T(2.4,2.39,1.019,.184,.099,INK)
    a.T(2.4,2.39,1.075,.116,.021,'62b6a8')
    a.T(2.4,2.39,1.086,.073,.018,DARK)
    _folder(a,1.259,2.175,.969,'3a7a82')
    _folder(a,3.337,2.581,.969,'c26948')
    _coffee(a,1.656,2.6,.969)
    _coffee(a,3.766,2.44,.969,'fce5c6')
    for x,y in [(2.36,1.945),(1.124,2.627),(3.197,2.031)]:
        a.B(x,y,.981,.384,.245,.022,IVORY,.006)
        for k in range(2):
            a.B(x-.027,y-.071+k*.067,.996,.217-.06*k,.025,.009,'85a5ab',.001)
        a.R((x+.244,y-.124,.986),(x+.273,y+.112,.986),.019,INK)
    # An open notebook computer facing the front row.
    a.B(2.469,2.839,.996,.655,.367,.053,'617789')
    a.B(2.469,2.674,1.177,.654,.046,.387,INK,.021,(.125,0,0))
    a.B(2.469,2.699,1.18,.578,.018,.314,'45758a',.008,(.125,0,0))
    for j in range(3):
        a.B(2.429,2.702+j*.01,1.258-.072*j,.388-.069*j,.018,.025,BRASS if j==0 else 'abdfd5',.004)


def _skyline(a, x):
    # Glazed city view with Venetian shade and brass pull.
    a.B(x,.052,1.482,2.76,.118,1.976,'bde2ff')
    for j, height in enumerate([.66,.935,.517,.425,.795,1.114,.566]):
        dx=x-1.107+j*.366
        a.B(dx,.13,.52+height/2,.359,.097,height,'8eb8ce' if j%2 else 'b4cbd6')
        for n in range(int(height/.2)-1):
            a.B(dx,.192,.68+n*.184,.22,.035,.061,'dcefff',.007)
    for offset in [-1.36,-.468,.468,1.36]:
        a.B(x+offset,.225,1.48,.089,.105,2.026,IVORY,.017)
    for z in [.503,2.475]:
        a.B(x,.231,z,2.91,.258,.112,IVORY,.029)
    for i in range(4):
        a.B(x,.267,2.379-.073*i,2.78,.132,.063,'e4c599',.015,(.35,0,0))
    a.R((x-1.275,.361,2.378),(x-1.275,.361,1.531),.012,WALNUT)
    a.S(x-1.275,.361,1.53,.049,.038,.059,BRASS)


def _library(a, x):
    a.B(x,.342,1.212,1.364,.593,2.415,'9a6246',.041)
    a.B(x,.591,1.584,1.21,.148,1.54,'60402f',.021)
    for z in [.745,1.314,1.862,2.382]:
        a.B(x,.624,z,1.384,.314,.079,'c28a59',.022)
    for s in [-1,1]:
        a.B(x+s*.298,.649,.396,.575,.082,.575,'b37a51',.025)
        a.S(x+s*.108,.711,.463,.041,.036,.044,BRASS)
    a.books(x-.494,.65,.789,7)
    a.books(x-.18,.65,1.357,7)
    for j in range(3):
        a.B(x-.41,.671,1.396+j*.084,.353,.228,.074,('d78046',IVORY,'529c91')[j],.013)
    # Framed award and cup on the top shelf.
    a.B(x-.31,.66,2.104,.408,.095,.393,BRASS,.023)
    a.B(x-.31,.717,2.104,.33,.022,.318,IVORY,.009)
    a.S(x-.31,.736,2.124,.073,.016,.083,'bc6141')
    a.T(x+.291,.663,1.939,.125,.07,DARK)
    a.T(x+.291,.663,2.034,.045,.158,BRASS)
    a.T(x+.291,.663,2.179,.099,.179,BRASS,16)
    for s in [-1,1]:
        a.S(x+.291+s*.143,.663,2.207,.062,.037,.071,BRASS)


def _bank_lamp(a, x, y, z):
    a.T(x,y,z+.044,.168,.088,'ae7433',7)
    a.T(x,y,z+.28,.039,.468,BRASS)
    a.R((x,y,z+.47),(x,y+.122,z+.625),.029,BRASS)
    a.S(x,y+.122,z+.597,.289,.171,.151,'24675e')
    a.S(x,y+.12,z+.527,.253,.134,.088,'ffdc90')


def director(a):
    a.group('Director')
    a.B(17.472,2.375,.015,4.164,3.408,.03,'2e5658',.014)
    a.B(17.472,2.375,.035,4.019,3.254,.016,'d5ad70',.007)
    a.B(17.472,2.375,.052,3.948,3.184,.022,'487879',.01)
    _skyline(a, 17.014)
    _library(a, 19.126)
    a.frames(15.024,.114,1.823,.86,1.065,'5f9c9d')
    a.plant(14.92,.752,.007,1.724)
    # Burgundy leather executive swivel chair behind the sprite.
    x,y = 17.48,1.318
    for j in range(5):
        ang=2*pi*j/5
        u,v=x+.423*cos(ang),y+.423*sin(ang)
        a.R((x,y,.208),(u,v,.093),.04,INK)
        a.S(u,v,.099,.058,.067,.06,INK)
    a.T(x,y,.375,.083,.398,BRASS)
    a.B(x,y,.589,1.005,.877,.247,'874831',.12)
    a.B(x,y-.423,1.062,1.137,.283,1.366,'794433',.13,(-.084,0,0))
    for j in range(3):
        a.B(x,y-.274,1.004+j*.236,1.021,.19,.222,'a05d3d',.089)
    for s in [-1,1]:
        a.B(x+s*.49,y,.821,.147,.592,.139,'75452e',.057)
    a.group('DirectorDesk')
    # Double-pedestal walnut desk with a brass reveal.
    x,y = 17.55,2.37
    a.B(x,y,.574,3.154,1.024,.704,'804933',.049)
    a.B(x,y,.844,3.406,1.144,.062,BRASS,.025)
    a.B(x,y,.955,3.46,1.17,.17,'ae7350',.072)
    for s in [-1,1]:
        a.B(x+s*1.225,y,.483,.724,1.077,.902,'90583e',.054)
        for j in range(3):
            a.B(x+s*1.225,y+.548,.238+j*.235,.624,.044,.211,'ac7048',.017)
            a.B(x+s*1.225,y+.583,.238+j*.235,.191,.035,.035,BRASS,.012)
    a.B(x,2.91,.549,1.718,.054,.485,'356461',.023)
    a.B(x,2.947,.556,.486,.02,.045,BRASS,.007)
    a.B(x,2.314,1.054,1.844,.782,.028,'345756',.014)
    _bank_lamp(a,16.248,2.436,1.041)
    _folder(a,16.939,2.52,1.068,'be673e')
    _coffee(a,18.733,2.565,1.04,IVORY)
    # Laptop at the right edge of the writing pad so the boss remains visible.
    a.B(17.968,2.277,1.102,.81,.518,.059,'435060')
    a.B(17.968,2.525,1.344,.837,.055,.54,'364454',.026,(-.163,0,0))
    a.S(17.968,2.555,1.349,.067,.019,.065,'e8dac8')
    a.B(17.356,2.426,1.084,.309,.44,.031,IVORY,.01)
    a.R((17.428,2.233,1.118),(17.462,2.573,1.118),.022,INK)
    a.T(18.846,2.028,1.173,.094,.262,DARK)
    for j in range(3):
        a.R((18.84,2.03,1.223),(18.766+j*.087,2.03,1.417+j*.039),.018,[CORAL,BRASS,IVORY][j])
