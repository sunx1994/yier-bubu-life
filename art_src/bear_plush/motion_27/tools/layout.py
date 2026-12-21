"""Offline contact sheet using the project's own Godot canvas layout."""
from pathlib import Path
from math import sin,cos
import numpy as np
from PIL import Image,ImageDraw
from sheets import font, text, INK, PAPER, TEAL
P=Path(__file__).resolve().parents[1]
A=P.parents[2]/'assets'
def bg(key):
    return Image.open(A/(key+'.png')).convert('RGBA').resize((1280,720),Image.Resampling.LANCZOS)
def shadow(base,x,y,w,h,strength):
    v,u=np.mgrid[0:h,0:w]
    r=np.sqrt(((u+.5)/w-.5)**2+((v+.5)/h-.5)**2)*2
    alpha=(np.interp(r,[0,.47,1],[1,.76,0])*strength*255).astype('uint8')
    layer=Image.new('RGBA',(w,h),(46,28,31))
    layer.putalpha(Image.fromarray(alpha))
    base.alpha_composite(layer,(int(x-w/2),int(y-h/2)))
def preview(name):
    if name in ('sit','type'):
        scene=bg('office');x,y,size,angle=657,448,237,0
        area=(410,153,910,503)
    elif name=='sleep':
        scene=bg('bedroom');x,y,size,angle=687,403,270,.2
        area=(424,132,924,482)
        for params in [(699,382,253,78,.48),(723,400,138,34,.35),(679,413,67,14,.28)]:shadow(scene,*params)
    else:
        scene=bg('bedroom');x,y,size,angle=534,516,241,0
        area=(284,222,784,572)
        shadow(scene,x+4,y-2,160,46,.42)
    a,b=cos(angle)*320/size,sin(angle)*320/size
    matrix=(a,b,160-a*x-b*y,-b,a,300+b*x-a*y)
    pic=Image.open(P/'png'/(name+'.png'))
    scene.alpha_composite(pic.transform(scene.size,Image.Transform.AFFINE,matrix,resample=Image.Resampling.BICUBIC))
    if name in ('sit','type'):scene.alpha_composite(bg('desk'))
    return scene.crop(area).convert('RGB')
if __name__=='__main__':
    sheet=Image.new('RGB',(1092,1366),PAPER);d=ImageDraw.Draw(sheet)
    text(d,34,55,'小熊动作  /  场景定位检查',36,'heavy')
    text(d,1058,58,'游戏绘制坐标模拟',20,'heavy',TEAL,'rm')
    for i,(key,label) in enumerate([('front','站立'),('sleep','卧姿'),('sit','就座'),('type','打字'),('eat','吃面'),('yawn','伸懒腰')]):
        x=34+524*(i%2);y=103+i//2*418
        sheet.paste(preview(key),(x,y))
        text(d,x+2,y+376,label,21,'heavy')
        text(d,x+498,y+376,key+'.png',17,'id',TEAL,'rm')
    sheet.save(P/'review/placement.png')
