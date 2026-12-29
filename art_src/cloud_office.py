"""Mint Studio. Blender -b -t 6 -P art_src/cloud_office.py -- office mask tour
The playable floor and the miniature have one plan. Never replace the classic art.
"""
from pathlib import Path
import sys
from math import cos, sin, pi
import bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'art_src'))
import hq as a
from hq import B, S, T, R, group

dest = root/'assets/morning/office'
dest.mkdir(parents=True, exist_ok=True)
ivory, honey, teal, ink = 'fff4cf', 'e99d4c', '159688', '19455b'


def flowers(x, y, z, count):
    B(x,y,z+.106,count*.29+.14,.39,.21,'cb7046',.055)
    B(x,y,z+.213,count*.29+.18,.421,.085,'f5ad61',.028)
    for j in range(count):
        dx = x+(j-(count-1)/2)*.29
        h = z+.4+.055*sin(2*j)
        S(dx,y,h-.114,.195,.174,.149,'579842')
        for k in range(5):
            t = 2*pi*k/5
            S(dx+.082*sin(t),y+.12-.037*cos(t),h+.069*cos(t),.061,.053,.063,
              [ivory,'ffbd21','ff7651'][j%3])
        S(dx,y+.155,h,.056,.056,.056,'ff982b')


def orange_tree(x,y):
    T(x,y,.31,.429,.62,'ca7542',12)
    T(x,y,.63,.55,.134,honey)
    T(x,y,1.21,.125,1.25,'9b6136',8)
    for i in range(5):
        ang = 2*pi*i/5
        S(x+.46*cos(ang),y+.44*sin(ang),1.925+.18*sin(i*4),.623,.57,.61,['599b45','7fb733'][i%2])
    S(x,y,2.4,.72,.68,.66,'97c83b')
    for i in range(9):
        ang = 2*pi*i/9
        u,v,h=x+.96*cos(ang),y+.96*sin(ang),2.03+.31*cos(i*5)
        S(u,v,h,.155,.156,.178,'ff9516')
        S(u+.071,v,h+.154,.103,.061,.057,'4a8b39',(0,-.36,0))


def mint_studio():
    # Native camera, furniture passes, collision and character anchors stay aligned.
    import hq_desks
    hq_desks.PALETTES = (
        ('176967','1db89a','b0f3d9','8cd9c7','259789'),
        ('a84324','ff6b32','ffdc96','ffbf79','ed823e'),
        ('215488','3498db','bee8fe','98ccef','3b85b8'))
    a.studio()
    s=a.s
    for ob in list(s.objects):
        name=ob.users_collection[0].name
        # Keep the elevator, reception, appliances, seats and ten original depth passes.
        if name in ('Plinth','Envelope') or (name=='White oak and stone' and ob.location.z>0):
            bpy.data.objects.remove(ob,do_unlink=True)
    # Colour changes are confined to this clean build.
    for old,new in {'ebd0a9':'ffd692','e5c59e':'ffc87b','e5cba8':'fad08a','e8cfac':'ffd897',
                    'e6f4e8':'103850','459796':'ffae34','83c3bc':'35e3cd','d7624d':'ffdf72',
                    'd8a779':'e7ae65','e7ba85':'ffc674','a4cec0':'4cc1aa','94b9ab':'25877e',
                    '526071':'233f58','487879':'4bbdb3','9ac4bf':'69c7be','a05d3d':'ea773e',
                    'c28a59':'eeae5d','9a6246':'b66e39','e0cfb9':'7cb5ba'}.items():
        if old not in a.b.mats: continue
        m=a.b.mats[old]
        m.diffuse_color=a.b.rgb(new)
        next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs['Base Color'].default_value=m.diffuse_color

    group('Sky deck')
    B(10,5,-.31,20.42,10.5,.29,'166b87',.096)
    B(10,5,-.151,20.54,10.46,.16,ivory,.065)
    B(10,5,-.082,20.2,10.2,.103,honey,.03)
    for x in [0,5.72,9.8,14.26,20]:
        B(x,0,1.46,.17,.2,2.94,ivory,.034)
    B(10,0,2.95,20.38,.23,.184,'298baf',.045)
    B(10,.015,2.726,20.2,.113,.069,ivory)
    B(10,0,.39,20,.128,.8,'78b8c1')
    for x in [0,20]:
        B(x,1.98,2.908,.18,4.1,.183,ivory)
        B(x,3.93,1.48,.18,.18,2.91,ivory)
        B(x,5,.36,.115,10,.72,'a8d6d4')
        B(x,5,.771,.166,10.12,.123,honey)
        for y in [6.95,9.98]: B(x,y,.458,.187,.191,.926,ivory)
    for x in [5.74,9.8,14.23]:
        B(x,1.04,1.23,.14,2.08,2.46,'aad9d5')
        B(x,3.16,.395,.153,2.32,.785,'8ccbc2')
        B(x,3.16,.82,.178,2.43,.083,ivory)
        B(x,2.06,1.24,.176,.14,2.5,'d48048')
        B(x,4.3,.46,.18,.17,.92,honey)

    group('Mint awning')
    for j in range(11):
        x=10.08+.378*j
        color = 'ff6535' if j%2==0 else 'fff3d7'
        B(x,.495,2.794,.38,1.26,.093,color,.032,(.234,0,0))
        B(x,1.101,2.563,.378,.113,.225,color,.055)
    for x in [10.12,13.82]: R((x,.12,2.1),(x,1.06,2.61),.037,honey)
    # Cushioned window seat behind the conference table.
    group('Reading bench')
    B(2.4,1.11,.939,3.75,.272,.79,'157d78',.13)
    for x in [1.205,2.4,3.595]:
        B(x,1.251,.931,1.177,.318,.747,'2ebfae',.124)
        B(x,1.493,.619,1.173,.757,.202,'5bdbc0',.098)
    for x in [.57,4.23]:
        B(x,1.406,.694,.27,.907,.641,'209f95',.125)
        B(x+(.282 if x<1 else -.282),1.493,.933,.484,.227,.468,'ffb338' if x<1 else ivory,.091,(0,.3,0))

    group('Orchard balconies')
    for x in [-.56,20.56]:
        B(x,2,-.108,1.216,4.04,.228,teal,.084)
        B(x,2,.008,1.256,4.12,.098,ivory,.042)
        orange_tree(x,1.61)
    for x in (.99,6.56,13.39,19.01): flowers(x,9.91,.0,6)
    # A woven runner in the main aisle. Keep all walking surfaces flush.
    B(10,5.57,.013,17.26,1.26,.022,'56bfaf',.01)
    for x in (1.49,1.606,18.394,18.51):
        B(x,5.57,.028,.048,1.22,.007,ivory,.002)
    for y in (5.033,6.107): B(10,y,.029,17.25,.029,.006,'bff0d9',.001)
    group('Daylight')
    s.render.film_transparent=True
    for ob in s.objects:
        if ob.type=='LIGHT': ob.data.energy *= .59
    a.b.lamp(-3,-2,12,2180,2.75,(9,-5,0),'fff2d5')
    s.view_settings.look='AgX - Medium High Contrast'


def tower_source(s):
    """Keep editable objects and floor collections before real-time mesh batching."""
    import cloud_export
    import cloud_levels
    from mathutils import Vector
    def group_floor(name, groups, lift):
        layer = bpy.data.collections.new(name)
        s.collection.children.link(layer)
        for child in groups:
            layer.children.link(child)
            s.collection.children.unlink(child)
            for ob in child.objects:
                ob.location.z += lift
    group_floor("02 - Mint Studio", [g for g in s.collection.children
                if g.name not in ('Daylight','Camera and softboxes')], 5)
    for builder,label,z in [(cloud_levels.cafe,"01 - Citrus Cafe",0),
                            (cloud_levels.garden,"03 - Wisteria Garden",10),
                            (cloud_export.staircase,"Stairs",0)]:
        before=set(s.collection.children)
        builder(a)
        group_floor(label,set(s.collection.children)-before,z)
    for ob in s.objects:
        if ob.type=='LIGHT': ob.location.z += 10
    camera=s.camera
    camera.data.ortho_scale=34
    aim=Vector((11.2,-5,6.3))
    camera.location=aim+Vector((-7,-39,8.5))
    camera.rotation_euler=(aim-camera.location).to_track_quat('-Z','Y').to_euler()
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            v=area.spaces.active
            v.region_3d.view_perspective='CAMERA'
            v.region_3d.view_camera_zoom=10
            v.shading.color_type='MATERIAL'
            v.overlay.show_overlays=False
    bpy.context.preferences.filepaths.save_version=0
    s.render.filepath='//tower-preview.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src/cloud_tower.blend'),compress=True)


def build(job):
    a.setup(False,job=='preview')
    mint_studio()
    s=a.s
    if job=='source':
        tower_source(s)
        return
    if job=='tour':
        import cloud_export
        cloud_export.export(a,dest)
        return
    if job=='mask':
        a.masks()
    elif job=='office':
        s.cycles.samples=15
        s.render.filepath='//../assets/morning/office/office.png'
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src/cloud_office.blend'),compress=True)
    elif job!='preview':
        raise ValueError(job)
    s.render.filepath=str(dest/(job+'.png'))
    bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    for job in a.jobs if '--' in sys.argv else ['office','mask','tour','source']:
        build(job)
