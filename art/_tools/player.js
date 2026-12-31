// 아주 작은 스켈레탈 플레이어 (WebGL). 부위 그림 + RIG + ANIMS만으로 움직인다.
const D2R=Math.PI/180, mul=(a,b)=>[a[0]*b[0]+a[2]*b[1],a[1]*b[0]+a[3]*b[1],a[0]*b[2]+a[2]*b[3],a[1]*b[2]+a[3]*b[3],a[0]*b[4]+a[2]*b[5]+a[4],a[1]*b[4]+a[3]*b[5]+a[5]];
const app=(m,x,y)=>[m[0]*x+m[2]*y+m[4],m[1]*x+m[3]*y+m[5]];
const ease=(u,e)=>e==="lin"?u:e==="in"?u*u*u:e==="out"?1-(1-u)**3:u*u*(3-2*u);
function sample(k,t){ if(t<=k[0][0])return k[0][1]; for(let i=1;i<k.length;i++) if(t<=k[i][0]){const a=k[i-1],b=k[i];return a[1]+(b[1]-a[1])*ease((t-a[0])/(b[0]-a[0]),b[2]);} return k[k.length-1][1]; }
const within=(q,t)=>q&&(Array.isArray(q[0])?q:[q]).find(w=>t>=w[0]&&t<w[1]);   // 구간은 하나([a,b])거나 여럿([[a,b],…])
const step=(k,t,d)=>{let v=d; for(const [a,b] of k||[]) if(t>=a) v=b; return v;};

class Player{
  constructor(canvas,parts,order){
    this.gl=canvas.getContext("webgl2",{alpha:true,premultipliedAlpha:true,antialias:true,preserveDrawingBuffer:true}); this.c=canvas; this.order=order;
    const gl=this.gl, sh=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);return o;}, p=gl.createProgram();
    gl.attachShader(p,sh(gl.VERTEX_SHADER,"attribute vec2 a,b;varying vec2 u;uniform vec4 v;void main(){u=b;gl_Position=vec4((a.x-v.x)/v.z*2.-1.,1.-(a.y-v.y)/v.w*2.,0,1);}"));
    gl.attachShader(p,sh(gl.FRAGMENT_SHADER,"precision mediump float;varying vec2 u;uniform sampler2D t;uniform float o;void main(){gl_FragColor=texture2D(t,u)*o;}"));
    gl.linkProgram(p); gl.useProgram(p); this.p=p; this.vb=gl.createBuffer(); this.ib=gl.createBuffer();
    this.uv=gl.getUniformLocation(p,"v"); this.uo=gl.getUniformLocation(p,"o"); gl.enable(gl.BLEND);
    this.names=Object.keys(RIG.bones); this.view=RIG.view; this.spr={}; this.mesh={};
    for(const n of order) this.mesh[n]=this.build(n,parts[n]);
    this.set(ANIMS.idle?"idle":Object.keys(ANIMS)[0]);
  }
  build(n,pt){
    const gl=this.gl, tex=gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D,tex); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,true);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,pt.img); gl.generateMipmap(gl.TEXTURE_2D);
    for(const [k,v] of [[gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR],[gl.TEXTURE_MAG_FILTER,gl.LINEAR],[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D,k,v);
    const at=RIG.parts[n], bend=Array.isArray(at), cl=(RIG.cell||{})[n]||16, nx=bend?Math.max(2,Math.round(pt.w/cl)):1, ny=bend?Math.max(2,Math.round(pt.h/cl)):1, V=[],I=[];
    for(let j=0;j<=ny;j++)for(let i=0;i<=nx;i++){const x=pt.x+pt.w*i/nx,y=pt.y+pt.h*j/ny; V.push({x,y,u:i/nx,v:j/ny,w:bend?this.weights(at,x,y):[[at,1]]});}
    for(let j=0;j<ny;j++)for(let i=0;i<nx;i++){const a=j*(nx+1)+i,b=a+1,c=a+nx+1,d=c+1; I.push(a,b,c,b,d,c);}
    return {tex,V,I:new Uint16Array(I),data:new Float32Array(V.length*4)};
  }
  weights([ch,tip,fn],x,y){ if(fn)return fn(x,y); // 부위마다 직접 정한 가중치
    // // 사슬 위 가장 가까운 지점을 찾아 이웃 뼈끼리 부드럽게 섞는다
    const P=ch.map(b=>RIG.bones[b].slice(1)).concat([tip]); let best=1e9,s=0;
    for(let i=0;i<ch.length;i++){const [ax,ay]=P[i],[bx,by]=P[i+1],dx=bx-ax,dy=by-ay,t=Math.max(0,Math.min(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy))),d=Math.hypot(ax+dx*t-x,ay+dy*t-y); if(d<best-.01){best=d;s=i+t;}}
    const i=Math.min(ch.length-1,Math.floor(s)), f=s-i, r=ch.length>3||RIG.springs.some(q=>q.chain[0]===ch[0])?.5:.32, sm=v=>v*v*(3-2*v);
    if(f<r&&i>0){const k=sm(.5+f/r/2);return [[ch[i],k],[ch[i-1],1-k]];}
    if(f>1-r&&i<ch.length-1){const k=sm(.5+(1-f)/r/2);return [[ch[i],k],[ch[i+1],1-k]];}
    return [[ch[i],1]];
  }
  set(a){this.anim=a;this.t=0;this.spr={};for(let i=0;i<150;i++)this.tick(1/60);this.t=0;this.pose(1/60);}
  tick(dt){const A=ANIMS[this.anim];this.t+=dt;if(this.t>=A.dur){this.t-=A.dur;if(!["idle","walk","attack","guard","skill"].includes(this.anim))this.spr={};}this.pose(dt);}
  pose(dt){
    const A=ANIMS[this.anim],t=this.t,L={}; this.M={};
    for(const n of this.names)L[n]={r:0,x:0,y:0,sx:1,sy:1};
    for(const k in RIG.base){const[b,p]=k.split(".");L[b][p]=RIG.base[k];}
    for(const k in A.tracks){const[b,p]=k.split(".");L[b][p]=sample(A.tracks[k],t);}
    this.L=L; this.solve();
    for(let [a,b,c,tg,ox,oy,dir] of RIG.ik){ const fw=(A.flip||{})[a]; if(fw&&t>=fw[0]&&t<fw[1])dir=-dir; // 팔이 곧게 펴진 순간에 팔꿈치 방향을 바꾼다
      // 두 뼈 IK
      const o=this.pos(a), T=app(this.M[tg],ox,oy), B=RIG.bones, l1=Math.hypot(B[b][1]-B[a][1],B[b][2]-B[a][2]), l2=Math.hypot(B[c][1]-B[b][1],B[c][2]-B[b][2]);
      const dx=T[0]-o[0],dy=T[1]-o[1],d=Math.max(12,Math.min(l1+l2-.5,Math.hypot(dx,dy))), base=Math.atan2(dy,dx), ra=Math.atan2(B[b][2]-B[a][2],B[b][1]-B[a][1]), rb=Math.atan2(B[c][2]-B[b][2],B[c][1]-B[b][1]), wrap=v=>Math.atan2(Math.sin(v),Math.cos(v));
      const a1=Math.acos(Math.max(-1,Math.min(1,(l1*l1+d*d-l2*l2)/(2*l1*d)))), a2=Math.acos(Math.max(-1,Math.min(1,(l1*l1+l2*l2-d*d)/(2*l1*l2))));
      const pr=this.ang(RIG.bones[a][0]); const da=base+dir*a1, db=da-dir*(Math.PI-a2); L[a].r=wrap(da-ra-pr)/D2R; L[b].r=wrap(db-rb-(da-ra))/D2R;
      this.solve(); if(c.startsWith("foot")){L[c].r=(this.ang(tg)-this.ang(b))/D2R; this.solve();}
    }
    for(const [b,src,k] of RIG.follow||[]) L[b].r=L[src].r*k; this.solve(); // 무릎 보호대는 무릎이 굽은 각도의 절반만 돈다
    for(const s of RIG.springs) s.chain.forEach((b,i)=>{ // 끝점이 늦게 따라오는 스프링
      const nx=s.chain[i+1], e=nx?RIG.bones[nx].slice(1):s.tip, o=RIG.bones[b], rest=app(this.M[b],e[0]-o[1],e[1]-o[2]), p=this.pos(b);
      const q=this.spr[b]||(this.spr[b]={x:rest[0],y:rest[1],vx:0,vy:0}), n=4,h=dt/n, k=s.k*(1-.1*i);
      for(let j=0;j<n;j++){q.vx+=((rest[0]-q.x)*k-q.vx*s.d)*h;q.vy+=((rest[1]-q.y)*k-q.vy*s.d)*h;q.x+=q.vx*h;q.y+=q.vy*h;}
      let da=Math.atan2(q.y-p[1],q.x-p[0])-Math.atan2(rest[1]-p[1],rest[0]-p[0]); da=Math.atan2(Math.sin(da),Math.cos(da));
      L[b].r+=Math.max(-(s.max||26),Math.min(s.max||26,da/D2R)); this.solve();
    });
  }
  solve(){for(const n of this.names){const[pn,x,y]=RIG.bones[n],l=this.L[n],pp=pn?RIG.bones[pn]:[0,0,0];let r=l.r*D2R;if(RIG.absolute.includes(n))r-=this.ang(pn);
    const c=Math.cos(r),s=Math.sin(r),m=[c*l.sx,s*l.sx,-s*l.sy,c*l.sy,x-pp[1]+l.x,y-pp[2]+l.y];this.M[n]=pn?mul(this.M[pn],m):m;}}
  ang(b){return b?Math.atan2(this.M[b][1],this.M[b][0]):0;} pos(b){return [this.M[b][4],this.M[b][5]];}
  draw(opt={}){
    const gl=this.gl,A=ANIMS[this.anim],t=this.t,eye=step(A.face,t,"open"),mo=step(A.mouth,t,"closed"); let al=1;
    if(A.fade)al=1-Math.max(0,Math.min(1,(t-A.fade[0])/(A.fade[1]-A.fade[0])));
    this.fade=al; al=1; // 서서히 사라짐은 부위별이 아니라 완성된 그림 전체에 적용한다
    gl.viewport(0,0,this.c.width,this.c.height);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.uniform4f(this.uv,...this.view);
    const F=RIG.front||{},on=A.front&&t>=A.front[0]&&t<A.front[1],hide=new Set(on?Object.keys(F):Object.values(F));
    for(const v in RIG.alt||{}){const q=(A.alt||{})[v];hide.add(within(q,t)?RIG.alt[v]:v);} // 같은 부위를 다른 순서에 그린 것
    for(const n of this.order){ if(hide.has(n))continue;
      if(n.startsWith("eyes_")&&n!=="eyes_"+eye)continue; if(n==="mouth"&&mo==="open"||n==="mouth_open"&&mo!=="open")continue;
      let o=al; if(n.startsWith("fx_")){const F=within(n==="fx_slash2"?A.fx2:A.fx,t);if(!F)continue;o=1-((t-F[0])/(F[1]-F[0]))**2;}
      const m=this.mesh[n];let q=0;
      for(const v of m.V){let X=0,Y=0;for(const[b,w]of v.w){const B=RIG.bones[b],r=app(this.M[b],v.x-B[1],v.y-B[2]);X+=r[0]*w;Y+=r[1]*w;}m.data[q++]=X;m.data[q++]=Y;m.data[q++]=v.u;m.data[q++]=v.v;}
      gl.bindTexture(gl.TEXTURE_2D,m.tex);gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA);gl.uniform1f(this.uo,o*(opt.ghost?.35:1));
      gl.bindBuffer(gl.ARRAY_BUFFER,this.vb);gl.bufferData(gl.ARRAY_BUFFER,m.data,gl.DYNAMIC_DRAW);gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,this.ib);gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,m.I,gl.DYNAMIC_DRAW);
      gl.enableVertexAttribArray(0);gl.enableVertexAttribArray(1);gl.vertexAttribPointer(gl.getAttribLocation(this.p,"a"),2,gl.FLOAT,false,16,0);gl.vertexAttribPointer(gl.getAttribLocation(this.p,"b"),2,gl.FLOAT,false,16,8);
      gl.drawElements(gl.TRIANGLES,m.I.length,gl.UNSIGNED_SHORT,0);
    }
  }
  overlay(ctx,W,H,bones){ // 그림자 · 불꽃 · 뼈대 (2D 캔버스)
    const v=this.view,A=ANIMS[this.anim],S=(x,y)=>[(x-v[0])/v[2]*W,(y-v[1])/v[3]*H],k=W/v[2];
    if(A.spark&&this.t>=A.spark[0]&&this.t<=A.spark[1]){const u=(this.t-A.spark[0])/(A.spark[1]-A.spark[0]),[x,y]=S(this.pos("shield")[0]-95,this.pos("shield")[1]-20);
      ctx.save();ctx.globalAlpha=1-u;ctx.lineCap="round";for(let i=0;i<9;i++){const a=(i*40+100)*D2R,r0=(20+90*u)*k,r1=(60+130*u)*k*(i%2?1:.7);ctx.beginPath();ctx.moveTo(x+Math.cos(a)*r0,y+Math.sin(a)*r0);ctx.lineTo(x+Math.cos(a)*r1,y+Math.sin(a)*r1);ctx.strokeStyle=i%2?"#fff":"#b893ff";ctx.lineWidth=9*k*(1-u*.6);ctx.stroke();}ctx.restore();}
    if(!bones)return; ctx.save();
    for(const n of this.names){const p=RIG.bones[n][0];if(!p||n==="fx"||n.startsWith("ik"))continue;const a=S(...this.pos(p)),b=S(...this.pos(n)),d=Math.hypot(b[0]-a[0],b[1]-a[1])||1,nx=-(b[1]-a[1])/d*6*k,ny=(b[0]-a[0])/d*6*k;
      ctx.beginPath();ctx.moveTo(a[0]+nx,a[1]+ny);ctx.lineTo(b[0],b[1]);ctx.lineTo(a[0]-nx,a[1]-ny);ctx.closePath();ctx.fillStyle="#ff5a7acc";ctx.fill();}
    for(const n of this.names){if(n==="fx")continue;const a=S(...this.pos(n));ctx.beginPath();ctx.arc(a[0],a[1],(n.startsWith("ik")?10:6)*k,0,7);ctx.fillStyle=n.startsWith("ik")?"#2ec4ff":"#fff";ctx.fill();ctx.strokeStyle="#b0204a";ctx.lineWidth=2.5*k;ctx.stroke();}
    ctx.restore();
  }
}
