"""Run in Blender 4.5 on a temporary copy of bear_plush_static.blend.

Read evaluated geometry from the plush studio, then build two independent
rigged GLBs. Blender coordinates are metres, Z up, forward -Y. Never save the
source file. The optional --rigs folder receives editable, stripped copies.
"""
import argparse
import math
from pathlib import Path
import sys
from collections import defaultdict

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

DEST = Path(__file__).resolve().parents[2] / "assets/bear3d_core"
P = argparse.ArgumentParser()
P.add_argument("--out", type=Path, default=DEST)
P.add_argument("--rigs", type=Path)
args = P.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
args.out.mkdir(exist_ok=True, parents=True)
if args.rigs:
    args.rigs.mkdir(exist_ok=True, parents=True)

# Vertex tint stays attached to the mesh, including the cheek dye and the
# little indent around the mouth. Material names describe the shader response.
TINT = {
    "Cotton flowers":"fff9e7", "Cotton pollen":"ffce75", "Pajama piping":"416f93",
    "Pajama collar":"aed6ed", "Blue cotton":"87bfe3", "Toffee":"bf794d",
    "Saddle stitch":"713d24", "Leather • flax stitch":"ffd79e", "Snap":"efb765",
    "Caramel leather":"a9592e", "Mocha • bead":"281917", "Embroidery • cocoa":"321915",
    "Catchlight • pearl":"fff1db", "Berry • velvet":"f38592", "Rosewater":"f9b4c4",
    "Pink sole":"d580a2", "Cocoa felt":"3b221e", "Peach & cream":"fff8eb",
    "Warm ivory velvet":"fff8eb",
}
BROWN = dict(TINT, **{
    "Peach & cream":"b87f55", "Warm ivory velvet":"b87f55", "Cocoa felt":"9b603e",
    "Embroidery • cocoa":"281411", "Blue cotton":"ffcf7b","Pajama collar":"ffe5a5",
    "Pajama piping":"b46a37", "Caramel leather":"75432a", "Toffee":"8a4d32",
    "Rosewater":"9dc9dc","Pink sole":"5e90aa", "Cotton pollen":"e29a4a",
})

def rgb(code):
    def lin(v):
        c = v/255
        return c/12.92 if c < .04045 else ((c+.055)/1.055)**2.4
    return Vector(tuple(lin(c) for c in bytes.fromhex(code)))

def smooth(a, b, v):
    k = max(0.,min(1.,(v-a)/(b-a)))
    return k*k*(3-2*k)

def spherical(p):
    return (.5+math.atan2(p.x,-p.y)/math.tau, .5+math.atan2(p.z,math.hypot(p.x,p.y))/math.pi)

def placement(o):
    parents = [o.name]
    while o.parent:
        o = o.parent
        parents.append(o.name)
    name = parents[0]
    if name == 'Tail':
        return 'Body','Tail'
    if 'Head' in parents:
        return 'Body','Head'
    for n in parents:
        if n.startswith('Sleeve '):
            # Top includes the original exposed paws. BareTop provides the
            # complete, seamless arm instead of ending at the pajama cuff.
            return 'Top', 'Arm'+('L' if n.endswith(' 1') else 'R')
        if n.startswith('Leg '):
            return ('Pants' if name.startswith(('Trouser','Cuff')) or any(x.startswith('Daisy') for x in parents)
                    else 'Shoes'), 'Leg'+('L' if n.endswith(' 1') else 'R')
    if 'Suit' in parents:
        return 'Top','Spine'
    if 'Satchel' in parents:
        return 'Pack','Spine' if name.startswith('Strap') else 'PackAnchor'
    raise ValueError(parents)

def response(mat):
    if mat == "Peach & cream":
        return "Cheeks"
    if mat in ("Cocoa felt","Warm ivory velvet","Rosewater"):
        return "Plush"
    if mat in ("Caramel leather","Saddle stitch","Toffee","Leather • flax stitch","Snap"):
        return "Leather"
    if mat in ("Mocha • bead","Catchlight • pearl"):
        return "Beads"
    if mat in ("Embroidery • cocoa","Berry • velvet"):
        return "Stitch"
    return "Cotton"

def source_parts():
    # The original still uses high tessellation for offline rendering.
    objects = [o for o in bpy.context.scene.objects if o.type in {'CURVE','MESH'}
               and not o.hide_render and o.parent and o.name!='Warm grey • contact']
    head = bpy.data.objects['Creamy cheeks']
    surf = BVHTree.FromPolygons([v.co for v in head.data.vertices],
                                [f.vertices[:] for f in head.data.polygons])
    cheek = surf.ray_cast(Vector((.811,-2,-.467)),Vector((0,1,0)))[0]
    for o in objects:
        if o.name.startswith('Handle'):
            # Lower the handle into the lid. The original satchel was made
            # for a single angle, where it pokes into the back of the head.
            for b in o.data.splines[0].bezier_points:
                b.co.y += .10
                b.co.z -= .068
        if o.type=='CURVE':
            o.data.resolution_u = min(5, o.data.resolution_u)
            o.data.bevel_resolution = min(2, o.data.bevel_resolution)
            continue
        count = len(o.data.vertices)
        if count > 250:
            mod = o.modifiers.new('Game surface','DECIMATE')
            mod.ratio = (.38 if o==head else .17 if count>2000 else .33)
    dg = bpy.context.evaluated_depsgraph_get()
    parts = []
    for o in objects:
        ev = o.evaluated_get(dg)
        m = ev.to_mesh()
        m.calc_loop_triangles()
        mat = m.materials[0].name
        slot,bone = placement(o)
        verts = []
        for v in m.vertices:
            local = v.co.copy()
            co = o.matrix_world @ local
            if bone == 'PackAnchor':
                # Keep the straps fitted to the shoulders. Compress the bag
                # around its inner face, preserving the lid and hardware.
                co.x *= .91
                co.y = .36 + (co.y - .36) * .72
                co.z = .86 + (co.z - .86) * .87
            uv = spherical(local)
            if slot=='Pack' or o.type=='CURVE':
                uv = (co.x*.24+co.y*.12+.5, co.z*.32+.1)
            verts.append((co,local,uv))
        faces = [tuple(t.vertices) for t in m.loop_triangles]
        parts.append((o.name,slot,bone,mat,verts,faces))
        ev.to_mesh_clear()
    # Round base forms fill in the studio model's missing skin under the clothes.
    for name,slot,bone,center,size in [
        ('Belly','Belly','Spine',(0,0,.729),(.518,.427,.544)),
        ('Tucked','Tucked','Spine',(0,0,.805),(.518,.427,.463)),
        ('Hips','BarePants','Spine',(0,0,.486),(.415,.335,.275))]:
        parts.append(ellipsoid(name,slot,bone,center,size))
    # The offline costume has only trouser legs. Close the missing waist
    # around the full belly so the shirt can be removed independently.
    parts.append(ellipsoid('Waist','Pants','Spine',(0,0,.455),(.355,.301,.207),
                           material='Blue cotton'))
    for sign,side in [(1,'L'),(-1,'R')]:
        parts += [
            ellipsoid('Shoulder','BareTop','Arm'+side,(sign*.511,-.108,.768),
                      (.168,.176,.338),(-.28,-.32*sign,0)),
            ellipsoid('Shin','BarePants','Leg'+side,(sign*.24,0,.33),(.215,.214,.257)),
            ellipsoid('Foot','BareShoes','Leg'+side,(sign*.249,-.05,.143),(.202,.252,.143))]
    return parts,cheek

def ellipsoid(name,slot,bone,center,size,angles=(0,0,0),material='Warm ivory velvet'):
    from mathutils import Euler
    vertices,faces = [],[]
    n,m = 32,18
    def index(i,j):
        return 0 if i==0 else (m-1)*n+1 if i==m else 1+(i-1)*n+j%n
    rot = Euler(angles).to_matrix()
    for i in range(m+1):
        lat = math.pi*(i/m-.5)
        for j in range(1 if i in [0,m] else n):
            a = math.tau*j/n
            p = Vector((math.cos(lat)*math.cos(a),math.cos(lat)*math.sin(a),math.sin(lat)))
            f = 1.-.12*p.z if name in ('Belly','Tucked') else 1.
            v = Vector((p.x*size[0]*f,p.y*size[1]*f,p.z*size[2]))
            if name=='Foot' and p.z < 0:
                v.z = -size[2]*(1.0 - (1.0+p.z)**2.6)
            vertices.append((Vector(center)+rot@v,p,spherical(p)))
    for i in range(m):
        for j in range(n):
            a,b,c,d = index(i,j),index(i,j+1),index(i+1,j+1),index(i+1,j)
            if i>0: faces.append((a,b,c))
            if i<m-1: faces.append((a,c,d))
    return name,slot,bone,material,vertices,faces

def shape(p,bone,brown):
    x,y,z = p
    if brown:
        # Apply one continuous warp to the whole face, including the inlaid eyes
        # and stitched mouth. Keep the head width change under five percent.
        if bone=='Head':
            x *= 1.042+.019*smooth(1.88,1.36,z)
            y *= 1.022
            z += .038*smooth(1.52,1.04,z)*(1-smooth(0.,.82,abs(x)))
        else:
            x *= 1.073
            y *= 1.058+.038*math.exp(-((z-.68)/.245)**2)
        z *= 1.03
    return (x,y,z)

def make_rig(brown):
    rig = bpy.data.armatures.new('BearRig')
    arm = bpy.data.objects.new('Rig',rig)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bones = [
        ('Root',None,(0,0,0)),('Spine','Root',(0,0,.45)), ('Head','Spine',(0,-.03,1.92)),
        ('Tail','Spine',(0,.31,.456)), ('Seat','Spine',(0,0,.209)),
        ('HatAnchor','Head',(0,0,2.77)), ('PackAnchor','Spine',(0,.492,.872))]
    for sign,side in [(1,'L'),(-1,'R')]:
        bones.extend([('Arm'+side,'Spine',(.463*sign,-.038,.957)),
                      ('Grip'+side,'Arm'+side,(.555*sign,-.232,.541)),
                      ('Leg'+side,'Root',(.245*sign,-.060,.492)),
                      ('Knee'+side,'Leg'+side,(.245*sign,0,.262))])
    for name,parent,xyz in bones:
        b = rig.edit_bones.new(name)
        b.head = shape(xyz, 'Head' if name=='HatAnchor' else name, brown)
        b.tail = b.head+Vector((0,.08,0))
        if parent:
            b.parent = rig.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    return arm

def tinted(name,mat,co,local,brown,cheek):
    col = rgb((BROWN if brown else TINT)[mat])
    x,y,z = co
    ao = 1.
    if mat == 'Peach & cream':
        u,v,w = local
        distance = math.sqrt(((abs(u)-cheek.x)*3.53)**2+((v-cheek.y)*2.22)**2+((w-cheek.z)*4.11)**2)
        col = col.lerp(rgb('f4cd6a' if brown else 'eea193'), 1.-smooth(.50,.94,distance))
        ao -= .16*smooth(-.58,-.88,w)*(1.-smooth(.3,.74,abs(x)))
        if v<-.45:
            ao -= .08*math.exp(-((abs(u)-.516)**2+(w+.234)**2)/.022)
    elif mat == 'Cocoa felt':
        r = math.hypot(local.x/.20,local.z/.187)
        if brown:
            col = col.lerp(rgb('673821'),smooth(.95,.60,r)*smooth(.03,-.03,local.y))
        ao -= .26*smooth(.98,.42,r)
    elif name.startswith('Paw'):
        ao -= .14*smooth(.58,.74,z)
    elif z < 1.4 and mat not in ('Catchlight • pearl','Mocha • bead'):
        # Soft occlusion under the chin, around sleeves, and along the hem.
        ao -= .32*smooth(.73,1.10,z)
        ao -= .16*smooth(.24,.52,abs(x))*(1.-smooth(.52,.72,abs(x)))
        ao -= .15*smooth(.18,.02,z)
    return col*ao

def ambient(parts):
    # Short, deterministic occlusion rays for contact around the collar,
    # buttons, eyelids and paws. Don't bake the removable bag onto the back.
    def tree(slots):
        coords,triangles = [],[]
        for name,slot,_,_,vs,ts in parts:
            # The mouth insert and tongue only belong to Yier. Their shadow
            # would otherwise be visible under Bubu's closed smile.
            if slot not in slots or name in ('Mouth','Tongue'): continue
            base = len(coords)
            triangles.extend((a+base,b+base,c+base) for a,b,c in ts)
            coords.extend(v[0] for v in vs)
        return BVHTree.FromPolygons(coords,triangles,all_triangles=True)
    trees = {
        'base':tree({'Body','Belly','BareTop','BarePants','BareShoes'}),
        'tucked':tree({'Body','Tucked','BareTop','Pants','Shoes'}),
        'dressed':tree({'Body','Top','Pants','Shoes'}),
        'bag':tree({'Body','Top','Pack'})
    }
    directions = []
    for k in range(36):
        z = 1-2*(k+.5)/36
        r = math.sqrt(1-z*z)
        a = math.pi*(3-math.sqrt(5))*k
        directions.append(Vector((r*math.cos(a),r*math.sin(a),z)))
    result = {}
    for name,slot,_,mat,coords,tris in parts:
        bvh = trees['base' if slot.startswith('Bare') or slot in ('Body','Belly')
                    else 'tucked' if slot=='Tucked'
                    else 'bag' if slot=='Pack' else 'dressed']
        normals = [Vector((0,0,0)) for _ in coords]
        for a,b,c in tris:
            n = (coords[b][0]-coords[a][0]).cross(coords[c][0]-coords[a][0])
            for i in (a,b,c): normals[i] += n
        values = []
        for (p,_,_),n in zip(coords,normals):
            n.normalize()
            total,shadow = 0.001,0.
            origin = p + n*.001
            for d in directions:
                weight = n.dot(d)
                if weight<=0: continue
                total += weight
                dist = bvh.ray_cast(origin,d,.43)[3]
                if dist is not None: shadow += weight*(1-dist/.43)**2
            values.append(1.-.64*shadow/total)
        # Smooth contact across decimated triangles; avoid faceted marks below
        # flowers and buttons that are smaller than a pair of body triangles.
        neighbours = [set() for _ in coords]
        for a,b,c in tris:
            neighbours[a].update([b,c])
            neighbours[b].update([a,c])
            neighbours[c].update([a,b])
        for _ in range(2):
            values = [v*.45 + .55*(sum(values[j] for j in adj)/len(adj) if adj else v)
                      for v,adj in zip(values,neighbours)]
        result[name] = values
    return result

def skin_weights(name, slot, bone, co):
    if not bone.startswith('Leg'):
        return [(bone, 1.)]
    # Keep the slipper, sole and toe embroidery rigid. Use the same falloff
    # on the trouser, its trim and the bare shin when the outfit changes.
    knee = 'Knee' + bone[-1]
    if slot in ('Shoes', 'BareShoes') or name.startswith('Cuff'):
        return [(knee, 1.)]
    # Spread the bend across the back of these very short, round legs.
    # A narrow transition here folds the back of the pants into the sole.
    rear = smooth(.0, .21, co.y)
    lower = 1. - smooth(.205 + rear*.065, .395 + rear*.105, co.z)
    return [(bone, 1. - lower), (knee, lower)]

def surface_key(name, bone, mat, coords, tri):
    if bone == 'Tail':
        return 'TailFur'
    if mat == 'Cocoa felt':
        # The ear is one continuous mesh. Split just the recessed front
        # faces into a material surface, retaining shared rim normals.
        p = sum((coords[i][1] for i in tri), Vector()) / 3
        if p.y < 0 and math.hypot(p.x/.20, p.z/.187) < .83:
            return 'InnerEar'
        return 'EarFur'
    return response(mat)

def print_uv(name, mat, local):
    # A second UV set wraps an integer number of repeats around each panel.
    # The constant coordinate on seams, cuffs, buttons and appliqués masks
    # them out of the print without changing the nap UV or adding a draw.
    if mat != 'Blue cotton':
        return (0., 0., 0)
    if name == 'Cotton top':
        repeats = 10
    elif name.startswith(('Short sleeve', 'Trouser')):
        repeats = 5
    else:
        return (0., 0., 0)
    offset = .5 if name.startswith('Trouser') else .04
    return ((.5 + math.atan2(local.x, -local.y)/math.tau) * repeats,
            local.z / .29 + offset, repeats)

def build(parts,cheek,occlusion,brown):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    arm = make_rig(brown)
    mats = {key:bpy.data.materials.new(key) for key in
            ('Cheeks','Plush','Beads','Stitch','Cotton','Leather','InnerEar','EarFur','TailFur')}
    for slot in sorted({p[1] for p in parts}):
        verts,uvs,colors,faces,material_ids = [],[],[],[],[]
        groups = defaultdict(lambda: defaultdict(list))
        prints = []
        ear_uv = {}
        used = []
        for name,s,bone,mat,coords,tris in parts:
            if s!=slot or (brown and name in ('Tongue','Mouth')): continue
            base = len(verts)
            for (co,local,uv),ao in zip(coords,occlusion[name]):
                for joint, weight in skin_weights(name, slot, bone, co):
                    if weight > 0:
                        groups[joint][weight].append(len(verts))
                if mat == 'Cocoa felt':
                    ear_uv[len(verts)] = (.5 + local.x/.48, .5 + local.z/.46)
                prints.append(print_uv(name, mat, local))
                verts.append(shape(co,bone,brown))
                uvs.append(uv)
                colors.append(tuple(tinted(name,mat,co,local,brown,cheek) * ao)+(1.,))
            faces.extend(tuple(i+base for i in tri) for tri in tris)
            for tri in tris:
                key = surface_key(name, bone, mat, coords, tri)
                if key not in used: used.append(key)
                material_ids.append(used.index(key))
        m = bpy.data.meshes.new(slot)
        m.from_pydata(verts,[],faces)
        for key in used:
            m.materials.append(mats[key])
        m.polygons.foreach_set("material_index",material_ids)
        m.polygons.foreach_set("use_smooth",[True]*len(faces))
        uv = m.uv_layers.new(name='Groom')
        if slot in ('Top','Pants'):
            pattern = m.uv_layers.new(name='Print')
            uv = m.uv_layers['Groom']
        else:
            pattern = None
        for poly in m.polygons:
            wrap = max(uvs[i][0] for i in poly.vertices)-min(uvs[i][0] for i in poly.vertices)>.5
            inner = used[poly.material_index] == 'InnerEar'
            if pattern:
                period = prints[poly.vertices[0]][2]
                us = [prints[i][0] for i in poly.vertices]
                crosses = max(us) - min(us) > period * .5
            for li in poly.loop_indices:
                i = m.loops[li].vertex_index
                u,v = uvs[i]
                uv.data[li].uv = ear_uv[i] if inner else (u+1 if wrap and u<.5 else u,v)
                if pattern:
                    a,b,_ = prints[i]
                    pattern.data[li].uv = (a+period if crosses and a<period*.5 else a,b)
        tint = m.color_attributes.new(name='Tint',type='FLOAT_COLOR',domain='POINT')
        tint.data.foreach_set('color',[a for c in colors for a in c])
        m.color_attributes.active_color_index=0
        m.update()
        ob = bpy.data.objects.new(slot,m)
        bpy.context.collection.objects.link(ob)
        ob.parent = arm
        ob.modifiers.new('Bear skin','ARMATURE').object=arm
        for bone,weights in groups.items():
            group = ob.vertex_groups.new(name=bone)
            for weight,idx in weights.items():
                group.add(idx,weight,'REPLACE')
        print(slot,len(verts),'vertices',len(faces),'triangles')
    label = 'bubu' if brown else 'yier'
    if args.rigs:
        for obj in bpy.context.scene.objects:
            obj.hide_set(obj.name.startswith('Bare') or obj.name in ('Belly','Tucked'))
        bpy.ops.wm.save_as_mainfile(filepath=str(args.rigs/(label+'.blend')),compress=True,copy=True)
    bpy.ops.export_scene.gltf(filepath=str(args.out/(label+'.glb')),export_format='GLB',
                              export_vertex_color='ACTIVE',export_animations=False,
                              export_extras=False, export_yup=True,export_skins=True,
                              export_def_bones=False,export_materials='EXPORT')

data, reference = source_parts()
ao = ambient(data)
for bubu in (False, True):
    build(data,reference,ao,bubu)
