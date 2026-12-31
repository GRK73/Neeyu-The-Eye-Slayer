# 웹 버전 만들기. 사용(프로젝트 맨 위 폴더에서): python web/build.py <결과 폴더> <작업 폴더>
# 원본 game/은 건드리지 않는다. 작업 폴더에 복사해서 웹용으로 가볍게 만든 뒤 내보낸다
import glob, hashlib, json, os, re, shutil, subprocess, sys
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
sys.path.insert(0, "web")
import font_subset as fs
GODOT = os.environ.get("GODOT") or next(iter(glob.glob(os.path.expanduser("~/Downloads/Godot_v4*/Godot_v4*_win64.exe"))), "godot") # 다른 곳에 있으면 환경 변수 GODOT에 적는다
SMALL = 0.75 # 군단장과 보스 그림. 휴대폰 메모리와 그림 크기 한도 때문에 줄인다
out, work = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
code = [f for f in glob.glob("game/**/*.gd", recursive=True) if not re.search(r"[\\/](test|tools)[\\/]", f)]
fs.subset(fs.FONTS + "/NotoSansKR-VF.ttf", "game/fonts/sans.ttf", fs.used(code) | fs.common())
fs.subset(fs.FONTS + "/NotoSerifKR-VF.ttf", "game/fonts/serif.ttf", fs.used([f for f in code if "story" in f or f.endswith(("weapons.gd", "game.gd"))])) # 엔딩의 기록에는 무기 이름과 숫자도 나온다

data = json.load(open("game/mobs/art/frames.json", encoding="utf-8"))
small = {k for k in data if k.startswith("boss") or k in ("knight", "archer", "warrior", "mage", "assassin")}
pages = {"mobs/art/%s%s.png" % (k, "_%d" % n if n else "") for k in small for n in range(data[k]["pages"])}
keep = set()
for root, dirs, files in os.walk("game"):
    dirs[:] = [d for d in dirs if d not in (".godot", "test", "tools")]
    for f in files:
        src = os.path.join(root, f)
        rel = os.path.relpath(src, "game").replace("\\", "/")
        dst = os.path.join(work, rel)
        keep.add(rel)
        if f == "README.md" or os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src):
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if rel in pages:
            im = Image.open(src).convert("RGBA")
            im.resize((round(im.width * SMALL), round(im.height * SMALL)), Image.LANCZOS).save(dst)
        elif re.fullmatch(r"mobs/art/.*\.png\.import|story/art/(tale\d+|paper|sleep|wake)\.png\.import", rel): # 순서를 담은 *_order.png는 값이 바뀌면 안 되니 그대로 둔다
            t = open(src, encoding="utf-8").read().replace("compress/mode=0", "compress/mode=1").replace("compress/lossy_quality=0.7", "compress/lossy_quality=%s" % (0.65 if rel.startswith("mobs") else 0.82))
            if rel[:-7] in pages: # 거의 제 크기로 그려져서 줄인 판(밉맵)이 필요 없다
                t = t.replace("mipmaps/generate=true", "mipmaps/generate=false")
            open(dst, "w", encoding="utf-8").write(t)
        elif rel == "mobs/art/frames.json":
            for k in small:
                data[k]["scale"] *= SMALL
                data[k]["frames"] = [[round(v * SMALL, 3) for v in f[:6]] + f[6:] for f in data[k]["frames"]]
            json.dump(data, open(dst, "w", encoding="utf-8"), ensure_ascii=False)
        else:
            shutil.copy(src, dst)
for root, dirs, files in os.walk(work): # 원본에서 지운 파일은 작업 폴더에서도 지운다
    dirs[:] = [d for d in dirs if d != ".godot"]
    for f in files:
        rel = os.path.relpath(os.path.join(root, f), work).replace("\\", "/")
        if rel not in keep and rel != "export_presets.cfg" and not rel.endswith((".import", ".uid")):
            os.remove(os.path.join(root, f))

shutil.copy("web/index.html", work + "/shell.html")
open(work + "/export_presets.cfg", "w", encoding="utf-8").write('''[preset.0]

name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter="shell.html"

[preset.0.options]

variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/custom_html_shell="res://shell.html"
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
progressive_web_app/enabled=false
''')
raw = work + "_out"
shutil.rmtree(raw, ignore_errors=True)
os.makedirs(raw)
for args in (["--import"], ["--export-release", "Web", raw + "/neeyu.html"]):
    r = subprocess.run([GODOT, "--headless", "--path", work, *args], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=400)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if re.search(r"ERROR|Parse Error", l) and not re.search("in use|leaked", l)]
    if bad:
        print("\n".join(bad[:12]))
if not os.path.exists(raw + "/neeyu.pck"):
    sys.exit("내보내기 실패")

h = hashlib.sha1()
for f in sorted(os.listdir(raw)):
    if not f.endswith(".html"):
        h.update(open(raw + "/" + f, "rb").read())
version = "v" + h.hexdigest()[:10]
os.makedirs(out, exist_ok=True)
for f in os.listdir(out): # 앞서 만든 판
    if re.fullmatch(r"v[0-9a-f]{10}", f):
        shutil.rmtree(out + "/" + f)
os.makedirs(out + "/" + version)
for f in os.listdir(raw):
    if f.startswith("neeyu") and f.endswith((".js", ".wasm", ".pck")):
        shutil.copy(raw + "/" + f, out + "/" + version + "/" + f)
page = open(raw + "/neeyu.html", encoding="utf-8").read()
cfg = json.loads(re.search(r"const CONFIG = (\{.*?\});\n", page).group(1))
cfg["executable"] = version + "/neeyu"
cfg["mainPack"] = version + "/neeyu.pck"
cfg["fileSizes"] = {version + "/" + k: v for k, v in cfg["fileSizes"].items()}
cfg["serviceWorker"] = ""
page = re.sub(r"const CONFIG = \{.*?\};\n", lambda m: "const CONFIG = " + json.dumps(cfg) + ";\n", page).replace('<script src="neeyu.js">', '<script src="%s/neeyu.js">' % version)
open(out + "/index.html", "w", encoding="utf-8", newline="\n").write(page)

# 시작 화면과 아이콘
Image.open("game/story/art/paper.png").convert("RGB").resize((1280, 720), Image.LANCZOS).save(out + "/paper.jpg", quality=84)
logo = Image.open("game/story/art/title.png").convert("RGBA")
logo.alpha_composite(Image.open("game/story/art/title_cut.png").convert("RGBA"))
logo.resize((1230, 570), Image.LANCZOS).save(out + "/logo.webp", quality=90)
face = Image.open("art/neeyu/따라그림.png").convert("RGB")
from PIL import ImageDraw, ImageFilter
hole = face.copy()
for at in ((0, 0), (1023, 0), (0, 1023), (1023, 1023)):
    ImageDraw.floodfill(hole, at, (255, 0, 255), thresh=26)
mask = Image.new("L", face.size, 255)
mask.putdata([0 if p == (255, 0, 255) else 255 for p in hole.get_flattened_data()])
mask = mask.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
def icon(size, box):
    x, y, w = box
    im = Image.new("RGB", (w, w), "#3b2a5e")
    d = ImageDraw.Draw(im)
    for r, c in ((0.47, "#57408a"), (0.36, "#7a5ab4")):
        d.ellipse([w * (0.5 - r), w * (0.5 - r), w * (0.5 + r), w * (0.5 + r)], fill=c)
    im.paste(face.crop((x, y, x + w, y + w)), (0, 0), mask.crop((x, y, x + w, y + w)))
    return im.resize((size, size), Image.LANCZOS)
BOX, WIDE = (246, 50, 590), (166, -20, 760) # 뒤엣것은 둥글게 잘리는 아이콘용
for n in (192, 512):
    icon(n, BOX).save(out + "/icon-%d.png" % n)
    icon(n, WIDE).save(out + "/icon-%d-mask.png" % n)
icon(180, BOX).save(out + "/icon-180.png")
json.dump({"id": "./", "name": "니유 : The Eye Slayer", "short_name": "니유", "description": "눈까리 군대를 베어 나가는 횡스크롤 액션 게임", "lang": "ko",
           "start_url": "./", "scope": "./", "display": "fullscreen", "display_override": ["fullscreen", "standalone"], "orientation": "landscape", "background_color": "#1a0f24", "theme_color": "#1a0f24", "categories": ["games"],
           "icons": [{"src": "icon-%d%s.png" % (n, m), "sizes": "%dx%d" % (n, n), "type": "image/png", "purpose": p} for n in (192, 512) for m, p in (("", "any"), ("-mask", "maskable"))]},
          open(out + "/manifest.webmanifest", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
files = ["./"] + [version + "/" + f for f in sorted(os.listdir(out + "/" + version))] + ["paper.jpg", "logo.webp", "manifest.webmanifest", "icon-192.png"]
open(out + "/sw.js", "w", encoding="utf-8", newline="\n").write(open("web/sw.js", encoding="utf-8").read().replace("$VERSION", version).replace("$FILES", json.dumps(files)))
open(out + "/.nojekyll", "w").close()
print("웹 버전", version, "%.1fMB" % (sum(os.path.getsize(os.path.join(r, f)) for r, _, fs_ in os.walk(out) for f in fs_) / 1e6))
