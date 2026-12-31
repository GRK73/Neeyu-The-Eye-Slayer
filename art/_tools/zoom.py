# 정해진 프레임을 크게 뽑아 본다. 사용: python zoom.py <캐릭터 폴더> <결과.png> 동작:프레임 ...
import sys, os, io, base64
from PIL import Image
from playwright.sync_api import sync_playwright
here = os.path.abspath(sys.argv[1]).replace("\\", "/"); I = []
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(); g.on("pageerror", lambda e: print("ERR", e)); g.goto(f"file:///{here}/미리보기.html#capture"); g.evaluate("ready")
    for q in sys.argv[3:]:
        a, f = q.split(":"); d = g.evaluate("([a,f])=>{P.set(a);for(let i=0;i<f;i++)P.tick(1/60);return shot(1400,1080,a+' '+f+'f');}", [a, int(f)]); I.append(Image.open(io.BytesIO(base64.b64decode(d.split(",")[1]))).convert("RGB").crop((0, 0, 1150, 1080)))
    b.close()
n = min(3, len(I)); S = Image.new("RGB", (1150*n, 1080*((len(I)+n-1)//n)))
for i, m in enumerate(I): S.paste(m, (1150*(i % n), 1080*(i//n)))
S.resize((S.width*2//3, S.height*2//3), Image.LANCZOS).save(sys.argv[2])
