# 무기별 동작을 보는 HTML 한 장. 사용(프로젝트 맨 위 폴더에서): python art/_tools/weapons_page.py → 무기별_동작.html
# 니유는 art/neeyu/미리보기.html의 뼈대와 동작을, 피해와 판정은 game/player/weapons.gd의 값을 그대로 쓴다. 둘 중 하나를 고치면 다시 실행한다
import re,json,io,base64,os
from PIL import Image
src=open("art/neeyu/미리보기.html",encoding="utf-8").read(); scripts="\n".join(re.findall(r"<script>.*?</script>",src,re.S)[:3])
W={}
t=open("game/player/weapons.gd",encoding="utf-8").read(); heads=[(m.group(1),m.start()) for m in re.finditer(r"^\t(\w+) = \{name",t,re.M)]+[("",t.index("static func"))]
for (id,a),(_,b) in zip(heads,heads[1:]):
    s=t[a:b]; d={k:v for k,v in re.findall(r'\b(name|about|skill|skill_about|swap|swap_about|spark) = "([^"]*)"',s)}; d.update({k:float(v) for k,v in re.findall(r"\b(cool|speed) = ([\d.]+)",s)}); d["cool"]=int(d["cool"]); d["spark"]="#"+d["spark"]; d["heavy"]="heavy = true" in s; q=re.search(r"\bdash = \[([\d.]+), ([\d.]+)\]",s); d["dash"]=[float(q[1]),float(q[2])] if q else None; q=re.search(r"\bcharge = ([\d.]+)",s); d["charge"]=float(q[1]) if q else None
    d["hits"]={m[0]:dict(rect=[float(v) for v in m[1].split(",")],dmg=float(m[2]),stop=float(m[3]),shake=float(m[4]),heavy=bool(m[5])) for m in re.findall(r"(\w+) = \[Rect2\(([^)]*)\), ([\d.]+), Vector2\([^)]*\), ([\d.]+), ([\d.]+)(, true)?\]",s)}; W[id]=d
assert len(W)==8
def uri(im,fmt="PNG",**k):
    b=io.BytesIO(); im.save(b,fmt,**k); return f"data:image/{fmt.lower()};base64,"+base64.b64encode(b.getvalue()).decode()
A="game/world/art/"; o=lambda p:Image.open(p).convert("RGBA")
bg=o(A+"sky.png").resize((1600,800))
def put(im,x,y): bg.alpha_composite(im,(max(0,x),max(0,y)),(max(0,-x),max(0,-y)))
put(o(A+"stars.png"),0,0); put(o(A+"moon.png"),880,-40); put(o(A+"moon_iris.png"),1010,140)
for n,y in (("hills",250),("trees_far",30),("trees_near",-660)): put(o(A+n+".png"),-120,y)
q=json.load(open(A+"tiles.json")); T=o(A+"tiles.png"); tile=lambda i:T.crop((i%8*64,i//8*64,i%8*64+64,i//8*64+64)).resize((128,128),Image.LANCZOS)
for x in range(0,1600,128): put(tile(q["masks"].index(110)),x,690)
ART={"bg":uri(bg.convert("RGB"),"JPEG",quality=86)}
for n in "arrow bolt crescent mote pillar shock pellet ball punch lance knife w_sword w_spear w_hammer w_staff w_bow w_gun w_glove w_dagger".split(): ART[n]=uri(o(f"game/player/art/{n}.png"))
D=json.load(open("game/mobs/art/frames.json",encoding="utf-8"))["basic"]; a=D["anims"].get("stand") or D["anims"]["move"]; f=D["frames"][int(a["start"])]; ART["foe"]=uri(o("game/mobs/art/basic.png").crop((f[0],f[1],f[0]+f[2],f[1]+f[3])))
pg=open("game/player/player.gd",encoding="utf-8").read(); num=lambda n:float(re.search(r"const "+n+r" := ([\d.]+)",pg).group(1))
g=f"const RUN={json.dumps(dict(speed=num('SPEED'),pace=num('RUN_PACE'),size=num('SIZE'),dash=[num('DASH_SPEED'),num('DASH_TIME')]))};const WEAPONS={json.dumps(W,ensure_ascii=False)};const ART={json.dumps(ART)};const FOE={json.dumps(dict(x=f[4],y=f[5],s=.39/D['scale']*1.15))};"
h=open("art/_tools/weapons_page.html",encoding="utf-8").read().replace("/*SCRIPTS*/",scripts).replace("/*GAME*/",g); open("무기별_동작.html","w",encoding="utf-8").write(h); print(len(h)//1024,"KB",{k:list(v["hits"]) for k,v in W.items()})
