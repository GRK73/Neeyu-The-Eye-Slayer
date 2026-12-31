# 동작별 프레임 시트. 사용: python sheet.py <캐릭터 폴더> <결과 폴더> 동작[:간격] ...   (한 브라우저에서 차례로 뽑는다)
import sys, os, io, base64
from PIL import Image
from playwright.sync_api import sync_playwright
here, out = os.path.abspath(sys.argv[1]).replace("\\", "/"), sys.argv[2]; os.makedirs(out, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(viewport={"width": 900, "height": 900}); g.on("pageerror", lambda e: print("ERR", e)); g.goto(f"file:///{here}/미리보기.html#capture"); g.evaluate("ready")
    print("다리가 안 닿는 프레임:", g.evaluate("Object.fromEntries(Object.entries(ANIMS).filter(([k,v])=>v.miss).map(([k,v])=>[k,v.miss.map(q=>q.join(' ')).join(', ')]))"))
    for a in sys.argv[3:]:
        a, st = (a.split(":") + ["2"])[:2]
        fr = g.evaluate("""([a,st])=>{P.set(a);const n=Math.round(ANIMS[a].dur*60),r=[];for(let i=0;i<n;i++){if(i%st===0)r.push(shot(420,324,i+'f'));P.tick(1/60);}return r;}""", [a, int(st)])
        I = [Image.open(io.BytesIO(base64.b64decode(d.split(",")[1]))).convert("RGB") for d in fr]; n = 5; S = Image.new("RGB", (420*n, 324*((len(I)+n-1)//n)), "#333")
        for i, m in enumerate(I): S.paste(m, (420*(i % n), 324*(i//n)))
        S.save(f"{out}/{a}.png")
    b.close()
