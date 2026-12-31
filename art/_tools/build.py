# 사용: python build.py <캐릭터 폴더> [--html | --only=조각,조각]   (--only는 그 조각의 그림만 다시 그린다)
# 부위 그림 → parts/*.png + parts.json + 요나카_미리보기.html + 확인용 프레임
import sys,io,json,base64,os,re
sys.dont_write_bytecode=True
tools=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[tools,os.path.abspath(sys.argv[1])]; os.chdir(sys.argv[1])
from draw_parts import *
from PIL import Image
from playwright.sync_api import sync_playwright
os.makedirs("parts",exist_ok=True)
open("그림.svg","w",encoding="utf-8").write(svg([n for n in ORDER if n not in HIDDEN]))
S=2; info={}; OX,OY=map(float,VB.split()[:2])   # 날개처럼 1024 밖으로 나가는 그림은 VB를 넓힌다
only=[n for a in sys.argv if a.startswith("--only=") for n in a[7:].split(",")]
if only: info=json.load(open("parts.json"))["parts"]
if "--html" in sys.argv: info=json.load(open("parts.json"))["parts"]   # 그림은 그대로, 동작만 바뀌었을 때
else:
  with sync_playwright() as p:
      b=p.chromium.launch(); g=b.new_page(viewport={"width":SIZE[0],"height":SIZE[1]},device_scale_factor=S)
      for n in only or ORDER:
          g.set_content(f"<body style='margin:0;background:transparent'>{svg([n])}</body>")
          im=Image.open(io.BytesIO(g.screenshot(omit_background=True))).convert("RGBA"); x0,y0,x1,y1=im.getbbox()
          x0,y0,x1,y1=max(0,x0-4),max(0,y0-4),min(im.width,x1+4),min(im.height,y1+4)
          im.crop((x0,y0,x1,y1)).save(f"parts/{n}.png"); info[n]=dict(x=x0/S+OX,y=y0/S+OY,w=(x1-x0)/S,h=(y1-y0)/S)
      b.close()
  for n,(k,cx,cy) in globals().get("GROW",{}).items():   # 그림은 그대로 두고 놓이는 크기만 키운다
      if n in info and (not only or n in only): q=info[n]; q.update(x=cx+(q["x"]-cx)*k,y=cy+(q["y"]-cy)*k,w=q["w"]*k,h=q["h"]*k)
json.dump(dict(order=ORDER,parts=info),open("parts.json","w"),indent=1)
data={n:dict(info[n],src="data:image/png;base64,"+base64.b64encode(open(f"parts/{n}.png","rb").read()).decode()) for n in ORDER}
rig=open("rig.js",encoding="utf-8").read() if os.path.exists("rig.js") else f"const LOOK={os.getcwd().rsplit('_',1)[1]};"+open(f"../{BASE}/rig.js",encoding="utf-8").read()+open(tools+"/looks_kit.js",encoding="utf-8").read()+open(f"../{BASE}/looks.js",encoding="utf-8").read()   # 레벨별 모습은 원래 뼈대를 함께 쓴다
import glob
rig+="".join("\n"+open(f,encoding="utf-8").read() for f in sorted(glob.glob("weapon_*.js")))   # 무기별 동작
t=open(tools+"/preview_template.html",encoding="utf-8").read()
t=t.replace("/*NAME*/",NAME).replace("/*RIG*/",open(tools+"/motion.js",encoding="utf-8").read()+open(tools+"/moves.js",encoding="utf-8").read()+rig).replace("/*PLAYER*/",open(tools+"/player.js",encoding="utf-8").read()).replace("/*DATA*/","const PARTS="+json.dumps(data)+";const ORDER="+json.dumps(ORDER)+";")
open("미리보기.html","w",encoding="utf-8").write(t); print("ok",len(t)//1024,"KB")
