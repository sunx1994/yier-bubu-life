"""Run in factory-startup Blender with -- <staging dir>. No sprite rendering."""
import ast
from pathlib import Path
import sys
import bpy
from mathutils import Vector

src = Path(__file__).resolve().parents[1]
dst = Path(sys.argv[sys.argv.index('--')+1]).resolve()
dst.mkdir(exist_ok=True,parents=True)
sys.dont_write_bytecode = True
sys.path.insert(0,str(src))
import shopkeepers as staff

# shoppers.py renders a whole 2D sprite sheet on import. Load its definitions
# alone so neither a camera loop nor a write to the game's images can run.
path = src/'shoppers.py'
tree = ast.parse(path.read_text())
tree.body = [stmt for stmt in tree.body if isinstance(stmt,(ast.Import,ast.ImportFrom,ast.Assign,ast.FunctionDef))]
shop = {'__file__':str(path)}
exec(compile(tree,str(path),'exec'),shop)
staff.camera(144,176,68)
scene=bpy.context.scene
mat=bpy.data.materials.new("Uniform")
mat.use_nodes=True
mat.node_tree.links.new(mat.node_tree.nodes.new("ShaderNodeVertexColor").outputs[0],
                        mat.node_tree.nodes.get("Principled BSDF").inputs['Base Color'])
out=[]

def merge(name,objects,z):
    mesh=bpy.data.meshes.new(name)
    points,faces,colors,smooth=[],[],[],[]
    pivot=Vector((0.,0.,z))
    for o in objects:
        start=len(points)
        points.extend(o.matrix_world@v.co-pivot for v in o.data.vertices)
        colors.extend(list(o.active_material.diffuse_color)*len(o.data.vertices))
        for face in o.data.polygons:
            faces.append([i+start for i in face.vertices])
            smooth.append(face.use_smooth)
    mesh.from_pydata(points,[],faces)
    mesh.polygons.foreach_set('use_smooth',smooth)
    color=mesh.color_attributes.new(name="Tint",type='BYTE_COLOR',domain='POINT')
    color.data.foreach_set('color',colors)
    mesh.materials.append(mat)
    part=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(part)
    part.location=pivot
    out.append(part)

for index in range(-1,5):
    name='Host' if index<0 else 'Guest'+str(index)
    staff.group(name)
    if index<0:
        staff.pose(0,0,(0,0,0))
    else:
        shop['person'](index,18,(0,0,0))
    objects=staff.b.group.objects
    root=next(o for o in objects if o.parent is None)
    root.rotation_euler.z=0
    bpy.context.view_layer.update()
    bodies=[o for o in objects if o.type=='MESH']
    if index>=0:
        for side in (-1,1):
            leg=[o for o in bodies if o.parent==root and o.location.x*side>0]
            merge(name+('Left' if side<0 else 'Right'),leg,.687)
        bodies=[o for o in bodies if o.parent!=root]
    merge(name,bodies,0)
bpy.ops.object.select_all(action='DESELECT')
for o in out: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(dst/'visitors.glb'),export_format='GLB',
    use_selection=True,export_yup=True,export_cameras=False,export_lights=False,
    export_vertex_color='ACTIVE',export_animations=False)
