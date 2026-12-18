"""Single-wall miniature kitchen. Coordinates match the home floor plan.
Hide the 'Fridge door' collection to expose shelves and food. The hinge is
on the left at (0.18, -0.84) and the handle is on the right.
"""
from math import pi


def furnish(b):
    box, ball, tube, rod = b.box, b.ball, b.tube, b.rod
    cream, white, milk = 'fff1d5', 'fffaf0', 'f6f1db'
    mint, leaf, sea = '8ecab6', '528f83', '366960'
    oak, wood, brass = 'e7b880', 'ad734b', 'd79b48'
    iron, charcoal, silver = '3d5660', '2b3741', 'b2c6c5'
    red, yolk = 'dc5941', 'f6b439'
    front = (pi/2, 0, 0)

    def jar(x, y, base, color, h=.23):
        tube(x, y, base+h/2, .099, h, color)
        tube(x, y, base+h+.017, .109, .04, wood)
        box(x, y-.099, base+h*.55, .115, .012, .068, white, .005)

    # The fridge cavity is real geometry, not a white panel behind the door.
    b.newgroup('Kitchen')
    box(.75, -.43, .088, 1.02, .69, .155, sea, .05)
    box(.75, -.135, 1.102, 1.14, .14, 1.965, mint, .065)
    box(.75, -.214, 1.11, 1.012, .03, 1.79, 'dcefff', .012)
    for x in (.233, 1.267):
        box(x, -.454, 1.10, .117, .755, 1.955, mint, .05)
    for z in (.18, 2.045):
        box(.75, -.45, z, 1.15, .765, .145, mint, .065)
    for z in (.264, .79, 1.34):
        box(.75, -.519, z, .95, .568, .054, white, .022)
        box(.75, -.802, z, .94, .035, .056, 'a2cdce', .015)
    box(.75, -.779, 1.958, .69, .078, .043, 'fff5ae', .019)
    # Three distinct shelves, visible from the high camera.
    for x, c, h in [(.446, 'eb9e4c', .26), (.705, 'c7634a', .21), (1.008, leaf, .30)]:
        jar(x, -.646, 1.368, c, h)
    box(.58, -.637, .875, .511, .303, .112, 'dfc8a1', .04)
    for x in (.422, .58, .738):
        for y in (-.55, -.706):
            ball(x, y, .944, .076, .075, .11, white)
    tube(1.016, -.62, .977, .114, .312, white)
    tube(1.016, -.62, 1.175, .114, .09, white, 5)
    tube(1.016, -.62, 1.232, .064, .047, '538db6')
    tube(1.016, -.62, .96, .116, .12, '80b0da')
    for x, c in [(.45, red), (.703, 'f59238'), (.979, '89b952')]:
        ball(x, -.619, .464, .132, .125, .126, c)
        ball(x+.037, -.619, .582, .064, .043, .024, '42794a', (0, -.33, 0))
    box(.75, -.773, .347, .917, .068, .155, cream, .025)

    b.newgroup('Fridge door')
    for z, h in ((.781, 1.323), (1.788, .65)):
        box(.75, -.858, z, 1.156, .177, h, 'b8dfc9', .085)
    for z, h in ((1.136, .37), (1.672, .223)):
        for end in (-1, 1):
            box(1.136, -.981, z+end*h*.45, .087, .109, .069, brass, .023)
        box(1.136, -1.026, z, .075, .071, h, white, .035)
    # Fridge magnets and the little pinned shopping list.
    box(.573, -.956, 1.092, .338, .023, .393, 'ffedb3', .011, (0, -.14, 0))
    for i in range(3):
        box(.56+.011*i, -.973, 1.135-.08*i, .21-.028*i, .012, .021, 'b98258', .003, (0, -.14, 0))
    ball(.558, -.979, 1.267, .058, .032, .058, red)
    ball(.51, -.961, 1.752, .104, .048, .101, red)
    ball(.561, -.97, 1.854, .066, .029, .031, leaf, (0, -.43, 0))
    tube(.839, -.966, 1.671, .077, .042, yolk, 10, front)
    box(.788, -.96, .355, .411, .024, .034, leaf, .012)

    b.newgroup('Kitchen counters')
    box(3.244, -.494, .101, 3.658, .732, .185, sea, .033)
    box(3.244, -.497, .531, 3.716, .85, .801, leaf, .038)
    for x in (1.705, 2.315, 2.925, 3.535):
        box(x, -.928, .531, .588, .102, .741, mint, .04)
        box(x, -.982, .513, .47, .019, .554, '9dd5bf', .009)
        ball(x+(.17 if x in (1.705, 2.925) else -.17), -1.015, .766, .042, .044, .042, brass)
    box(4.468, -.928, .528, 1.189, .116, .751, cream, .041)
    box(4.468, -.997, .439, .992, .047, .451, iron, .023)
    box(4.468, -1.026, .433, .834, .018, .294, charcoal, .008)
    box(4.468, -1.035, .656, .848, .064, .055, silver, .026)
    for x in (4.077, 4.34, 4.595, 4.858):
        tube(x, -1.018, .793, .063, .061, brass, 10, front)
    box(3.242, -.554, .953, 3.778, .997, .113, oak, .045)
    box(3.242, -.538, .893, 3.752, .961, .04, wood, .016)

    # Backsplash and framed little garden window above the sink.
    b.newgroup('Kitchen tiles and window')
    for col in range(8):
        for row in range(4):
            if col < 3 and row > 0:
                continue
            color = ('f6eacf', 'f4e3c6', 'fff3dd')[(col+row*2) % 3]
            box(1.615+.469*col, -.077, 1.177+.324*row, .457, .059, .314, color, .017)
    box(2.04, -.119, 1.812, 1.36, .068, .985, 'bde2ff', .016)
    ball(2.348, -.171, 2.029, .113, .014, .113, 'ffdd91')
    for x, z, c in [(1.602, 1.502, '82b980'), (1.923, 1.447, '4f9782'), (2.352, 1.521, '7bb07b')]:
        ball(x, -.159, z, .234, .01, .159, c)
    for x in (1.385, 2.046, 2.704):
        box(x, -.203, 1.814, .07, .099, .972, white, .016)
    box(2.042, -.207, 2.278, 1.425, .128, .1, oak, .026)
    box(2.042, -.223, 1.358, 1.426, .313, .084, white, .02)
    b.plant(2.51, -.241, 1.405, .64)

    b.newgroup('Kitchen worktop')
    box(1.973, -.623, 1.024, .969, .619, .053, white, .024)
    box(1.973, -.623, 1.052, .84, .501, .041, silver, .02)
    box(1.973, -.621, 1.074, .725, .401, .031, '679496', .015)
    tube(1.975, -.639, 1.093, .064, .009, iron)
    rod((1.89, -.282, 1.03), (1.89, -.282, 1.443), .037, iron)
    rod((1.89, -.282, 1.443), (1.89, -.535, 1.443), .037, iron)
    rod((1.89, -.535, 1.443), (1.89, -.535, 1.355), .037, iron)
    tube(2.114, -.265, 1.089, .057, .143, brass)
    # Clear cutting board is the landing place for the carried egg.
    box(3.07, -.681, 1.045, .845, .519, .069, wood, .034)
    box(3.07, -.681, 1.082, .792, .469, .023, 'f4cd92', .011)
    box(3.522, -.689, 1.054, .233, .147, .054, wood, .025)
    tube(3.565, -.69, 1.083, .039, .01, '75412a')
    # Little pepper mill and canister.
    tube(2.917, -.259, 1.132, .067, .25, wood, 7)
    ball(2.917, -.259, 1.276, .077, .077, .071, wood)
    jar(3.172, -.253, 1.012, cream, .175)
    box(3.343, -.206, 1.925, 1.039, .351, .079, wood, .024)
    for x, c in [(3.031, red), (3.328, cream), (3.621, sea)]:
        jar(x, -.229, 1.967, c, .224)
    rod((2.915, -.203, 1.795), (3.747, -.203, 1.795), .023, brass)
    for i, x in enumerate((3.039, 3.32, 3.611)):
        rod((x, -.215, 1.801), (x, -.215, 1.527), .027, wood)
        if i == 1:
            box(x, -.223, 1.463, .152, .044, .185, iron, .022)
        else:
            ball(x, -.223, 1.473, .077, .046, .112, iron if i == 0 else red)

    b.newgroup('Kitchen stove')
    box(4.433, -.563, 1.046, 1.158, .741, .067, charcoal, .033)
    tube(4.336, -.644, 1.089, .303, .031, silver)
    tube(4.336, -.644, 1.147, .272, .098, iron, 11)
    tube(4.336, -.644, 1.201, .255, .014, charcoal)
    rod((4.566, -.703, 1.142), (4.986, -.88, 1.245), .047, wood)
    tube(4.802, -.353, 1.1, .168, .042, silver)
    tube(4.802, -.353, 1.236, .17, .235, red, 9)
    tube(4.802, -.353, 1.364, .17, .044, red)
    ball(4.802, -.353, 1.414, .069, .069, .05, iron)
    # Shallow range hood leaves the pan visible from above.
    box(4.466, -.192, 2.159, .612, .241, .361, milk, .043)
    box(4.466, -.28, 1.957, 1.075, .44, .184, mint, .055)
    box(4.466, -.493, 1.927, 1.015, .044, .069, leaf, .017)
    for x in (4.706, 4.837):
        ball(x, -.516, 1.934, .032, .018, .028, brass)
