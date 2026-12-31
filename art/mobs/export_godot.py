# 눈까리 몹 → Godot용 프레임. 사용: python art/mobs/export_godot.py game
#   game/mobs/art/<몹>.png (잘라 담은 프레임 모음), game/mobs/art/frames.json, 날아가는 것들 shot_*.png
# 걷기(move)·서기(stand)는 이음매 없이 반복되도록, 한 바퀴 T초 안에 모든 흔들림이 정수 번 돌게 진동수를 맞춘다.
import sys,os,json,io,re,math
from PIL import Image
from playwright.sync_api import sync_playwright
from concurrent.futures import ThreadPoolExecutor
here=os.path.dirname(os.path.abspath(__file__)); out=os.path.join(os.path.abspath(sys.argv[1]),"mobs","art"); os.makedirs(out,exist_ok=True)
MOB_K=.62; MOB_BOX=(-330,-390,660,450); LOOP_FPS=24; ACT_FPS=30   # K: 원본 1당 px
WALK=dict(basic=.9,worm=5/(2*math.pi),horn=1.2,guard=.6,bomb=1.7,bite=.7,boss1=.7,knight=.8,archer=1,warrior=.7,assassin=1.5,boss2=1.1)
src=open(here+"/mobs.js",encoding="utf-8").read()+open(here+"/bosses.js",encoding="utf-8").read()+"\n"+open(here+"/captains.js",encoding="utf-8").read()
BOSS=dict(k=.7,box=(-345,-470,690,490),loop=16,act=24)
CAPTAINS="knight archer warrior mage assassin".split(); isboss=lambda id:id.startswith("boss") or id in CAPTAINS
boxof=lambda id:(-370,-560,720,580) if id=="boss2" else (-400,-470,800,490) if id=="boss3b" else BOSS["box"]; PAGE=8192   # 그림 한 장의 최대 높이. 넘치면 다음 장으로
TUNE=dict(boss1=(.95,12,16),boss3=(.7,14,20),boss3b=(.7,14,20)); tune=lambda id:TUNE.get(id,(BOSS["k"],BOSS["loop"],BOSS["act"]))   # 보스마다 배율과 1초 장수. 소환물은 아주 크게 나와서 크게 굽고 장수를 줄인다
loop=re.sub(r"\bt\*(-?\d+(?:\.\d+)?)",r"t*QF(\1)",src)   # 반복용: 진동수를 T에 맞게 반올림
loop=loop.replace("const step=(t,sp=1)=>{","const step=(t,sp=1)=>{sp=Math.max(1,Math.round(sp*T))/T;").replace("(t+o)%3.1","(t+o)%T").replace("o.t*QF(-140)","o.t*-360/T").replace("const blink=(t,o=0)=>{","let NOBLINK=0;const blink=(t,o=0)=>{if(NOBLINK)return 0;").replace("(t*1.1+o)%1","(t*Math.round(1.1*T)/T+o)%1").replace("(t*QF(1.1)+o)%1","(t*Math.round(1.1*T)/T+o)%1").replace("(t*QF(1.6))%1","(t*Math.round(1.6*T)/T)%1").replace("((t*QF(26))%26)","((t/T*3%1)*26)")
QF="let T=2;const QF=k=>{const s=2*Math.PI/T;return Math.sign(k)*Math.max(1,Math.round(Math.abs(k)/s))*s;};"
def page(b,js):
    g=b.new_page(viewport={"width":2048,"height":1130}); g.on("pageerror",lambda e:print("오류",e)); g.set_content(f"<body style='margin:0;background:transparent'><div id=o></div><script>{js}\nwindow.G=(id,L,box,k)=>{{const m=MOBS.find(m=>m.id===id);GAME=1;document.body.innerHTML='<svg width=0 height=0 style=position:absolute>'+DEFS+'</svg><div style=\"display:flex;flex-wrap:wrap;width:2048px\">'+L.map(q=>{{STILL=q.still||0;try{{NOBLINK=q.nb||0}}catch(e){{}}HURT=q.hurt||0;const s=m.draw(q.t,q.p,q.k||1);HURT=STILL=0;return `<svg viewBox=\"${{box.join(' ')}}\" width=\"${{k*box[2]}}\" height=\"${{k*box[3]}}\" style=\"overflow:hidden\">${{s}}</svg>`}}).join('')+'</div>'}}</script></body>"); return g
def shoot(g,id,L):   # 여러 프레임을 한 장에 늘어놓고 찍어 자른다
    boss=isboss(id); BOX=boxof(id) if boss else MOB_BOX; K=tune(id)[0] if boss else MOB_K; w,h=round(BOX[2]*K),round(BOX[3]*K); nx=2048//w; ny=1130//h; R=[]
    k=w/BOX[2]; box=[BOX[0],BOX[1],BOX[2],h/k]
    for i in range(0,len(L),nx*ny):
        g.evaluate("([id,L,b,k])=>G(id,L,b,k)",[id,L[i:i+nx*ny],box,k]); im=Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA")
        for j in range(len(L[i:i+nx*ny])): x,y=j%nx*w,j//nx*h; R.append(im.crop((x,y,x+w,y+h)))
    return R,k
def bake(ids):
    res={}
    with sync_playwright() as p:
        b=p.chromium.launch(); g=page(b,src); q=page(b,QF+loop); info={m["id"]:m for m in g.evaluate("MOBS.map(({id,name,role,atk,dur,atks})=>({id,name,role:role||'보스',atk,dur,atks}))")}
        for id in ids:
            m=info[id]; boss=isboss(id); LOOP_FPS=tune(id)[1] if boss else 24; ACT_FPS=tune(id)[2] if boss else 30; BOX=boxof(id) if boss else MOB_BOX; sp=WALK.get(id); T=max(1,round(2.2*sp))/sp if sp else 2.2; n=round(T*LOOP_FPS); q.evaluate("t=>{T=t}",T); sets={}
            LT=[i*T/n for i in range(n)]
            sets["move"]=(LOOP_FPS,[dict(t=t,p=-1,nb=1 if sp else 0) for t in LT],q)
            if sp and id!="worm": sets["stand"]=(LOOP_FPS,[dict(t=t,p=-1,still=1) for t in LT],q)
            for j,q1 in enumerate(m.get("atks") or [dict(dur=m["dur"])]): d=q1["dur"]; sets["attack"+(str(j+1) if j else "")]=(ACT_FPS,[dict(t=i/ACT_FPS,p=min(i/ACT_FPS,d-.001),k=j+1) for i in range(round(d*ACT_FPS))],g)
            sets["hurt"]=(ACT_FPS,[dict(t=0,p=-1,hurt=1,still=1)],g)
            F=[];A={}
            for a,(fps,L,pg) in sets.items():
                R,k=shoot(pg,id,L); A[a]=dict(fps=fps,start=len(F),count=len(R)); F+=R
            # 빈 곳을 잘라 내고 줄 맞춰 담는다
            B=[f.getbbox() or (0,0,1,1) for f in F]; order=sorted(range(len(F)),key=lambda i:-(B[i][3]-B[i][1])); W=2048; x=y=rh=pg0=0; pos={}; high=[0]
            for i in order:
                w,h=B[i][2]-B[i][0]+4,B[i][3]-B[i][1]+4
                if x+w>W: x=0;y+=rh;rh=0
                if y+h>PAGE: x=y=0; rh=0; pg0+=1; high.append(0)
                pos[i]=(x+2,y+2,pg0); x+=w; rh=max(rh,h); high[-1]=max(high[-1],y+h)
            S=[Image.new("RGBA",(W,h)) for h in high]; fr=[]
            for i,f in enumerate(F): c=f.crop(B[i]); px,py,pn=pos[i]; S[pn].paste(c,(px,py)); fr.append([px,py,c.width,c.height,round(B[i][0]+BOX[0]*k,2),round(B[i][1]+BOX[1]*k,2),pn])
            for n,s in enumerate(S): s.save(f"{out}/{id}{'_%d'%n if n else ''}.png")
            res[id]=dict(name=m["name"],role=m["role"],loop=T,scale=k,anims=A,frames=fr,pages=len(S),size=(W,sum(high)))
        b.close()
    return res
IDS="basic worm laser wizard bat horn cry guard bomb spider flower bite boss1 boss2 boss3 boss3b knight archer warrior mage assassin".split()
if __name__=="__main__":
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(5) as ex: R={k:v for d in ex.map(bake,[["boss3b"],["boss2"],["boss3"],["boss1"],["warrior"],["mage"],["archer"],["knight"],["assassin"],IDS[0:12:3],IDS[1:12:3],IDS[2:12:3]]) for k,v in d.items()}
    # 날아가는 것들
    SH=dict(orb='ci(0,0,17,"#ff4fae",LN,5)+spark(0,0,15,"#fff",0)',tear="drop(0,0,1,0)",puddle='el(0,0,26,6,"#7fd6f5",LN,4)',seed='eye({r:17,col:"red",lw:5})',star='pa(star(0,0,8,52,23,20),"#fff",LN,6)',star2='pa(star(0,0,8,44,20,0),"#fff39a",LN,5)',puff='pa("M-34 0q-2 -20 14 -20q8 -16 24 -8q18 -6 20 12q14 4 8 16q-6 8 -20 4q-14 8 -24 0q-16 4 -22 -4Z","#fff",LN,5)',boom='boom(0,0,190,.35)',muzzle='pa(star(0,0,8,46,24,10),"#d8fffb",LN,5)',web='ci(0,0,20,"#ffffff",LN,5)+pa("M-18 -6Q0 6 18 -6M-14 -14L14 14M14 -14L-14 14M-18 6Q0 -6 18 6","none","#b9a8d8",4)',fall='pa("M-30 -34Q-26 -92 -8 -130Q-4 -84 4 -76Q14 -100 26 -118Q24 -70 32 -34Z","#ff8a3a",LN,6)+eye({r:44,col:"red",lw:7,look:[0,.2]})',arrow='pa("M-46 0H40","none",LN,13)+pa("M-44 0H38","none","#c07a4c",5)+pa("M34 -14L64 0L34 14Z","#dfe9ff",LN,5)+pa("M-46 0L-62 -13M-46 0L-62 13M-34 0L-50 -13M-34 0L-50 13","none","#58c06a",5)',axe='g("translate(0 70)",pa("M0 40V-120","none",LN,20)+pa("M0 38V-118","none","#8a5a34",9)+pa("M-10 -132C-40 -150 -76 -138 -84 -92C-76 -50 -40 -40 -10 -58ZM10 -132C40 -150 76 -138 84 -92C76 -50 40 -40 10 -58Z","#c9d3e4",LN,8)+eye({x:0,y:-95,r:21,col:"red",lw:6}))',kunai='pa("M54 0L4 -15L-8 0L4 15Z","#e8d6ff",LN,6)+pa("M-8 0H-36","none",LN,14)+pa("M-8 0H-36","none","#ff5fa8",6)+ci(-44,0,8,"none",LN,6)',wave='pa("M-40 -92C40 -60 62 -24 62 0C62 24 40 60 -40 92C0 50 10 24 10 0C10 -24 0 -50 -40 -92Z","#5f8cf0",LN,8)+pa("M-14 -62C34 -34 42 -14 42 0C42 14 34 34 -14 62C16 34 24 16 24 0C24 -16 16 -34 -14 -62Z","#e4eeff","none",0)',spike='pa("M-13 0L0 -56L14 0Z","#a14bff",LN,5)')
    with sync_playwright() as p:
        b=p.chromium.launch(); g=page(b,src); g.set_viewport_size({"width":420,"height":420})
        for n,e in SH.items():
            g.evaluate("e=>{document.body.innerHTML='<svg viewBox=\"-210 -210 420 420\" width=420 height=420>'+DEFS+eval(e)+'</svg>'}",e); im=Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA"); x0,y0,x1,y1=im.getbbox(); r=max(210-x0,x1-210,210-y0,y1-210)+4; im.crop((210-r,210-r,210+r,210+r)).save(f"{out}/shot_{n}.png")
        b.close()
    json.dump({k:R[k] for k in IDS},open(out+"/frames.json","w",encoding="utf-8"),ensure_ascii=False,separators=(",",":"))
    print("몹",len(R),"프레임",sum(len(v["frames"]) for v in R.values()),"메모리",round(sum(v["size"][0]*v["size"][1]*4 for v in R.values())/1e6),"MB",{k:v["size"][1] for k,v in R.items()})
