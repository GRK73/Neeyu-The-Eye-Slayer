# 동작을 60fps 영상용 프레임으로 뽑는다(타격 멈춤 포함). 사용: python clip.py <캐릭터 폴더> <프레임 폴더> 동작:초 ...
import sys, os, base64
from playwright.sync_api import sync_playwright
here = os.path.abspath(sys.argv[1]).replace("\\", "/"); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(); g.on("pageerror", lambda e: print("ERR", e)); g.goto(f"file:///{here}/미리보기.html#capture"); g.evaluate("ready")
    print(g.evaluate("(()=>{const e=P.gl.getExtension('WEBGL_debug_renderer_info');return e?P.gl.getParameter(e.UNMASKED_RENDERER_WEBGL):'?'})()"))
    for q in sys.argv[3:]:
        a, s = q.split(":"); fr = g.evaluate("""([a,n])=>{combo=a==="combo"?0:-1;go(a==="combo"?COMBO[0]:a);const r=[],l=a==="combo"?"연속기 1→2→3":ANIMS[a].name;for(let i=0;i<n;i++){r.push(shot(840,648,l,"image/jpeg"));advance(1/60);}return r;}""", [a, round(float(s)*60)])
        for i, d in enumerate(fr): open(f"{out}/{a}_{i:04d}.jpg", "wb").write(base64.b64decode(d.split(",")[1]))
    b.close()
