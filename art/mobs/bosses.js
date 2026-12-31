// 보스 둘(문지기는 captains.js에). mobs.js 뒤에 이어 붙는다. draw(t, p, k): k = 몇 번째 공격인가(1~3), p = 그 공격이 시작된 뒤 흐른 시간(초, 쉬는 중이면 -1)
const twig=(x,y,d,s=1)=>g(at(x,y,0,d*s,s),pa("M0 0C6 -34 22 -52 30 -92M14 -40C30 -48 44 -50 54 -68M24 -66C12 -78 8 -90 10 -104","none",LN,20)+pa("M0 0C6 -34 22 -52 30 -92M14 -40C30 -48 44 -50 54 -68M24 -66C12 -78 8 -90 10 -104","none","#8a5a3a",9)+[[54,-70,30],[10,-106,-20],[30,-96,10]].map(([a,b,r])=>g(at(a,b,r),pa("M0 4C-16 -8 -14 -26 0 -36C14 -26 16 -8 0 4Z","#58c06a",LN,5)+pa("M0 0V-24","none","#2f8a4a",3))).join(""));
const crown=(x,y,w,h,gem="#ff2c55")=>pa(`M${f1(x-w)} ${f1(y)}L${f1(x-w*1.12)} ${f1(y-h)}L${f1(x-w*.52)} ${f1(y-h*.5)}L${f1(x)} ${f1(y-h*1.25)}L${f1(x+w*.52)} ${f1(y-h*.5)}L${f1(x+w*1.12)} ${f1(y-h)}L${f1(x+w)} ${f1(y)}Q${f1(x)} ${f1(y+h*.3)} ${f1(x-w)} ${f1(y)}Z`,"#ffcf3f",LN,7)+pa(`M${f1(x-w*.86)} ${f1(y-h*.1)}Q${f1(x)} ${f1(y+h*.2)} ${f1(x+w*.86)} ${f1(y-h*.1)}`,"none","#f29a1a",7)+[-1.12,0,1.12].map(k=>ci(x+w*k,y-(k?h:h*1.25),9,gem,LN,5)).join("")+el(x,y-h*.26,11,13,gem,LN,5);
const BOSSES=[
{id:"boss1",name:"마왕의 소환물",atks:[{dur:1.8},{dur:1.9},{dur:2},{dur:3.6}],draw(t,p,k=1){
  let o=0,h=0,sq=0,air=0,sn=0,bk=0,sh=0; const s0=p<0?step(t,.7):k===3&&p>.55&&p<1.6?step(p-.55,2.6):{a:[0,0],b:[0,0],y:0};
  if(p>=0&&k===1){o=io(sg(p,0,.45))*(1-sg(p,.7,.76));h=out(sg(p,.55,.72))*(1-io(sg(p,1.05,1.6)));sn=p>.74&&p<1.05?1:0;bk=o*(1-h);}
  if(p>=0&&k===2){const c=io(sg(p,.05,.42))*(1-sg(p,.46,.52));air=sg(p,.46,.56)*(1-sg(p,1.06,1.1));const l=out(sg(p,1.1,1.14))*(1-io(sg(p,1.35,1.8)));sq=.2*c-.14*air+.26*l;o=air*.6;sn=l>.4?1:0;}
  if(p>=0&&k===3){const c=io(sg(p,0,.45))*(1-sg(p,.5,.56));o=out(sg(p,.52,.62))*(1-io(sg(p,1.55,1.85)));sq=.12*c;bk=c*.8;sn=c>.7?1:0;sh=o*4*sin(t*62);}
  if(p>=0&&k===4){o=io(sg(p,.1,.7))*(1-sg(p,2.95,3.02));bk=o*.9;sh=o*3*sin(t*50);h=out(sg(p,2.9,3.05))*(1-io(sg(p,3.2,3.6)));sn=p>3.02&&p<3.3?1:0;}
  const x=36+26*bk-104*h+sh,y=-178+s0.y*1.4-8*o+90*max(0,sq)*.9,br=.05*sin(t*3); let s="";
  const lx=(a,d)=>pa(`M${f1(x+d)} ${f1(y+104*(1-sq))}L${f1(x+d+a[0]*.9+(air?d*.3:0)+(d>0?20:-14)*h)} ${f1(air?y+150:a[1])}l-28 0`,"none",LN,11);
  s+=lx(s0.b,42)+lx(s0.a,-30)+pa(`M${f1(x+104)} ${f1(y+30)}Q${f1(x+146)} ${f1(y+44)} ${f1(x+142)} ${f1(y+86-120*max(o,air))}`,"none",LN,10)+hand(x+146,y+86-120*max(o,air),15)+pa(`M${f1(x-100)} ${f1(y+40)}Q${f1(x-150)} ${f1(y+58)} ${f1(x-146)} ${f1(y+88-110*max(o,air))}`,"none",LN,10)+hand(x-146,y+88-110*max(o,air),15);
  const T=110*sq; s+=twig(x+52,y-88+T,1,1.12)+twig(x-52,y-88+T,-1,1.12);
  s+=eye({x,y,r:118,form:[1.08,.96],seed:3.8,hv:.05,col:"red",pupil:"slit",look:[-.16,.02],ir:.58,ps:1-.4*o,lid:sn?.49:p<0?.27+br:mix(.3,.06,o),low:sn?.46:p<0?.2+br*.6:mix(.22,.04,o),skin:"#3f8a55",teeth:42+8*o,rot:-10*bk+8*h,sx:1+.05*h+sq,sy:1-sq,lw:8.5,t});
  s+=pa(`M${f1(x-92)} ${f1(y-78+T)}q18 -34 44 -36q10 -18 34 -16q22 -14 46 0q28 -4 36 18q24 8 28 34`,"none",LN,20)+pa(`M${f1(x-92)} ${f1(y-78+T)}q18 -34 44 -36q10 -18 34 -16q22 -14 46 0q28 -4 36 18q24 8 28 34`,"none","#6fd07a",10);
  if(k===4&&o>.4)for(let i=0;i<16;i++){const u=(t*1.6+i*.37)%1,n=(i*2.4)%1.9-.95,R0=(1-u)*250+70;s+=pa(`M${f1(x-R0*cos(n))} ${f1(y+R0*sin(n))}L${f1(x-(R0-34*(1-u)-8)*cos(n))} ${f1(y+(R0-34*(1-u)-8)*sin(n))}`,"none",i%3?"#fff":"#ffb0c0",3+5*u);}
  if(sn&&(k===1||k===4))s+=[-46,0,46].map(q=>pa(`M${f1(x-140)} ${f1(y+q)}l-46 ${f1(q*.5)}`,"none","#fff",7)).join("");
  if(k===3&&o>.6)s+=[-70,-24,24,70].map((q,i)=>pa(`M${f1(x-150-12*sin(t*40+i))} ${f1(y+q)}l-54 ${f1(q*.6)}`,"none","#fff",7)).join(""); return s;}},
{id:"boss3",name:"마왕",atks:[{dur:2.8},{dur:2.3},{dur:2.2},{dur:1.3},{dur:2.4}],draw(t,p,k=1){
  const Q=this.b,C=Q?{robe:"#2b1436",fold:"#0e0616",skin:"#7a0f2c",iris:"red",fur:"#6a5678",gem:"#5fe0ff",rod:"#8a1030"}:{robe:"#c4183c",fold:"#8a0f30",skin:"#6a3a9a",iris:"amber",fur:"#fff6ee",gem:"#ff2c55",rod:"#ffcf3f"}; let tl=0,ds=0;
  let c=0,b=0,up=0,dn=0; if(p>=0&&k===1){c=sg(p,.05,.9);b=p>.92&&p<2.25?min(1,(p-.92)/.06)*min(1,(2.25-p)/.15):0;}
  if(p>=0&&k===2)up=io(sg(p,0,.45))*(1-io(sg(p,1.8,2.2))); if(p>=0&&k===3){up=io(sg(p,0,.45))*(1-sg(p,.58,.66));dn=out(sg(p,.6,.68))*(1-io(sg(p,1.6,2.1)));}
  if(p>=0&&k===4){const w=out(sg(p,0,.3))*(1-sg(p,.33,.4));ds=out(sg(p,.33,.42))*(1-io(sg(p,.8,1.25)));tl=12*w-24*ds;up=.5*w;} if(p>=0&&k===5)up=1.15*io(sg(p,0,.5))*(1-io(sg(p,1.9,2.4)));
  const x=20+(b?2.4*sin(t*80):0)+18*b-30*ds,y=-226+(p<0?10*sin(t*2):0)-26*up+24*dn,w=sin(t*2.6); let s="";
  s+=pa(`M${f1(x-70)} ${f1(y-40)}Q${f1(x+30)} ${f1(y-90)} ${f1(x+96)} ${f1(y-30)}Q${f1(x+170+14*w)} ${f1(y+90)} ${f1(x+150+18*w)} ${f1(y+214)}L${f1(x+112)} ${f1(y+190+8*w)}L${f1(x+76+10*w)} ${f1(y+218)}L${f1(x+34)} ${f1(y+190)}L${f1(x-8+6*w)} ${f1(y+214)}L${f1(x-44)} ${f1(y+186)}L${f1(x-84+4*w)} ${f1(y+206)}Q${f1(x-96)} ${f1(y+80)} ${f1(x-70)} ${f1(y-40)}Z`,C.robe,LN,8)+pa(`M${f1(x-30)} ${f1(y+90)}Q${f1(x-34)} ${f1(y+140)} ${f1(x-40)} ${f1(y+176)}M${f1(x+40)} ${f1(y+96)}Q${f1(x+50)} ${f1(y+140)} ${f1(x+46)} ${f1(y+180)}M${f1(x+100)} ${f1(y+70)}Q${f1(x+122)} ${f1(y+130)} ${f1(x+122)} ${f1(y+176)}`,"none",C.fold,7)+(Q?[[30,128,15],[84,150,12],[-22,160,11]].map(([a,c,r],i)=>eye({x:x+a,y:y+c,r,seed:i+1,col:"red",lw:5,look:[-.2,0],lid:.2+.75*blink(t,i*.7),skin:"#2b1436",t})).join(""):"");
  s+=pa(`M${f1(x+92)} ${f1(y+26)}Q${f1(x+140)} ${f1(y+40)} ${f1(x+136)} ${f1(y+84-70*up)}`,"none",LN,9)+hand(x+138,y+86-70*up,13);
  const hx=x-134-16*dn,hy=y+44-96*up+8*dn,a=-6+16*up-4*dn; s+=pa(`M${f1(x-86)} ${f1(y+34)}Q${f1((x-86+hx)/2)} ${f1(hy+36)} ${f1(hx+6)} ${f1(hy+4)}`,"none",LN,9);
  s+=eye({x,y,r:106,form:[1.06,.98],seed:4.4,hv:.03,col:b>0||c>.3&&k===1?"cyan":C.iris,pupil:Q?"slit":"dot",look:[-.18,k===1&&p>=0?.12:.02],ir:.62,ps:k===1&&p>=0?mix(1,.45,c):1-.25*up,glow:b||(k===1&&p>=0&&c<1?c*.4:0),lid:p<0?.3+.65*blink(t):mix(.3,.12,max(c,up,dn)),low:.12,la:Q?-16:-6,skin:C.skin,lw:8.5,t});
  s+=pa(`M${f1(x-96)} ${f1(y+62)}Q${f1(x)} ${f1(y+122)} ${f1(x+98)} ${f1(y+58)}`,"none",LN,40)+pa(`M${f1(x-96)} ${f1(y+62)}Q${f1(x)} ${f1(y+122)} ${f1(x+98)} ${f1(y+58)}`,"none",C.fur,27)+[-70,-34,4,42,78].map(q=>el(x+q,y+93-(q/98)**2*30,4.5,8,LN)).join("")+crown(x+2,y-86,70,74,C.gem)+(Q?pa(`M${f1(x-14)} ${f1(y-168)}l10 24l-14 14l12 26`,"none",LN,6):"");
  s+=g(at(hx,hy,a-70*ds),pa("M0 150L0-104","none",LN,20)+pa("M0 148L0-104","none",C.rod,9)+pa("M-34-112C-46-150-20-166 0-168C20-166 46-150 34-112C22-100-22-100-34-112Z","#ffcf3f",LN,7)+eye({x:0,y:-136,r:25,seed:3,col:"red",lw:6,glow:up*.6,look:[-.1,0],t}))+hand(hx,hy,13);
  if(k===5&&up>.6)s+=pa(star(x-20,y+6,8,54+8*sin(t*30),26,t*90),Q?"#ffb0b8":"#fff39a",LN,6);
  if(k===2&&up>.5||k===1&&c>.1&&c<1)for(let i=0;i<9;i++){const q=(t*1.7+i*.37)%1,n=i*2.4,[cx,cy]=k===2?[hx+20*sin(a*PI/180),hy-136]:[x-20,y+8];s+=ci(cx+(1-q)*110*cos(n),cy+(1-q)*110*sin(n),2+6*q,k===2?"#ff9ad0":"#bffff6",LN,3);}
  if(b>0)s+=pa(star(x-22,y+10,8,62*b*(1+.1*sin(t*60)),32*b,t*200),"#d8fffb",LN,6); if(dn>.6&&p<1)s+=puff(hx,-4,sg(p,.66,1),1.8);
  if(Q){const W=d=>{const f=sin(t*3)*.14,X=x+d*60,Y=y-10;return pa(`M${f1(X)} ${f1(Y)}C${f1(X+d*50)} ${f1(Y-130-60*f)} ${f1(X+d*120)} ${f1(Y-170-90*f)} ${f1(X+d*196)} ${f1(Y-120-120*f)}C${f1(X+d*170)} ${f1(Y-80-60*f)} ${f1(X+d*176)} ${f1(Y-40-50*f)} ${f1(X+d*186)} ${f1(Y-4-40*f)}C${f1(X+d*150)} ${f1(Y-24)} ${f1(X+d*126)} ${f1(Y)} ${f1(X+d*120)} ${f1(Y+44)}C${f1(X+d*90)} ${f1(Y+16)} ${f1(X+d*50)} ${f1(Y+20)} ${f1(X)} ${f1(Y+60)}Z`,"#3a1030",LN,8)+pa(`M${f1(X+d*10)} ${f1(Y)}Q${f1(X+d*90)} ${f1(Y-90-60*f)} ${f1(X+d*180)} ${f1(Y-112-110*f)}M${f1(X+d*14)} ${f1(Y+14)}Q${f1(X+d*90)} ${f1(Y-40)} ${f1(X+d*172)} ${f1(Y-14-40*f)}`,"none","#a01c46",6);};s=W(1)+W(-1)+s;}
  return tl?g(`rotate(${f1(tl)} ${f1(x)} ${f1(y+190)})`,s):s;}},
];
BOSSES.push({...BOSSES.find(b=>b.id==="boss3"),id:"boss3b",name:"마왕",b:1});   // 2페이즈 모습
MOBS.push(...BOSSES);
