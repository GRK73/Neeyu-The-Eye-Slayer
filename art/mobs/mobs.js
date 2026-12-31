// 눈까리 몹. 땅은 y=0, 가운데 x=0, 모두 왼쪽을 본다. draw(t, p): t = 흐른 시간(초), p = 공격이 시작된 뒤 흐른 시간(초, 공격 중이 아니면 -1)
const LN="#3b0014", {sin,cos,PI,abs,min,max,hypot}=Math;
const COL={ // 홍채: 가장 어두운 색, 가운데 색, 밝은 색, 흰자 아래쪽에 비치는 색
  red:["#5a0009","#e8101c","#ff8a70","#f7cfd0"], amber:["#7d3600","#f7a400","#fff07a","#fdf3c8"], purple:["#1b0459","#5f1bd0","#c993ff","#ddd2f6"], blue:["#00344f","#0c93c9","#7deaff","#c9dce8"],
  green:["#1d5c00","#55dc1c","#e2ff7c","#d9f2cf"], pink:["#74003f","#ff3d9c","#ffc1e2","#fbd3e6"], cyan:["#003f4a","#00c8d8","#c4fff6","#cdeff0"], orange:["#6b1500","#ff5a12","#ffd06a","#5b4a63"]};
let HURT=0, GAME=0, STILL=0;
const f1=v=>(+v).toFixed(1), cl=v=>max(0,min(1,v)), sg=(p,a,b)=>cl((p-a)/(b-a)), io=u=>u*u*(3-2*u), out=u=>1-(1-u)**3, inn=u=>u*u*u, mix=(a,b,u)=>a+(b-a)*u;
const pa=(d,f="none",s=LN,w=6,x="")=>`<path d="${d}" fill="${f}" stroke="${s}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${x}/>`;
const ci=(x,y,r,f,s="none",w=0,x2="")=>`<circle cx="${f1(x)}" cy="${f1(y)}" r="${f1(max(0,r))}" fill="${f}" stroke="${s}" stroke-width="${w}" ${x2}/>`;
const el=(x,y,a,b,f,s="none",w=0,x2="")=>`<ellipse cx="${f1(x)}" cy="${f1(y)}" rx="${f1(max(0,a))}" ry="${f1(max(0,b))}" fill="${f}" stroke="${s}" stroke-width="${w}" ${x2}/>`;
const g=(tr,s,x="")=>`<g transform="${tr}" ${x}>${s}</g>`, at=(x,y,r=0,a=1,b=a)=>`translate(${f1(x)} ${f1(y)}) rotate(${f1(r)}) scale(${a.toFixed(3)} ${b.toFixed(3)})`;
const poly=L=>"M"+L.map(q=>f1(q[0])+" "+f1(q[1])).join("L")+"Z", star=(x,y,n,R,r,a=0)=>poly([...Array(n*2).keys()].map(i=>{const q=a*PI/180-PI/2+i*PI/n,k=i%2?r:R;return[x+k*cos(q),y+k*sin(q)];}));
const spark=(x,y,R,f="#ffe98a",w=4)=>pa(`M${f1(x)} ${f1(y-R)}Q${f1(x+R*.14)} ${f1(y-R*.14)} ${f1(x+R*.7)} ${f1(y)}Q${f1(x+R*.14)} ${f1(y+R*.14)} ${f1(x)} ${f1(y+R)}Q${f1(x-R*.14)} ${f1(y+R*.14)} ${f1(x-R*.7)} ${f1(y)}Q${f1(x-R*.14)} ${f1(y-R*.14)} ${f1(x)} ${f1(y-R)}Z`,f,LN,w);
const shadow=(x,a,c="#00000030")=>GAME?"":el(x,3,a,a*.13,c);
const flame=(s,t)=>{const w=1+.1*sin(t*19),k=.12*sin(t*13);return g(`scale(${f1(s*10)/10*w} ${s})`,pa(`M0 34C-26 34-27 8-14-8C-13 2-8 4-6-2C-10-22 ${f1(4+k*40)}-36 ${f1(8+k*60)}-54C10-36 26-22 24 4C24 22 16 34 0 34Z`,"#ff2a12","none",0)+pa(`M0 32C-16 32-16 14-7 4C-4 10-1 6 ${f1(1+k*30)}-20C8-8 16 2 15 14C14 26 8 32 0 32Z`,"#ff9a1f","none",0)+pa("M1 30C-8 30-8 20-2 12C0 6 2 4 3-2C8 8 10 14 9 20C8 27 5 30 1 30Z","#fff39a","none",0));};
const blob=(R,n,k,t)=>{const q=[...Array(n).keys()].map(i=>{const a=2*PI*i/n,r=R*(1+k*(sin(i*2.4+t*2.2)+.6*sin(i*5.1-t*3)));return[r*cos(a),r*sin(a)*.86];});let d="";for(let i=0;i<n;i++){const a=q[i],b=q[(i+1)%n],m=[(a[0]+b[0])/2,(a[1]+b[1])/2];d+=i?`Q${f1(a[0])} ${f1(a[1])} ${f1(m[0])} ${f1(m[1])}`:"";if(!i)d=`M${f1(m[0])} ${f1(m[1])}`;}const a=q[0],b=q[1];return d+`Q${f1(a[0])} ${f1(a[1])} ${f1((a[0]+b[0])/2)} ${f1((a[1]+b[1])/2)}Z`;};
// 손으로 그린 듯 살짝 찌그러진 덩어리의 윤곽. seed마다 모양이 다르다. hv = 아래가 통통한 정도, dr = 바깥으로 넓히는 폭, vary = 선 굵기가 달라지는 폭
const lump=(rx,ry,seed=1,k=1,hv=0,dr=0,vary=0)=>{const n=22,q=[...Array(n).keys()].map(i=>{const a=2*PI*i/n,w=1+k*(.007*sin(2*a+seed)+.009*sin(3*a+seed*1.7)+.007*sin(5*a+seed*2.9)),e=dr+vary*sin(a+seed*2.3)+vary*.5*sin(3*a+seed);return[(rx*w+e)*cos(a)*(1+hv*sin(a)),(ry*w+e)*sin(a)];});
  let d="";for(let i=0;i<n;i++){const a=q[i],b=q[(i+1)%n],m=f1((a[0]+b[0])/2)+" "+f1((a[1]+b[1])/2);d+=i?`Q${f1(a[0])} ${f1(a[1])} ${m}`:"M"+m;}const a=q[0],b=q[1];return d+`Q${f1(a[0])} ${f1(a[1])} ${f1((a[0]+b[0])/2)} ${f1((a[1]+b[1])/2)}Z`;};
const fill=(d,f,x="")=>`<path d="${d}" fill="${f}" ${x}/>`; let CID=0;
// 눈까리 하나. form [가로, 세로] 비율, seed 찌그러진 모양, hv 아래가 통통한 정도, tilt 몸 기울기 · lid·low 위아래 눈꺼풀이 덮은 정도(0~1), la 눈꺼풀 기울기, teeth 눈꺼풀에 난 이빨 길이
function eye(o){
  o={x:0,y:0,r:70,col:"red",look:[-.2,0],ir:.6,pupil:"dot",ps:1,lid:0,low:0,la:0,rot:0,sx:1,sy:1,lw:6,t:0,skin:null,teeth:0,glow:0,white:null,form:[1.06,.95],seed:1,hv:0,tilt:0,...o}; if(HURT)o={...o,pupil:o.pupil==="melt"?"melt":"dot",ps:.4,lid:0,low:0,look:[.05,-.08]};
  const r=o.r,rx=r*o.form[0],ry=r*o.form[1],[dk,md,li]=COL[o.col],R=r*o.ir,L=hypot(...o.look)*r,k=L>r*.97-R?(r*.97-R)/L:1,ix=o.look[0]*r*k,iy=o.look[1]*r*k,h=o.lw/2,id="c"+(CID=(CID+1)%1e6),inner=lump(rx,ry,o.seed,1,o.hv,-h),mid=lump(rx,ry,o.seed,1,o.hv,0); let i="";
  const s0=fill(mid,o.white||`url(#s-${o.col})`),ring=fill(lump(rx,ry,o.seed,1,o.hv,h,o.lw*.22)+inner,LN,'fill-rule="evenodd"');
  if(o.pupil==="melt")i=pa(blob(R*1.14,15,.085,o.t*.7),LN,"none",0)+pa(blob(R*1.14-o.lw*.75,15,.085,o.t*.7),`url(#i-${o.col})`,"none",0)+pa(blob(R*.6,11,.12,o.t*.7+2),LN,"none",0);
  else{ const a=R*1.03,b=R*.97,w=o.lw*.36; i=fill(lump(a,b,o.seed+2,.9,0,w,o.lw*.16),LN)+fill(lump(a,b,o.seed+2,.9,0,-w),`url(#i-${o.col})`); let ray=""; for(let a=0;a<15;a++){const q=a*PI/7.5+.22*sin(a*2.7+o.seed),b=.9-.13*abs(sin(a*1.9)),c=q+.13;ray+=`M${f1(R*.46*cos(q))} ${f1(R*.46*sin(q))}Q${f1(R*.72*cos(q+.1))} ${f1(R*.7*sin(q+.1))} ${f1(R*b*cos(c))} ${f1(R*b*.95*sin(c))}`;} i+=pa(ray,"none",li,R*.06,'opacity=".13"')+el(0,R*.48,R*.7,R*.4,`url(#g-${o.col})`)+el(R*.05,-R*.66,R*.72,R*.27,dk,"none",0,'opacity=".3"');
    const p=R*.46*o.ps; i+=o.pupil==="slit"?fill(lump(p*.36,p*1.75,o.seed,1.6),LN):o.pupil==="star"?spark(0,0,R*.6*o.ps,"#fff6a8",o.lw*.4):o.pupil==="flame"?ci(0,0,p*1.1,LN,"none",0,'opacity=".55"'):o.pupil==="ring"?fill(lump(p*.66,p*.6,o.seed,1.4,0,o.lw*.3),LN)+fill(lump(p*.66,p*.6,o.seed,1.4,0,-o.lw*.3),"#fff"):o.pupil==="spiral"?ci(0,0,p*1.5,LN,"none",0,'opacity=".25"')+g(at(0,0,o.t*-140),pa("M0 0C5-9 17-4 13 8C8 21-13 18-18 2C-22-18 0-32 19-24C40-14 40 18 22 32","none","#fff",6),`style="scale:${(R/46*o.ps).toFixed(3)}"`):fill(lump(p*1.14,p*1.06,o.seed+4,1.5),"url(#p)"); }
  if(o.glow)i+=ci(0,0,R*(.4+.5*o.glow),"#fff","none",0,`opacity="${f1(o.glow*.9)}"`);
  i+=g(at(-R*.35,-R*.43,-24),fill(lump(R*.27,R*.22,o.seed,1.6),"#fff"))+el(-R*.05,-R*.1,R*.1,R*.085,"#fff"); let s=g(at(ix,iy),i);
  const lidp=(u,up)=>{const y=up?-ry+2*ry*u:ry-2*ry*u,x=rx*Math.sqrt(max(0,1-(y/ry)**2)),b=up?1:-1,bow=v=>y+b*r*.14*(1-(v/(1.5*r))**2),W=1.5*r; let T="";
    if(o.teeth){const n=7;for(let j=0;j<n;j++){const q=.1*sin(j*3.7+o.seed),a=-x+2*x*(j+.06+q*.4)/n,e=-x+2*x*(j+.94+q*.4)/n,m=(a+e)/2+q*20;T+=pa(`M${f1(a)} ${f1(bow(a))}Q${f1(mix(a,m,.7))} ${f1(bow(m)+b*o.teeth*.35)} ${f1(m)} ${f1(bow(m)+b*o.teeth*(1+q*1.6)*min(1,(x/r)**1.5*1.15)*(1-.45*abs(m/x)))}Q${f1(mix(e,m,.7))} ${f1(bow(m)+b*o.teeth*.35)} ${f1(e)} ${f1(bow(e))}Z`,"#fffbe8",LN,o.lw*.6);}}
    return T+pa(`M${f1(-W)} ${f1(y-b*3*r)}L${f1(W)} ${f1(y-b*3*r)}L${f1(W)} ${f1(y)}Q${f1(r*.12)} ${f1(y+b*r*.28)} ${f1(-W)} ${f1(y)}Z`,o.skin||"#f7e9ec",LN,o.lw*.9);};
  if(o.low>.02)s+=lidp(o.low,false); if(o.lid>.02)s+=g(`rotate(${f1(o.la)})`,lidp(o.lid,true));
  s=s0+`<clipPath id="${id}"><path d="${mid}"/></clipPath><g clip-path="url(#${id})">${s}</g>`+ring; if(o.pupil==="flame")s+=g(at(ix,iy-R*.16),flame(R/46*o.ps,o.t));
  return g(at(o.x,o.y,o.rot+o.tilt,o.sx,o.sy),s);
}
// 졸라맨 팔다리
const hand=(x,y,r=8)=>g(at(x,y,-28),el(0,0,r*1.12,r*.9,"#fff",LN,5));   // 고리 모양 손. 팔은 늘 몸보다 먼저 그려 몸 뒤에서 나온다
const arm=(x,y,hx,hy,b=14,r=8)=>{const mx=(x+hx)/2,my=(y+hy)/2,d=hypot(hx-x,hy-y)||1;return pa(`M${f1(x)} ${f1(y)}Q${f1(mx-(hy-y)/d*b)} ${f1(my+(hx-x)/d*b)} ${f1(hx)} ${f1(hy)}`)+hand(hx,hy,r);};
const leg=(x,y,fx,fy=0,b=-10,foot=16)=>pa(`M${f1(x)} ${f1(y)}Q${f1((x+fx)/2+b)} ${f1((y+fy)/2)} ${f1(fx)} ${f1(fy)}L${f1(fx-foot)} ${f1(fy)}`);
const blink=(t,o=0)=>{const q=(t+o)%3.1;return q<.16?1-abs(q-.08)/.08:0;};
// 왼쪽으로 걷기: 든 발은 앞(왼쪽)으로 옮기고, 디딘 발은 땅과 같은 빠르기로 뒤(오른쪽)로 밀린다
const step=(t,sp=1)=>{if(STILL)return{a:[0,0],b:[0,0],y:-2-2*sin(t*2.5)};const f=u=>{u-=Math.floor(u);return u<.5?[22-44*io(u*2),-22*sin(PI*u*2)]:[-22+44*(u*2-1),0];},u=t*sp;return{a:f(u),b:f(u+.5),y:-abs(sin(u*2*PI))*7};};
const puff=(x,y,u,s=1)=>u>0&&u<1?`<g opacity="${f1(1-u)}">`+[-1,1].map(d=>pa(`M${f1(x+d*30*s)} ${f1(y)}q${d*8} -16 ${d*22} -8q${d*20} -8 ${d*20} 8q${d*2} 12 ${d*-12} 10`,"#fff",LN,4,`transform="translate(${f1(d*46*u*s)} ${f1(-10*u)})"`)).join("")+"</g>":"";
const drop=(x,y,s,a=0,f="#8fe6ff")=>g(at(x,y,a,s),pa("M0-20C8-6 12 0 12 7A12 12 0 0 1-12 7C-12 0-8-6 0-20Z",f,LN,5)+el(-4,6,3,5,"#fff"));
const boom=(x,y,R,u)=>u<=0||u>=1?"":`<g opacity="${f1(min(1,(1-u)*2.4))}">`+pa(star(x,y,11,R*out(u),R*.62*out(u),u*20),"#ff5a12",LN,7)+pa(star(x,y,11,R*.74*out(u),R*.46*out(u),12),"#ffd23a","none",0)+pa(star(x,y,9,R*.46*out(u),R*.3*out(u),5),"#fff","none",0)+"</g>";

const MOBS=[
{id:"basic",name:"눈까리",role:"기본 몹",atk:"달려들어 박치기",dur:1.2,key:.52,draw(t,p){
  const s=step(t,.9),w=p<0?1:0,b=io(sg(p,0,.32))*(1-sg(p,.38,.46)),h=out(sg(p,.38,.5))*(1-io(sg(p,.7,1.1))),x=26*b-96*h,y=-132+w*s.y+14*b-6*h,r=16*b-26*h;
  const A=w?s.a:[-16-20*h,0],B=w?s.b:[20+26*b*0+34*h,-14*h];
  return shadow(x,70)+leg(x+20,y+66,x+18+B[0]*.8,B[1])+leg(x-18,y+66,x-14+A[0]*.8,A[1])+arm(x+64,y+24,x+100+20*h,y+50-70*h-w*6*sin(t*5.6),-10)+arm(x-62,y+26,x-96+40*b+10*h,y+52-w*6*sin(t*5.6+1)-50*h,10)+eye({x,y,r:74,form:[1.09,.97],seed:1.2,tilt:-3,rot:r,sx:1+.1*b-.06*h,sy:1-.1*b+.04*h,look:[-.2,.02*sin(t*2)],lid:.95*blink(t)*w+.3*b+.3*h,la:p>=0?14:0,t})
    +(h>.6?pa(star(x-104,y-4,8,44,20,t*300),"#fff39a",LN,5):"");}},
{id:"worm",name:"줄줄이",role:"눈 애벌레",atk:"몸을 세웠다가 덮치기",dur:1.7,key:.62,draw(t,p){
  const c=["red","amber","green","blue","purple"],R=[50,40,36,31,25],X=[-104,-32,28,81,126],a=io(sg(p,0,.5))*(1-inn(sg(p,.66,.8))),h=out(sg(p,.7,.84))*(1-io(sg(p,1.1,1.6))); let s="",q=[];
  for(let i=0;i<5;i++){const w=p<0?1:.25,ph=t*5+i*1.05,k=[1,.62,.22,0,0][i]; q.push([X[i]-w*9*sin(ph)+a*[86,50,16,0,0][i]-h*[78,64,44,24,10][i],-R[i]-9-w*max(0,cos(ph))*12-a*[150,104,40,0,0][i]*1]);}
  s+=shadow(10-30*h,150); const up=i=>q[i][1]+R[i]<-30; for(let i=4;i>=0;i--){const [x,y]=q[i]; for(const d of [-.45,.45]){const w=sin(t*10-i*1.6+d*4);s+=up(i)?pa(`M${f1(x-R[i]*.86)} ${f1(y+d*R[i])}l${f1(-13)} ${f1(4*w)}`):pa(`M${f1(x+d*R[i])} ${f1(y+R[i]*.86)}L${f1(x+d*R[i])} ${f1(p<0?-7*max(0,cos(t*5+i*1.05+d)):0)}l-7 0`);}
    if(i===0)for(const [d,e] of [[-14,-30],[16,-8]]){const ex=x+d*1.2+e*.4,ey=y-R[0]-32-4*sin(t*4+d);s+=pa(`M${f1(x+d)} ${f1(y-R[0]+4)}Q${f1(x+d)} ${f1(y-R[0]-18)} ${f1(ex)} ${f1(ey)}`)+eye({x:ex,y:ey,r:11,seed:2,col:"pink",lw:4.5,t});}
    s+=eye({x,y,r:R[i],form:[[1.08,.96],[1.02,1.03],[1.1,.94],[1,1.02],[1.1,.95]][i],seed:i*1.9+.6,col:c[i],look:i?[-.16,-.1*sin(t*2+i)]:[-.22,.04],lid:i?.42*(.5+.5*sin(t*2.4-i*.9)):.24*(a+h)+.95*blink(t),la:i?0:-18*(a+h),lw:5.5,rot:-10*a*(i<2),t});}
  return s+puff(q[0][0],-4,sg(p,.8,1.2),1.2);}},
{id:"laser",name:"조준눈",role:"원거리",atk:"눈 한가운데서 레이저",dur:2.3,key:1.25,draw(t,p){
  const c=sg(p,.05,.85),on=p>.95&&p<1.65,u=on?min(1,(p-.95)/.06)*min(1,(1.65-p)/.12):0,sh=(c>.4&&!on&&p<1?2.4*sin(t*70):0)+(on?1.6*sin(t*90):0),x=20+sh+22*out(sg(p,.95,1.02))*(1-io(sg(p,1.7,2.1))),y=-158+(p<0?4*sin(t*2.4):6*c),fx=[-62,24,84]; let s=shadow(16,86);
  for(const [i,k] of [[2,18],[1,-4],[0,-20]])s+=pa(`M${f1(x+k)} ${f1(y+50)}Q${f1(x+k*2.8+(i-1)*8)} ${f1(y+66)} ${f1(fx[i])} -2l${i===0?-14:i===2?14:-10} 0`);
  const ey={x,y,r:70,form:[1.01,1.05],seed:4.1,tilt:4,col:"cyan",look:[-.3,.02],ir:.58,ps:p<0?1:mix(1,.5,c),glow:u||(c<1&&p>=0?c*.45:0),lid:.95*blink(t,1)*(p<0)+.2*(p>=0),low:.2*(p>=0),t}; s+=pa(`M${f1(x-12)} ${f1(y-60)}Q${f1(x+26)} ${f1(y-98)} ${f1(x+58)} ${f1(y-66)}`,"none",LN,6)+ci(x+60,y-60,8,p>=0&&sin(t*30)>0?"#ff3040":"#ffb0b0",LN,5); s+=eye(ey);
  const mx=x-21,my=y+1; if(p>=0&&c<1)for(let i=0;i<9;i++){const q=(c*2.2+i*.37)%1,a=i*2.4;s+=ci(mx+(1-q)*96*cos(a),my+(1-q)*96*sin(a),2+5*q,"#bffff6",LN,2.5);}
  if(u>0){const j=1+.12*sin(t*60),w=(a,f,q=1)=>GAME?"":`<rect x="-700" y="${f1(my-a*u*j)}" width="${f1(mx+700)}" height="${f1(2*a*u*j)}" fill="${f}" opacity="${q}"/>`;s+=w(30,"#00e5ff",.35)+w(20,LN)+w(16,"#19d9ea")+w(9,"#d8fffb")+w(4,"#fff")+pa(star(mx,my,8,46*u*j,24*u,t*200),"#d8fffb",LN,5)+ci(mx,my,15*u,"#fff");}
  return s;}},
{id:"wizard",name:"눈법사",role:"원거리",atk:"지팡이로 유도 마법탄 3발",dur:2.2,key:1.02,draw(t,p){
  const a=io(sg(p,0,.4))*(1-io(sg(p,1.7,2.1))),c=out(sg(p,.62,.74))*(1-io(sg(p,1.4,1.7))),y=-130+(p<0?4*sin(t*2.6):-10*a),x=22,hx=x-94-14*a-8*c,hy=y+18-46*a+26*c,rot=6-14*a-14*c+(p<0?2*sin(t*2.6):0); let s=shadow(x,74);
  s+=pa(`M${x-40} ${f1(y-30)}Q${x+30} ${f1(y-60)} ${x+66} ${f1(y-10)}Q${f1(x+112+6*sin(t*3))} ${f1(y+60)} ${f1(x+96+10*sin(t*3))} ${f1(-22+4*sin(t*4))}L${f1(x+66)} ${f1(-34)}L${f1(x+38)} ${f1(-18+3*sin(t*3))}L${f1(x+6)} ${f1(-36)}L${x-34} ${f1(-26)}Z`,"#3a2a8c")+leg(x+18,y+64,x+22)+leg(x-18,y+64,x-18)+arm(x+62,y+26,x+96,y+30-60*a,-12)+pa(`M${x-58} ${f1(y+28)}Q${f1((x-58+hx)/2)} ${f1(hy+34)} ${f1(hx+8)} ${f1(hy+3)}`);
  s+=eye({x,y,r:72,col:"pink",form:[1.09,.95],seed:2.6,hv:.04,pupil:"spiral",look:[-.2,.05],ir:.62,lid:.95*blink(t,2)*(p<0),t:p>=0?t*3:t});
  s+=g(at(x+4,y-52,-8+5*a+(p<0?1.5*sin(t*2.6):0)),pa("M-62 4C-44-34-30-88 4-138C20-154 58-150 74-122C54-128 38-118 38-98C40-60 52-24 62 6Z","#4b38ad")+pa("M-49-22C-20-10 26-8 55-20L62 6L-62 4Z","#ffcf3f")+el(0,6,92,17,"#4b38ad",LN,6)+pa(star(2,-58,5,15,6.5),"#ffe45c",LN,4)+ci(28,-94,5,"#ffe45c",LN,3.5)+ci(-26,-46,4,"#ffe45c",LN,3.5)+ci(74,-120,9,"#ffe45c",LN,5));
  s+=g(at(hx,hy,rot),pa("M0 104L0-70","none",LN,17)+pa("M0 102L0-70","none","#a8672f",7)+pa("M-22-92C-34-66-12-58 0-62C14-58 36-68 22-94","none",LN,17)+pa("M-22-92C-34-66-12-58 0-62C14-58 36-68 22-94","none","#ffcf3f",7)+eye({x:0,y:-94,r:21,seed:3,col:"purple",lw:5,glow:a*.5,t}))+hand(hx,hy,9);
  const ox=hx+94*sin(rot*PI/180),oy=hy-94*cos(rot*PI/180); if(a>.2&&c<1&&p<.8)s+=g(at(ox,oy,t*120),pa(star(0,0,6,44*a,24*a),"none","#ff7ac8",5)+ci(0,0,46*a,"none","#ff7ac8",4));
  for(let i=0;i<3&&!GAME;i++){const q=sg(p,.68+i*.16,1.5+i*.16);if(q>0&&q<1){const bx=ox-q*330,by=oy+80*q+sin(q*7+i*2)*34*(1-i*.8);for(let j=3;j>0;j--)s+=ci(bx+j*17,by-j*5+3*sin(t*20+j),11-j*2.6,"#ffb3e2","none",0,`opacity="${1-j*.25}"`);s+=ci(bx,by,17,"#ff4fae",LN,5)+spark(bx,by,15,"#fff",0);}}
  return g("scale(.83)",s);}},
{id:"bat",name:"눈박쥐",role:"비행",atk:"급강하 후 다시 떠오르기",dur:1.7,key:.66,draw(t,p){
  const d=p<0?0:io(sg(p,.35,.68))*(1-io(sg(p,.8,1.4))),b=io(sg(p,0,.3))*(1-sg(p,.35,.5)),x=30+18*b-120*d,y=-206+(p<0?12*sin(t*3):0)-26*b+118*d,f=d>.15&&p<.8?-.35:sin(t*(b>0?20:13)),rot=-24*d+8*b; let s=shadow(x,40+30*d);
  const wing=k=>pa(`M${k*46} -14C${k*76} ${f1(-60-34*f)} ${k*120} ${f1(-70-52*f)} ${k*158} ${f1(-34-70*f)}C${k*142} ${f1(-26-34*f)} ${k*140} ${f1(-6-20*f)} ${k*144} ${f1(14-22*f)}C${k*124} ${f1(0-14*f)} ${k*110} ${f1(10-6*f)} ${k*104} ${f1(30-8*f)}C${k*88} ${f1(12)} ${k*70} 18 ${k*52} 26Z`,"#7a3b1c")+pa(`M${k*60} -16Q${k*100} ${f1(-40-36*f)} ${k*140} ${f1(-22-52*f)}M${k*60} -6Q${k*88} ${f1(-14-14*f)} ${k*106} ${f1(16-8*f)}`,"none","#b86a35",4);
  s+=g(at(x,y,rot),pa(`M34 40Q74 66 86 ${f1(40+10*sin(t*4))}`,"none")+pa(`M86 ${f1(24+10*sin(t*4))}l16 14l-18 14l-8-14Z`,"#7a3b1c",LN,5)+wing(1)+wing(-1)+pa("M-40-40L-52-82L-14-60Z","#7a3b1c")+pa("M40-40L50-82L14-60Z","#7a3b1c")+eye({r:60,col:"amber",form:[1.1,.96],seed:5.2,hv:-.05,pupil:"slit",look:[-.14,.12],ir:.62,ps:p<0?1:.8,lid:.95*blink(t,.7)*(p<0)+.26*(p>=0),la:-14*(p>=0),t})+pa(`M-14 56l3 16l7-13M12 57l-2 15l-8-12`,"#fff",LN,4.5)+pa("M-28 55l-7 15m-2 0l-6 5m6-5l4 6M28 55l8 15m2 0l6 5m-6-5l-4 6","none",LN,5));
  if(d>.3&&p<.75)for(const k of [-30,0,30])s+=pa(`M${f1(x+70+abs(k)*.4)} ${f1(y-70+k)}l54 -44`,"none","#fff",5,'opacity=".8"'); return s;}},
{id:"horn",name:"뿔난눈",role:"돌격",atk:"뛰어올라 쿵 찍기, 충격파",dur:1.9,key:.98,draw(t,p){
  const c=io(sg(p,0,.3))*(1-sg(p,.3,.36)),j=p<0?0:sin(PI*cl(sg(p,.32,.62)*.5+(p>.78?sg(p,.78,.92)*.5:0))),l=out(sg(p,.92,.97))*(1-io(sg(p,1.3,1.8))),s0=p<0?step(t,1.2):{a:[0,0],b:[0,0],y:0},y=-122+s0.y+18*c-124*j+16*l,x=p<0?1.6*sin(t*40):0,up=max(j,c*.4); let s=shadow(x,70-26*j,"#4a208a55");
  if(l>0){const u=sg(p,.93,1.4);s+=`<g opacity="${f1(1-u)}">`+[-1,1].map(d=>[0,1,2].map(i=>pa(`M${d*(70+i*44*out(u))} 0l${d*12} ${f1(-(56-i*13)*(1-u*.5))}l${d*14} ${f1((56-i*13)*(1-u*.5))}Z`,"#a14bff",LN,5)).join("")).join("")+"</g>";}
  s+=leg(x+20,y+62,x+26+s0.b[0]*.8+14*j,j>.05?y+96:s0.b[1],8*j-8)+leg(x-18,y+62,x-18+s0.a[0]*.8-10*j,j>.05?y+94:s0.a[1]);
  s+=pa(`M${f1(x-60)} ${f1(y-44)}Q${f1(x-82)} ${f1(y-74)} ${f1(x-64)} ${f1(y-104)}Q${f1(x-54)} ${f1(y-82)} ${f1(x-30)} ${f1(y-68)}Z`,"#6a2fd0")+pa(`M${f1(x+60)} ${f1(y-44)}Q${f1(x+82)} ${f1(y-74)} ${f1(x+64)} ${f1(y-104)}Q${f1(x+54)} ${f1(y-82)} ${f1(x+30)} ${f1(y-68)}Z`,"#6a2fd0");
  s+=arm(x+64,y+4,x+100,y-34-34*up+60*l+4*sin(t*22)*(p<0),12)+arm(x-64,y+4,x-100,y-34-34*up+60*l+4*sin(t*22+2)*(p<0),-12);
  s+=eye({x,y,r:72,col:"purple",form:[1.1,.95],seed:.4,hv:.05,pupil:"flame",look:[-.12,.12],ir:.64,lid:.36,la:-8,sx:1+.12*c+.14*l-.06*j,sy:1-.12*c-.14*l+.08*j,t});
  s+=g(at(x+48,y-60,8,.9+.12*sin(t*9)),pa("M-20-6Q-6-6-6-20M6-20Q6-6 20-6M20 6Q6 6 6 20M-6 20Q-6 6-20 6","none",LN,15)+pa("M-20-6Q-6-6-6-20M6-20Q6-6 20-6M20 6Q6 6 6 20M-6 20Q-6 6-20 6","none","#ff2a2a",7));
  return s+puff(x,-2,sg(p,.92,1.3),1.6)+(p<0?puff(x+20,-2,(t*1.6)%1,.6):"");}},
{id:"cry",name:"울보눈",role:"장판",atk:"눈물을 뿌려 웅덩이 만들기",dur:2,key:.86,draw(t,p){
  const a=io(sg(p,0,.4))*(1-io(sg(p,1.3,1.8))),sh=p>=0&&p<1.4?2*sin(t*46):1.2*sin(t*24),x=26+sh,y=-76-4*a+2*sin(t*2); let s=el(20,4,128+14*sin(t*1.4),17,"#7fd6f5",LN,5)+el(-18,1,42,5,"#d6f7ff");
  s+=pa(`M${f1(x+30)} ${f1(y+62)}Q${f1(x+62)} ${f1(y+44)} ${f1(x+74)} -4l14 -4M${f1(x-20)} ${f1(y+66)}Q${f1(x-46)} ${f1(y+50)} ${f1(x-60)} -2l-14 -2`)+arm(x+66,y+22,x+92,-14-60*a+10*sin(t*20)*a,-10)+arm(x-60,y+22,x-94,-14-60*a+10*sin(t*20+2)*a,10);
  s+=eye({x,y,r:74,col:"blue",form:[1.1,.95],seed:3.3,hv:.1,pupil:"melt",look:[-.1,.18],ir:.6,rot:6*sin(t*2)-8*a,sx:1+.02*sin(t*12),t,white:"url(#s-blue)"});
  for(const [dx,o] of [[-34,0],[22,.4]]){const q=(t*1.1+o)%1;s+=drop(x+dx,y+48+q*28,.5+.5*q);}
  let v="";for(let i=0;i<6;i++)v+=`M${f1(x+18+i*11)} ${f1(y-98+(i%2)*9)}l0 ${36+(i*17)%22}`;s+=pa(v,"none","#1d1026",4.5);
  for(let i=0;i<5&&!GAME;i++){const q=sg(p,.45+i*.1,1.15+i*.1),d=-90-i*46,h=130+i*16;if(q>0&&q<1){const X=x-40+d*q,Y=y-10-h*4*q*(1-q)*.7+66*q;s+=drop(X,Y,.95,(q-.45)*-150+0);}else if(q>=1&&p>0){const u=sg(p,1.15+i*.1,2);s+=el(x-40+d,2,26*out(min(1,u*4)),6*out(min(1,u*4)),"#7fd6f5",LN,4,`opacity="${f1(1-inn(u))}"`);}}
  return s;}},
{id:"guard",name:"겁쟁이 기사",role:"방패",atk:"방패 뒤에서 포크 찌르기",dur:1.5,key:.52,draw(t,p){
  const b=io(sg(p,0,.3))*(1-sg(p,.38,.46)),h=out(sg(p,.38,.48))*(1-io(sg(p,.75,1.2))),s0=p<0?step(t,.6):{a:[0,0],b:[0,0],y:0},tr=p<0?1.6*sin(t*34):0,x=36+tr+12*b-26*h,y=-124+s0.y*.6+8*b; let s=shadow(x-14,88);
  s+=leg(x+20,y+62,x+22+s0.b[0]*.5+18*h,s0.b[1]*.5)+leg(x-16,y+62,x-16+s0.a[0]*.5-16*h,s0.a[1]*.5);
  const fy=y+50,fx=x+30+40*b-104*h; s+=pa(`M${f1(fx+96)} ${f1(fy)}L${f1(fx-92)} ${f1(fy-4)}`,"none",LN,14)+pa(`M${f1(fx+94)} ${f1(fy)}L${f1(fx-90)} ${f1(fy-4)}`,"none","#c9d3e4",5)+pa(`M${f1(fx-90)} ${f1(fy-24)}L${f1(fx-90)} ${f1(fy+16)}M${f1(fx-90)} ${f1(fy-24)}l-38 0M${f1(fx-90)} ${f1(fy-4)}l-40 0M${f1(fx-90)} ${f1(fy+16)}l-38 0`,"none",LN,13)+pa(`M${f1(fx-90)} ${f1(fy-24)}L${f1(fx-90)} ${f1(fy+16)}M${f1(fx-90)} ${f1(fy-24)}l-38 0M${f1(fx-90)} ${f1(fy-4)}l-40 0M${f1(fx-90)} ${f1(fy+16)}l-38 0`,"none","#c9d3e4",5)+arm(x+58,y+28,fx+46,fy,-8);
  s+=eye({x,y,r:70,col:"green",form:[1.07,.98],seed:1.9,tilt:3,pupil:"ring",look:[-.2,-.04+(p<0?.05*sin(t*5):0)],ir:.6,ps:1-.3*b,lid:.95*blink(t,1.6)*(p<0),t});
  s+=pa(`M${f1(x-66)} ${f1(y-26)}C${f1(x-62)} ${f1(y-92)} ${f1(x+62)} ${f1(y-94)} ${f1(x+66)} ${f1(y-26)}Q${f1(x)} ${f1(y-46)} ${f1(x-66)} ${f1(y-26)}Z`,"#9aa7bd")+pa(`M${f1(x-34)} ${f1(y-62)}Q${f1(x-14)} ${f1(y-74)} ${f1(x+8)} ${f1(y-72)}`,"none","#e6eefb",6)+pa(`M${f1(x+62)} ${f1(y-40)}l44 -10`,"none",LN,17)+pa(`M${f1(x+64)} ${f1(y-40)}l42 -10`,"none","#5a3a2a",7);
  const sx=x-88+8*b-6*h,sy=y+50; s+=g(at(sx,sy,-6+4*sin(t*3)),el(0,0,40,56,"#b5713a",LN,7)+el(0,0,29,44,"#d99a55",LN,4)+pa("M-22 0Q0 20 22 0M-17 7l-5 9M-6 11l-2 10M6 11l2 10M17 7l5 9","none",LN,5));
  if(p<0||b>0)s+=drop(x+44,y-50+((t*26)%26),.8); if(h>.7)for(const k of [-20,0,20])s+=pa(`M${f1(fx-146)} ${f1(fy-4+k)}l-34 ${k*.5}`,"none","#fff",5); return s;}},
{id:"bomb",name:"폭탄눈",role:"자폭",atk:"부풀다가 펑",dur:2.4,key:.98,draw(t,p){
  const c=sg(p,0,.95),e=sg(p,1,1.5),back=out(sg(p,2,2.35)),gone=p>1.04&&p<2,s0=p<0?step(t,1.7):{a:[0,0],b:[0,0],y:0},k=(p>=1.04?back:1+.26*io(c)+.05*sin(t*50)*c),x=p>=0&&p<1?3*c*sin(t*60):0,y=-114+s0.y-10*c; let s=gone?"":shadow(x,66*k);
  if(!gone){const red=p>=0&&p<1.04&&sin(p*p*46)>0; s+=leg(x+18,y+58,x+18+s0.b[0],s0.b[1])+leg(x-16,y+58,x-16+s0.a[0],s0.a[1])+arm(x+60,y+16,x+94,y+34-60*c+8*sin(t*10)*(p<0),-10)+arm(x-60,y+16,x-92,y+34-60*c+8*sin(t*10+2)*(p<0),10);
    s+=g(at(x,y,0,k),pa("M-24-60L-20-84L20-84L24-60Z","#6b5a78")+pa("M0-84C-2-108 26-116 36-100","none",LN,12)+pa("M0-84C-2-108 26-116 36-100","none","#e8c48a",5)+fill(lump(73,66,2.2,1.1,.04,3,1.3),LN)+fill(lump(73,66,2.2,1.1,.04,-3),red?"#ff4a3a":"#3d3150")+pa("M-48-26Q-38-48-16-54","none",red?"#ffc0b0":"#7d6b96",8)+eye({x:-10,y:6,r:46,form:[1.08,.96],seed:4.6,col:"orange",white:"#fff",look:[-.12,0],ir:.66,ps:1-.55*c,lid:.95*blink(t,.3)*(p<0),lw:5,t})+pa(star(38,-102,7,15+4*sin(t*31),7,t*200),"#ffe14a","#ff5a12",4));}
  return s+boom(0,-104,190,e)+puff(0,-2,sg(p,1.1,1.8),2);}},
{id:"spider",name:"거미눈",role:"매복",atk:"천장에서 뚝 떨어지기",dur:2.2,key:.8,draw(t,p){
  const b=io(sg(p,0,.3))*(1-sg(p,.42,.5)),d=inn(sg(p,.45,.66))*(1-io(sg(p,1.3,2.1))),x=0,y=-214+(p<0?10*sin(t*1.8):0)-24*b+146*d,sq=p>.66&&p<1?.16*(1-sg(p,.66,1)):0,sw=p<0?3*sin(t*1.3):0; let s=shadow(x,34+44*d);
  if(!GAME)s+=pa(`M${x} -420L${f1(x)} ${f1(y-50)}`,"none","#fff",3.5); let L="";
  for(const k of [-1,1])for(let i=0;i<4;i++){const q=.5*sin(t*3+i*1.3+k),a=[-.55,-.15,.3,.75][i]+.1*q-.25*d,kx=x+k*(84+14*sin(i)),ky=y-46+i*18-22*b+10*q,ex=x+k*([112,132,126,98][i]+20*d),ey=mix(y+[18,38,60,78][i]+10*q,-2,d*.96);L+=pa(`M${f1(x+k*44*cos(a))} ${f1(y+44*sin(a))}Q${f1(kx+k*8)} ${f1(ky-26)} ${f1(ex)} ${f1(ey)}`,"none",LN,7);}
  s+=L+g(at(x,y,sw,1+sq,1-sq),eye({r:56,col:"red",form:[1.13,.94],seed:2.9,hv:.05,pupil:"slit",look:[-.08,.14],ir:.64,lid:.22+.2*(p>=0),la:-8,skin:"#6b2140",t})+eye({x:-36,y:-43,r:14,seed:1,col:"red",lw:4.5,t})+eye({x:-1,y:-55,r:19,seed:2,form:[1,1.06],col:"red",lw:4.5,t})+eye({x:36,y:-41,r:16,seed:4,col:"red",lw:4.5,t})+pa("M-14 52l4 17l8-14M14 52l-4 17l-8-14","#fff",LN,4.5));
  return s+puff(x,-2,sg(p,.66,1.1),1.7);}},
{id:"flower",name:"눈꽃",role:"고정 포대",atk:"씨눈 3발 뱉기",dur:2.1,key:.74,draw(t,p){
  const f=[.5,.8,1.1],b=io(sg(p,0,.4))*(1-io(sg(p,1.35,1.9))),k=f.reduce((v,q)=>v+(p>=q&&p<q+.22?1-(p-q)/.22:0),0),sw=p<0?sin(t*1.8):0,x=14+8*sw+26*b-34*k,y=-196+3*sw+12*b; let s=shadow(20,60);
  s+=pa(`M30 0C64 -60 ${f1(x+58)} -110 ${f1(x+10)} ${f1(y+20)}`,"none",LN,20)+pa(`M30 0C64 -60 ${f1(x+58)} -110 ${f1(x+10)} ${f1(y+20)}`,"none","#4fb22a",9);
  const leaf=(X,Y,a,q)=>g(at(X,Y,a,q),pa("M0 0C-22-34-70-40-96-14C-70 10-26 16 0 0Z","#62cf33")+pa("M-8-3Q-46-18-80-13","none","#2f7d14",4)); s+=leaf(36,-24,8+5*sw-14*b,1)+g("translate(72 0) scale(-1 1)",leaf(24,-36,18-5*sw,.9))+pa("M-6 4Q30 -22 68 4Z","#8a5a34");
  let P="";for(let i=0;i<8;i++)P+=g(at(x,y,i*45+8*sw+(b>.5?8*sin(t*30):0)),pa(`M-20-40C-34-74-20-${f1(98+8*k)} 0-${f1(98+8*k)}C20-${f1(98+8*k)} 34-74 20-40Z`,i%2?"#ff7ab8":"#ff9fce")); s+=P;
  s+=eye({x,y,r:54,form:[1.1,.96],seed:.9,col:"amber",pupil:"star",look:[-.16,.04],ir:.66,ps:1-.3*b+.5*k,low:.24-.1*k,sx:1-.08*k,sy:1+.08*k,lid:.95*blink(t,2.2)*(p<0),t})+el(x-34,y+26,11,6,"#ff9aa0","none",0,'opacity=".8"')+el(x+30,y+28,11,6,"#ff9aa0","none",0,'opacity=".8"');
  if(!GAME)f.forEach((q,i)=>{const u=sg(p,q+.06,q+.75);if(u>0&&u<1)s+=eye({x:x-50-240*u,y:y+[10,40,80][i]*u+30*u*u,r:17,seed:i+1,col:["red","green","blue"][i],lw:5,rot:-500*u,t});}); return s;}},
{id:"bite",name:"한입눈",role:"정예",atk:"눈꺼풀을 쩍 벌려 물기",dur:1.9,key:.62,draw(t,p){
  const o=io(sg(p,0,.45))*(1-sg(p,.7,.76)),h=out(sg(p,.55,.72))*(1-io(sg(p,1.05,1.6))),sn=p>.74&&p<1.05?1:0,s0=p<0?step(t,.7):{a:[0,0],b:[0,0],y:0},x=40+26*o*(1-h)-104*h,y=-152+s0.y*1.4-6*o,br=.05*sin(t*3); let s=shadow(x,100);
  s+=pa(`M${f1(x+36)} ${f1(y+88)}L${f1(x+38+s0.b[0]*.9+20*h)} ${f1(s0.b[1])}l-24 0M${f1(x-26)} ${f1(y+92)}L${f1(x-26+s0.a[0]*.9-14*h)} ${f1(s0.a[1])}l-24 0`,"none",LN,9)+pa(`M${f1(x+88)} ${f1(y+26)}Q${f1(x+122)} ${f1(y+40)} ${f1(x+118)} ${f1(y+72-90*o)}`,"none",LN,8)+hand(x+122,y+72-90*o,12)+pa(`M${f1(x-84)} ${f1(y+34)}Q${f1(x-128)} ${f1(y+50)} ${f1(x-124)} ${f1(y+74-80*o)}`,"none",LN,8)+hand(x-124,y+74-80*o,12);
  s+=eye({x,y,r:98,form:[1.07,.97],seed:3.8,hv:.05,col:"red",pupil:"slit",look:[-.16,.02],ir:.6,ps:1-.4*o,lid:sn?.49:p<0?.27+br:mix(.27,.1,o),low:sn?.46:p<0?.2+br*.6:mix(.2,.07,o),skin:"#8c1f3c",teeth:34+6*o,rot:-10*o*(1-h)+8*h,sx:1+.05*h,lw:7.5,t});
  s+=pa(`M${f1(x-40)} ${f1(y-86)}l-14 -26l26 12M${f1(x+4)} ${f1(y-95)}l0 -28l20 22M${f1(x+48)} ${f1(y-80)}l18 -24l4 30`,"#8c1f3c",LN,6);
  if(sn)s+=[-40,0,40].map(k=>pa(`M${f1(x-120)} ${f1(y+k)}l-40 ${f1(k*.5)}`,"none","#fff",6)).join(""); return s;}},
];
const DEFS=`<defs><radialGradient id="p"><stop offset=".62" stop-color="${LN}"/><stop offset=".85" stop-color="${LN}" stop-opacity=".8"/><stop offset="1" stop-color="${LN}" stop-opacity="0"/></radialGradient>`+Object.entries(COL).map(([k,[d,m,l,w]])=>`<radialGradient id="s-${k}" cx=".42" cy=".34" r=".72"><stop offset=".45" stop-color="#fff"/><stop offset="1" stop-color="${w}"/></radialGradient><radialGradient id="i-${k}" cx=".5" cy=".46" r=".56"><stop offset=".12" stop-color="${d}"/><stop offset=".5" stop-color="${m}"/><stop offset=".78" stop-color="${m}"/><stop offset="1" stop-color="${d}"/></radialGradient><radialGradient id="g-${k}"><stop offset="0" stop-color="${l}"/><stop offset=".45" stop-color="${l}" stop-opacity=".75"/><stop offset="1" stop-color="${l}" stop-opacity="0"/></radialGradient>`).join("")+"</defs>";
const HIT={worm:[-128,-40],bat:[-22,-196],spider:[-46,-190],flower:[-30,-190],cry:[-36,-70],bite:[-62,-150]};   // 맞은 자리
// 피격: 몸이 뒤로 눌렸다가 돌아오고 눈동자가 작아진다. q = 맞은 뒤 흐른 시간(초)
function drawMob(m,t,p=-1,q=-1){ if(q<0||q>.5){HURT=0;return m.draw(t,p);} HURT=1; const u=q/.5,k=(1-u)**2,s=m.draw(t,-1); HURT=0; return g(at(34*k*cos(u*3)+(q<.12?5*sin(q*160):0),0,9*k,1+.16*k*cos(u*14),1-.16*k*cos(u*14)),s)+(q<.14?pa(star(...(HIT[m.id]||[-50,-130]),8,52,23,20),"#fff",LN,6):""); }
