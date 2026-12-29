"""One vertex-coloured mesh per storey for the optional office viewer."""
import sys
from pathlib import Path
import bpy
import bmesh
from array import array
sys.path.insert(0,str(Path(__file__).resolve().parent))
import cloud_levels


def staircase(a):
    a.group("Garden stairs")
    for level in range(2):
        start = 1.1 if level else 8.9
        step = .39 if level else -.39
        for n in range(20):
            z = 5*level+(n+1)*.25
            a.B(22.54,start+(n+.5)*step,z-.127,1.77,.42,.254,'d88c48',.034)
            a.B(22.54,start+(n+.5)*step,z-.043,1.78,.42,.088,'ffcb77',.032)
        for x in [21.72,23.36]:
            for n in [0,5,10,15,20]:
                a.B(x,start+step*n,level*5+.25*n+.59,.131,.136,1.18,'c3763b')
            for h in [-.19,1.13]:
                a.R((x,start,5*level+h),(x,start+step*20,5*level+5+h),.099,'eaa254')
    for i, y in enumerate([8.9,1.1,8.9]):
        a.B(21.70,y,5*i-.15,3.54,1.7,.284,'cc7c37',.047)
        a.B(21.7,y,5*i-.061,3.54,1.72,.12,'ffca78')
        edge = y+(.79 if i!=1 else -.79)
        a.B(21.75,edge,5*i+1.03,3.5,.132,.131,'ffd092')
        for x in [20.1,21.73,23.36]:
            a.B(x,edge,5*i+.52,.13,.13,1.04,'b56f34')
        a.B(23.36,y,5*i+1.03,.132,1.66,.132,'ffd092')
    for x in (.12,19.9):
        for y in (.12,9.85):
            a.B(x,y,4.92,.22,.21,9.84,'fff2cd',.04)
            for h in (0,5):
                a.B(x,y,h+.19,.32,.33,.38,'288a89',.045)


def pack(name, mat):
    # Rounded edges matter at room scale. Drop tiny bevels and simplify repeated
    # spheres for the miniature, without touching the high-res offline render.
    objects = [o for o in bpy.context.scene.objects if o.type in ('MESH','CURVE')]
    for ob in objects:
        if max(ob.dimensions)<.64: ob.modifiers.clear()
        for mod in ob.modifiers:
            if mod.type=='BEVEL': mod.segments=1
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    merged=bmesh.new()
    small=bmesh.new()
    bmesh.ops.create_uvsphere(small,u_segments=12,v_segments=8,radius=1.)
    for face in small.faces: face.smooth=True
    sphere=bpy.data.meshes.new("Miniature")
    small.to_mesh(sphere)
    small.free()
    palette=array('f')
    for ob in objects:
        src=ob.evaluated_get(deps)
        mesh=sphere if ob.name.startswith('Dome') else src.to_mesh()
        n=len(merged.verts)
        merged.from_mesh(mesh)
        merged.verts.ensure_lookup_table()
        for idx in range(n,len(merged.verts)):
            v=merged.verts[idx]
            v.co=ob.matrix_world @ v.co
        palette.extend(array('f',ob.data.materials[0].diffuse_color)*(len(merged.verts)-n))
        if mesh!=sphere: src.to_mesh_clear()
    for ob in objects: bpy.data.objects.remove(ob,do_unlink=True)
    data=bpy.data.meshes.new(name)
    merged.to_mesh(data)
    merged.free()
    print(name,len(data.vertices),'vertices')
    colors=data.color_attributes.new(name="Tint",type='BYTE_COLOR',domain='POINT')
    colors.data.foreach_set('color',palette)
    data.materials.append(mat)
    return bpy.data.objects.new(name,data)


def paint():
    mat=bpy.data.materials.new('Paint')
    mat.use_nodes=True
    tree=mat.node_tree
    shader=next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED')
    color=tree.nodes.new('ShaderNodeVertexColor')
    color.layer_name="Tint"
    tree.links.new(color.outputs[0],shader.inputs['Base Color'])
    shader.inputs['Roughness'].default_value=.85
    return mat


def save(parts,path):
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        bpy.context.scene.collection.objects.link(part)
        part.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',
        use_selection=True,export_animations=False,export_cameras=False,
        export_vertex_color='ACTIVE',export_texcoords=False)


def export(a,dest):
    mat=paint()
    parts=[pack('Studio',mat)]
    for build,name in [(cloud_levels.cafe,'Cafe'),(cloud_levels.garden,'Garden'),(staircase,'Stairs')]:
        build(a)
        parts.append(pack(name,mat))
    save(parts,dest/'studio.glb')


if __name__=='__main__':
    # HQ's character generator owns a fresh Blender scene. Run in a separate
    # invocation without '--' to keep its portrait render jobs independent.
    import hq_people
    mat=paint()
    people=[]
    for idx in range(7):
        hq_people.build(idx,False)
        people.append(pack('Pal%d'%idx,mat))
    save(people,hq_people.root/'assets/morning/office/staff.glb')
