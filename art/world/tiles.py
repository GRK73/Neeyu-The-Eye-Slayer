# 땅·발판 타일. 사용: python art/world/tiles.py game  → game/world/art/tiles.png (64px, 8열)
# 테마 셋(숲·굴·성)을 각각 tiles.png, tiles_cave.png, tiles_castle.png로 만든다.
# 이웃 8칸이 땅인지에 따라 47가지 모양을 만든다. 4배로 그려 줄이므로 모서리가 둥글고 매끈하다.
import sys,os,json
import numpy as np
from PIL import Image,ImageFilter
from scipy import ndimage as nd
N=64; Q=4; n=N*Q; LN=(42,14,40); rng=np.random.default_rng(7)
out=os.path.join(sys.argv[1],"world","art"); os.makedirs(out,exist_ok=True)
D=[(0,-1),(1,0),(0,1),(-1,0),(1,-1),(1,1),(-1,1),(-1,-1)]   # 북 동 남 서 북동 남동 남서 북서
def norm(m):   # 옆 두 칸이 다 있을 때만 모서리 칸이 의미가 있다
    for c,(a,b) in {4:(0,1),5:(1,2),6:(2,3),7:(3,0)}.items():
        if not(m>>a&1 and m>>b&1): m&=~(1<<c)
    return m
PAL=dict(   # 흙 밝은 쪽·어두운 쪽, 돌, 윗면 밝은 쪽·어두운 쪽·테두리빛, 풀잎 둘, 발판 밝은 쪽·어두운 쪽·윗면
 forest=dict(soil=((86,64,104),(44,33,66)),stone=(98,78,122),top=((108,219,170),(38,128,124),(150,240,186)),tuft=((60,166,140),(92,205,160)),plank=((190,132,98),(124,78,82),(222,170,122))),
 cave=dict(soil=((62,84,122),(27,35,70)),stone=(84,112,150),top=((196,126,236),(92,54,150),(236,184,255)),tuft=((110,214,236),(176,126,240)),plank=((132,120,168),(76,64,116),(176,162,210))),
 castle=dict(soil=((112,96,124),(58,46,78)),stone=(134,116,146),top=((214,52,82),(126,22,62),(255,206,96)),tuft=((214,52,82),(255,206,96)),plank=((168,96,84),(98,46,66),(240,190,96))))
PL=PAL["forest"]; F=lambda c:np.array(c)*1.
MASKS=sorted({norm(m) for m in range(256)}); assert len(MASKS)==47
X=(np.arange(n)+.5)/Q; wave=lambda x,a,b:a*np.sin(2*np.pi*x/N+b)+a*.7*np.sin(4*np.pi*x/N+b*2.3)+a*.4*np.sin(6*np.pi*x/N+b*.7)
noise=nd.gaussian_filter(rng.standard_normal((n,n)),Q*5,mode="wrap"); noise/=np.abs(noise).max()
def mixc(a,b,u): return a+(b-a)*u[...,None]
def solid(mask,deco=0):
    g=np.ones((5,5),bool)
    for i,(dx,dy) in enumerate(D): g[2+dy,2+dx]=mask>>i&1
    g[0,:]=g[1,:];g[4,:]=g[3,:];g[:,0]=g[:,1];g[:,4]=g[:,3]
    B=np.kron(g,np.ones((n,n),bool)); r=13*Q; yy,xx=np.mgrid[-r:r+1,-r:r+1]; disk=xx**2+yy**2<=r*r
    pad=np.pad(B,r,mode="edge"); e=nd.distance_transform_edt(pad)>r; B=(nd.distance_transform_edt(~e)<=r)[r:-r,r:-r]   # 튀어나온 모서리를 둥글게
    dist=nd.distance_transform_edt(np.pad(B,1,mode="edge"))[1:-1,1:-1]/Q
    up=np.zeros(B.shape); c=np.full(B.shape[1],1e3)
    for y in range(B.shape[0]): c=np.where(B[y],c+1/Q,0); up[y]=c   # 위쪽 표면까지의 깊이
    s=slice(2*n,3*n); b,d,u=B[s,s],dist[s,s],up[s,s]; xs=X[None,:].repeat(n,0)
    soil=mixc(F(PL["soil"][0]),F(PL["soil"][1]),np.clip((d+noise*9-6)/44,0,1)); soil=np.where((d+noise*10<20)[...,None],soil*1.07,soil)
    if PL is PAL["castle"]:   # 벽돌 줄눈
        ys=X[:,None].repeat(n,1); row=(ys//16).astype(int); gx=np.abs((xs+(row%2)*16)%32-16); gy=np.abs(ys%16-8); soil=np.where(((gx>14.9)|(gy>6.9))[...,None],soil*.74,soil); soil=np.where(((gy>5.4)&(gy<=6.9)&(ys%16<8))[...,None],soil*1.13,soil)
    if deco==1:
        for cx,cy,rr in ((20,24,7),(44,44,9),(40,16,4)):
            q=np.hypot((xs-cx)/1.25,X[:,None]-cy); soil=np.where((q<rr+1.8)[...,None],np.array(LN)+12.,soil); soil=np.where((q<rr)[...,None],F(PL["stone"])-(X[:,None]-cy)[...,None]*2.2,soil)
    if deco==2:   # 땅속에 잠든 눈
        q=np.hypot((xs-32)/1.35,(X[:,None]-32)); soil=np.where((q<14)[...,None],np.array(LN)*1.,soil); soil=np.where((q<11.6)[...,None],F(PL["stone"])*1.2-(X[:,None]-32)[...,None]*1.6,soil)
        arc=np.abs(X[:,None]-(33+6*np.cos((xs-32)/11)-4)); soil=np.where(((arc<1.5)&(np.abs(xs-32)<13))[...,None],np.array(LN)*1.,soil)
        for k in (-8,0,8): ln=np.abs(xs-32-k*(1+(X[:,None]-34)*.02))<1.1; soil=np.where((ln&(X[:,None]>35-abs(k)*.2)&(X[:,None]<41-abs(k)*.2))[...,None],np.array(LN)*1.,soil)
    col=soil; g1=15+wave(xs,2.6,1.1); drip=g1+5*np.maximum(0,np.sin(2*np.pi*xs/16+np.sin(2*np.pi*xs/N)*1.4))**2
    if not mask&1 or not(mask>>4&1) or not(mask>>7&1):   # 위가 열린 곳에만 풀
        gr=(u<drip); ol=(u<drip+3.6)&~gr; col=np.where(ol[...,None],np.array(LN)*1.,col)
        grass=mixc(F(PL["top"][0]),F(PL["top"][1]),np.clip((u-4)/13,0,1)); grass=np.where((u<8.6+wave(xs,1.1,.3))[...,None],F(PL["top"][2]),grass); col=np.where(gr[...,None],grass,col)
    col=np.where((d<5.2+.5*np.sin(2*np.pi*xs/N*2))[...,None],np.array(LN)*1.,col)
    im=np.dstack([np.clip(col,0,255),b*255.]).astype(np.uint8); return Image.fromarray(im).convert("RGBa").resize((N,N),Image.LANCZOS).convert("RGBA")
def plank(l,r):   # 아래에서 뛰어올라 설 수 있는 나무 발판. 윗면이 칸의 맨 위
    y=X[:,None].repeat(n,1); xs=X[None,:].repeat(n,0); x0=5 if l else -20; x1=N-5 if r else N+20; h=21+wave(xs,.8,.4)
    def box(p): cx=np.clip(xs,x0+9,x1-9); cy=np.clip(y,9.,h-9); return np.hypot(xs-cx,y-cy)-9+p
    c=mixc(F(PL["plank"][0]),F(PL["plank"][1]),np.clip((y-3)/18,0,1)); grain=np.abs(((y+wave(xs,1.3,2.))%7)-3.5)<.5; c=np.where((grain&(y>7))[...,None],c*.82,c); c=np.where((y<7)[...,None],F(PL["plank"][2]),c)
    for k in ([14] if l else [])+([N-14] if r else []): q=np.hypot(xs-k,y-12.5); c=np.where((q<4)[...,None],np.array(LN)*1.,c); c=np.where((q<2.2)[...,None],np.array([240,214,150.]),c)
    c=np.where((box(0)>-4.6)[...,None],np.array(LN)*1.,c); im=np.dstack([np.clip(c,0,255),(box(0)<0)*255.]).astype(np.uint8); return Image.fromarray(im).convert("RGBa").resize((N,N),Image.LANCZOS).convert("RGBA")
def tuft(k):   # 땅 위로 삐죽 나온 풀
    from PIL import ImageDraw
    im=Image.new("RGBA",(n,n)); d=ImageDraw.Draw(im); r=np.random.default_rng(k)
    for x in np.linspace(10,54,[4,6,3][k]):
        h=r.uniform(13,27); w=r.uniform(4,6); lean=r.uniform(-8,8); P=[(x-w,66),(x-w*.6+lean*.4,66-h*.6),(x+lean,64-h),(x+w*.7+lean*.4,66-h*.55),(x+w,66)]; p=[(a*Q,b*Q) for a,b in P]
        d.line(p,fill=LN+(255,),width=7*Q,joint="curve"); d.ellipse((p[2][0]-3*Q,p[2][1]-3*Q,p[2][0]+3*Q,p[2][1]+3*Q),fill=LN+(255,)); d.polygon(p,fill=PL["tuft"][int(r.integers(2))]+(255,))
    return im.convert("RGBa").resize((N,N),Image.LANCZOS).convert("RGBA")
for name,PL in PAL.items():
    T=[solid(m) for m in MASKS]+[solid(255,1),solid(255,2)]+[plank(1,0),plank(0,0),plank(0,1),plank(1,1)]+[tuft(k) for k in range(3)]
    W=Image.new("RGBA",(8*N,-(-len(T)//8)*N))
    for i,q in enumerate(T): W.paste(q,(i%8*N,i//8*N))
    W.save(out+"/tiles"+("" if name=="forest" else "_"+name)+".png")
json.dump(dict(masks=MASKS,stones=47,eye=48,plank=[49,50,51,52],tuft=[53,54,55]),open(out+"/tiles.json","w")); print("타일",len(T),W.size)
