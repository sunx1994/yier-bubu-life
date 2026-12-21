"""Install only fully rendered Grok clips, leaving the shared type and eat animations alone."""
import shutil,struct
from pathlib import Path
P=Path(__file__).resolve().parent
dest=P.parents[1]/'assets'
jobs=[]
for clip,folder,count in [('typing','hq/typing',24),('lunch','hq/lunch',24),('stride','motion/stride',8),('shots','shots',24)]:
    for i in range(count):
        name='work_%04d.jpg'%(i+1) if clip=='shots' else '%02d.png'%i
        source=P/'local'/clip/name
        target=dest/folder/name
        data=source.read_bytes()
        if clip=='shots':
            assert data[:2]==b'\xff\xd8' and data[-2:]==b'\xff\xd9',source
        else:
            assert data[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>IIBB',data[16:26])==(320,320,8,6),source
        jobs.append((source,target))
for source,target in jobs:
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(source,target)
    assert source.read_bytes()==target.read_bytes()
print(len(jobs),'Grok animation frames installed')
