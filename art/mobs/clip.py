# 미리보기 화면을 30fps 프레임으로 뽑는다. 사용: python art/mobs/clip.py <폴더> <시작 프레임> <끝 프레임>
import sys, os
from playwright.sync_api import sync_playwright
here = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/"); o, a, z = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); os.makedirs(o, exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(viewport={"width": 1240, "height": 976}); g.goto(f"file:///{here}/미리보기.html#capture"); g.add_style_tag(content="header,button{display:none!important}body{padding:10px!important}.info{padding:6px 12px 8px!important}#grid{grid-template-columns:repeat(4,1fr)!important;gap:8px!important}")
    for i in range(z):
        g.evaluate("t=>frame(t)", .6+i/30)
        if i >= a: g.screenshot(path=f"{o}/{i:04d}.jpg", type="jpeg", quality=92)
    b.close()
