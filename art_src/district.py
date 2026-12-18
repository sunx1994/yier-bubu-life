"""Town extension. Invoke street.py with -- --district [--west]. All positions in projected px."""
from math import pi,cos,sin
def build(b):
    box,rod,oval,cyl,ring,label,group,pot,lamp,choose=[getattr(b,s) for s in ('box','rod','oval','cyl','ring','label','group','pot','lamp','choose')]
    west=b.west
    tea,ink,ivory,rust,gold,white='368987','284e60','ffedc6','cd684b','ffbb50','fff7e3'
    grass=['7aac58','9ec856','449459','73b25b']
    rand=b.rng.uniform
    sc=b.sc
    width=2560 if west else 2880
    group('10   Market Street / lane')
    if not west:
        box(2785,125,7,610,280,125,'d69f72',4)
        box(2785,125,130,618,283,12,'ffdda2',4)
        box(2716,586,6,332,226,3.15,'a6c575',1)
        box(2740,412,-.2,375,130,.36,'999dab',0)
        for y in [409,415]: box(2757,y,0,345,3,.43,'f4d274',.16)
        for y in [350,475]: box(2750,y,6,385,5,3.4,ivory)
        for yy in range(282,345,16):
            for xx in range(2580,2901,40): box(xx,yy,7,39,15,1.4,'eedfd1',.5)
    # upper and lower continuations of each of the two 33 degree junctions
    box(width/2,200,-55,width+300,3910,54,'858c9c',0)
    box(width/2,-662,.1,width+420,724,7.14,'dccfb9',2)
    for yy in [-363,-374,-660,-670]:
        box(width/2,yy,6,width+250,5,1.3,ivory,1)
    for x in range(-5,width+60,73):
        for i in range(5):
            box(x+(i%2)*37,-406-54*i,6,72,53,1.7,choose('f7dfbf','ebd2b1','efd3b4','f4d8b7','f2dab9'),.7)
    for xx in [1102,1458]:
        box(xx,-129,.06,62,401,7,'d8cabb',1)
        for i in range(21):
            box(xx,-313+i*16,7,56,15,1,choose('f6e7d2','f5e0d1','efdfd3'),.65)
        for off in [-25,25]:box(xx+off,-118,7,6,418,2,white)
    for i in range(4):box(1280,-266+70*i,0,5,36,.4,white)
    for i in range(9):box(1168+i*28,-281,.1,16,30,.4,white)
    # roof edging and skylights on existing buildings
    for x,w,h in [(371,426,258 if west else 363),(2154,554,358),(6,290,360),(2586,272,360)]:
        if x==2586:continue
        box(x,138,h-3,w+7,286,12,ivory,4)
        box(x,138,h+8,w-14,263,4,'c1987e',3)
        for i in [-1,1]:
            box(x+i*w*.22,183,h+10,75,58,15,'96867e',4)
            box(x+i*w*.22,183,h+24,64,49,7,'abb8ba',3)
            box(x+i*w*.22,183,h+31,58,43,2,'7798a3')
    for x in [55,382,917,1610,2070,2380,2680]:
        if x<width-20:
            lamp(x,-688,1 if x%2 else -1)
    def tree(x,y,r,autumn=False):
        cyl(x,y,7,13*r,77*r,'925739',.69)
        cols=['de7c3f','f89b4c','f2c357'] if autumn else ['4c9461','80b656','aac859']
        for i in range(3):
            for j in range(6):
                a=j*1.047+i
                oval(x+cos(a)*(29-i*7)*r,y+sin(a)*(16-i*4)*r,(71+28*i)*r,(60-i*6)*r,(39-i*4)*r,58*r,cols[i])
        oval(x,y,137*r,49*r,24*r,40*r,cols[-1])
    def shop(x,w,theme,n):
        wall,accent,canopy,bg=theme
        y=-776
        h=350 if n%2 else 304
        box(x,y-150,5,w,300,h,wall,7)
        box(x,y-144,h,w+8,314,16,bg,3)
        box(x,y-140,h+15,w-16,270,9,accent,3)
        for side in [-1,1]:
            for k in [-1,1]:
                u=x+side*w*.249+k*w*.105
                box(u,y,h-100,w*.157,8,83,accent,4)
                box(u,y+4,h-94,w*.14,4,72,'75b5c5',2)
                for xb in [0,-14]:
                    box(u+xb,y+6,h-86,6 if xb else 12,.8,52,'acdfe9',.2).rotation_euler.y=.42
                box(u,y+7,h-104,w*.17,13,9,bg)
            u=x+side*w*.278
            ww=w*.307
            box(u,y,15,ww+14,14,127,accent,6)
            box(u,y+6,24,ww,7,112,'386071',3)
            for j in range(2):
                box(u,y+10,30+j*41,ww,8,6,'d6a36d')
                for k in range(7):
                    dx=u+(k-3)*ww/8
                    col=choose(white,gold,rust,'80bb9d','f49d95','da8045','88bdd1')
                    if n in [1,2,5]:
                        box(dx,y+11,36+j*41,ww/9,6,rand(15,33),col,1)
                        box(dx,y+14,44+j*41,ww/10,.8,2,ivory)
                    else:
                        oval(dx,y+12,45+j*41,ww/8,10,20,col)
            for k in [-1,1]:box(u+ww*k*.27,y+16,21,4,5,115,accent)
        box(x,y+4,8,97,9,128,accent,4)
        box(x,y+9,14,81,5,115,'83baca',3)
        for i in [-1,0,1]:box(x+i*17,y+12,38,7,.6,69,'add7db',.2).rotation_euler.y=.45
        box(x+29,y+14,55,6,5,28,gold)
        box(x,y+22,6,112,24,6,bg,3)
        box(x,y+12,148,w-23,18,54,accent,6)
        name=(['BAKERY','ART CLUB','CINEMA','TOYS','ICE CREAM','GARDEN'] if west else ['RECORDS','LIBRARY','CINEMA','BREAD','ICE CREAM','STUDIO'])[n]
        label(x,y+22,175,33,name,bg)
        for j in range(16):
            u=x+(j-7.5)*(w-20)/16
            col=canopy if j%2 else bg
            box(u,y+25,128,(w-20)/16,40,9,col,3).rotation_euler.x=.32
            box(u,y+44,109,(w-20)/16,9,17,col,3)
        for s in [-1,1]: pot(x+s*(w*.5-32),y+37,1.03)
        if n==2:
            for s in [-1,1]:
                for i in range(13):
                    oval(x+(i-6)*(w-48)/12,y+22,175+s*21,6,4,6,'ffce59')
        elif n==0:
            for r,col in [(29,ink),(21,'377b8f'),(10,gold)]:
                b.rod((x,y+10,h-65),(x,y+14+10/r,h-65),r,col)
    themes=[('e59779','9c4946','e97269',white),('88aba9','315866','69a29d',ivory),('ecb469','994746','e88452','ffefc6'),('f3cf96','ab5d3d','ea9547',ivory),('d8aac3','934465','ee829b',white),('92c6a4','346559','6abe83',white)]
    for n,(x,w) in enumerate([(234,460),(715,474),(1829,471),(2326,510),(2760,350)]):
        if x<width:shop(x,w,themes[(n+int(west)*2)%6],n)
    # Park-like station forecourt. Station portals are independent foreground assets.
    box(1276,-997,4,650,520,8,'96c075',4)
    for j in range(12):
        x=982+52*j
        box(x,-1016,10,52,52,55,'579865',12)
        for i in (-1,1): oval(x+i*10,-1016,59,41,38,38,'7eae55')
    for x in [1014,1080,1496,1548]:
        tree(x,-785,1.45,x<1080)
    for x in range(40,width,195):
        if abs(x-1280)>207:
            pot(x,-331,1.27)
    for x in [1052,1500]:
        if not west: lamp(x,-254,1)
    group('11   Riverside gardens')
    # The south walk is a pedestrian promenade, with lamps at either end.
    for x in [1032,1531]:lamp(x,868,-1 if x>1280 else 1)
    for x in [585,887,1635,2138,2498]:
        for xx in [-53,53]:
            for yy in [-13,13]:box(x+xx,862+yy,8,8,9,33,ink,3)
            box(x+xx,849,10,6,8,63,ink,2)
        for zz in [42,56,70]: box(x,846,zz,141,8,11,'bd7343',2)
        for yy in [853,864,875]:box(x,yy,35,143,10,7,'dd9455',2)

    box(width/2,1031,1,width+340,676,5.3,'a6c575',.2)
    for x in (1280,):
        box(x,672,2,300,405,5.5,'818da0',1)
        for i in range(5):box(x,567+i*63,7.6,5,32,.6,white)
        for i in range(10):box(1154+28*i,830,1.3,16,44,.6,white)
        for xx in [1098,1462]:
            box(xx,784,5,64,208,3,'eddfcc',1)
    for y,d,col in [(995,236,'f9e6c7'),(996,195,'dfb48b'),(1260,209,'f3e2c7')]:
        box(width/2,y,7.1+y*.001,width+500,d,1,col,.44)
    for j in range(6):
        for x in range(-86,width+113,120):
            box(x+(j%2)*60,915+32*j,10,119.4,31,1.5,choose('e3b48b','eac29a','eac39b','e4b48b'),.65)
    for x in range(-19,width+137,122):
        box(x,1346,11,121,27,5,ivory,2)
        for z in [29,42]:box(x,1351,z,121,4,4,'f5d89c')
        cyl(x+61,1351,14,6,40,'886044')
        oval(x+61,1351,55,16,9,9,'e6bb75')
    for x in [120,698,1272,1729,2332,2760]:
        if x>width-40: continue
        box(x,1130,8,260,41,15,'bd764b',7)
        box(x,1130,22,254,35,9,'719245',5)
        for i in range(50):
            u=x+rand(-124,124);v=1130+rand(-13,13)
            oval(u,v,32,23,16,18,choose(*grass))
            oval(u,v,44,12,8,10,choose('fb9979','fff3b2',white,'ffd449'))
        tree(x+72,1133,.81,x%2==0)
        lamp(x-95,1140,1)
    for x in [82,480,790,980,1560,2110,2480,2785]:
        if x>width-45: continue
        tree(x,802,.87 if x%3 else 1.25,x%4==0)
    for j in range(185):
        x=rand(30,width-30);y=rand(702,870)
        if abs(x-1280)>245:
            oval(x,y,8,rand(5,18),4,1,choose('b2d289','c6d86e','d6e890'))
    def cart(x,y,col,fruit):
        for side in [-1,1]:
            ring(x+side*74,y+20,33,21,6,ink,True)
            ring(x+side*74,y+20,33,12,5,gold,True)
            cyl(x+side*88,y,19,5,151,'905732')
        box(x,y,36,201,67,44,col,6)
        box(x,y,75,212,72,10,'e7b574',4)
        for k in [-1,0,1]:
            box(x+k*62,y,83,60,41,10,'a96340',3)
            for i in range(10):
                oval(x+k*62+rand(-19,19),y+rand(-14,14),97+rand(0,9),16,10,17,choose(*fruit))
        for i in range(10):
            xx=x-99+i*22
            shade=ivory if i%2 else col
            box(xx,y,154,22,96,9,shade,2).rotation_euler.x=.22
            box(xx,y+49,127,22,6,16,shade,4)
        box(x,y+36,45,110,6,23,ivory,4)
        label(x,y+40,56,15,'FRESH',ink)
    cart(345,826,'df7855',['ce533a','ffbf39','ffa954'])
    if west:cart(1870,820,'478b85',['79c562','db8594','ffc963'])
    # Sculpted river and ducks
    group('12   Willow River')
    box(width/2,1630,-8,width+310,577,10,'65bdc4',1)
    box(width/2,1366,-1,width+310,16,10,'ab835e',3)
    for i in range(149):
        x=rand(-10,width);y=rand(1378,1770)
        oval(x,y,3,rand(16,65),rand(1.5,5.7),1,choose('8fd6d3','b7e9e1','75c9ce'))
    for j in range(5):
        xx=250+541*j
        for i in range(3):
            x=xx+57*i;y=rand(1450,1567)
            oval(x,y,5,69,18,2,'b8ebe3')
            oval(x,y,12,39,19,24,white if not i else 'ffdf87')
            oval(x-12,y,27,22,14,23,white if not i else gold)
            oval(x-24,y+2,23,15,9,7,'ee803c')
            oval(x-15,y+6,30,3,3,4,ink)
    for x,y in [(0,-495),(0,1175)]:
        b.lamp_sky('Fill',(x,(360-y)*b.Y,15),790,(1,.91,.8),17)
    sc.camera.data.ortho_scale=max(width,2970)/100
    sc.camera.location+=b.p(width/2,245,0)
    sc.render.resolution_x=width
    sc.render.resolution_y=2970
    sc.cycles.samples=6
    sc.cycles.max_bounces=2
    sc.render.resolution_percentage=100
    tag='west' if west else 'east'
    sc.render.filepath=str(b.root/'assets/city'/('district_'+tag+'.png'))
    return 'district_'+tag+'.blend'
