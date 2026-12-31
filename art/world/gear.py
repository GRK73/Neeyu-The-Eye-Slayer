# 무기 아이콘과 니유가 쏘는 것. 사용: python art/world/gear.py game → game/player/art/*.png
import sys,os,io
from PIL import Image
from playwright.sync_api import sync_playwright
sys.dont_write_bytecode=True
here=os.path.dirname(os.path.abspath(__file__)); out=os.path.abspath(os.path.join(sys.argv[1],"player","art")); os.makedirs(out,exist_ok=True)
sys.path[:0]=[here+"/../_tools",here+"/../neeyu"]
import draw_parts as D
C=lambda c1,c2,c3:D.cl(D.crescent(330,120,78,-78,0,1),D.LN,9)+D.fl(D.crescent(330,120,78,-78,0,1),c1)+D.fl(D.crescent(330,120,78,-78,0,.74),c2)+D.fl(D.crescent(330,120,78,-78,0,.46),c3)
raw=dict(arrow=(D.P["arrow"],.46),crescent=(C("#05bff5","#b9f0ff","#ffffff"),.5),punch=(D.P["glove"],.75),lance=(D.P["spear"],.5),knife=(D.P["dagger"],.42)); icon=dict(sword="sword",spear="spear",hammer="hammer",staff="staff",bow="bow",gun="gun",glove="glove",dagger="dagger"); TURN=dict(bow=0,glove=22,gun=30)
JS=open(here+"/../mobs/mobs.js",encoding="utf-8").read()
SH=dict(bolt='ci(0,0,46,"#7fe4ff","none",0,`opacity=".3"`)+ci(0,0,37,"#c8f6ff","none",0,`opacity=".55"`)+pa(star(0,0,6,46,25,10),"#e9fdff","#19a8d8",4)+eye({r:22,col:"blue",lw:4,look:[.12,0]})',mote='ci(0,0,32,"#8ff5e8","none",0,`opacity=".45"`)+eye({r:22,col:"cyan",lw:5,look:[-.1,0]})',
 pillar='pa("M-52 0C-30 -14 -36 -46 -22 -70C-30 -100 -8 -120 -14 -160C-2 -150 -4 -200 6 -224C10 -190 24 -170 16 -136C34 -110 20 -84 28 -60C40 -40 34 -12 54 0Z","#ff5fb8",LN,6)+pa("M-28 -2C-14 -30 -18 -56 -8 -84C-10 -112 2 -130 4 -170C12 -130 8 -106 12 -84C20 -56 14 -30 30 -2Z","#ffd6ee","none",0)+g("translate(3 -62)",eye({r:17,col:"pink",lw:4,look:[0,-.1]}))',
 pellet='ci(0,0,24,"#fff3a8","none",0,`opacity=".5"`)+eye({r:17,col:"red",lw:4,look:[.15,0]})',ball='pa(star(0,0,12,74,60,6),"#ffd23a",LN,7)+eye({r:52,col:"red",lw:7,look:[.2,-.05]})',
 shock='pa("M-46 0L-30 -52L-16 -26L2 -104L20 -34L36 -62L50 0Z","#ffc83a",LN,7)+pa("M-22 0L-14 -26L2 -66L18 -20L26 0Z","#fff6c0","none",0)')
with sync_playwright() as p:
    b=p.chromium.launch(); g=b.new_page(viewport={"width":1400,"height":1400})
    def shot(svg,name,k,w=None):
        g.set_content(f"<body style='margin:0;background:transparent'>{svg}</body>"); im=Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA"); im=im.crop(im.getbbox())
        if w: k=w/max(im.size)
        im=im.convert("RGBa").resize((max(1,round(im.width*k)),max(1,round(im.height*k))),Image.LANCZOS).convert("RGBA")
        if w: q=Image.new("RGBA",(w+8,w+8)); q.paste(im,((w+8-im.width)//2,(w+8-im.height)//2)); im=q
        im.save(f"{out}/{name}.png")
    box="<svg xmlns='http://www.w3.org/2000/svg' width='1400' height='1400' viewBox='-188 -188 1400 1400'>"
    for n,(s,k) in raw.items(): shot(box+f"<g transform='translate(1000 0) scale(-1 1)'>{s}</g></svg>",n,k)   # 오른쪽을 보게
    im=Image.open(f"{out}/lance.png").transpose(Image.ROTATE_90); im.crop((0,0,im.width,round(im.height*.55))).save(f"{out}/lance.png")   # 창 숲: 날이 위로 솟는다
    for n,s in icon.items(): shot(box+f"<g transform='translate(1024 0) scale(-1 1) rotate({TURN.get(n,50)} 742 744) translate(0 {0 if n=='bow' else -160})'>{D.P[s]}</g></svg>","w_"+n,1,132)
    g.set_content(f"<body style='margin:0;background:transparent'></body><script>{JS}</script>")
    for n,e in SH.items():
        g.evaluate("e=>{document.body.innerHTML='<svg viewBox=\"-250 -350 500 500\" width=500 height=500>'+DEFS+eval(e)+'</svg>'}",e); im=Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA"); im.crop(im.getbbox()).save(f"{out}/{n}.png")
    b.close()
print(os.listdir(out))
