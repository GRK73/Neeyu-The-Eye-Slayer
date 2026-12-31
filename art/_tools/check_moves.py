# 동작 수치 검사: 끝 자세가 기본 자세와 같은가 · 디딘 발이 미끄러지는가 · 발이 땅을 뚫는가 · 미리보기 버튼이 오류 없이 도는가. 사용: python check_moves.py <캐릭터 폴더> [화면.png]
import sys, os, json
from playwright.sync_api import sync_playwright
here = os.path.abspath(sys.argv[1]).replace("\\", "/"); err = []
JS = """()=>{const R={},d=(a,b)=>{const v=((a-b)%360+540)%360-180;return Math.abs(v)};
 const end=(a,i)=>{const o={};for(const k in ANIMS[a].tracks){if(k.startsWith('fx'))continue;const T=ANIMS[a].tracks[k];o[k]=(i?T[T.length-1]:T[0])[1];}return o;}, cmp=(x,y)=>Math.max(...Object.keys(x).map(k=>k.endsWith('.r')?d(x[k],y[k]??0):Math.abs(x[k]-(y[k]??0))*(k.match(/s[xy]$/)?100:1)));
 const G=end('dash',0),AIR=end('air_attack',0);
 for(const a in ANIMS){const A=ANIMS[a],r={frames:Math.round(A.dur*60)}; r.endDiff=A.loop?cmp(end(a,1),end(a,0)):a==='down'?null:cmp(end(a,1),a==='jump'||a==='air_attack'?AIR:G);
  P.set(a);let low=-1e9,at=0;for(let f=0;f<=r.frames;f++){P.t=Math.min(A.dur,f/60);P.pose(0);for(const s of ['n','f'])for(const p of SETUP.sole[s]){const k=(a==='idle'?'f_':'w_')+s,m=P.M[k],B=RIG.bones[k],y=app(m,p[0],p[1])[1]-GROUND;if(y>low){low=y;at=f;}}} r.footBelowGround=Math.round(low*10)/10+'@'+at+'f'; if(A.tracks['wpn.r']){let g=-1e9,gf=0,on=[];for(let f=0;f<=r.frames;f++){P.t=Math.min(A.dur,f/60);P.pose(0);const p=app(P.M.wpn,-372,0),y=p[1]-GROUND;if(y>g){g=y;gf=f;}if(y>4)on.push(f);} r.tipBelowGround=Math.round(g)+'@'+gf+'f'+(on.length?' ['+on.join(',')+']':'');}
  if(A.miss)r.miss=A.miss.map(m=>m.join('/')).join(' '); R[a]=r;}
 const slip=[];P.set('run');for(let f=0,q=null;f<=Math.floor(RS*RT);f++){P.t=f/60;P.pose(0);const c=SETUP.sole.n.map(p=>app(P.M.w_n,...p)).reduce((a,b)=>b[1]>a[1]+.05?b:a);const i=SETUP.sole.n.map(p=>app(P.M.w_n,...p));if(q)slip.push(Math.min(...i.map((v,k)=>Math.abs((v[0]-q[k][0])-RIG.speed/60)+Math.max(0,GROUND-v[1]))).toFixed(1));q=i;}
 R.runSpeed=Math.round(RIG.speed);R.slipPerFrame=slip.join(' '); const hy=ANIMS.run.tracks['hip.y'].map(k=>k[1]);R.runBob=Math.round((Math.max(...hy)-Math.min(...hy))*10)/10;
 R.legs={};for(const a in ANIMS){if(a==='idle')continue;const l=ANIMS[a].leg;R.legs[a]='무릎 최대 '+Math.max(...l.map(q=>q[2]))+' 최소 '+Math.min(...l.map(q=>q[2]))+' / 발 '+Math.min(...l.map(q=>q[3]))+'~'+Math.max(...l.map(q=>q[3]));}
 R.comboJoin=[cmp(end('attack2',0),(()=>{const o={},t=ANIMS.attack1.events.cancel/60;for(const k in ANIMS.attack1.tracks)if(!k.startsWith('fx'))o[k]=sample(ANIMS.attack1.tracks[k],t);return o;})()),cmp(end('attack3',0),(()=>{const o={},t=ANIMS.attack2.events.cancel/60;for(const k in ANIMS.attack2.tracks)if(!k.startsWith('fx'))o[k]=sample(ANIMS.attack2.tracks[k],t);return o;})())]; return R;}"""
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(viewport={"width": 1100, "height": 1150}); g.on("pageerror", lambda e: err.append(str(e)))
    g.goto(f"file:///{here}/미리보기.html#capture"); g.evaluate("ready"); R = g.evaluate(JS)
    for k, v in R.items(): print(k, json.dumps(v, ensure_ascii=False))
    g.goto("about:blank"); g.goto(f"file:///{here}/미리보기.html"); g.evaluate("ready")
    for q in g.query_selector_all("#anims button"): q.click(); g.wait_for_timeout(250)
    seen = set(); [(g.wait_for_timeout(40), seen.add(g.evaluate("P.anim"))) for _ in range(60)]; print("연속기 재생:", sorted(seen))
    for i in ("play", "next", "next", "prev", "bones", "flip", "play", "bones", "flip"): g.click("#"+i)
    g.wait_for_timeout(200)
    if len(sys.argv) > 2: g.screenshot(path=sys.argv[2])
    b.close()
print("화면 오류:", err or "없음")
