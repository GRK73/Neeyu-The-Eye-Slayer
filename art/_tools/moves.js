// sd-action-animation 스킬의 동작 표기(moves.json)를 읽어 뼈 회전으로 바꾼다. rig.js보다 먼저 들어간다.
// 각도: 0 = 앞(화면 왼쪽), 90 = 위, 180 = 뒤, -90 = 아래. 최단 경로로 돌지 않으므로 한 동작 안에서 각도를 이어서 적는다. f = 60fps 프레임 번호.
// hip [앞, 위] 발은 제자리 · body [앞, 위] 몸 전체 · spin 앞으로 도는 회전 · squash 지면 기준 크기 · stretch 골반 기준 크기 · lean·chest·head 앞으로 기운 각도
// arm_n·arm_f [위팔, 아래팔] · sh_n·sh_f 어깨 이동 [앞, 위] · reach 소매 길이 배율 · foot_n·foot_f [몸 가운데 기준 앞뒤, 바닥에서 높이, 발끝 각도(+가 위)] · turn 0 = 정면 골반, 1 = 옆모습 골반
const EASE={linear:u=>u,hold:u=>0,in:u=>u*u*u,out:u=>1-(1-u)**3,inout:u=>u*u*(3-2*u),snap:u=>1-(1-u)**5,soft:u=>.5-.5*Math.cos(Math.PI*u),over:u=>{const s=1.5,v=u-1;return 1+(s+1)*v*v*v+s*v*v;}};
const CH={hip:2,body:2,spin:1,squash:2,stretch:2,lean:1,chest:1,head:1,arm_n:2,arm_f:2,sh_n:2,sh_f:2,reach:1,reach_f:1,foot_n:3,foot_f:3,turn:1,hair:2,weapon:1,wscale:1,weapon_f:1};
const REST={hip:[0,0],body:[0,0],spin:0,squash:[1,1],stretch:[1,1],lean:0,chest:0,head:0,sh_n:[0,0],sh_f:[0,0],reach:1,reach_f:1,turn:1,hair:[0,1],weapon:0,wscale:1,weapon_f:0};
const rot=(d,x,y)=>{const c=Math.cos(d*rad),s=Math.sin(d*rad);return [x*c-y*s,x*s+y*c];};
function compileMove(m,POSES,B,S){
  // ── 키 채우기: 적지 않은 값은 앞 키의 값을 유지한다. 포즈를 불러올 때 팔 각도는 가장 가까운 바퀴로 맞춘다
  let cur={...REST,...POSES[m.base||"guard"]}; const K=[];
  for(const k of m.keys){const p=k.use?{...POSES[k.use]}:{}; for(const a of ["arm_n","arm_f"])if(p[a])p[a]=p[a].map((v,i)=>v+360*Math.round((cur[a][i]-v)/360)); if(p.weapon!=null)p.weapon+=360*Math.round((cur.weapon-p.weapon)/360);
    cur={...cur,...p}; for(const c in k)if(c in CH)cur[c]=k[c]; K.push({...cur,f:k.f,ease:k.ease||"inout",face:k.face});}
  const N=m.length; if(m.loop)K.push({...K[0],f:N}); else if(K[K.length-1].f<N)K.push({...K[K.length-1],f:N});
  const at=(k,c,i)=>CH[c]===1?k[c]:k[c][i];
  const val=(c,i,f)=>{ if(m.smooth){return m._c[c+i]||(m._c[c+i]=curve(K.slice(0,-1).map(k=>[k.f/N,at(k,c,i)])));} let j=0;while(j<K.length-2&&f>=K[j+1].f)j++;const a=K[j],b=K[j+1],u=Math.max(0,Math.min(1,(f-a.f)/(b.f-a.f)));return at(a,c,i)+(at(b,c,i)-at(a,c,i))*EASE[a.ease](u);};
  m._c={}; const out={},put=(k,t,v)=>(out[k]=out[k]||[]).push([t,v,"lin"]);
  for(let f=0;f<=N;f++){
    const t=f/60,q={}; for(const c in CH){const g=i=>{const v=val(c,i,f);return typeof v==="function"?v(f/N):v;}; q[c]=CH[c]===1?g(0):[...Array(CH[c]).keys()].map(g);}
    if(m.fn)m.fn(q,f/N); if(m.carry)m.carry(q,f/N);
    const hr=-q.lean,cr=-q.chest,er=-q.head, hx=-q.hip[0],hy=-q.hip[1];
    put("hip.x",t,hx);put("hip.y",t,hy);put("hip.r",t,hr);put("chest.r",t,cr-hr);put("head.r",t,er-cr);put("hb1.r",t,q.hair[0]);put("hb1.sx",t,q.hair[1]);   // hair [뒷머리 기울기, 폭]
    // ── 팔: 월드 각도 → 부모 기준 회전
    for(const s of ["n","f"]){const a=q["arm_"+s],R=S.arm[s],w1=a[0]-R[0],w2=a[1]-R[1],o=rot(-cr,-q["sh_"+s][0],-q["sh_"+s][1]),re=s==="n"?q.reach:q.reach_f;
      put(`a1${s}.x`,t,o[0]);put(`a1${s}.y`,t,o[1]);put(`a1${s}.r`,t,w1-cr);put(`a2${s}.r`,t,w2-w1);put(`a2${s}.sx`,t,re);put(`a2${s}.sy`,t,re);
      if(s==="n"&&S.gear){put("wpn.r",t,S.follow?R[1]+q.weapon:q.weapon-w2);put("wpn.sx",t,q.wscale/re);put("wpn.sy",t,(1+(q.wscale-1)*.25)/re);}
      if(s==="f"&&S.far){put("wpnf.r",t,R[1]+q.weapon_f);put("wpnf.sx",t,1/re);put("wpnf.sy",t,1/re);}}   // 소매가 늘어나도 무기 크기는 그대로. 먼 손의 무기(와 권갑)는 아래팔을 따라가고 weapon_f는 거기서 더 돌린 각도다
    // ── 다리: 두 뼈 역운동학. 무릎은 늘 앞(왼쪽)으로 굽고, 발의 가장 낮은 점이 [높이]에 온다
    for(const s of ["n","f"]){const L=(m.front?["t_","s_","f_"]:["u_","v_","w_"]).map(b=>b+s),T=B[L[0]],H=B.hip,Kn=B[L[1]],F=B[L[2]],sh=m.front?S.turn[s]*q.turn:0,g=rot(hr,T[1]-H[1]+sh,T[2]-H[2]),A=[H[1]+hx+g[0],H[2]+hy+g[1]],[fx,fh,fr]=q["foot_"+s];
      const low=Math.max(...S.sole[s].map(p=>rot(fr,...p)[1])),G=[S.cx-fx,S.ground-low-fh],l1=Math.hypot(Kn[1]-T[1],Kn[2]-T[2]),l2=Math.hypot(F[1]-Kn[1],F[2]-Kn[2]);
      const dx=G[0]-A[0],dy=G[1]-A[1],d=Math.max(Math.abs(l1-l2)+8,Math.min(l1+l2-.4,Math.hypot(dx,dy))),base=Math.atan2(dy,dx),a1=Math.acos((l1*l1+d*d-l2*l2)/(2*l1*d)),ta=base+a1,kx=A[0]+l1*Math.cos(ta),ky=A[1]+l1*Math.sin(ta),ex=A[0]+d*Math.cos(base),ey=A[1]+d*Math.sin(base),sa=Math.atan2(ey-ky,ex-kx);
      const wrap=v=>((v+540)%360+360)%360-180, w1=wrap(ta/rad-Math.atan2(Kn[2]-T[2],Kn[1]-T[1])/rad), w2=wrap(sa/rad-Math.atan2(F[2]-Kn[2],F[1]-Kn[1])/rad);
      put(L[0]+".x",t,sh);put(L[0]+".r",t,w1-hr);put(L[1]+".r",t,w2-w1);put(L[2]+".r",t,fr-w2); if(!m.front)put("p_"+s+".r",t,wrap(w1-hr)*.82);   // 반바지 자락은 허벅지를 조금 덜 따라간다
      (m.leg=m.leg||[]).push([f,s,Math.round(wrap(w2-w1)),Math.round(wrap(fr-w2))]); if(Math.hypot(dx,dy)>l1+l2+6)(m.miss=m.miss||[]).push([f,s,Math.round(Math.hypot(dx,dy)-l1-l2)]);}   // 무릎 굽힘, 정강이에 대한 발 각도
    // ── 몸 전체: 몸 가운데를 축으로 돌고, squash는 땅, stretch는 골반을 기준으로 늘어난다
    const sx=q.squash[0]*q.stretch[0],sy=q.squash[1]*q.stretch[1],c=S.center,rr=-q.spin,v=[c[0]-S.cx,(c[1]-S.ground)],p0=[v[0]*sx,v[1]*sy],p1=rot(rr,...p0),hh=S.ground-B.hip[2];
    put("root.r",t,rr);put("root.sx",t,sx);put("root.sy",t,sy);put("root.x",t,-q.body[0]+p0[0]-p1[0]);put("root.y",t,-q.body[1]+p0[1]-p1[1]-hh*q.squash[1]*(1-q.stretch[1]));
  }
  // ── 효과: at [앞, 위]은 몸 가운데 기준, rot에서 시작해 life 동안 sweep만큼 앞아래로 돈다
  const win=[null,null],trails=[];
  // trail: 칼끝이 실제로 지나간 길을 따라간다. f~to 동안 어깨를 가운데로 칼끝에 붙어 돌고, 그 뒤로는 그 자리에서 사라진다
  const mm=(a,b)=>[a[0]*b[0]+a[2]*b[1],a[1]*b[0]+a[3]*b[1],a[0]*b[2]+a[2]*b[3],a[1]*b[2]+a[3]*b[3],a[0]*b[4]+a[2]*b[5]+a[4],a[1]*b[4]+a[3]*b[5]+a[5]];
  const world=(b,f)=>{const l=(p,d)=>out[b+"."+p]?out[b+"."+p][f][1]:d,[pn,x,y]=B[b],pp=pn?B[pn]:[0,0,0],r=l("r",0)*rad,c=Math.cos(r),s=Math.sin(r),X=l("sx",1),Y=l("sy",1),w=[c*X,s*X,-s*Y,c*Y,x-pp[1]+l("x",0),y-pp[2]+l("y",0)];return pn?mm(world(pn,f),w):w;};
  for(const x of (m.fx||[]).filter(x=>x.name==="trail")){let th=null; const h=x.hand==="f"?["a1f","wpnf"]:["a1n","wpn"],at=f=>{const c=world(h[0],f),w=world(h[1],f),tip=[w[0]*-S.blade+w[4],w[1]*-S.blade+w[5]],dx=tip[0]-c[4],dy=tip[1]-c[5];let a=Math.atan2(-dy,-dx)/rad;if(th!=null)a+=360*Math.round((th-a)/360);th=a;return {c,a,R:Math.hypot(dx,dy)};};
    const dir=x.dir||-1,L=[];for(let f=x.f;f<=x.f+x.life;f++)L.push([f,f<=x.to?at(f):null]); let q=null;
    for(const [f,v] of L){const u=Math.max(0,f-x.to)/(x.f+x.life-x.to);if(v)q=v;const k=q.R*(1.015+.04*u)/440,t=f/60;put("fxw.x",t,q.c[4]-B.fxw[1]);put("fxw.y",t,q.c[5]-B.fxw[2]);put("fxw.r",t,q.a+dir*7*u-dir*70);put("fxw.sx",t,k);put("fxw.sy",t,-dir*k);}
    trails.push([(x.f-.5)/60,(x.f+x.life)/60]);}
  for(const x of (m.fx||[]).filter(x=>x.name!=="trail")){const b=x.name==="slam"?"fx2":"fx"; win[b==="fx"?0:1]=[(x.f-.5)/60,(x.f+x.life)/60];   // 반 프레임 앞서 켜서 소수 오차로 한 프레임 늦지 않게
   
    for(let i=0;i<=x.life;i++){const u=i/x.life,e=1-(1-u)**3,t=(x.f+i)/60,sg=x.scale[1]<0?1:-1; put(b+".x",t,-x.at[0]);put(b+".y",t,-x.at[1]);put(b+".r",t,-(x.rot||0)-(x.sweep||0)*e);put(b+".sx",t,x.scale[0]*(.86+.2*e));put(b+".sy",t,x.scale[1]*(.86+.2*e));}}
  const face=[],mouth=[]; for(const k of K)if(k.face){const [e,o]=S.faces[k.face];face.push([Math.max(0,k.f-.5)/60,e]);mouth.push([Math.max(0,k.f-.5)/60,o]);}
  if(m.blink)for(const b of m.blink)face.push([b/60,"closed"],[(b+7)/60,"open"]);
  const o={name:m.name,dur:N/60,loop:!!m.loop,tracks:out,events:m.events||{},face:face.length?face:null,mouth:mouth.length?mouth:null,fx:trails.length?trails:win[0],fx2:win[1],miss:m.miss,leg:m.leg};
  o.alt={}; if(!m.front)for(const k of S.alt)o.alt[k]=[0,N/60+1]; for(const k of [...S.gear||[],...S.far||[]])o.alt[k]=[0,N/60+1]; if(S.always)for(const k of S.over)o.alt[k+"x"]=[0,N/60+1]; else if(m.over)for(const k of S.over)o.alt[k+"x"]=(Array.isArray(m.over[0])?m.over:[m.over]).map(w=>w.map(f=>(f-.5)/60)); for(const k in m.swap||{})o.alt[k]=m.swap[k].map(w=>w.map(f=>(f-.5)/60)); return o;
}
