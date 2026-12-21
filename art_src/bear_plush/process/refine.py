from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
from mathutils.bvhtree import BVHTree
def g(x,r):return exp(-(x/r)**2)
head=O['Creamy cheeks']
for p in head.data.vertices:
    x,y,z=p.co
    lo=g(z+.426,.189)
    broad=g(z+.492,.29)
    side=g(abs(x)-.846,.30)
    front=max(0,-y)
    y+=side*front*(.086*lo-.074*broad)
    rear=(1+tanh(y*6))*.5
    x*=1+(.024*broad-.028*lo)*side-.013*lo*rear+.018*broad*g(abs(x)-.98,.22)
    y*=1+.017*broad+.013*rear*g(z+.27,.29)
    # Push the hidden lower jaw seam back so the two halves read as one volume.
    z-=.012*front*g(x,.31)*g(z+.77,.13)
    p.co=(x,y,z)
head.data.update()
for o in O['Head'].children:
    if o.name.startswith('Chocolate ear'):
        o.location.z-=.012
        o.rotation_euler.z*=.62
for o in O['Suit'].children:
    if o.name.startswith('Collar edge'):
        i=1 if o.data.splines[0].bezier_points[0].co.x>0 else -1
        for b,(x,y,z) in zip(o.data.splines[0].bezier_points,[(.014,-.437,.223),(.129,-.422,.138),(.235,-.411,.169),(.285,-.37,.278)]):b.co=(x*i,y,z)
        o.data.bevel_depth=.010
    elif o.name.startswith('Collar'):
        o.location.y=-.378
        o.scale=(1.0,1.0,1.04)
    elif o.name.startswith('Button edge'):
        o.data.bevel_depth=.0078
for i in (-1,1):
    leg=O['Leg '+str(i)]
    for ob in leg.children:
        if ob.name.startswith('Trouser'):
            for p in ob.data.vertices:
                x,y,z=p.co
                x-=i*.045*g(z-.068,.139)*(.65-.35*x*i/.201)
                p.co=(x,y,z)
            ob.data.update()
        if ob.name.startswith('Toe'):
            ob.location.z-=.005
        if ob.name.startswith('Sole'):
            for p in ob.data.vertices:
                x,y,z=p.co
                p.co.z+=i*x*.0045
            ob.data.update()
    arm=O['Sleeve '+str(i)]
    arm.rotation_euler.x=-.351
    for ob in arm.children:
        if ob.name.startswith('Paw'):
            for p in ob.data.vertices:
                x,y,z=p.co
                p.co.x*=1-.049*g(z+.058,.074)
                p.co.z-=.009*g(z+.134,.07)
            ob.data.update()
bpy.context.view_layer.update()
save('work/04_soft.blend')
render('04_soft',12)
