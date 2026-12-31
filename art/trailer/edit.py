# 찍은 장면을 음악 박자(150BPM, 한 박 24프레임)에 맞춰 잇는다. 사용: python art/trailer/edit.py <장면 폴더> <음악.wav> <작업 폴더> <나올 영상.mp4>
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont
CUT, MUSIC, WORK, OUT = sys.argv[1:5]
os.makedirs(WORK, exist_ok=True)
BAR = 96
def began(n): return int(re.search(r"시작 (\d+)", open(f"{CUT}/{n}.txt", encoding="utf-8").read()).group(1))
A = lambda n, off, ln, **k: dict(src=n, at=began(n) + off, n=ln, **k) # 찍기 시작한 때부터
B = lambda n, at, ln, **k: dict(src=n, at=at, n=ln, **k)              # 영상의 프레임 번호로
SLASH = 287 # title.avi에서 칼이 지나가는 프레임
EDL = [
    dict(src="tale", at=14, n=6 * BAR, take=690, calm=True, sfx=0.8, zoom=1.1),
    A("wake", 10, 168, calm=True, sfx=0.7, out=6), dict(black=True, n=24),
    # 무기 여덟
    A("w_sword", 0, BAR), A("w_spear", 0, BAR), A("w_hammer", 4, BAR), A("w_staff", 2, BAR),
    A("w_bow", 24, BAR), A("w_gun", 8, BAR), A("w_glove", 0, BAR), A("w_dagger", 0, BAR),
    # 연계
    A("l_sword", 6, BAR), A("l_glove", 8, BAR), A("l_spear", 14, BAR), A("l_gun", 8, BAR),
    # 회피
    A("parry1", 14, BAR), A("parry2", 4, BAR), B("mage", 184, BAR, zoom=1.35, cy=0.72), B("boss2", 552, BAR, zoom=1.12, cy=0.7),
    # 마왕
    A("c_king", 30, BAR, calm=True), A("c_king2", 104, BAR, calm=True),
    # 군단장 다섯
    A("c_knight", 78, 48), A("c_archer", 26, 48), A("c_warrior", 62, 48), A("c_mage", 54, 48), A("c_assassin", 56, 48),
    # 보스
    B("boss1", 1026, 48, zoom=1.2, cy=0.8), B("boss1", 800, BAR, zoom=1.15, cy=0.7), B("boss2", 1626, BAR, zoom=1.12, cy=0.7), B("king1", 1004, BAR, zoom=1.2, cy=0.75),
    B("king2", 1366, BAR, zoom=1.2, cx=0.45, cy=0.78), B("king2", 2694, BAR, zoom=1.12, cx=0.7, cy=0.75), B("king2", 2872, BAR, zoom=1.2, cx=0.62, cy=0.75),
    dict(src="title", at=SLASH - 2 * BAR, n=4 * BAR, calm=True, sfx=1.0), dict(still="end", n=2 * BAR),
]
total = sum(s["n"] for s in EDL)
assert total == 41 * BAR, (total, 41 * BAR)

def segment(i):
    s = EDL[i]; v = f"{WORK}/v{i:02d}.mp4"; a = f"{WORK}/a{i:02d}.wav"; sec = s["n"] / 60
    if s.get("black"):
        inp = ["-f", "lavfi", "-i", f"color=0x07040c:s=1920x1080:r=60:d={sec}", "-f", "lavfi", "-i", f"anullsrc=r=48000:cl=stereo:d={sec}"]; vf = "null"; af = "anull"
    elif s.get("still"): # 끝 화면: 천천히 다가간다
        inp = ["-loop", "1", "-framerate", "60", "-i", f"{WORK}/{s['still']}.png", "-f", "lavfi", "-i", f"anullsrc=r=48000:cl=stereo:d={sec}"]; af = "anull"
        vf = "scale=w='2*trunc(960*(1+0.0002*n))':h=-2:eval=frame:flags=bicubic,crop=1920:1080"
    else:
        take = s.get("take", s["n"]); k = take / s["n"]
        inp = ["-ss", f"{s['at'] / 60:.5f}", "-i", f"{CUT}/{s['src']}.avi"]
        vf = f"setpts=(PTS-STARTPTS)/{k:.5f},fps=60"
        z = s.get("zoom", 1.0); cx, cy = s.get("cx", 0.5), s.get("cy", 0.5)
        punch = "0" if s.get("calm") else "0.055*exp(-n/4.5)" # 장면이 바뀔 때 살짝 튀어나온다
        if z != 1.0 or punch != "0":
            vf += f",scale=w='2*trunc(960*({z}+{punch}))':h=-2:eval=frame:flags=bicubic,crop=1920:1080:x='(iw-1920)*{cx}':y='(ih-1080)*{cy}'"
        vf += f",tpad=stop_mode=clone:stop_duration=6"
        if s.get("out"): vf += f",fade=t=out:st={sec - s['out'] / 60:.4f}:d={s['out'] / 60:.4f}:color=0x07040c"
        af = (f"atempo={k:.5f}," if abs(k - 1) > 0.01 else "") + f"aresample=48000,volume={s.get('sfx', 0.62)},afade=t=in:d=0.01,apad,atrim=0:{sec},afade=t=out:st={sec - 0.05}:d=0.05"
    r = subprocess.run(["ffmpeg", "-v", "error", "-y", *inp, "-filter_complex", f"[0:v]{vf},format=yuv444p[v];[{0 if s.get('src') else 1}:a]{af},aformat=channel_layouts=stereo[a]",
        "-map", "[v]", "-frames:v", str(s["n"]), "-c:v", "libx264", "-preset", "veryfast", "-crf", "10", "-r", "60", v, "-map", "[a]", "-t", f"{sec:.5f}", "-c:a", "pcm_s16le", a], capture_output=True, text=True)
    if r.returncode or r.stderr: print(i, s, r.stderr[-500:])

# ── 글자
FONT = "C:/Windows/Fonts/NotoSerifKR-VF.ttf"; SANS = "C:/Windows/Fonts/NotoSansKR-VF.ttf"
def font(px, w=900, path=FONT):
    f = ImageFont.truetype(path, px); f.set_variation_by_axes([w]); return f
def words(name, text, px, color="#fff6ea", sub="", subc="#ffd23a", slash=False, align="l"):
    f, g = font(px), font(int(px * 0.5), 800, SANS); m = 40
    w = int(f.getlength(text)); w2 = int(g.getlength(sub)) if sub else 0
    W = max(w, w2) + m * 2 + (220 if slash else 0); H = int(px * 1.55) + (int(px * 0.78) if sub else 0) + m
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    if slash:
        big = Image.new("RGBA", (W * 2, H * 2)); e = ImageDraw.Draw(big) # 로고의 칼자국처럼 가운데가 굵고 끝이 날카롭다
        def cut(x0, y0, x1, y1, w, c):
            dx, dy = x1 - x0, y1 - y0; n = (dx * dx + dy * dy) ** 0.5; e.polygon([(x0 * 2, y0 * 2), ((x0 + dx * 0.55 - dy / n * -w) * 2, (y0 + dy * 0.55 - dx / n * w) * 2), (x1 * 2, y1 * 2), ((x0 + dx * 0.45 + dy / n * -w) * 2, (y0 + dy * 0.45 + dx / n * w) * 2)], fill=c)
        cut(4, H * 0.8, W - 4, H * 0.12, px * 0.2, "#170b20"); cut(12, H * 0.79, W - 14, H * 0.13, px * 0.145, "#c81e28"); cut(60, H * 0.86, W * 0.72, H * 0.46, px * 0.03, "#c81e28")
        im.alpha_composite(big.resize((W, H), Image.LANCZOS))
    x = (W - w) // 2 if align == "c" else m
    d.text((x, 10), text, font=f, fill=color, stroke_width=max(6, px // 11), stroke_fill="#170b20")
    if sub: d.text(((W - w2) // 2 if align == "c" else m + 4, int(px * 1.5)), sub, font=g, fill=subc, stroke_width=6, stroke_fill="#170b20")
    im.save(f"{WORK}/{name}.png"); return W, H
TEXT = [] # [그림, x, y, 시작 프레임, 끝 프레임, 미끄러져 오는 쪽]
def put(name, x, y, b0, b1, slide=-1, **k):
    W, H = words(name, **k); TEXT.append((name, x - (W // 2 if k.get("align") == "c" else 0), y, int(b0 * BAR), int(b1 * BAR), slide))
put("h1", 960, 70, 8, 9.9, text="여덟 가지 무기", px=118, slash=True, align="c")
for i, (n, sk, c) in enumerate((("기본 검", "초승달", "#9be8ff"), ("눈꼬챙이 창", "꿰뚫기", "#b9f0ff"), ("왕눈 망치", "눈사태", "#ffd23a"), ("눈망울 지팡이", "눈동자 떼", "#c9a0ff"), ("눈초리 활", "화살비", "#ffe9a0"), ("눈총", "눈알 포탄", "#ffb84d"), ("눈탱이 권갑", "", "#ffe14a"), ("속눈썹 쌍단검", "눈 깜짝할 새", "#d9a8ff"))):
    put(f"w{i}", 70, 866, 8 + i, 9 + i, text=n, px=78, sub=sk, subc=c)
put("h2", 960, 70, 16, 18, text="바꾸는 순간, 이어진다", px=112, slash=True, align="c")
put("h3", 960, 70, 20, 22, text="붉은 자리를 뚫어라", px=112, slash=True, align="c")
put("h4", 960, 850, 24.25, 25.9, text="왕좌가 눈을 떴다", px=118, slash=True, align="c")
for i, n in enumerate(("철벽 기사단장", "매눈 궁수단장", "핏발 전사단장", "별점 마도단장", "그늘눈 암살단장")): put(f"c{i}", 70, 890, 26 + i / 2, 26.5 + i / 2, text=n, px=84)
for i, (n, a, b) in enumerate((("마왕의 소환물", 28.5, 30), ("마왕성 문지기", 30, 31), ("마왕", 31, 32))): put(f"b{i}", 70, 890, a, b, text=n, px=92, color="#ff5a6a")
put("h5", 960, 60, 32.5, 34.4, text="쓰러질 때마다, 다시 일어선다", px=104, slash=True, align="c")
def end():
    im = Image.open("game/story/art/paper.png").convert("RGB"); im = im.resize((1920, round(im.height * 1920 / im.width)) if im.height * 1920 / im.width >= 1080 else (round(im.width * 1080 / im.height), 1080), Image.LANCZOS)
    im = im.crop(((im.width - 1920) // 2, (im.height - 1080) // 2, (im.width - 1920) // 2 + 1920, (im.height - 1080) // 2 + 1080)).convert("RGBA")
    logo = Image.open("game/story/art/title.png").convert("RGBA"); logo.alpha_composite(Image.open("game/story/art/title_cut.png").convert("RGBA")); logo = logo.resize((1180, 547), Image.LANCZOS)
    im.alpha_composite(logo, (370, 90)); d = ImageDraw.Draw(im)
    for text, y, f, c in (("지금, 설치 없이 바로 플레이", 690, font(72), "#2a120c"), ("grk73.github.io/Neeyu-The-Eye-Slayer", 818, font(52, 700, SANS), "#a81a1c"), ("PC와 휴대폰, 웹 브라우저에서", 912, font(36, 600, SANS), "#5a3422")):
        d.text(((1920 - f.getlength(text)) / 2, y), text, font=f, fill=c)
    im.convert("RGB").save(f"{WORK}/end.png")
end()

if __name__ == "__main__":
    only = [int(v) for v in sys.argv[5].split(",") if v] if len(sys.argv) > 5 else range(len(EDL)) # 다시 만들 장면만
    with ThreadPoolExecutor(5) as t: list(t.map(segment, only))
    open(f"{WORK}/v.txt", "w").write("".join(f"file 'v{i:02d}.mp4'\n" for i in range(len(EDL)))); open(f"{WORK}/a.txt", "w").write("".join(f"file 'a{i:02d}.wav'\n" for i in range(len(EDL))))
    marks = [8, 16, 20, 26, 32, 37] # 크게 치는 마디에 번쩍
    PARTS = [(0, 12), (12, 18), (18, 24), (24, 30), (30, 41)] # 나눠서 함께 만든다
    def part(k): # 글자와 번쩍임을 얹는다
        b0, b1 = PARTS[k][0] * BAR, PARTS[k][1] * BAR
        ins, fc, last, at = [], [], "[0:v]", 0
        names = []
        for i, s in enumerate(EDL): # 이 구간에 드는 장면
            if b0 <= at < b1: names.append(f"file 'v{i:02d}.mp4'\n")
            at += s["n"]
        open(f"{WORK}/p{k}.txt", "w").write("".join(names))
        for name, x, y, f0, f1, sl in TEXT:
            a, b = max(f0, b0) - b0, min(f1, b1) - b0
            if a >= b: continue
            j = len(ins) // 8 + 1; d = (b - a) / 60; o = f0 - b0
            ins += ["-loop", "1", "-framerate", "60", "-t", f"{d:.4f}", "-i", f"{WORK}/{name}.png"]
            fx = ("" if f0 < b0 else f",fade=t=in:d={0.07 if sl else 0.4}:alpha=1") + ("" if f1 > b1 else f",fade=t=out:st={max(0, d - 0.12):.3f}:d=0.12:alpha=1")
            fc.append(f"[{j}:v]format=rgba{fx},setpts=PTS+{a / 60:.4f}/TB[p{j}]")
            fc.append(f"{last}[p{j}]overlay=x='{x}+({sl * 90})*exp(-max(n-({o}),0)/3.2)':y={y}:eof_action=pass:enable='between(n,{a},{b - 1})'[t{j}]"); last = f"[t{j}]"
        e = "+".join(["0"] + [f"between(n,{m * BAR - b0},{m * BAR - b0 + 7})*0.75*exp(-max(n-{m * BAR - b0},0)/2.2)" for m in marks if b0 <= m * BAR < b1])
        fc.append(f"{last}eq=brightness='{e}':eval=frame" + (",fade=t=in:d=0.5" if k == 0 else "") + (f",fade=t=out:st={(b1 - b0) / 60 - 0.7}:d=0.7" if k == len(PARTS) - 1 else "") + ",format=yuv420p[v]")
        r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", f"{WORK}/p{k}.txt", *ins, "-filter_complex", ";".join(fc), "-map", "[v]", "-frames:v", str(b1 - b0), "-c:v", "libx264", "-preset", "fast", "-crf", "17", "-threads", "3", "-profile:v", "high", "-r", "60", f"{WORK}/p{k}.mp4"], capture_output=True, text=True)
        if r.stderr: print(k, r.stderr[-600:])
    with ThreadPoolExecutor(4) as t: list(t.map(part, range(len(PARTS))))
    open(f"{WORK}/all.txt", "w").write("".join(f"file 'p{k}.mp4'\n" for k in range(len(PARTS))))
    r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", f"{WORK}/all.txt", "-i", MUSIC, "-f", "concat", "-i", f"{WORK}/a.txt", "-filter_complex", f"[1:a]volume=0.86[m];[m][2:a]amix=inputs=2:normalize=0,alimiter=limit=0.82:level=0,atrim=0:{total / 60}[a]",
        "-map", "0:v", "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", OUT], capture_output=True, text=True)
    print(r.stderr[-900:]); print("길이 %.1f초 %.1fMB" % (total / 60, os.path.getsize(OUT) / 1e6))
