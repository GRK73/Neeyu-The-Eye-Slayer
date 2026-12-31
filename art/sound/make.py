# 효과음을 계산으로 만든다. 사용: python art/sound/make.py game
import sys,os,wave
import numpy as np
SR=44100; rng=np.random.default_rng(1); out=os.path.join(sys.argv[1],"sound"); os.makedirs(out,exist_ok=True)
T=lambda s:np.arange(int(SR*s))/SR
def tone(f0,f1,s,k=1.,shape="sin"):
    t=T(s); f=f1+(f0-f1)*np.exp(-t*k*6/s); p=2*np.pi*np.cumsum(f)/SR; return {"sin":np.sin(p),"sq":np.tanh(3*np.sin(p)),"tri":2/np.pi*np.arcsin(np.sin(p))}[shape]
def noise(s,lo,hi):
    n=int(SR*s); F=np.fft.rfft(rng.standard_normal(n)); f=np.fft.rfftfreq(n,1/SR); F*=1/(1+(f/hi)**4)*(1-1/(1+(f/max(lo,1))**4)); x=np.fft.irfft(F,n); return x/np.abs(x).max()
env=lambda s,a,k:np.minimum(T(s)/a,1)*np.exp(-T(s)*k)
def mix(*L):
    n=max(len(x)+int(d*SR) for x,d in L); y=np.zeros(n)
    for x,d in L: i=int(d*SR); y[i:i+len(x)]+=x
    return y
S=dict(
 swing=noise(.16,900,5200)*np.sin(np.pi*np.minimum(T(.16)/.13,1))**2*.7,
 swing_big=mix((noise(.3,500,4200)*np.sin(np.pi*np.minimum(T(.3)/.26,1))**2*.8,0),(noise(.16,900,6000)*np.sin(np.pi*T(.16)/.16)**2*.6,.2)),
 hit=mix((tone(260,70,.16,1.5)*env(.16,.002,22)*1.1,0),(noise(.09,700,7000)*env(.09,.001,48)*.9,0),(tone(900,300,.05)*env(.05,.001,60)*.4,0)),
 hit_big=mix((tone(210,42,.34,1.6)*env(.34,.002,11)*1.3,0),(noise(.2,300,5500)*env(.2,.001,22)*.9,0)),
 kill=mix((tone(420,90,.2,1.4)*env(.2,.002,16),0),(noise(.22,1200,8000)*env(.22,.001,20)*.6,0),(tone(300,1100,.1,.6)*env(.1,.004,22)*.5,.05)),
 clang=mix(*[(tone(f,f,.3)*env(.3,.001,14)*a,0) for f,a in ((1370,.5),(2210,.35),(3190,.25))],(noise(.04,2000,9000)*env(.04,.001,80)*.6,0)),
 hurt=mix((tone(520,180,.22,1.2,"tri")*env(.22,.002,12),0),(noise(.12,300,3000)*env(.12,.001,30)*.7,0)),
 jump=tone(260,560,.13,.7,"tri")*env(.13,.006,16)*.7, land=mix((tone(130,55,.12)*env(.12,.002,26),0),(noise(.08,200,1800)*env(.08,.001,40)*.5,0)), step=noise(.05,250,1700)*env(.05,.002,75)*.6,
 dash=noise(.24,400,7000)*env(.24,.02,13)*.9, slam=mix((tone(120,34,.42,1.4)*env(.42,.002,8)*1.4,0),(noise(.3,80,2200)*env(.3,.001,13),0)),
 pop=tone(900,240,.07)*env(.07,.001,40), coin=mix((tone(1180,1180,.07,1,"tri")*env(.07,.001,30)*.6,0),(tone(1760,1760,.2,1,"tri")*env(.2,.001,16)*.6,.06)),
 heal=mix(*[(tone(f,f,.3,1,"tri")*env(.3,.01,10)*.5,d) for f,d in ((523,0),(659,.08),(784,.16),(1047,.24))]), charge=tone(180,900,.7,-.2,"tri")*np.minimum(T(.7)/.6,1)*.35,
 laser=mix((tone(1500,420,.6,.5,"sq")*env(.6,.004,3.4)*.4,0),(noise(.6,900,9000)*env(.6,.003,5)*.5,0)), cast=mix((tone(500,1300,.16,.5,"tri")*env(.16,.004,12)*.6,0),(tone(1300,900,.18)*env(.18,.004,14)*.4,.05)),
 boom=mix((tone(140,28,.8,1.3)*env(.8,.002,5)*1.5,0),(noise(.7,40,2600)*env(.7,.001,6)*1.1,0)), gate=mix(*[(tone(f,f*1.01,.7,1,"tri")*env(.7,.05,5)*.4,d) for f,d in ((262,0),(392,.1),(523,.2),(784,.32))],(noise(.5,100,900)*env(.5,.05,7)*.5,0)),
 roar=mix((tone(150,70,.8,.7,"sq")*env(.8,.05,3.5)*.6*(1+.4*np.sin(2*np.pi*27*T(.8))),0),(noise(.8,120,1500)*env(.8,.05,4)*.6,0)))
S.update(   # 무기마다 다른 타격음과, 묵직한 한 방에 겹치는 낮은 울림
 thump=mix((tone(105,36,.26,1.6)*env(.26,.002,13)*1.5,0),(noise(.05,60,900)*env(.05,.001,60)*.5,0)),
 slice=mix((noise(.12,2600,11000)*env(.12,.001,30)*.9,0),*[(tone(f,f*.97,.2)*env(.2,.001,20)*a,.004) for f,a in ((2480,.2),(3710,.14))],(tone(520,140,.07)*env(.07,.001,45)*.5,0)),
 stab=mix((noise(.05,1500,8000)*env(.05,.001,85),0),(tone(680,120,.09,1.8)*env(.09,.001,34)*.9,.004)),
 crunch=mix((noise(.22,120,1900)*env(.22,.001,17)*1.1,0),(noise(.05,1200,6000)*env(.05,.001,70)*.7,0),(noise(.08,300,2600)*env(.08,.001,40)*.6,.045),(tone(150,48,.24,1.5)*env(.24,.002,14),0)),
 zap=mix((tone(1900,520,.14,1.2,"tri")*env(.14,.001,24)*.7,0),(tone(2600,1500,.1,1,"tri")*env(.1,.001,30)*.4,.03),(noise(.07,2500,9000)*env(.07,.001,50)*.5,0)))
S.update(   # 눈총·권갑
 gun=mix((tone(230,40,.3,1.8)*env(.3,.001,13)*1.4,0),(noise(.26,200,6500)*env(.26,.001,18)*1.2,0),(noise(.03,3000,12000)*env(.03,.0005,110)*.8,0)),
 reload=mix((noise(.03,1800,8000)*env(.03,.001,110)*.7,0),(tone(1500,900,.05)*env(.05,.001,60)*.4,0),(noise(.04,1000,7000)*env(.04,.001,90),.1),(tone(820,420,.07)*env(.07,.001,45)*.6,.1)),
 punch=mix((tone(190,60,.13,1.6)*env(.13,.001,24)*1.3,0),(noise(.05,500,4200)*env(.05,.001,65)*1.1,0),(noise(.03,2500,9000)*env(.03,.001,120)*.5,.002)))
S["parry"]=mix(*[(tone(f,f*.995,.5)*env(.5,.001,k)*a,0) for f,k,a in ((1568,7,.5),(2349,9,.42),(3720,13,.3),(5230,20,.2))],(noise(.04,2500,12000)*env(.04,.0005,90)*.9,0),(tone(240,70,.14,1.5)*env(.14,.001,22)*.9,0))   # 권갑 튕겨내기
S.update(   # 교체·물약·눈구슬·경고
 swap=mix((noise(.18,1500,9000)*np.sin(np.pi*np.minimum(T(.18)/.16,1))**2*.7,0),*[(tone(f,f*1.02,.32,1,"tri")*env(.32,.002,11)*a,d) for f,a,d in ((988,.45,.05),(1480,.35,.09),(1976,.25,.12))]),
 drink=mix(*[(tone(f,f*1.7,.08,.6)*env(.08,.004,30)*.8,d) for f,d in ((240,0),(290,.09),(340,.18))],*[(tone(f,f,.35,1,"tri")*env(.35,.01,9)*.35,.28) for f in (784,1047,1319)]),
 gem=mix((tone(1568,1568,.08,1,"tri")*env(.08,.001,24)*.5,0),(tone(2349,2349,.3,1,"tri")*env(.3,.001,10)*.5,.05),(tone(3136,3136,.3,1,"tri")*env(.3,.001,12)*.25,.09)),
 warn=mix(*[(tone(880,860,.12,1,"sq")*env(.12,.004,12)*.4,d) for d in (0,.16)]))
S["bow"]=mix((tone(300,95,.2,.6,"tri")*env(.2,.001,20)*1.1,0),(noise(.16,1800,9000)*env(.16,.004,22)*.6,.01),(tone(620,560,.12,1,"tri")*env(.12,.001,30)*.4,0))   # 활시위
S.update(   # 두루마리: 종이가 펼쳐지는 소리와 붓이 스치는 소리
 scroll=noise(1.1,900,7000)*env(1.1,.08,2.2)*(.35+.65*np.abs(np.sin(2*np.pi*(5.5*T(1.1)+1.6*T(1.1)**2)))**3)*.8,
 brush=noise(.9,1800,6500)*np.sin(np.pi*T(.9)/.9)**1.4*(.55+.45*np.sin(2*np.pi*2.6*T(.9)))*.5)
gate_=lambda s,r,k:(rng.random(int(s*r)+1)>k)[np.minimum((T(s)*r).astype(int),int(s*r))]*1.
S.update(   # 시뮬레이션이 꺼지는 소리와 실전 철문
 glitch=mix((tone(190,170,.34,1,"sq")*gate_(.34,38,.42)*.55,0),(noise(.34,1500,11000)*gate_(.34,46,.55)*.6,0),(tone(2600,900,.2,1,"sq")*gate_(.2,60,.6)*.25,.08)),
 unload=mix((tone(720,55,2.4,.55,"tri")*env(2.4,.05,.9)*.6,0),(noise(2.4,2500,12000)*gate_(2.4,26,.6)*env(2.4,.1,.7)*.28,0),(tone(90,30,2.6,.4)*env(2.6,.2,1.1)*.9,0)),
 alarm=mix(*[(tone(660,640,.3,1,"sq")*np.sin(np.pi*T(.3)/.3)**.5*.32,d) for d in (0,.62,1.24)],*[(tone(495,480,.3,1,"sq")*np.sin(np.pi*T(.3)/.3)**.5*.32,d) for d in (.31,.93,1.55)]),
 latch=mix((tone(110,38,.5,1.5)*env(.5,.001,8)*1.4,0),(noise(.18,400,5000)*env(.18,.001,26),0),*[(tone(f,f*.99,.6)*env(.6,.001,8)*a,.01) for f,a in ((410,.35),(873,.25),(1390,.15))]),
 shutter=mix((noise(1.0,60,900)*(.6+.4*np.sign(np.sin(2*np.pi*19*T(1.0))))*np.sin(np.pi*T(1.0)/1.0)**.4*.9,0),(tone(74,62,1.0,.5,"sq")*np.sin(np.pi*T(1.0)/1.0)**.5*.4,0)),
 drain=mix((noise(1.5,150,1600)*np.sin(np.pi*T(1.5)/1.5)**.7*.7,0),*[(tone(f,f*1.8,.09,.6)*env(.09,.004,26)*.45,d) for f,d in ((260,.3),(310,.55),(230,.8),(350,1.0),(280,1.2))]))
for n,x in S.items():
    x=x*np.minimum(1,(len(x)-np.arange(len(x)))/(SR*.008)); x=np.tanh(x*1.1)/max(1,np.abs(np.tanh(x*1.1)).max())*.85
    with wave.open(f"{out}/{n}.wav","wb") as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((x*32767).astype("<i2").tobytes())
print("소리",len(S))
