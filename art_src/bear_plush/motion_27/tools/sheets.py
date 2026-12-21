"""Review only. Show the original PNG canvases, without trimming, recentering or scaling."""
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
NAMES = (
    "front idle back sit sleep walk0 walk1 walk2 walk3 walk4 walk5 walk6 walk7 "
    "front_blink idle_blink type yawn eat sip back0 back1 back2 back3 down0 down1 down2 down3"
).split()
GROUPS = (
    ("站姿与日常动作", [
        ("front", "正面"), ("front_blink", "正面眨眼"), ("idle", "待机"), ("idle_blink", "待机眨眼"),
        ("back", "背面"), ("sit", "坐姿"), ("type", "打字"), ("sleep", "睡眠"),
        ("yawn", "哈欠"), ("eat", "吃面"), ("sip", "喝咖啡"),
    ]),
    ("侧向行走", [(f"walk{i}", "侧向") for i in range(8)]),
    ("正面与背面行走", [(f"down{i}", "正面") for i in range(4)] + [(f"back{i}", "背面") for i in range(4)]),
)
PAPER, INK, SECOND, TEAL = "#f9f6ef", "#302621", "#66554c", "#226358"
FIELD, GUIDE, TICK, RULE = "#adbebf", "#829b9d", "#3e6467", "#d4ccc0"
STEP, MARGIN = 344, 52
WIDTH = MARGIN * 2 + STEP * 4 - 24

@lru_cache(None)
def font(kind, size):
    family, index = {
        "zh": ("Hiragino Sans GB", 0), "heavy": ("Hiragino Sans GB", 2),
        "id": ("Menlo", 0), "bold": ("Avenir Next", 2),
    }[kind]
    return ImageFont.truetype(f"/System/Library/Fonts/{family}.ttc", size, index=index)

def text(d, x, y, t, size, kind="zh", fill=INK, anchor="lm"):
    d.text((x, y), t, font=font(kind, size), fill=fill, anchor=anchor)

def field(guides):
    bg = Image.new("RGB", (320,320), FIELD)
    if guides:
        d = ImageDraw.Draw(bg)
        d.line((0,300,319,300), fill=GUIDE)
        d.line((0,300,15,300), fill=TICK, width=2)
        d.line((304,300,319,300), fill=TICK, width=2)
        d.line((160,0,160,7), fill=TICK, width=2)
        d.line((160,301,160,319), fill=TICK, width=2)
    return bg

def tile(bg, sprite):
    canvas = bg.copy()
    canvas.paste(sprite, (0,0), sprite)
    return canvas

def overview(images, out):
    # One 320-pixel panel per PNG. Each ID is the original Blender marker.
    sheet = Image.new("RGB", (WIDTH, 3096), PAPER)
    d = ImageDraw.Draw(sheet)
    x0, x1 = MARGIN, WIDTH - MARGIN
    text(d,x0,79,"小熊动作图集",51,"heavy")
    text(d,x1,88,"27 帧    /    320 × 320 px    /    透明 PNG",26,"heavy",TEAL,"rm")
    y = 152
    bg = field(True)
    for n, (name, items) in enumerate(GROUPS):
        d.line((x0,y,x1,y), fill=RULE, width=2)
        text(d,x0,y+42,name,30,"heavy",INK)
        text(d,x1,y+42,f"{len(items):02d} 帧",21,"heavy",SECOND,"rm")
        y += 81
        for j,(key,label) in enumerate(items):
            x,top = x0 + j % 4 * STEP, y + j//4 * 380
            sheet.paste(tile(bg,images[key]), (x,top))
            text(d,x+2,top+344,f"{NAMES.index(key)+1:02d}",22,"bold",TEAL)
            text(d,x+46,top+344,label,21,"heavy")
            text(d,x+318,top+344,key,19,"id",SECOND,"rm")
        if n == 0:
            x, top = x0 + 3*STEP, y+2*380
            text(d,x,top+78,"读图说明",25,"heavy",TEAL)
            for k,note in enumerate(("编号对应 Blender 时间轴。","帧图按原尺寸排布。","青灰底用于观察透明边缘。","底线对应游戏锚点高度。")):
                text(d,x,top+138+40*k,note,20,"zh",SECOND)
            text(d,x,top+313,"(160, 300)",24,"id",TEAL)
        y += ((len(items)+3)//4) * 380 + 10
    assert y <= sheet.height
    sheet.save(out/"overview.png")

def save_loop(frames, delays, path):
    # One shared palette avoids changes to the preview background between frames.
    # Quantize *after* compositing, so partially transparent nap stays antialiased.
    w,h = frames[0].size
    sample = Image.new("RGB", (w, h*len(frames)))
    for i,frame in enumerate(frames):
        sample.paste(frame,(0,h*i))
    palette = sample.quantize(colors=256,method=Image.Quantize.MEDIANCUT)
    indexed = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    indexed[0].save(path,save_all=True,append_images=indexed[1:],loop=0,
                    duration=delays,disposal=1,optimize=False)

def previews(images, out):
    # game.gd and world.gd: normal keyboard speed 230, 17 px/step,
    # vertical velocity multiplier 0.68, vertical texture changes every two steps.
    # The shared loop uses 3 side cycles and 2 vertical cycles in 1.76 s.
    bg = field(False)
    groups = (("walk", "侧向行走", 8), ("down", "正面行走", 4), ("back", "背面行走", 4))
    native = {k:tile(bg,v) for k,v in images.items()}
    for prefix,_,length in groups:
        frames = [native[f"{prefix}{i}"] for i in range(length)]
        ms = 1000 * 17/230 * (1 if length==8 else 2/.68)
        times = [round(ms*i/10)*10 for i in range(length+1)]
        save_loop(frames,[b-a for a,b in zip(times,times[1:])],out/f"{prefix}.gif")
    frames=[]
    for t in range(24):
        canvas=Image.new("RGB",(1032,438),PAPER)
        d=ImageDraw.Draw(canvas)
        for col,(prefix,label,length) in enumerate(groups):
            x=18+338*col
            j = (t if length==8 else t//3) % length
            text(d,x+1,35,label,23,"heavy")
            text(d,x+318,35,f"{prefix}{j}",20,"id",TEAL,"rm")
            canvas.paste(tile(field(True),images[f"{prefix}{j}"]),(x,66))
            cell=320//length
            for k in range(length):
                d.rounded_rectangle((x+k*cell+2,408,x+(k+1)*cell-3,413),radius=2,
                                    fill=TEAL if k==j else RULE)
        frames.append(canvas)
    save_loop(frames,[70,80,70]*8,out/"walking.gif")

def main(src=ROOT/"png",out=ROOT/"review"):
    assert src.resolve()!=out.resolve()
    assert set(p.stem for p in src.glob("*.png"))==set(NAMES)
    images={}
    for key in NAMES:
        with Image.open(src/(key+".png")) as im:
            assert im.size==(320,320) and im.mode=="RGBA",key
            images[key]=im.copy()
    out.mkdir(exist_ok=True,parents=True)
    overview(images,out)
    previews(images,out)
    print("Saved",out)

if __name__=="__main__":
    main()
