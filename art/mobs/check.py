# 공격을 단계별로 펼쳐 본다. 사용: python art/mobs/check.py <결과.png>
import sys, os
from playwright.sync_api import sync_playwright
here = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
JS = """()=>{const N=8;document.body.innerHTML='<svg width="0" height="0" style="position:absolute">'+DEFS+'</svg>'+MOBS.map(m=>'<div style="display:flex">'+[...Array(N).keys()].map(i=>{const p=i===N-1?-1:m.dur*(i+.35)/(N-1);return `<svg viewBox="-260 -320 460 380" width="230" style="background:linear-gradient(#cfd6e6 0 84.2%,#a9aec4 84.2%);outline:1px solid #888"><text x="-250" y="-290" font-size="24">${m.name} ${p<0?'피격':p.toFixed(2)}</text>${drawMob(m,1+i*.13,p,p<0?.1:-1)}</svg>`}).join('')+'</div>').join('');document.body.style.padding=0;}"""
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(viewport={"width": 1840, "height": 2280}); g.on("pageerror", lambda e: print("오류", e)); g.goto(f"file:///{here}/미리보기.html#capture"); g.evaluate(JS); g.screenshot(path=sys.argv[1]); b.close()
