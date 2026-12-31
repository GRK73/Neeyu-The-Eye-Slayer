# 강화 단계별 무기 그림. 사용(프로젝트 맨 위 폴더에서): python art/neeyu/gear_tiers.py game
#   → game/units/neeyu/gear/<조각>_<단계>.png + gear.json(놓이는 자리), game/player/art/w_<무기>_<단계>.png(아이콘)
# 단계마다 앞 단계의 장식 위에 하나씩 쌓인다: 1 보석 · 2 금장식 · 3 색이 바뀐 날과 새 눈 · 4 날개 · 5 불꽃 테두리 · 6 무지개와 왕관
# 좌표는 draw_parts.py와 같다: sw("앞으로 아래로"), 손잡이 가운데가 (0, 0)
import sys,os,io,json,math,re
sys.dont_write_bytecode=True
here=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[here,here+"/../_tools"]
import draw_parts as D
from draw_parts import shape,ball,sw,fl,cl,ln,el,ins,star,X,Y,LN,WH,YE,PK,CY,RD,GR,P
BOX=(-260,-260,1544,1544)
RAINBOW=["#ff5a6e","#ff9f45","#ffe14a","#8df05a","#4fd8ff","#a98bff"]
def pt(a,b): return X-a,Y+b
def gem(a,b,r,c,tall=1.5):   # 마름모 보석
    return shape(sw(f"{a-r} {b}!,{a} {b-r*tall}!,{a+r} {b}!,{a} {b+r*tall}!"),c,fl(sw(f"{a-r} {b}!,{a} {b-r*tall}!,{a+r*.2} {b}!"),WH,.55))
def spike(a,b,da,db,w,c):   # 뿌리 (a,b)에서 (da,db)만큼 뻗는 뿔
    l=math.hypot(da,db); nx,ny=-db/l*w,da/l*w
    return shape(sw(f"{a+nx:.1f} {b+ny:.1f}!,{a+da*.55+nx*.75:.1f} {b+db*.55+ny*.75:.1f},{a+da:.1f} {b+db:.1f}!,{a+da*.55-nx*.75:.1f} {b+db*.55-ny*.75:.1f},{a-nx:.1f} {b-ny:.1f}!"),c)
def feather(a,b,ang,l,w,c):   # ang: 0 = 앞, 90 = 아래
    t=math.radians(ang); f=lambda u,v:f"{a+math.cos(t)*u-math.sin(t)*v:.1f} {b+math.sin(t)*u+math.cos(t)*v:.1f}"
    o=sw(f"{f(0,-w*.4)}!,{f(l*.45,-w)},{f(l*.85,-w*.6)},{f(l,w*.25)}!,{f(l*.6,w*.75)},{f(0,w*.4)}!")
    return shape(o,c,fl(sw(f"{f(0,w*.1)}!,{f(l*.6,w*.2)},{f(l,w*.25)}!,{f(l*.6,w*1.2)},{f(0,w*1.2)}!"),"#000000",.13))
def wings(a,b,l,cols,back=130,spread=24):   # 위아래 한 쌍. 깃 세 장이 뒤로 눕는다
    s=""
    for k in (-1,1):
        for i in (2,1,0): s+=feather(a-i*l*.1,k*b,k*(back-i*spread),l*(1-.2*i),l*.2,cols[i])
    return s
def flame(top,c1,c2,n=7,amp=34):   # top: 앞으로 가며 위쪽 윤곽 [(a, 반폭)…]. 위아래로 혀가 날름거리는 테두리
    def edge(amp,pad):
        L=[];N=n*2
        for i in range(N+1):
            u=i/N; a=top[0][0]+(top[-1][0]-top[0][0])*u; j=max(k for k in range(len(top)-1) if top[k][0]<=a+1e-6); (a0,h0),(a1,h1)=top[j],top[j+1]; h=h0+(h1-h0)*(a-a0)/(a1-a0)
            up=i%2==1; L.append((a-(amp*.55 if up else 0),h+pad+(amp*(.75+.25*math.sin(i*2.3)) if up else 0),up))
        return L
    def poly(amp,pad,tip):
        L=edge(amp,pad); e=top[-1][0]+tip; f=lambda k:[f"{a:.1f} {k*h:.1f}{'!' if up else ''}" for a,h,up in L]
        return sw(",".join(f(-1)+[f"{e:.1f} 0!"]+f(1)[::-1]))
    o=poly(amp,13,amp*1.5); return cl(o,LN,9)+fl(o,c1)+fl(poly(amp*.55,8,amp*.9),c2)
def crown(a,b,s,k=-1):   # k=-1이면 위(화면 위쪽)를 본다
    return shape(sw(f"{a-s} {b}!,{a-s*1.15} {b+k*s*1.1}!,{a-s*.45} {b+k*s*.55}!,{a} {b+k*s*1.5}!,{a+s*.45} {b+k*s*.55}!,{a+s*1.15} {b+k*s*1.1}!,{a+s} {b}!"),YE)+el(*pt(a,b+k*s*.42),s*.2,s*.2,RD)
def stars(*L): return "".join(shape(star(*pt(a,b),r,r*.46,t),c) for a,b,r,c,t in L)
def eye(a,b,r,c,rim): return ball(*pt(a,b),r,r,X-a-r*.12,Y+b,r*.62,r*.62,c,rim,X-a-r*.16,Y+b,r*.25,(X-a-r*.34,Y+b-r*.3,r*.15,r*.15),max(3,r*.12))
def bands(o,a0,a1,h,lean=26,extra=""):   # 윤곽 안을 무지개 띠로 채운다
    w=(a1-a0)/len(RAINBOW); return ins(o,"".join(fl(sw(f"{a0+i*w:.1f} {-h}!,{a0+(i+1)*w+1:.1f} {-h}!,{a0+(i+1)*w+1-lean:.1f} {h}!,{a0+i*w-lean:.1f} {h}!"),c) for i,c in enumerate(RAINBOW))+extra)+cl(o)
def dye(s,m):
    for a,b in m.items(): s=s.replace(a,b)
    return s
STEEL={3:{"#e6f4ff":"#c9fbff","#9cc4ee":"#5fdcf5","#6f9bd6":"#19a9d8"},4:{"#e6f4ff":"#ffe3f4","#9cc4ee":"#ff9fd2","#6f9bd6":"#f0559f"},5:{"#e6f4ff":"#efe0ff","#9cc4ee":"#b995ff","#6f9bd6":"#7f55e0"}}; STEEL[6]=STEEL[5]
WING={4:["#ffffff","#ffd1ea","#ff8fca"],5:["#ffffff","#dcc7ff","#a983ff"],6:["#fff6c8","#ffe14a","#ffab2e"]}
FIRE={5:("#8a4dff","#ff7ae0"),6:("#ff4d8d","#ffd23a")}
BLADE="40 -20!,120 -21,220 -23,300 -27!,336 -17,372 0!,336 17,300 27!,220 23,120 21,40 20!"
def sword(v):
    s=dye(P["sword"],STEEL.get(v,{})); back=front=""
    if v>=6: front+=bands(sw(BLADE),60,372,34,30,fl(sw("70 -15!,250 -17!,240 -10!,70 -9!"),WH,.8))
    if v>=1: front+="".join(gem(a,0,11,CY if v<3 else WH) for a in (112,162,212))
    if v>=2: front+="".join(spike(44,k*50,34,k*52,13,YE)+gem(43,k*46,9,PK,1.2) for k in (-1,1))
    if v>=3: front+=eye(270,0,21,"#ffb31f","#8a3d00")
    if v>=4: back+=wings(46,34,118,WING[v])
    if v>=5: back+=flame([(66,20),(230,24),(300,27),(352,10)],*FIRE[v],7,34)
    if v>=6: front+=stars((398,0,34,YE,90),(96,-62,19,WH,12),(168,58,16,CY,-14))+eye(42,0,20,"#ff2436","#9b0a1c")+crown(42,-26,22)
    return back+s+front
HEAD="382 -10!,404 -34,452 -36,500 -20,562 0!,500 20,452 36,404 34,382 10!"
def spear(v):
    s=dye(P["spear"],STEEL.get(v,{})); back=front=""
    if v>=3: s=dye(s,{"#c07a4c":["#3f7fd0","#d05a9a","#6a48c0","#6a48c0"][v-3],"#8f5238":["#2a5aa6","#a03a76","#4a2e96","#4a2e96"][v-3]})
    if v>=6: front+=bands(sw(HEAD),392,556,46,20,fl(sw("416 -25!,466 -25!,456 -17!,418 -16!"),WH,.85))
    if v>=1: front+="".join(gem(a,0,11,CY) for a in (150,210,270))
    if v>=2: front+="".join(spike(372,k*18,52,k*62,14,YE) for k in (-1,1))+gem(-190,0,13,PK)
    if v>=3: front+=eye(446,0,20,"#ffb31f","#8a3d00")
    if v>=4: back+=wings(352,16,116,WING[v],140)
    if v>=5: back+=flame([(388,20),(440,36),(500,22),(546,7)],*FIRE[v],5,32)
    if v>=6: front+=stars((588,0,30,YE,90),(330,-58,18,WH,10),(-262,0,26,YE,-90))+crown(371,-26,20)
    return back+s+front
HAM="252 -74!,270 -84,390 -84,408 -74!,414 -30,414 30,408 74!,390 84,270 84,252 74!,246 30,246 -30"
def hammer(v):
    s=P["hammer"]; back=front=""
    if v>=3: s=dye(s,{3:{"#8e6cc4":"#2f9fd8","#6b49a0":"#1c6fae","#c3a8ec":"#a8ecff"},4:{"#8e6cc4":"#e0559f","#6b49a0":"#a92f74","#c3a8ec":"#ffc4e4"},5:{"#8e6cc4":"#6a3fd0","#6b49a0":"#46229c","#c3a8ec":"#d4baff"},6:{"#8e6cc4":"#6a3fd0","#6b49a0":"#46229c","#c3a8ec":"#d4baff"}}[v])
    if v>=6: front+=bands(sw(HAM),246,414,90,40)+eye(330,0,56,"#ff2436","#8c0512")
    if v>=1: front+="".join(gem(330+d*62,k*54,12,CY,1.2) for d in (-1,1) for k in (-1,1))
    if v>=2: front+="".join(spike(330+d*58,k*110,d*12,k*46,17,YE) for d in (-1,0,1) for k in (-1,1))+gem(252,0,14,PK)
    if v>=3: front+=eye(330,-92,19,"#ffb31f","#8a3d00")+eye(330,92,19,"#ffb31f","#8a3d00")
    if v>=4: back+=wings(262,40,150,WING[v],118,26)
    if v>=5: back+=flame([(236,96),(300,112),(380,112),(428,70)],*FIRE[v],4,44)
    if v>=6: front+=stars((452,0,32,YE,90),(446,-62,20,WH,70),(446,62,20,CY,110),(-108,0,24,YE,-90))
    return back+s+front
def staff(v):
    s=P["staff"]; back=front=""
    if v>=3: s=dye(s,{"#4b3a8c":["#1f86c0","#b83f86","#6a3fd0","#6a3fd0"][v-3],"#32246a":["#145f90","#862a62","#46229c","#46229c"][v-3]})
    if v>=1: front+="".join(gem(a,0,12,CY) for a in (92,132,172))
    if v>=2: front+="".join(spike(352,k*70,26,k*48,14,YE)+spike(404,k*58,46,k*14,10,YE) for k in (-1,1))+gem(278,0,15,PK)
    if v>=3: front+="".join(eye(320,k*62,18,"#19d9ea","#0a4f80") for k in (-1,1))
    if v>=4: back+=wings(276,12,136,WING[v],138)
    if v>=5: back+=flame([(292,34),(340,76),(400,66),(424,30)],*FIRE[v],4,40)
    if v>=6:
        o=el(*pt(376,0),50,50,LN)+"".join(f'<circle cx="{X-376}" cy="{Y}" r="{46-i*2.6}" fill="{c}"/>' for i,c in enumerate(RAINBOW))
        front+=o+eye(376,0,31,"#ff4dab","#74003f")+stars((462,0,34,YE,90),(430,-104,20,WH,20),(430,104,20,CY,-20),(-232,0,24,YE,-90))
    return back+s+front
def bow(v,drawn):
    s=P["bowdx" if drawn else "bow"]; back=front=""; tx,ty,bx=(-108,214,22) if drawn else (-66,236,34); mid=lambda u:(bx-6+(tx+4-(bx-6))*u*u*1.0,ty*u)   # 활대 위의 자리
    if v>=3: s=dye(s,{"#12c7b0":["#1f9fe0","#f0559f","#7f4de0","#ff9f2e"][v-3],"#5ff0cf":["#a5ecff","#ffc0e2","#c9a8ff","#ffe98a"][v-3]})
    for k in (-1,1):
        L=[(mid(u)[0],k*mid(u)[1]) for u in (.34,.52,.7)]
        if v>=1: front+="".join(gem(a+4,b,12,CY,1.25) for a,b in L)
        if v>=2: front+=spike(bx+4,k*ty*.24,44,k*16,13,YE)+spike(tx+8,k*(ty+8),30,k*46,13,YE)
        if v>=3: front+=eye(tx+2,k*(ty+4),23,"#ffb31f","#8a3d00")
        if v>=4: back+="".join(feather(20-i*6,k*(34+i*8),k*(38+i*26),112*(1-.17*i),23,WING[v][i]) for i in (2,1,0))
        if v>=5:
            c1,c2=FIRE[v]
            for u in (.3,.45,.6,.75,.9):
                a,b=mid(u); back+=spike(a,k*b,58,k*(10+34*u),19,c1)
            for u in (.3,.45,.6,.75,.9):
                a,b=mid(u); back+=fl(sw(f"{a} {k*b-11}!,{a+36} {k*(b+6+20*u):.1f}!,{a} {k*b+11}!"),c2)
        if v>=6: front+=stars((mid(.52)[0]+66,k*(mid(.52)[1]+20),18,WH if k<0 else CY,10*k),(tx+44,k*(ty+58),24,YE,20*k))
    if v>=2: front+=gem(16,0,15,PK)
    if v>=6:
        n=len(RAINBOW)
        for k in (-1,1):
            for i,c in enumerate(RAINBOW):
                a,b=mid(.2+.62*i/(n-1)); front+=el(*pt(a+4,k*b),10,10,LN)+el(*pt(a+4,k*b),7,7,c)
        front+=stars((52,0,26,YE,90))
    return back+s+front
up=lambda s,dy:f"<g transform='translate(0 {dy})'>{s}</g>"
BARREL="-26 -62!,196 -64!,258 -98!,284 -98!,284 34!,258 34!,196 0!,-26 -4!"
def gun(v):
    s=P["gun"]; back=front=""
    if v>=3:
        i=min(v,5)-3; s=dye(s,{"#3f8fd0":["#19b8c8","#f0559f","#7f4de0"][i],"#2a669c":["#0d7f92","#b0306e","#4f2aa6"][i],"#bfe6ff":["#c9fbff","#ffd6ea","#dcc7ff"][i],"#c07a4c":["#3f7fd0","#d05a9a","#6a48c0"][i],"#8f5238":["#2a5aa6","#a03a76","#4a2e96"][i]})
    if v>=6: front+=bands(sw(BARREL),90,284,104,30,fl(sw("96 -56!,196 -57!,246 -84!,248 -76!,198 -49!,96 -48!"),WH,.7))+shape(sw("256 -106!,288 -106!,288 42!,256 42!"),YE)
    if v>=1: front+="".join(gem(a,-33,11,WH if v>=6 else CY,1.3) for a in (108,130,194))
    if v>=2: front+=spike(198,-62,34,-52,13,YE)+spike(198,-2,34,50,13,YE)+spike(118,-62,26,-36,11,YE)+gem(-2,32,11,CY,1.2)
    if v>=3: front+=eye(-104,14,22,"#19d9ea","#0a4f80")
    if v>=4: back+="".join(feather(8-i*8,-62,-(132-i*24),128*(1-.2*i),25,WING[v][i]) for i in (2,1,0))+"".join(feather(96-i*8,0,118-i*24,92*(1-.2*i),20,WING[v][i]) for i in (2,1,0))
    if v>=5: back+=up(flame([(120,36),(200,36),(262,68),(296,56)],*FIRE[v],5,40),-32)
    if v>=6: front+=stars((352,-32,32,YE,90),(150,-104,18,WH,10),(236,74,16,CY,-14))+crown(54,-62,20)
    return back+s+front
GLOVE="-46 -40!,-22 -58,20 -66,58 -54,80 -20,78 22,52 52,8 60,-30 48,-46 36!"
def glove(v):
    s=P["glove"]; back=front=""
    if v>=3:
        i=min(v,5)-3; s=dye(s,{"#2f8cff":["#14c2b4","#ff5fb0","#8a55ea"][i],"#1c5cc4":["#0b8a86","#c22f7c","#5a2fb4"][i],"#5aa8ff":["#4fe0d0","#ff96cc","#b08cff"][i],"#bfe0ff":["#d0fff6","#ffe0f0","#e8dcff"][i]})
    if v>=6: s=s.split("<ellipse",1)[0]+bands(sw(GLOVE),-46,80,74,20)+shape(sw("-20 26!,8 14,36 20,40 38,20 50,-14 46!"),"#ffb31f")+"<ellipse"+s.split("<ellipse",1)[1]
    if v>=1: front+="".join(gem(-60,b,9,CY,1.2) for b in (-18,16))
    if v>=2: back+="".join(spike(a,b,da,db,14,YE) for a,b,da,db in ((56,-50,36,-26),(76,-20,46,-8),(76,16,46,12)))+spike(-60,-34,-20,-36,11,YE)+spike(-60,34,-20,36,11,YE)
    if v>=3: front+=eye(48,24,15,"#ffb31f","#8a3d00")
    if v>=4: back=wings(-52,30,112,WING[v],140)+back
    if v>=5: back=flame([(-20,52),(20,58),(60,50),(88,30)],*FIRE[v],4,36)+back
    if v>=6: front+=stars((132,-4,26,YE,90),(6,-88,17,WH,12),(20,84,15,CY,-12))+crown(-14,-56,19)
    return back+s+front
LASH="26 -15!,90 -26,152 -56,214 -112!,204 -48,152 2,90 20,26 17!"
def dagger(v):
    s=P["dagger"]; back=front=""
    if v>=3:
        i=min(v,5)-3; s=dye(s,{"#f3ddff":["#c9fbff","#ffe3f4","#efe0ff"][i],"#c79bf0":["#5fdcf5","#ff9fd2","#b995ff"][i],"#5b2a86":["#0d6f92","#a92f74","#46229c"][i]})
    if v>=6: front+=bands(sw(LASH),30,212,120,40,fl(sw("40 -9!,92 -17,140 -36!,94 -10,40 -4!"),WH,.8))
    if v>=1: front+="".join(gem(a,b,9,CY if v<3 else WH,1.4) for a,b in ((72,-2),(108,-10),(142,-26)))
    if v>=2: front+=spike(22,-28,26,-42,11,YE)+spike(22,28,26,42,11,YE)+gem(-8,0,8,CY,1.2)
    if v>=3: front+=eye(-50,0,16,"#ffb31f","#8a3d00")
    if v>=4: back+=wings(20,24,96,WING[v],136)
    if v>=5:
        c1,c2=FIRE[v]; L=((60,14,24,42),(96,16,34,40),(132,4,42,34),(166,-20,48,22),(194,-56,46,2),(206,-92,34,-40))
        back+="".join(spike(a,b,da,db,17,c1) for a,b,da,db in L)+"".join(fl(sw(f"{a-9} {b}!,{a+da*.6:.0f} {b+db*.6:.0f}!,{a+9} {b}!"),c2) for a,b,da,db in L)
    if v>=6: front+=stars((226,-128,26,YE,40),(66,-62,15,WH,12))+eye(26,0,21,"#ff4dab","#74003f")+crown(26,-26,17)
    return back+s+front
DRAW=dict(gunx=gun,glovex=glove,daggerx=dagger,swordx=sword,spearx=spear,hammerx=hammer,staffx=staff,bowx=lambda v:bow(v,False),bowdx=lambda v:bow(v,True))
def doc(body,size=1544,extra=""): return f"<body style='margin:0;background:transparent'><svg xmlns='http://www.w3.org/2000/svg' width='{size}' height='{size}' viewBox='{BOX[0]} {BOX[1]} {BOX[2]} {BOX[3]}'>{extra}{body}</svg></body>"
if __name__=="__main__":
    from PIL import Image
    from playwright.sync_api import sync_playwright
    out=sys.argv[1]; gear=f"{out}/units/neeyu/gear"; os.makedirs(gear,exist_ok=True); place={}
    only=sys.argv[2].split(",") if len(sys.argv)>2 else list(DRAW)   # gear_tiers.py game gunx,glovex 처럼 고른 것만 다시 그릴 수 있다
    if len(sys.argv)>2: place=json.load(open(gear+"/gear.json"))
    with sync_playwright() as p:
        b=p.chromium.launch(); g=b.new_page(viewport=dict(width=1544,height=1544))
        shot=lambda s:Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA") if g.set_content(s) is None else None
        for n in only:
            f=DRAW[n]
            k=D.GROW[n][0]; place[n]=[]
            for v in range(1,7):
                im=shot(doc(f(v))); x0,y0,x1,y1=im.getbbox(); x0,y0,x1,y1=x0-10,y0-10,x1+10,y1+10; c=im.crop((x0,y0,x1,y1)); w,h=x1-x0,y1-y0
                c.convert("RGBa").resize((round(w*k*.5),round(h*k*.5)),Image.LANCZOS).convert("RGBA").save(f"{gear}/{n}_{v}.png")
                place[n].append([round(q,2) for q in (X+(x0+BOX[0]-X)*k,Y+(y0+BOX[1]-Y)*k,w*k,h*k)])
                if n!="bowdx":   # 아이콘: 앞이 오른쪽 위를 보게
                    t=0 if n=="bowx" else 22 if n=="glovex" else 30 if n=="gunx" else 50; im=shot(doc(f"<g transform='translate(1024 0) scale(-1 1) rotate({t} 742 744) translate(0 {0 if n=='bowx' else -160})'>{f(v)}</g>")); im=im.crop(im.getbbox())
                    q=132/max(im.size); im=im.convert("RGBa").resize((max(1,round(im.width*q)),max(1,round(im.height*q))),Image.LANCZOS).convert("RGBA"); o=Image.new("RGBA",(140,140)); o.paste(im,((140-im.width)//2,(140-im.height)//2)); o.save(f"{out}/player/art/w_{n[:-1]}_{v}.png")
        burst=lambda r,q,t=0:",".join(f"{math.cos(math.radians(i*15+t))*(r if i%2==0 else q):.1f} {math.sin(math.radians(i*15+t))*(r if i%2==0 else q):.1f}!" for i in range(24))
        im=shot(doc("<g transform='translate(512 512)'>"+cl(burst(125,78),LN,10)+fl(burst(125,78),CY)+fl(burst(98,60),"#b9f0ff")+fl(burst(66,38),WH)+"</g>")); im.crop(im.getbbox()).save(f"{out}/player/art/blast.png")   # 창 스킬 +3: 길에서 터지는 빛
        b.close()
    json.dump(place,open(gear+"/gear.json","w"))
    print("단계별 무기",sum(len(v) for v in place.values()),"장")
