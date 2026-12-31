# 사용: python art/mobs/build.py [확인용 그림 폴더]  → 미리보기.html, 디자인시트_대기.png, 디자인시트_공격.png
import sys, os
from playwright.sync_api import sync_playwright
here = os.path.dirname(os.path.abspath(__file__)); rd = lambda f: open(os.path.join(here, f), encoding="utf-8").read()
open(os.path.join(here, "미리보기.html"), "w", encoding="utf-8").write(rd("template.html").replace("/*MOBS*/", rd("mobs.js")))
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(viewport={"width": 1540, "height": 1300}); g.on("pageerror", lambda e: print("오류", e)); g.goto("file:///"+here.replace("\\", "/")+"/미리보기.html#capture")
    for m in ("대기", "공격"): g.evaluate("m=>sheet(m)", m); g.screenshot(path=os.path.join(here, f"디자인시트_{m}.png"), full_page=True)
    if len(sys.argv) > 1: g.evaluate("sheet('피격')"); g.screenshot(path=sys.argv[1]+"/mob_hit.png", full_page=True)
    b.close()
