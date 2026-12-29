"""Run in Blender on a copy of art_src/mall_level1.blend, with -- <staging dir>.
Only the evaluated first-floor meshes are processed. Never save the Blender file.
"""
import sys
from pathlib import Path
from collections import defaultdict
import math
import bpy
import numpy as np

dst = Path(sys.argv[sys.argv.index('--')+1]).resolve()
dst.mkdir(parents=True, exist_ok=True)
scene = bpy.context.scene
assert scene.camera.data.type == 'ORTHO' and 'MUSE left window' in bpy.data.collections
SIZE = 3072
PAD = 5
batches = defaultdict(list)
sheets = []
uvs = {}
tiles = []
def select(objects):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]

def classify(o):
    group = o.users_collection[0].name
    if o.type == 'FONT': return 'Lettering'
    if o.active_material.diffuse_color[3] < .99:
        return 'RailGlass' if group == 'Twin escalators' else 'ShowGlass'
    if o.dimensions.x > 100: return 'Stage'
    if group == 'Twin escalators': return 'Steps'
    if group == 'Atrium': return 'Fountain'
    if group == 'Service island': return 'Info'
    if -o.location.y < 2.57 and o.location.z > .1: return 'Stores'
    return 'Plaza'

def charts(o):
    # The original sets use independent convex primitives with rounded edges.
    # Unfold each primitive along local axes, keeping its bevels, without seams
    # through the front of a sign, a tile or an entire shop window.
    mesh = o.data
    coords = np.empty((len(mesh.vertices),3),np.float32)
    coords_flat = coords.ravel()
    mesh.vertices.foreach_get('co',coords_flat)
    coords *= np.abs(o.scale[:])
    indices = np.empty(len(mesh.loops),np.int32)
    mesh.loops.foreach_get('vertex_index',indices)
    normals = np.empty((len(mesh.polygons),3),np.float32)
    mesh.polygons.foreach_get('normal',normals.ravel())
    axis = np.argmax(np.abs(normals),axis=1)
    signs = normals[np.arange(len(axis)),axis]<0
    lengths = np.empty(len(axis),np.int32)
    mesh.polygons.foreach_get('loop_total',lengths)
    side = np.repeat(axis*2+signs,lengths)
    uvs[o] = np.zeros((len(indices),2),np.float32)
    for i in np.unique(side):
        at = np.flatnonzero(side==i)
        pair = np.delete(coords[indices[at]], i//2, axis=1)
        pair -= pair.min(axis=0)
        dims = pair.max(axis=0)
        if dims[0]<dims[1]:
            pair,dims = pair[:,::-1],dims[::-1]
        # Spend texels on visible surfaces, not on the undersides of boards.
        weight = 1.0
        if i==5 and abs(o.rotation_euler.x)+abs(o.rotation_euler.y)<.2: weight=.24
        if o.dimensions.x>100: weight=0.
        sheets.append((o,at,pair/np.maximum(dims,1e-8),dims*weight,i))

def pack(density, write=False):
    sizes=[]
    for j,(o,_,_,(w,h),side) in enumerate(sheets):
        w,h=max(6,math.ceil(w*density)),max(6,math.ceil(h*density))
        if side==4 and o.dimensions.x>100: w=h=980
        sizes.append((h,w,j))
    x=y=line=0
    for h,w,j in sorted(sizes,reverse=True):
        if w+2*PAD>SIZE: return False
        if x+w+2*PAD>SIZE: x,y,line=0,y+line,0
        if y+h+2*PAD>SIZE: return False
        if write:
            obj,at,unit,_,_=sheets[j]
            uvs[obj][at] = ((x+PAD+.5,y+PAD+.5)+unit*(w-1,h-1))/SIZE
            tiles.append((x+PAD,y+PAD,w,h,obj.dimensions.x>100))
        x+=w+2*PAD
        line=max(line,h+2*PAD)
    return True

def smooth_lighting(target):
    """Filter the path-traced illumination locally, before applying the view transform.
    Each chart holds one material. Keep adjacent colors out of the filter support.
    """
    light=np.empty((SIZE,SIZE,4),dtype=np.float32)
    target.pixels.foreach_get(light.ravel())
    for x,y,w,h,stage in tiles:
        plane=light[y:y+h,x:x+w,:3].copy()
        # Small bevels share texels with the occluded face at the chart boundary.
        if w>=9: plane[:,[0,-1]]=plane[:,[1,-2]]
        if h>=9: plane[[0,-1]]=plane[[1,-2]]
        for axis in (0,1):
            v=plane.swapaxes(0,axis)
            radius=5 if stage else 3
            t=np.concatenate((v[radius:0:-1],v,v[-2:-2-radius:-1]))
            kernel=(1,4,10,18,25,28,25,18,10,4,1) if stage else (1,5,11,14,11,5,1)
            v[:]=sum(k*t[j:j+len(v)] for j,k in enumerate(kernel))/sum(kernel)
        light[y-PAD:y+h+PAD,x-PAD:x+w+PAD,:3]=np.pad(
            plane,((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')
    target.pixels.foreach_set(light.ravel())
    target.update()

source=[o for o in scene.objects if o.type in ('MESH','FONT')]
labels={o.name:classify(o) for o in source}
print('MALL1 source',len(source),'lights',sum(o.type=='LIGHT' for o in scene.objects),flush=True)
select(source)
bpy.ops.object.convert(target='MESH')
special={'ShowGlass','RailGlass','Lettering'}
for o in bpy.context.selected_objects:
    part=labels[o.name]
    batches[part].append(o)
    if part not in special:
        if o.data.users>1: o.data=o.data.copy()
        charts(o)
lo,hi=1,140
while hi-lo>1:
    mid=(hi+lo)//2
    if pack(mid): lo=mid
    else: hi=mid
assert pack(lo,True)
print('MALL1 atlas',SIZE,'px per unit',lo,'islands',len(sheets),flush=True)
for o,uv in uvs.items():
    o.data.uv_layers.new(name='Baked').data.foreach_set('uv',uv.ravel())
parts={}
for name,items in batches.items():
    select(items)
    if len(items)>1: bpy.ops.object.join()
    obj=bpy.context.object
    obj.name=name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    parts[name]=obj
assert len(parts)>=7
solid=[o for name,o in parts.items() if name not in special]
select(solid)
atlas=dst/'atrium.png'
def bake():
    target=bpy.data.images.new('Indirect',SIZE,SIZE,alpha=False,float_buffer=True)
    for mat in {m for o in solid for m in o.data.materials if m}:
        nodes=mat.node_tree.nodes
        node=nodes.new('ShaderNodeTexImage')
        node.image=target
        nodes.active=node
    scene.cycles.samples=36
    scene.cycles.device='CPU'
    scene.render.bake.use_clear=True
    scene.render.bake.margin_type='EXTEND'
    scene.render.bake.margin=PAD
    scene.render.bake.use_selected_to_active=False
    scene.cycles.use_denoising=False
    print('MALL1 baking',flush=True)
    result=bpy.ops.object.bake(type='COMBINED',pass_filter={'DIRECT','INDIRECT','DIFFUSE','GLOSSY','EMIT'})
    assert 'FINISHED' in result
    smooth_lighting(target)
    scene.render.image_settings.file_format='PNG'
    scene.render.image_settings.color_mode='RGB'
    scene.render.image_settings.color_depth='8'
    target.save_render(str(atlas),scene=scene)
bake()
print('MALL1 export',flush=True)
image=bpy.data.images.load(str(atlas))
m=bpy.data.materials.new('CyclesAgX')
m.use_nodes=True
tree=m.node_tree
tex=tree.nodes.new('ShaderNodeTexImage')
tex.image=image
tree.links.new(tex.outputs[0],tree.nodes.get('Principled BSDF').inputs['Base Color'])
for obj in solid:
    obj.data.materials.clear()
    obj.data.materials.append(m)
select(list(parts.values()))
bpy.ops.export_scene.gltf(filepath=str(dst/'mall1.glb'),export_format='GLB',
    use_selection=True,export_yup=True,export_cameras=False,export_lights=False,
    export_materials='EXPORT',export_normals=False,export_animations=False)
print('MALL1 final',list(parts),sum(len(o.data.loop_triangles) for o in parts.values()),flush=True)
