"""Check the native Blender output. Export plain PNG files to an archive, no modifiers."""
from pathlib import Path
import csv,hashlib,json,zipfile
from PIL import Image, ImageDraw
import numpy as np
from sheets import tile, field, save_loop, text, PAPER, TEAL, NAMES, ROOT
src=ROOT/'png';review=ROOT/'review';game=ROOT.parents[2]/'assets/bear'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for line in (ROOT/'work/original.sha256').read_text().splitlines():
    expected,file=line.split('  ',1)
    assert sha(ROOT/file)==expected,file
assert sorted(p.name for p in src.iterdir())==sorted(p.name for p in game.glob('*.png'))==sorted(n+'.png' for n in NAMES)
settings=json.loads((ROOT/'work/verified.json').read_text())
assert list(settings)==NAMES
rows=[]
images={}
for idx,name in enumerate(NAMES,1):
    f=src/(name+'.png')
    assert f.read_bytes()[24:26]==bytes([8,6])
    im=Image.open(f)
    assert im.format=='PNG' and im.mode=='RGBA' and im.size==(320,320)
    im.load()
    images[name]=im
    alpha=im.getchannel('A')
    assert alpha.getextrema()==(0,255)
    x,y,right,bottom=alpha.getbbox()
    assert min(x,y,320-right,320-bottom)>=5
    silhouette=alpha.point(lambda v:255 if v>=128 else 0).getbbox()
    # Verify the actual pink outsole pixels in each RGBA frame. The sleeping paw is lower.
    r,g,b,a=np.asarray(im,dtype=int).transpose(2,0,1)
    pink=(r>g*1.075)&(b>g*1.03)&(a>=128)&(np.arange(320)[:,None]>230)
    sole=np.nonzero(pink)[0].max()+1
    assert sole==300,(name,sole)
    assert silhouette[-1]==300 or name=='sleep'
    rows.append([idx,f.name,320,320,'RGBA8',160,300,int(sole),x,y,320-right,320-bottom,sha(f)])
assert len({row[-1] for row in rows})==27
for k,l in [('idle','idle_blink'),('front','front_blink'),('sit','type')]:
    a=np.array(images[k].getchannel('A'));b=np.array(images[l].getchannel('A'))
    # No changes to the head contour between paired idle or desk poses.
    assert np.array_equal(a[:188]>=128,b[:188]>=128),(k,l)
with open(review/'frames.csv','w',encoding='utf-8-sig',newline='') as f:
    csv.writer(f).writerows([['帧','文件','宽','高','格式','锚点 X','锚点 Y','鞋底下边界','左留白','上留白','右留白','下留白','SHA-256'],*rows])
bundle=ROOT/'bear_plush_27_png.zip'
with zipfile.ZipFile(bundle,'w',compression=zipfile.ZIP_STORED) as z:
    for n in NAMES:z.write(src/(n+'.png'),n+'.png')
with zipfile.ZipFile(bundle,'r') as z:
    assert z.testzip()==None and len(z.namelist())==27
    for n in z.namelist():assert (src/n).read_bytes()==z.read(n)
print('Verified 27 distinct native PNGs, silhouettes, y=300, filenames, archive bytes and source hashes.')
print('Min margins LTRB',np.min([row[8:12] for row in rows],axis=0))
# Synchronized blink and work toggles for visual registration checks.
canvas=[]
for t in range(34):
    pic=Image.new('RGB',(1032,410),PAPER);ctx=ImageDraw.Draw(pic)
    for col,(main,alt,tag) in enumerate([('front','front_blink','正面眨眼'),('idle','idle_blink','待机眨眼'),('sit','type','坐姿与打字')]):
        name=alt if (t in (31,32) if col<2 else t%2==1) else main
        x=18+338*col
        text(ctx,x,35,tag,23,'heavy')
        text(ctx,x+318,35,name,19,'id',TEAL,'rm')
        pic.paste(tile(field(True),images[name]),(x,66))
    canvas.append(pic)
save_loop(canvas,[110]*31+[70,70,150],review/'paired.gif')
for name,count in [('walking',24),('walk',8),('back',4),('down',4),('paired',34)]:
    with Image.open(review/(name+'.gif')) as im:
        assert im.n_frames==count
        assert im.info['loop']==0
        im.seek(im.n_frames-1); im.load()
