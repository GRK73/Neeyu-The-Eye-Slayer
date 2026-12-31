# 캐릭터 → Godot용 데이터. 사용: python art/_tools/export_godot.py art/neeyu game
#   game/units/<이름>/parts/*.png, game/units/<이름>/rig.json (뼈대·메시·무기별 동작 묶음)
# 팔다리는 회전값으로 굽고, 머리카락·장식의 흔들림은 게임 안에서 계산한다. BIPWar의 같은 도구를 바탕으로 했다.
import sys,os,json
import numpy as np
from PIL import Image
from playwright.sync_api import sync_playwright
CELL=24; FPS=60; PAD=16; TEX=.5   # TEX: 원본 1px당 그림 크기. 게임에서는 0.21배로 보이므로 이 정도면 넉넉하다
here=os.path.abspath(sys.argv[1]); UNIT=os.path.basename(here); out=os.path.join(os.path.abspath(sys.argv[2]),"units",UNIT); os.makedirs(out+"/parts",exist_ok=True)
JS="""([cell,fps,pad])=>{
  const spr=RIG.springs,R={bones:RIG.bones,ground:RIG.ground,speed:RIG.speed,springs:spr,order:ORDER,parts:{},sets:{}};
  for(const n of ORDER){const o=PARTS[n],p={x:o.x-pad,y:o.y-pad,w:o.w+2*pad,h:o.h+2*pad},at=RIG.parts[n],b=Array.isArray(at),nx=b?Math.max(2,Math.round(p.w/cell)):1,ny=b?Math.max(2,Math.round(p.h/cell)):1,V=[];
    for(let j=0;j<=ny;j++)for(let i=0;i<=nx;i++){const x=p.x+p.w*i/nx,y=p.y+p.h*j/ny;V.push([x,y,i/nx,j/ny,b?P.weights(at,x,y):[[at,1]]]);} R.parts[n]={nx,ny,V,w:p.w,h:p.h};}
  RIG.springs=[];
  // player.js의 draw()와 같은 규칙으로 그 순간 보이는 부위를 고른다
  const seen=(A,t)=>{const eye=step(A.face,t,"open"),mo=step(A.mouth,t,"closed"),hide=new Set(); for(const v in RIG.alt){hide.add(within((A.alt||{})[v],t)?RIG.alt[v]:v);}
    return ORDER.filter(n=>!hide.has(n)&&!(n.startsWith("eyes_")&&n!=="eyes_"+eye)&&!(n==="mouth"&&mo==="open"||n==="mouth_open"&&mo!=="open")&&!(n.startsWith("fx_")&&!within(n==="fx_slash2"?A.fx2:A.fx,t)));};
  for(const w in SETS){ if(w==="none")continue; useWeapon(w); const S=R.sets[w]={name:SETS[w].name,combo:COMBO,anims:{}};
    for(const a in ANIMS){const A=ANIMS[a],N=Math.round(A.dur*fps),T=[],B={},vis=[];P.set(a);for(const n of P.names)B[n]=[];
      for(let i=0;i<=N;i++){P.t=Math.min(A.dur,i/fps);P.pose(0);T.push(P.t);vis.push(seen(A,P.t));
        for(const n of P.names){const l=P.L[n],o=RIG.bones[n],pp=o[0]?RIG.bones[o[0]]:[0,0,0];B[n].push([o[1]-pp[1]+l.x,o[2]-pp[2]+l.y,l.r*Math.PI/180,l.sx,l.sy]);}}
      S.anims[a]={name:A.name,dur:A.dur,loop:A.loop,events:A.events,fx:A.fx||null,fx2:A.fx2||null,T,B,vis};}}
  RIG.springs=spr; return R;}"""
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-angle=d3d11","--enable-gpu","--ignore-gpu-blocklist"]); g=b.new_page(); g.goto("file:///"+here.replace("\\","/")+"/미리보기.html#capture"); g.evaluate("ready"); D=g.evaluate(JS,[CELL,FPS,PAD]); b.close()
def reduce(T,V,tol):  # 직선으로 이어도 tol 안에 드는 중간 키는 버린다
    V=np.asarray(V,float); T=np.asarray(T)
    if np.ptp(V,axis=0).max()<=tol*.5: return [[0.0,*V[0].round(5).tolist()]]
    keep={0,len(T)-1}; st=[(0,len(T)-1)]
    while st:
        i,j=st.pop()
        if j-i<2: continue
        u=((T[i+1:j]-T[i])/(T[j]-T[i]))[:,None]; e=np.abs(V[i]+(V[j]-V[i])*u-V[i+1:j]).max(1); k=int(e.argmax())
        if e[k]>tol: k+=i+1; keep.add(k); st+=[(i,k),(k,j)]
    return [[round(float(T[k]),5),*V[k].round(5).tolist()] for k in sorted(keep)]
names=list(D["bones"]); ALL=[(w,a,A) for w,S in D["sets"].items() for a,A in S["anims"].items()]
used_parts={n for _,_,A in ALL for v in A["vis"] for n in v}
R=dict(unit=UNIT,ground=[D["bones"]["root"][1],D["ground"]],run_speed=round(D["speed"],2),bones=[dict(name=n,parent=D["bones"][n][0],pos=D["bones"][n][1:]) for n in names],springs=D["springs"],parts=[],sets=[])
for f in os.listdir(out+"/parts"):
    if f.endswith(".png") and f[:-4] not in used_parts: os.remove(f"{out}/parts/{f}")   # 전에 내보냈지만 이제 안 쓰는 그림
for n in D["order"]:
    if n not in used_parts: continue
    q=D["parts"][n]; im=Image.open(f"{here}/parts/{n}.png").convert("RGBA"); c=Image.new("RGBA",(im.width+4*PAD,im.height+4*PAD)); c.paste(im,(2*PAD,2*PAD)); im=c; W,H=max(2,round(q["w"]*TEX)),max(2,round(q["h"]*TEX)); al=np.asarray(im)[...,3]
    im.convert("RGBa").resize((W,H),Image.LANCZOS).convert("RGBA").save(f"{out}/parts/{n}.png"); nx,ny=q["nx"],q["ny"]; quads=[]
    for j in range(ny):
        for i in range(nx):
            y0,y1,x0,x1=int(j*al.shape[0]/ny),int(np.ceil((j+1)*al.shape[0]/ny)),int(i*al.shape[1]/nx),int(np.ceil((i+1)*al.shape[1]/nx))
            if al[max(0,y0-14):y1+14,max(0,x0-14):x1+14].any(): a=j*(nx+1)+i; quads.append([a,a+1,a+nx+2,a+nx+1])   # 그림이 없는 칸은 뺀다
    used=sorted({v for c in quads for v in c}); m={v:k for k,v in enumerate(used)}; V=[q["V"][v] for v in used]; W8={}
    for k,v in enumerate(V):
        for bn,w in v[4]: W8.setdefault(bn,[0.0]*len(V))[k]=round(w,5)
    R["parts"].append(dict(name=n,verts=[c for v in V for c in (round(v[0],3),round(v[1],3))],uvs=[c for v in V for c in (round(v[2]*W,3),round(v[3]*H,3))],quads=[[m[v] for v in c] for c in quads],weights=W8))
moving={(n,k) for n in names for k,(a,z) in dict(position=(0,2),rotation=(2,3),scale=(3,5)).items() if np.ptp(np.array([r[a:z] for _,_,A in ALL for r in A["B"][n]]),axis=0).max()>1e-4}
for w,S in D["sets"].items():
    Q=dict(id=w,label=S["name"],combo=S["combo"],anims=[]); R["sets"].append(Q)
    for a,A in S["anims"].items():
        tr=[]; T=A["T"]
        for n in names:
            for k,(i,j,tol) in dict(position=(0,2,.06),rotation=(2,3,.0012),scale=(3,5,.0008)).items():
                if (n,k) not in moving: continue
                v=np.array([r[i:j] for r in A["B"][n]]); v=np.unwrap(v,axis=0) if k=="rotation" else v; q=reduce(T,v,tol)
                if k=="rotation":   # 여러 바퀴 도는 회전이 짧은 쪽으로 돌지 않게 중간 키를 남긴다
                    ks=[min(range(len(T)),key=lambda i:abs(T[i]-b[0])) for b in q]; full=set(ks)
                    for i,j in zip(ks,ks[1:]):
                        c=int(abs(v[j][0]-v[i][0])//2.4)+1; full|={round(i+(j-i)*u/c) for u in range(c)}
                    q=[[round(float(T[i]),5),round(float(v[i][0]),5)] for i in sorted(full)]
                    assert max([abs(b[1]-a[1]) for a,b in zip(q,q[1:])] or [0])<3,(a,n)
                tr.append(dict(bone=n,prop=k,keys=q))
        vis={}
        for n in sorted(used_parts):
            s=[n in v for v in A["vis"]]; vis[n]=[[round(T[i],5),s[i]] for i in range(len(s)) if i==0 or s[i]!=s[i-1]]
        fx=lambda f:[] if not f else f if isinstance(f[0],list) else [f]
        Q["anims"].append(dict(id=a,label=A["name"],length=A["dur"],loop=bool(A["loop"]),events={k:round(f/FPS,5) for k,f in A["events"].items()},tracks=tr,vis=vis,fx=fx(A["fx"]),fx2=fx(A["fx2"])))
json.dump(R,open(out+"/rig.json","w",encoding="utf-8"),ensure_ascii=False,separators=(",",":"))
print("뼈",len(R["bones"]),"부위",len(R["parts"]),"꼭짓점",sum(len(p["verts"])//2 for p in R["parts"]),"무기",{s["id"]:len(s["anims"]) for s in R["sets"]},"rig.json",os.path.getsize(out+"/rig.json")//1024,"KB")
