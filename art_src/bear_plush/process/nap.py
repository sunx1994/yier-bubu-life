from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
import numpy as np
# Comb in surface space without reseeding the follicles. Retain the silhouette flyaways.
head=O['Creamy cheeks']
def waisted(P):
    x,y,z=P.T
    P[:,0]*=1-.016*np.exp(-((z+.157)/.164)**2)*np.clip((np.abs(x)-.64)/.36,0,1)**2
def getVec(coll,attr):
    v=np.empty((len(coll),3),dtype=np.float32)
    coll.foreach_get(attr,v.ravel());return v
v=getVec(head.data.vertices,'co')
waisted(v)
head.data.vertices.foreach_set('co',v.ravel());head.data.update()
for o in s.objects:
    if o.type!='CURVES':continue
    d=o.data;isHead=o.parent==head
    isEar=o.parent.name.startswith('Chocolate ear')
    P=getVec(d.position_data,'vector').reshape((-1,3,3))
    n=getVec(d.attributes['nap_normal'].data,'vector')
    root=P[:,0]+n*.00115
    v=P[:,2]-root
    x,y,z=root.T
    h=np.sum(v*n,axis=1,keepdims=True)
    t=v-n*h
    if isHead:
        # Retain pile right up to the features, with the last few fibres pressed into the seam.
        e=np.sqrt(((np.abs(x)-.516)/.13)**2+((z+.234)/.14)**2)
        m=np.sqrt((x/.185)**2+((z+.29)/.138)**2)
        def ease(t):
            t=np.clip(t,0,1);return t*t*(3-2*t)
        before=.09+.91*ease((np.minimum(e,m)-.77)/.98)
        after=.17+.83*ease((np.minimum(e,m)-.69)/.65)
        lift=np.where(y<-.42,after/before,1.)[:,None]
        t*=lift;h*=lift
        waisted(root)
    if isHead or isEar or o.parent.name.startswith('Paw'):
        comb=np.stack((.54*x+.04,.18*y,-.92+.31*z),axis=1)
        comb-=np.sum(comb*n,axis=1,keepdims=True)*n
        comb/=np.maximum(np.linalg.norm(comb,axis=1,keepdims=True),.001)
        ln=np.linalg.norm(t,axis=1,keepdims=True)
        t=(t*.71+comb*ln*.29)*(.65 if isHead else .72)
        h*=.91 if isEar else .78
        pts=np.stack((root-n*.0009,root+n*h*.71+t*.443,root+n*h+t),axis=1).astype(np.float32)
        d.position_data.foreach_set('vector',pts.ravel())
        rad=d.attributes['radius'].data
        r=np.empty(len(rad),dtype=np.float32);rad.foreach_get('value',r)
        r*=.866
        rad.foreach_set('value',r)
        d.update_tag()
for name in ['Peach & cream','Nap • cream + peach']:
    ramp=M[name].node_tree.nodes['Peach • gradient'].color_ramp
    ramp.elements[0].color=rgb('f6ac99')
    ramp.elements[0].position=.612
    ramp.elements[1].color=rgb('fff7e8')
for name in ('Nap • cream + peach','Nap • ivory','Nap • truffle','Nap • powder pink'):
    m=M[name];nt=m.node_tree;link=nt.links.new
    ramp=nt.nodes['Yarn • dye'].color_ramp
    ramp.elements[0].color=(.845,.841,.816,1);ramp.elements[1].color=(1.157,1.15,1.14,1)
    if name=='Nap • truffle':continue
    dye=next(n for n in nt.nodes if n.type=='MIX_RGB')
    diff=next(n for n in nt.nodes if n.type=='BSDF_DIFFUSE')
    out=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL')
    em=node(nt,'Emission',316,156)
    em.inputs[1].default_value=.74
    link(dye.outputs[0],em.inputs[0])
    mix=node(nt,'MixShader',566,400);mix.inputs[0].default_value=.13
    link(diff.outputs[0],mix.inputs[1]);link(em.outputs[0],mix.inputs[2])
    out.location.x=830;link(mix.outputs[0],out.inputs[0])
# Slightly soften the direct cotton tint, match the game's less saturated sky blue.
for name in ['Mocha • bead','Embroidery • cocoa']:
    bs=M[name].node_tree.nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=.47 if name.startswith('Mocha') else .78
bpy.context.view_layer.update()
save('work/08_combed.blend')
render('08_combed',24)
