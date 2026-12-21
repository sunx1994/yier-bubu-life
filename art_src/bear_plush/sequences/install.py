"""Install only the known player files. Leave unrelated sprites and .import metadata in place."""
from pathlib import Path
from shutil import copyfile
from PIL import Image
P=Path(__file__).resolve().parents[1]
D=P/'local/full'
A=P.parents[1]/'assets'
counts=dict(rise=20,stretch=20,flop=20,coffee=20,bread=20,play=28,chat=20,rest=20,sitdown=14,type=24,eat=24)
names=[Path('motion',k,'%02d.png'%n) for k,v in counts.items() for n in range(v)]
for pattern,qty in [('diner/bite_*.png',20),('staff/sip_*.png',20),('staff/hold_*.png',25),('city/scooter_*.png',14),('clips/wash*.jpg',20)]:
    files=sorted(f.relative_to(A) for f in A.glob(pattern) if 'park' not in f.stem)
    if len(files)!=qty:raise ValueError((pattern,qty,files))
    names.extend(files)
for name in names:
    with Image.open(D/'frames'/name) as im, Image.open(A/name) as old:
        im.load()
        if name.parts[0]=='clips':
            assert im.size==(808,352) and im.mode=='RGB'
        else:
            assert im.mode=='RGBA' and im.size==old.size,(name,im.mode,im.size,old.size)
            a=im.getchannel('A')
            assert a.getextrema()==(0,255) and not any(a.crop(box).point(lambda v:255 if v>100 else 0).getbbox() for box in [(0,0,im.width,1),(0,im.height-1,im.width,im.height),(0,0,1,im.height),(im.width-1,0,im.width,im.height)]),name
for name in names:
    copyfile(D/'frames'/name,A/name)
    assert (A/name).read_bytes()==(D/'frames'/name).read_bytes()
print('Installed and verified',len(names),'player textures')
