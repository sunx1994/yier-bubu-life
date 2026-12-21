from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
# Work only with Blender-native data. Existing Fleece cards remain available in the source.
for ob in list(s.objects):
    if ob.name.startswith('Fleece'):
        bpy.data.objects.remove(ob,do_unlink=True)
def cloth(name,hexcol,rough,sheen,strength,scale,variation,tuft=0,spec=.2):
    m=M[name];nt=m.node_tree;link=nt.links.new
    bs=nt.nodes.get('Principled BSDF')
    for n in list(nt.nodes):
        if n.type in ('BUMP','TEX_NOISE'):nt.nodes.remove(n)
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['Sheen Weight'].default_value=sheen
    bs.inputs['Sheen Roughness'].default_value=.515 if sheen<.3 else .635
    bs.inputs['Specular IOR Level'].default_value=spec
    m.diffuse_color=rgb(hexcol)
    tc=node(nt,'TexCoord',-1780,-230)
    def noise(x,y,scale,detail):
        n=node(nt,'TexNoise',x,y)
        n.inputs['Scale'].default_value=scale
        n.inputs['Detail'].default_value=detail
        n.inputs['Roughness'].default_value=.61
        link(tc.outputs['Object'],n.inputs['Vector']);return n
    coarse=noise(-1440,-196,14 if tuft else 34,3)
    fine=noise(-1440,-608,scale,2)
    b=node(nt,'Bump',-880,-495)
    b.inputs['Distance'].default_value=.004
    b.inputs['Strength'].default_value=strength
    link(fine.outputs['Fac'],b.inputs['Height'])
    b2=node(nt,'Bump',-560,-450)
    b2.inputs['Distance'].default_value=.021 if tuft else .0055
    b2.inputs['Strength'].default_value=tuft if tuft else .145
    link(b.outputs['Normal'],b2.inputs['Normal']);link(coarse.outputs['Fac'],b2.inputs['Height'])
    link(b2.outputs['Normal'],bs.inputs['Normal'])
    dye=node(nt,'ValToRGB',-1000,-95)
    for idx,(pos,v) in enumerate([(.20,1-variation),(.80,1+variation*.57)]):
        dye.color_ramp.elements[idx].position=pos
        dye.color_ramp.elements[idx].color=(v,v,v,1)
    link(coarse.outputs['Fac'],dye.inputs[0])
    blend=node(nt,'MixRGB',-290,-30);blend.blend_type='MULTIPLY';blend.inputs[0].default_value=1
    link(dye.outputs[0],blend.inputs[2])
    if name=='Peach & cream':
        ramp=nt.nodes.get('Peach • gradient')
        ramp.color_ramp.elements[0].color=rgb('f39481')
        ramp.color_ramp.elements[0].position=.584
        ramp.color_ramp.elements[1].color=rgb(hexcol)
        link(ramp.outputs[0],blend.inputs[1])
    else:blend.inputs[1].default_value=rgb(hexcol)
    link(blend.outputs[0],bs.inputs['Base Color'])
    bs.location=(60,325);nt.nodes.get('Material Output').location=(440,312)
    return m
cloth('Peach & cream','fff6e4',.91,.30,.4,134,.10,.32,.115)
cloth('Warm ivory velvet','fff6e4',.91,.29,.4,134,.10,.28,.12)
cloth('Cocoa felt','2b1816',.89,.105,.42,127,.15,.28,.10)
cloth('Blue cotton','8abbd9',.90,.295,.435,157,.165,0,.15)
cloth('Pajama collar','abcee3',.86,.24,.35,143,.118)
cloth('Pajama piping','456988',.78,.16,.29,141,.072)
cloth('Cotton flowers','efeee1',.86,.22,.30,192,.10)
cloth('Cotton pollen','f6d6a0',.86,.21,.23,136,.088)
cloth('Rosewater','f4bed2',.89,.32,.42,131,.12,.20)
cloth('Pink sole','ce88a4',.81,.18,.27,100,.10)
cloth('Caramel leather','9c5939',.735,.04,.39,104,.16,0,.26)
cloth('Toffee','bd7950',.74,.06,.35,102,.148,0,.25)
cloth('Saddle stitch','6d3a2a',.74,.035,.39,91,.12,0,.24)
for name in ('Collar edge','Collar edge.001','Hem','Button edge'):
    o=O[name];o.data.use_fill_caps=True
for ob in s.objects:
    if ob.name.startswith('Daisy'):
        if ob.parent.name.startswith('Suit'):
            ob.scale.y*=.64
            if abs(ob.location.x)>.425 and ob.location.z>0:ob.scale*=.75
        if ob.parent.name.startswith('Sleeve') and abs(ob.location.y)>.10:
            ob.location.z-=.027
            ob.location.x+=.022*(1 if ob.location.x>0 else -1)
            ob.location.y+=.014
    elif ob.name.startswith('Toe'):
        ob.scale.y*=1.09;ob.location.z-=.001
# Tiny rolled edge and saddle stitches on the visible sides of the bag
def seam(parent,name,lines,radius,mat):
    d=bpy.data.curves.new(name,'CURVE');d.dimensions='3D'
    d.bevel_depth=radius;d.bevel_resolution=2;d.resolution_u=4;d.use_fill_caps=True
    for line in lines:
        sp=d.splines.new('POLY');sp.points.add(len(line)-1)
        for pt,co in zip(sp.points,line):pt.co=(*co,1)
    ob=O.new(name,d);s.collection.objects.link(ob);ob.parent=parent;d.materials.append(mat)
    return ob
thread=M['Toffee'].copy();thread.name='Leather • flax stitch';thread.diffuse_color=rgb('e5af80')
next(n for n in thread.node_tree.nodes if n.type=='MIX_RGB').inputs[1].default_value=thread.diffuse_color
for i in (-1,1):
    bag=O['Satchel']
    seam(bag,'Flap • stitch', [[(i*.4385,.032-.067+j*.019,-.027),(i*.4385,.032-.056+j*.019,-.027)] for j in range(8) if j not in (3,4)],.0029,thread)
    seam(bag,'Flap • binding',[[(i*.429,.032-.083,-.044),(i*.429,.032+.083,-.044)]],.004,M['Saddle stitch'])
    seam(bag,'Gusset • stitch',[[(i*.4308,.032+.066*k,-.079-j*.02),(i*.4308,.032+.066*k,-.092-j*.02)] for k in (-1,1) for j in range(5)],.0028,thread)
# Tiny stitch accents on the existing slipper welt. Keep the two original toe decorations.
for i in (-1,1):
    leg=O['Leg '+str(i)]
    seam(leg,'Slipper • blanket stitch', [[(.181*cos(a)* (1-.085*sin(a)),-.068+.282*sin(a),-.38) for a in (j*pi/25,(j+.56)*pi/25)] for j in range(50)],.0037,M['Rosewater'])
bpy.context.view_layer.update()
save('work/06_fabric.blend')
render('06_fabric',15)
