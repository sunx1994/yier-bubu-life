from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
from mathutils.bvhtree import BVHTree
graph=bpy.context.evaluated_depsgraph_get()
for o in O['Panda'].children_recursive:
    if not o.hide_render and o.type in ('MESH','CURVE'):o.material_slots[0].link='DATA'
head=O['Creamy cheeks']
surf=BVHTree.FromObject(head,graph)
def yface(x,z):
    return surf.ray_cast((x,-2,z),(0,1,0))[0].y
def mat(col,name,rough=.66,sp=.16):
    m=M.new(name)
    m.use_nodes=True
    m.diffuse_color=rgb(col)
    b=m.node_tree.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value=m.diffuse_color
    b.inputs['Roughness'].default_value=rough
    b.inputs['Specular IOR Level'].default_value=sp
    return m
# Set the flowers against the changed pant leg surface.
for i in (-1,1):
    for ob in (O['Leg '+str(i)],O['Sleeve '+str(i)]):
        patch=next(o for o in ob.children if o.name.startswith(('Trouser','Short sleeve')))
        tree=BVHTree.FromObject(patch,graph)
        for f in ob.children:
            if f.name.startswith('Daisy'):
                p,n,index,_=tree.find_nearest(f.location-patch.location)
                f.location=patch.location+p+n*.002
                f.scale*=.98
                f.scale.y*=.63
                f.rotation_euler=n.to_track_quat('-Y','Z').to_euler()
    # Seat the piped collar in its cloth, keeping an exposed rounded edge.
    col=next(o for o in O['Suit'].children if o.type=='MESH' and o.name.startswith('Collar') and o.location.x*i>0)
    line=next(o for o in O['Suit'].children if o.name.startswith('Collar edge') and o.data.splines[0].bezier_points[0].co.x*i>0)
    matrix=col.matrix_local.copy()
    tree=BVHTree.FromPolygons([matrix@p.co for p in col.data.vertices],[p.vertices[:] for p in col.data.polygons])
    sp=line.data.splines[0]
    sp.bezier_points.add(4)
    for pt,(x,z) in zip(sp.bezier_points,[(.014,.229),(.045,.181),(.083,.147),(.13,.135),(.18,.139),(.223,.158),(.256,.192),(.279,.247)]):
        p,n,_,_=tree.find_nearest((i*x,-.445,z))
        pt.co=p+n*.002
        pt.handle_left_type=pt.handle_right_type='AUTO'
    line.data.bevel_depth=.0105
# Flattened inset felt ovals. Project each vertex against the sculpt rather than a flat decal.
def inset(o,cx,cz,width,height,depth,lift,tilt=0,lip=0):
    rx=max(v.co.x for v in o.data.vertices)
    ry=max(v.co.y for v in o.data.vertices)
    rz=max(v.co.z for v in o.data.vertices)
    o.rotation_euler=(0,0,0)
    o.location=(cx,yface(cx,cz),cz)
    for p in o.data.vertices:
        u,v,w=p.co.x/rx,p.co.y/ry,p.co.z/rz
        x=width*u*(1+lip*w);z=height*w+tilt*u
        y=yface(cx+x,cz+z)-o.location.y+v*depth-lift
        p.co=(x,y,z)
    o.data.update()
    md=o.modifiers.new('Soft welt','SUBSURF');md.levels=md.render_levels=1
eye=mat('281915','Mocha • bead',.42,.235)
dot=mat('f9e5c9','Catchlight • pearl',.29,.25)
ink=mat('2e1916','Embroidery • cocoa',.73,.12)
pink=mat('ec8390','Berry • velvet',.77)
for o in O['Awake'].children:
    i=1 if o.location.x>0 else -1
    x,z=i*.516,-.234
    inset(o,x,z,.106,.112,.015,.003,.005*i)
    o.data.materials[0]=eye
    h=o.children[0];h.location=(-.033,yface(x-.033,z+.041)-o.location.y-.0167,.041)
    h.scale=(.755,.60,.755);h.data.materials[0]=dot
    h.rotation_euler.z=.39*i
for o in O['Smile'].children:
    o.data.materials[0]=ink
    if o.type=='CURVE':
        sp=o.data.splines[0];i=1 if sp.bezier_points[-1].co.x>0 else -1
        sp.bezier_points.add(2)
        for pt,(x,z,r) in zip(sp.bezier_points,[(0,-.227,.6),(.007,-.249,1.05),(.035,-.276,1.04),(.081,-.286,1.02),(.121,-.273,1),(.143,-.244,.97),(.146,-.228,.63)]):
            pt.co=(i*x,yface(i*x,z)-.007,z)
            pt.handle_left_type=pt.handle_right_type='AUTO'
            pt.radius=r
        o.data.bevel_depth=.0139
        o.data.use_fill_caps=True
    elif o.name=='Mouth':
        inset(o,0,-.326,.066,.068,.008,.0035,lip=.19)
    elif o.name=='Tongue':
        inset(o,0,-.345,.049,.036,.005,.012)
        o.data.materials[0]=pink
# Replace spherical blush falloff by a softly feathered patch wrapped over each cheek.
m=M['Peach & cream'];nt=m.node_tree;link=nt.links.new
bs=nt.nodes.get('Principled BSDF')
for n in list(nt.nodes):
    if n.type not in ('BSDF_PRINCIPLED','OUTPUT_MATERIAL','TEX_NOISE','BUMP'):nt.nodes.remove(n)
def blush(nt,col):
    l=nt.links.new
    tex=node(nt,'TexCoord',-1720,580)
    split=node(nt,'SeparateXYZ',-1520,580);l(tex.outputs['Object'],split.inputs[0])
    x=node(nt,'Math',-1320,610);x.operation='ABSOLUTE';l(split.outputs[0],x.inputs[0])
    vec=node(nt,'CombineXYZ',-1110,565);l(x.outputs[0],vec.inputs[0]);l(split.outputs[1],vec.inputs[1]);l(split.outputs[2],vec.inputs[2])
    delta=node(nt,'VectorMath',-915,570);delta.operation='SUBTRACT'
    delta.inputs[1].default_value=(.811,yface(.811,-.467),-.467);l(vec.outputs[0],delta.inputs[0])
    mul=node(nt,'VectorMath',-723,570);mul.operation='MULTIPLY';mul.inputs[1].default_value=(3.53,2.22,4.11);l(delta.outputs[0],mul.inputs[0])
    r=node(nt,'VectorMath',-535,570);r.operation='LENGTH';l(mul.outputs[0],r.inputs[0])
    cream=node(nt,'ValToRGB',-350,570);cream.name='Peach • gradient'
    cr=cream.color_ramp;cr.interpolation='EASE';cr.elements[0].color=rgb('f79282');cr.elements[0].position=.54
    cr.elements[1].color=rgb(col);cr.elements[1].position=.993
    l(r.outputs['Value'],cream.inputs[0]);return cream.outputs[0]
link(blush(nt,'fff8ed'),bs.inputs['Base Color'])
print('mouth',yface(0,-.306),'cheek y',yface(.811,-.467))
bpy.context.view_layer.update()
save('work/05_face.blend')
render('05_face',18)
