# 뼈대를 넣기 전에 부위를 관절에서 돌려 보고 이음매·가려진 곳을 확인한다. 사용: python pose_check.py <캐릭터 폴더> <결과.png>
import sys, io, os, json; sys.dont_write_bytecode = True
out = os.path.abspath(sys.argv[2]); sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.abspath(sys.argv[1])]; os.chdir(sys.argv[1])
import draw_parts as D
from PIL import Image
from playwright.sync_api import sync_playwright
C = json.load(open("pose_check.json", encoding="utf-8")); J, G = C["joints"], C["groups"]   # joints: 이름 → [부모, x, y], groups: 이름 → 부위들
own = {p: j for j, L in G.items() for p in L}; assert not set(D.ORDER) - set(own), set(D.ORDER) - set(own)
def tf(j, pose):
    s = ""
    while j: r, dx, dy = (pose.get(j, []) + [0, 0, 0])[:3]; s = f"translate({dx} {dy}) rotate({r} {J[j][1]} {J[j][2]}) " + s; j = J[j][0]
    return s
W = []
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(viewport={"width": 760, "height": 760})
    for c in C["poses"]:
        face = c.get("show", []); hide = set(D.HIDDEN) - set(face) | set(c.get("hide", []))
        body = "".join(f'<g transform="{tf(own[n], c["pose"])}">{D.P[n]}</g>' for n in D.ORDER if n not in hide)
        g.set_content(f'<body style="margin:0"><svg xmlns="http://www.w3.org/2000/svg" width="760" height="760" viewBox="60 -20 1080 1080"><rect x="0" y="-40" width="1200" height="1200" fill="#bfbfc1"/>{body}</svg></body>'); W.append(Image.open(io.BytesIO(g.screenshot())).convert("RGB"))
    b.close()
n = min(3, len(W)); I = Image.new("RGB", (760*n, 760*((len(W)+n-1)//n)))
for i, w in enumerate(W): I.paste(w, (760*(i % n), 760*(i//n)))
I.save(out)
