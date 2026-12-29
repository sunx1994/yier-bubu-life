"""Export model-space animation for the offline 2D costume pass. Python 3 + NumPy.
Uses the Blender GLBs, pose channels and the same pose functions as the sprite studio.
No Blender UI, GPU, changes to the source rigs or edits of the original sprites.
"""
from pathlib import Path
import struct, json, sys, math
from math import sin, cos, pi
import numpy as np

art = Path(__file__).resolve().parents[1]
assets = art.parent / 'assets'
motion = art / 'bear_plush/motion_27/work'
out = Path(sys.argv[1])
out.mkdir(exist_ok=True, parents=True)
styles = ['berry','marina','lemon','luna','fern']
rigs = [{}, {}]

def transform(loc=(0,0,0), rot=(0,0,0), scale=(1,1,1)):
    x,y,z = rot
    a,b,c = map(cos,rot)
    d,e,f = map(sin,rot)
    m = np.eye(4)
    m[:3,:3] = np.array([[b*c,c*e*d-a*f,a*c*e+d*f],[b*f,a*c+d*e*f,a*e*f-c*d],[-e,b*d,a*b]]) * scale
    m[:3,3] = loc
    return m

def around(center, rot, scale=(1,1,1), move=(0,0,0)):
    return transform(np.array(center)+move,rot,scale) @ transform(-np.array(center))

def glb(name):
    with (assets/(name+'.glb')).open('rb') as f:
        f.seek(12)
        n,t = struct.unpack('<II',f.read(8))
        doc = json.loads(f.read(n))
        f.read(8)
        data = f.read()
    def read(i):
        a = doc['accessors'][i]
        v = doc['bufferViews'][a['bufferView']]
        t = {5126:'f',5123:'H',5121:'B',5125:'I'}[a['componentType']]
        arr = np.frombuffer(data,dtype=t,offset=v.get('byteOffset',0)+a.get('byteOffset',0),
                            count=v['byteLength']//np.dtype(t).itemsize).reshape(a['count'],-1)
        return arr/np.iinfo(t).max if a.get('normalized') else arr
    return doc,read

# The renderer gets one copy of the bind meshes and a matrix per joint per shot.
joints = ['Spine','Head','Tail','PackAnchor','ArmL','ArmR','LegL','LegR','KneeL','KneeR']
def library(bear):
    pieces = []
    for custom, name in enumerate(['bear3d_core/'+['yier','bubu'][bear], 'morning/closet/outfits']):
        doc,read = glb(name)
        if not custom:
            nodes = doc['nodes']
            bones = [nodes[i]['name'] for i in doc['skins'][0]['joints']]
            def traverse(i,base):
                n = nodes[i]
                xyz = base+np.array(n.get('translation',[0.,0.,0.]))
                if n['name'] in joints: rigs[bear][n['name']] = xyz
                for child in n.get('children',[]): traverse(child,xyz)
            traverse(doc['skins'][0]['joints'][bones.index('Root')],np.zeros(3))
        for mesh in doc['meshes']:
            key = mesh['name']
            if custom:
                label,joint = key.split('_')
                style = next(i for i,s in enumerate(styles) if label.startswith(s))
                layer = {'Top':1,'Pants':7,'Shoes':13,'':19}[label[len(styles[style]):]]+style
            elif key not in ['Body','BareTop','Top','Pants','Shoes','Pack']: continue
            else:
                layer = dict(Body=25,BareTop=26,Top=0,Pants=6,Shoes=12,Pack=24)[key]
            for p in mesh['primitives']:
                a = p['attributes']
                v,n = (read(a[k])[:,[0,2,1]] * [1,-1,1] for k in ('POSITION','NORMAL'))
                if custom:
                    if bear: v *= [1.044,1.022,1.03] if joint=='Head' else [1.073,1.089,1.03]
                    ids = np.full(len(v),joints.index(joint))
                else:
                    lookup = np.array([joints.index(k) if k in joints else 0 for k in bones])
                    ids = lookup[read(a['JOINTS_0'])[:,0]]
                rgb = read(a['COLOR_0'])[:,:3]
                pieces.append((layer,np.column_stack((v,n,rgb,ids)),read(p['indices'])))
    with (out/str(bear)).open('wb') as f:
        for layer,v,t in pieces:
            f.write(struct.pack('iii',layer,len(v),len(t)))
            v.astype('f').tofile(f)
            t.astype('i').tofile(f)
for bear in range(2): library(bear)

def export(key,actors,width,height,span,focus=1.52,angle=pi/15):
    if len(sys.argv)>2 and key not in sys.argv[2:]: return
    path = out/(key.replace('/','-')+'.pose')
    scale = width/span
    projection = np.array([[scale,0,0,width/2],[0,-sin(angle)*scale,-cos(angle)*scale,height/2+focus*cos(angle)*scale],
                           [0,-cos(angle),sin(angle),0],[0,0,0,1]])
    with path.open('wb') as f:
        f.write(struct.pack('iii',width,height,len(actors)))
        for bear,m in actors.items():
            f.write(struct.pack('i',bear))
            np.array([projection @ m[k] for k in joints],dtype='f').tofile(f)

# Original short-plush Yier uses separate pivots. Preserve the corrected foot contacts.
extent = json.loads((motion/'extent.json').read_text())
for entry in json.loads((motion/'poses.json').read_text())['keys']:
    key,c = entry['name'],entry['channels']
    if key in ('sleep','yawn','eat','sip','type'): continue
    walk = key.startswith(('walk','down','back')) and key!='back'
    sit = key=='sit'
    pos,rot,scale = c['Panda']
    pos[2] *= .53 if walk else 1.
    dz = extent[key]['correct_z']
    if not walk and not sit: pos[2] += dz
    root = transform(pos,rot,scale)
    m = dict(Spine=root,Tail=root,PackAnchor=root)
    loc,rot,_ = c['Head']
    m['Head'] = root @ transform(loc,rot) @ transform(-rigs[0]['Head'])
    for i,s in [(1,'L'),(-1,'R')]:
        loc,rot,_ = c['Leg '+str(i)]
        if walk or sit: loc[2] += dz
        if sit: rot[0] = -1.1
        pivot = rigs[0]['Leg'+s]
        m['Leg'+s] = root @ around(pivot,(rot[0],0,i*(.042 if walk else .199 if sit else 0)),move=(0,loc[1],loc[2]-.447))
        m['Knee'+s] = m['Leg'+s] @ around(rigs[0]['Knee'+s],(.835 if sit else 0,0,0))
        loc,rot,sc = c['Sleeve '+str(i)]
        swing = rot[0]+.116-.048 if walk else rot[0]+.116 if sit else 0
        m['Arm'+s] = root @ around(rigs[0]['Arm'+s],(swing,0,0),sc)
    export('bear/'+key,{0:m},320,320,3.335,1.442)
    if key in ('front','idle'): export('bear/'+key+'_blink',{0:m},320,320,3.335,1.442)

# Run only the original numeric keyframe sections, with a lightweight bone adapter.
class XYZ:
    def __init__(self,values=(0,0,0)): self.x,self.y,self.z = values
    def __iter__(self): return iter((self.x,self.y,self.z))
class Bone:
    def __setattr__(self,k,v):
        object.__setattr__(self,k,XYZ(v))
class Rig:
    def __init__(self,index): self.index = index
bubu,yier = Rig(1),Rig(0)
def pose(rig,x,yaw,lift=0):
    rig.location = XYZ((x,0,lift))
    rig.yaw = yaw
    rig.p = {key:Bone() for key in joints}
    for b in rig.p.values():
        b.location = b.rotation_euler = (0,0,0)
        b.scale = (1,1,1)
    return rig.p
def matrices(rig):
    s = 1.035 if rig==bubu else 1.
    root = transform(tuple(rig.location),(0,0,rig.yaw),(s,s,s))
    m = {}
    for k,b in rig.p.items():
        parent = root
        if k.startswith('Knee'): parent = m['Leg'+k[-1]]
        elif not k.startswith('Leg') and k!='Spine': parent = m['Spine']
        m[k] = parent @ around(rigs[rig.index][k],tuple(b.rotation_euler),tuple(b.scale),tuple(b.location))
    return m
def render(name,pair=False):
    if name.startswith('wake'): return  # bed and rising use the unmodified studio footage
    actors = {r.index:matrices(r) for r in (yier,bubu) if abs(r.location.x)<4}
    export('morning/'+folder+name,actors,576 if pair else 288,288,6.94 if pair else 3.47)
lids = []
def animate(filename,start,stop=None):
    source = (art/('bear3d_lab/'+filename+'.py')).read_text()
    code = source[source.index(start):]
    if stop: code = code[:code.index(stop)]
    exec(compile(code,filename,'exec'),globals())
folder = ''
animate('morning','pose(yier,8,0)')
folder = 'breakfast/'
animate('breakfast','def blink(')
folder = 'night/'
animate('goodnight','def blink(','def fabric(')
folder = 'grocery/'
def bake(name,w,h,span):
    actors = {r.index:matrices(r) for r in (yier,bubu) if abs(r.location.x)<4}
    export('morning/'+folder+name,actors,w,h,span)
animate('grocery','# One paw reaches','for obj in s.objects:')
folder = 'comfort/'
for i in range(7):
    u = i/6
    pose(yier,9,0)
    p = pose(bubu,0,-.39+.13*u,-.04*u)
    p['Spine'].rotation_euler.x = .12*u
    p['Head'].rotation_euler = (.04+.29*u,-.106*u,-.16+.1*u)
    p['ArmR'].rotation_euler = (-.48*u,.13*u,.1*u)
    render('gate%02d'%i)
