from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
from mathutils.bvhtree import BVHTree
import numpy as np
# Seat the small embroideries that moved into the wider sleeves.
for i in (-1,1):
    arm=O['Sleeve '+str(i)]
    sleeve=next(o for o in arm.children if o.name.startswith('Short sleeve'))
    tree=BVHTree.FromObject(sleeve,bpy.context.evaluated_depsgraph_get())
    for f in arm.children:
        if f.name.startswith('Daisy') and f.location.y<-.1:
            p,n,_,_=tree.find_nearest(f.location-sleeve.location)
            f.location=p+sleeve.location+n*.001
            f.rotation_euler=n.to_track_quat('-Y','Z').to_euler()
for name in ['Blue cotton','Peach & cream','Warm ivory velvet']:
    m=M[name];nt=m.node_tree
    ramp=next(n for n in nt.nodes if n.type=='VALTORGB' and n.name!='Peach • gradient')
    for pt in ramp.color_ramp.elements:
        pt.color=tuple((c-1)*.50+1 for c in pt.color)
s.render.hair_type='STRIP'
s.render.hair_subdiv=0
rng=np.random.default_rng(1345)
layer=bpy.data.collections.new('Pile • render | 短绒')
s.collection.children.link(layer)
def hairmat(name,base):
    m=M[base].copy()
    m.name=name;nt=m.node_tree;link=nt.links.new
    src=nt.nodes.get('Peach • gradient')
    for n in list(nt.nodes):
        if n.type in ('TEX_NOISE','BUMP','BSDF_PRINCIPLED','OUTPUT_MATERIAL','MIX_RGB') or (n.type=='VALTORGB' and n!=src):nt.nodes.remove(n)
    # Tangent-independent shading. Each curve carries its own interpolated root normal.
    a=node(nt,'Attribute',-675,0);a.attribute_name='nap_normal'
    transform=node(nt,'VectorTransform',-420,0);transform.vector_type='NORMAL'
    transform.convert_from='OBJECT';transform.convert_to='WORLD'
    link(a.outputs['Vector'],transform.inputs[0])
    hair=node(nt,'HairInfo',-610,333)
    dye=node(nt,'ValToRGB',-330,275);dye.name='Yarn • dye'
    ramp=dye.color_ramp
    ramp.elements[0].color=(.67,.63,.60,1);ramp.elements[1].color=(1.21,1.19,1.19,1)
    link(hair.outputs['Random'],dye.inputs[0])
    mix=node(nt,'MixRGB',38,555);mix.blend_type='MULTIPLY';mix.inputs[0].default_value=1
    if src:link(src.outputs[0],mix.inputs[1])
    else:mix.inputs[1].default_value=m.diffuse_color
    link(dye.outputs[0],mix.inputs[2])
    fur=node(nt,'BsdfDiffuse',302,400)
    fur.inputs['Roughness'].default_value=.58
    link(mix.outputs[0],fur.inputs[0]);link(transform.outputs[0],fur.inputs['Normal'])
    link(fur.outputs[0],node(nt,'OutputMaterial',555,390).inputs[0])
    return m
cream=hairmat('Nap • cream + peach','Peach & cream')
ivory=hairmat('Nap • ivory','Warm ivory velvet')
dark=hairmat('Nap • truffle','Cocoa felt')
rose=hairmat('Nap • powder pink','Rosewater')
def normalize(x):
    return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-10)
def gridnoise(coords,freq):
    # Coherent silk direction field sampled on a periodic vector lattice.
    grid=rng.normal(size=(32,32,32,3))
    t=coords*freq+13
    start=np.floor(t).astype(np.int32)
    f=t-start
    f=f*f*(3-2*f)
    out=np.zeros_like(coords)
    for d in np.ndindex(2,2,2):
        xyz=(start+d)%32
        out+=grid[xyz[:,0],xyz[:,1],xyz[:,2]]*np.prod(np.where(d,f,1-f),axis=1,keepdims=True)
    return out
def groom(o,count,ln,width,mat):
    mesh=o.data;mesh.calc_loop_triangles()
    V=np.empty((len(mesh.vertices),3),dtype=np.float32)
    vn=np.empty_like(V);idx=np.empty((len(mesh.loop_triangles),3),dtype=np.int32)
    mesh.vertices.foreach_get('co',V.ravel());mesh.vertices.foreach_get('normal',vn.ravel())
    mesh.loop_triangles.foreach_get('vertices',idx.ravel())
    tris=V[idx]
    area=np.linalg.norm(np.cross(tris[:,1]-tris[:,0],tris[:,2]-tris[:,0]),axis=1).astype(np.float64)
    selection=idx[rng.choice(len(area),size=count,p=area/area.sum())]
    u,v=rng.uniform(size=(2,count,1));u=np.sqrt(u)
    weights=np.stack((1-u,u*(1-v),u*v),axis=1)
    roots=np.sum(V[selection]*weights,axis=1)
    normal=normalize(np.sum(vn[selection]*weights,axis=1))
    x,y,z=roots.T
    a=gridnoise(roots,5.1);b=gridnoise(roots,21)
    random=rng.normal(size=normal.shape)
    comb=np.stack((.40*x+.10,.32*y,-.81+.28*z),axis=-1)
    flow=comb+a*.68+b*.60+random*.265
    flow-=normal*np.sum(normal*flow,axis=1,keepdims=True)
    tangent=normalize(flow)
    side=np.cross(normal,tangent)
    mask=np.ones(count)
    if mat==cream:
        de=np.sqrt(((np.abs(x)-.516)/.13)**2+((z+.234)/.14)**2)
        dm=np.sqrt((x/.185)**2+((z+.29)/.138)**2)
        cell=np.clip((np.minimum(de,dm)-.77)/.98,0,1)
        mask=np.where(y<-.42,.09+.91*cell**2*(3-2*cell),1)
    length=ln*np.clip(.99+.15*a[:,1]+.115*b[:,0]+.19*random[:,1],.46,1.77)*mask
    loft=(length*np.clip(.60+.215*b[:,1]+.13*random[:,2],.23,1.01))[:,None]
    drift=(length*np.clip(1+.15*random[:,0],.65,1.43))[:,None]
    curve=side*b[:,0:1]*drift*.18
    P=np.stack((roots-normal*.00115,roots+normal*loft*.77+tangent*drift*.42+curve*.21,roots+normal*loft+tangent*drift+curve),axis=1)
    radii=width*np.clip(.99+.19*random[:,2],.56,1.55)[:,None]*np.array([.98,.74,.095])
    data=bpy.data.hair_curves.new('Velour | '+o.name)
    data.add_curves([3]*count)
    data.position_data.foreach_set('vector',np.ascontiguousarray(P,dtype=np.float32).ravel())
    data.attributes.new('radius','FLOAT','POINT').data.foreach_set('value',np.ascontiguousarray(radii,dtype=np.float32).ravel())
    data.attributes.new('nap_normal','FLOAT_VECTOR','CURVE').data.foreach_set('vector',np.ascontiguousarray(normal,dtype=np.float32).ravel())
    data.materials.append(mat)
    obj=O.new('Velour | '+o.name,data);layer.objects.link(obj);obj.parent=o
    obj.visible_shadow=False;obj.visible_diffuse=False;obj.visible_glossy=False
    obj.hide_set(True)
    obj['Fibre length']=ln
    print('Fur:',o.name,count,flush=True)
groom(O['Creamy cheeks'],261000,.023,.00137,cream)
for ob in list(s.objects):
    if ob.name.startswith('Chocolate ear'):groom(ob,18000,.016,.00127,dark)
    if ob.name.startswith('Paw') or ob.name=='Tail':groom(ob,11900,.015,.00119,ivory)
    if ob.name.startswith('Slipper') and ob.type=='MESH':groom(ob,8400,.0095,.00108,rose)
bpy.context.view_layer.update()
s.cycles.adaptive_threshold=.017
save('work/07_pile.blend')
render('07_pile',18)
