# 원본과 따라 그린 그림을 비교. 사용: python compare.py <캐릭터 폴더> <결과.png>
import sys,io,os; sys.dont_write_bytecode=True
out=os.path.abspath(sys.argv[2]); sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.abspath(sys.argv[1])]; os.chdir(sys.argv[1])
import draw_parts as D
from PIL import Image
import numpy as np
from playwright.sync_api import sync_playwright
o=Image.open("원본.png").convert("RGB"); bg="#%02x%02x%02x"%o.getpixel((20,1000))
with sync_playwright() as p:
    b=p.chromium.launch(); g=b.new_page(viewport={"width":1024,"height":1024}); g.set_content("<body style='margin:0'>"+D.svg([n for n in D.ORDER if n not in D.HIDDEN],f'<rect width="1024" height="1024" fill="{bg}"/>')+"</body>"); a=Image.open(io.BytesIO(g.screenshot())).convert("RGB"); b.close()
d=np.abs(np.asarray(a).astype(int)-np.asarray(o)).max(2); print("색 차이 40 넘는 픽셀: %.2f%%"%(100*(d>40).mean()))
W=Image.new("RGB",(3072,1024)); W.paste(o,(0,0)); W.paste(a,(1024,0)); m=np.asarray(o.convert("L").convert("RGB")).copy(); m[d>40]=(255,0,0); W.paste(Image.fromarray(m),(2048,0)); W.save(out); a.save("따라그림.png")
