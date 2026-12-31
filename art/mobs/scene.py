# 니유와 몹을 한 화면에 세워 크기와 그림체를 비교한다. 사용: python art/mobs/scene.py <결과.png> <몹 배율>
import sys, os
from playwright.sync_api import sync_playwright
here = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/"); K = float(sys.argv[2])
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist"]); g = b.new_page(); g.goto(f"file:///{here}/../neeyu/미리보기.html#capture"); g.evaluate("ready")
    im = g.evaluate("()=>{P.set('attack1');P.t=8/60;P.pose(0);P.view=RIG.view;P.draw({});return $('gl').toDataURL();}"); v = g.evaluate("RIG.view"); gr = g.evaluate("RIG.ground")
    g = b.new_page(device_scale_factor=1.5, viewport={"width": 1800, "height": 505}); g.goto(f"file:///{here}/미리보기.html#capture")
    g.evaluate("""([im,v,gr,K])=>{const L=[["basic",830],["worm",1290],["laser",1770],["wizard",2130],["horn",2500],["guard",2960],["bomb",3330],["cry",3760],["flower",4180],["bite",4640],["bat",1500,-560],["spider",3560,-420]];document.body.innerHTML=`<svg viewBox="-620 -1330 5560 1560" width="1800" height="505" style="display:block"><defs></defs>${DEFS}<rect x="-620" y="-1330" width="5560" height="1330" fill="#cfd6e6"/><rect x="-620" y="0" width="5560" height="900" fill="#a9aec4"/>${L.map(([id,x,y],i)=>`<g transform="translate(${x} ${y||0}) scale(${K})">${y?pose(id,1.3+i*.17,-1).replace(/<ellipse[^>]*>/,""):pose(id,1.3+i*.17,-1)}</g>`).join("")}<g transform="scale(-1 1)"><image href="${im}" x="${v[0]-560}" y="${v[1]-gr}" width="${v[2]}" height="${v[3]}"/></g></svg>`;document.body.style.padding=0;}""", [im, v, gr, K])
    g.wait_for_timeout(300); g.screenshot(path=sys.argv[1]); b.close()
