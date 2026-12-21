"""Lay out native Blender PNGs without any retouching."""
from pathlib import Path
from PIL import Image,ImageFont,ImageDraw
root=Path(__file__).resolve().parents[1]
r=root/'renders'
bg='#f6f2eb'
ink='#372e28'
light='#79685b'
def font(sz,bold=False):
    return ImageFont.truetype('/System/Library/Fonts/Hiragino Sans GB.ttc',sz,index=2 if bold else 0)
def title(d,x,y,t,sz=36,bold=True,fill=ink):
    d.text((x,y),t,font=font(sz,bold),fill=fill,anchor='lm')
def source(tag,view):
    f=root/'work'/(tag+'.png') if tag.startswith('solid') else r/(tag+'_'+view+'.png')
    im=Image.open(f).convert('RGB')
    assert im.size==(1024,1024)
    return im
def pair(prev,now,out,oldlabel,newlabel,head,sub):
    im=Image.new('RGB',(2152,2330),bg);d=ImageDraw.Draw(im)
    title(d,44,62,head,46);title(d,44,121,sub,28,False,light)
    for x,tag,txt in ((40,prev,oldlabel),(1088,now,newlabel)):
        title(d,x,195,txt,32)
        for y,v in ((232,'front'),(1274,'left45')):
            im.paste(source(tag,v),(x,y))
    im.save(root/out)
def issue():
    im=Image.new('RGB',(2152,2330),bg);d=ImageDraw.Draw(im)
    title(d,44,62,'黑点排查  /  单独切换原模型的 Fleece 毛片',45)
    title(d,44,121,'上排为实体视图复现，下排为相同主光和补光下的 Cycles 渲染。关闭毛片后，头顶暗刺和脸上的直边同时消失。',27,False,light)
    for x,tag,lab,key in ((40,'00_base','开启原毛片','solid_with'),(1088,'01_no_fleece','关闭原毛片','solid_without')):
        title(d,x,195,lab,32)
        im.paste(source(key,''),(x,232));im.paste(source(tag,'front'),(x,1274))
    im.save(root/'comparisons/diagnosis.png')
stages=[
 ('00_base','原始模型','第 2 帧背包站姿，校正根节点和头部偏航，固定棚拍条件。'),
 ('01_no_fleece','关闭原毛片','保留原材质，只关闭六组 Fleece。眼睛上方的直边和耳朵上的暗点消失。'),
 ('02_clay','原始白模','用同一种哑光材质检查原轮廓。下巴收得快，脚底弧度较大。'),
 ('03_shape','第一轮塑形','调整原头部截面，降低脸颊最宽点，拉平下巴。外移耳朵，缩短双手，放宽腿距并压平鞋底。'),
 ('04_soft','第二轮塑形','缓和侧脸转折，微收耳高，让上臂向前抱，收拢裤腿内侧，调整领口滚边。'),
 ('05_face','五官与腮红','恢复衣物颜色，眼睛外移和下移，沿脸面压薄眼口，重做浅笑和舌尖，腮红沿低位脸颊渐隐。'),
 ('06_fabric','布料与皮革','头部改用奶白底绒，降低睡衣饱和度，压低背包反光，补上侧袋和拖鞋缝线。'),
 ('07_pile','第一版短绒','以曲线替换三角毛片，在眼口周围逐渐压短纤维。修正袖花位置，减轻布面色斑。'),
 ('08_combed','梳理短绒','缩短沿表面延伸的毛束并减轻打旋，调浅腮红，略收颊上轮廓。保留原毛根分布。')]
def sequence(start=1):
    for i in range(start,len(stages)):
        a,lab,_=stages[i-1]
        b,new,note=stages[i]
        pair(a,b,'comparisons/%02d.png'%i,lab,new,'%02d   /   %s      ·      正面与左前 45°'%(i,new),note)
stages.append(('09_detail','材质收尾','给睡衣加一层细短的棉绒，柔化耳缘和下巴暗部，把嘴角收成圆头绣线。'))
stages.append(('final','正式渲染','独立进程重新打开静态工程。保持模型和机位不变，采样上限由 24 提升至 48，检查眼口与绒毛边缘。'))
def final():
    sequence(9)
    pair('00_base','final','before_after.png','修改前   /   原始模型','修改后   /   短绒静态版','小熊  /  静态角色对照','上排为正面，下排为角色左前 45°。两列使用相同的正交相机、柔光、暖灰背景和站位。')
    im=Image.new('RGB',(2064,1024),bg)
    for idx,v in enumerate(['front','left45']):im.paste(source('final',v),(1040*idx,0))
    im.save(root/'two_views.png')
if __name__=='__main__':
    issue()
    sequence(1)
    final()
