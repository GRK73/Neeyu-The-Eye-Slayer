# 두루마리 마지막 장의 제목. 글꼴 없이 붓질을 하나씩 만들어 쓴다. 사용(프로젝트 맨 위 폴더에서): python art/story/title.py game
# title.png 먹으로 쓴 글자 · title_cut.png 붉은 칼자국. 둘 다 *_order.png에 그 자리가 언제 칠해졌는지(0~1)가 담겨 게임에서 쓰는 순서대로 나타난다
import sys, os
import numpy as np, cv2
out = os.path.join(sys.argv[1], "story", "art")
W, H, S = 1640, 760, 2
rng = np.random.default_rng(11)
INK, RED = (0x1d, 0x0e, 0x0a), (0xb4, 0x1d, 0x18)


def noise(n, step, seed):
    """0~1 사이로 부드럽게 흔들리는 값 n개"""
    r = np.random.default_rng(seed)
    k = max(2, int(n / step) + 3)
    x = np.linspace(0, k - 1.001, n)
    p = r.random(k)
    i = x.astype(int)
    f = x - i
    f = f * f * (3 - 2 * f)
    return p[i] * (1 - f) + p[np.minimum(i + 1, k - 1)] * f


class Layer:
    def __init__(self):
        self.rgb = np.zeros((H * S, W * S, 3), np.float32)
        self.a = np.zeros((H * S, W * S), np.float32)
        self.t = np.ones((H * S, W * S), np.float32)

    def put(self, x, y, a, color, t):
        xi, yi = np.round(x * S).astype(int).ravel(), np.round(y * S).astype(int).ravel()
        a, t = a.ravel(), np.broadcast_to(t, x.shape).ravel()
        ok = (xi >= 0) & (yi >= 0) & (xi < W * S) & (yi < H * S) & (a > 0.02)
        xi, yi, a, t = xi[ok], yi[ok], a[ok], t[ok]
        order = np.argsort(a)
        xi, yi, a, t = xi[order], yi[order], a[order], t[order]
        new = a >= self.a[yi, xi]
        xi, yi, a, t = xi[new], yi[new], a[new], t[new]
        self.a[yi, xi] = a
        self.rgb[yi, xi] = color
        self.t[yi, xi] = np.minimum(self.t[yi, xi], t)

    def save(self, name):
        a = cv2.GaussianBlur(self.a, (0, 0), 0.8)
        rgb = self.rgb.copy()
        fill = cv2.dilate(rgb, np.ones((7, 7)))
        rgb = np.where(self.a[..., None] > 0, rgb, fill)
        t = cv2.erode(self.t, np.ones((5, 5)))
        size = (W, H)
        rgb, a, t = (cv2.resize(m, size, interpolation=cv2.INTER_AREA) for m in (rgb, a, t))
        img = np.dstack([rgb[..., ::-1], np.clip(a, 0, 1) * 255])
        cv2.imwrite(os.path.join(out, name + ".png"), img.round().astype(np.uint8))
        n = (np.clip(t, 0, 1) * 65535).astype(np.uint16) # 빨강에 큰 자리, 초록에 작은 자리
        cv2.imwrite(os.path.join(out, name + "_order.png"), np.dstack([n * 0, n & 255, n >> 8]).astype(np.uint8))


def curve(pts, n):
    """점들을 지나는 매끄러운 길"""
    p = np.array(pts, float)
    p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    m = len(p) - 3
    for i in range(m):
        u = np.linspace(0, 1, 60, endpoint=i == m - 1)[:, None]
        a, b, c, d = p[i], p[i + 1], p[i + 2], p[i + 3]
        out.append(0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u ** 2 + (3 * b - a - 3 * c + d) * u ** 3))
    q = np.vstack(out)
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(q, axis=0).T))]
    k = np.linspace(0, s[-1], n)
    return np.c_[np.interp(k, s, q[:, 0]), np.interp(k, s, q[:, 1])], s[-1]


def stroke(lay, pts, wide, when, dry=(0.0, 0.5), color=INK, seed=0, rough=0.09, skew=0.0):
    """붓질 하나. wide [(지점, 굵기) …] · when (시작, 끝) · dry 처음과 끝의 마른 정도(0 젖음 ~ 1 갈라짐) · skew 붓끝이 기운 정도"""
    _, long = curve(pts, 50)
    n = int(long * S * 1.5)
    q, _ = curve(pts, n)
    u = np.linspace(0, 1, n)
    d = np.gradient(q, axis=0)
    d /= np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9
    d = cv2.GaussianBlur(d.astype(np.float32), (1, 2 * int(9 * S) + 1), 0)
    nx, ny = -d[:, 1], d[:, 0]
    half = np.interp(u, *np.array(wide, float).T) / 2
    top = half.max()
    m = int(top * 2 * S * 1.5) + 4
    v = np.linspace(-1, 1, m)
    # 양쪽 가장자리가 제각각 거칠다
    lo = 1 - rough * (noise(n, 110, seed + 1) + 0.5 * noise(n, 34, seed + 2) + 0.16 * noise(n, 9, seed + 7))
    hi = 1 - rough * (noise(n, 110, seed + 3) + 0.5 * noise(n, 34, seed + 4) + 0.16 * noise(n, 9, seed + 8))
    # 붓털: 털마다 먹이 떨어지는 때가 다르다
    hair = 0.55 * noise(m, 9, seed + 5) + 0.45 * noise(m, 3, seed + 6)
    drift = np.stack([noise(n, 90, seed + 20 + i) for i in range(5)], 1)
    mix = np.stack([np.exp(-((v - c) / 0.35) ** 2) for c in np.linspace(-1, 1, 5)], 1)
    wave = drift @ mix.T / mix.sum(1)
    dryness = np.interp(u, [0, 0.35, 1], [dry[0], dry[0] + (dry[1] - dry[0]) * 0.6, dry[1]])
    wet = hair[None, :] * 0.72 + wave * 0.5 + 0.12 * (1 - np.abs(v))[None, :]
    a = np.clip((wet - dryness[:, None] * 1.02) * 9 + 0.6, 0, 1)
    side = np.where(v[None, :] < 0, lo[:, None], hi[:, None])
    a *= np.clip((side - np.abs(v)[None, :]) * half[:, None] * 1.4 + 0.2, 0, 1)
    slip = skew * v[None, :] * half[:, None]
    x = q[:, 0, None] + nx[:, None] * v[None, :] * half[:, None] + d[:, 0, None] * slip
    y = q[:, 1, None] + ny[:, None] * v[None, :] * half[:, None] + d[:, 1, None] * slip
    tone = np.array(color, float)
    lay.put(x, y, a.astype(np.float32), tone, (when[0] + (when[1] - when[0]) * u)[:, None])


def drop(lay, x, y, r, t, color=INK, tail=None):
    """튄 먹 한 방울. tail이면 그쪽으로 꼬리가 난다"""
    g = np.arange(-r * 3.2, r * 3.2, 0.33)
    gx, gy = np.meshgrid(g, g)
    ang = np.arctan2(gy, gx)
    lump = 1 + 0.12 * np.sin(ang * 3 + x) + 0.08 * np.sin(ang * 5 + y)
    dist = np.hypot(gx, gy)
    if tail is not None:
        along = gx * np.cos(tail) + gy * np.sin(tail)
        across = -gx * np.sin(tail) + gy * np.cos(tail)
        k = np.clip(along / (r * 3), 0, 1)
        dist = np.where(along > 0, np.hypot(along * 0.36, across / (1 - 0.8 * k + 1e-6)), dist)
    lay.put(x + gx, y + gy, np.clip((r * lump - dist) * 1.6, 0, 1).astype(np.float32), np.array(color, float), t)


def splash(lay, x, y, n, spread, way, t, color=INK, big=6):
    for _ in range(n):
        a = way + rng.normal(0, 0.45)
        far = spread * rng.random() ** 0.6
        drop(lay, x + np.cos(a) * far, y + np.sin(a) * far, max(0.9, big * rng.random() ** 2.4 * (1 - 0.5 * far / spread)), t + 0.02, color, a if rng.random() < 0.6 else None)


ink = Layer()
# ── 니 ──
stroke(ink, [(262, 118), (276, 150), (268, 250), (262, 350), (292, 388), (380, 372), (500, 318)], [(0, 34), (.05, 92), (.2, 70), (.45, 62), (.58, 88), (.78, 58), (1, 5)], (0.0, 0.13), (0.0, 0.62), seed=10, skew=.35)
stroke(ink, [(604, 40), (622, 84), (614, 240), (606, 400), (588, 548)], [(0, 30), (.07, 104), (.24, 76), (.6, 66), (.85, 40), (1, 3)], (0.15, 0.27), (0.0, 0.7), seed=30, skew=.4)
# ── 유: ㅇ은 눈이다 ──
c = np.array([1010, 190.0])
ring = [c + np.array([np.cos(a) * 150, np.sin(a) * 112]) for a in np.linspace(-2.2, -2.2 + 2 * np.pi * 1.04, 15)]
stroke(ink, ring, [(0, 18), (.08, 54), (.3, 34), (.55, 58), (.8, 36), (1, 8)], (0.29, 0.42), (0.0, 0.66), seed=50)
stroke(ink, [(716, 372), (752, 392), (960, 372), (1180, 350), (1350, 342), (1388, 372)], [(0, 24), (.06, 82), (.3, 54), (.7, 58), (.9, 92), (1, 8)], (0.44, 0.55), (0.0, 0.58), seed=70, skew=.5)
stroke(ink, [(924, 388), (918, 440), (880, 510), (806, 574)], [(0, 58), (.3, 62), (.7, 40), (1, 3)], (0.56, 0.62), (0.05, 0.75), seed=90)
stroke(ink, [(1118, 366), (1130, 430), (1126, 520), (1112, 610)], [(0, 64), (.25, 72), (.65, 52), (1, 3)], (0.63, 0.7), (0.0, 0.72), seed=110)
# 눈동자: 붉은 홍채와 세로로 찢어진 동공
for i, r in enumerate(np.linspace(8, 56, 7)):
    arc = [c + np.array([np.cos(a) * r, np.sin(a) * r]) for a in np.linspace(i, i + 2 * np.pi * 1.02, 13)]
    stroke(ink, arc, [(0, 10), (.5, 13), (1, 9)], (0.71, 0.75), (0.05, 0.3), RED, seed=130 + i)
stroke(ink, [c + (3, -66), c + (0, 0), c + (-3, 68)], [(0, 2), (.5, 32), (1, 2)], (0.755, 0.78), (0, 0.1), (0x12, 0x06, 0x05), seed=150)
for a in np.linspace(-2.72, -0.42, 7): # 속눈썹
    p = c + np.array([np.cos(a) * 172, np.sin(a) * 132])
    e = c + np.array([np.cos(a) * (214 + 16 * np.sin(a * 5)), np.sin(a) * 170])
    stroke(ink, [p, (p + e) / 2 + (3, 0), e], [(0, 17), (.5, 11), (1, 1)], (0.42, 0.44), (0, 0.4), seed=int(160 + a * 10))
# 튄 먹
splash(ink, 500, 322, 15, 120, -0.5, 0.12, big=7)
splash(ink, 590, 545, 12, 62, 1.7, 0.26, big=6)
splash(ink, 1385, 362, 16, 110, 0.2, 0.55, big=7)
splash(ink, 806, 574, 9, 40, 2.4, 0.61, big=6)
splash(ink, 1112, 602, 8, 26, 1.6, 0.69, big=6)
splash(ink, 262, 120, 9, 90, -2.3, 0.02, big=6)
# ── THE EYE SLAYER: 끝이 칼날처럼 뾰족한 획 ──
GLYPH = {
    "T": (62, [[(0, 8), (30, 3), (64, 6)], [(33, 4), (32, 50), (28, 104)]]),
    "H": (66, [[(6, 0), (8, 50), (3, 100)], [(58, -4), (57, 50), (60, 108)], [(4, 54), (32, 48), (62, 46)]]),
    "E": (56, [[(8, 0), (9, 50), (5, 98)], [(4, 5), (28, 2), (58, -4)], [(8, 50), (28, 47), (46, 44)], [(3, 96), (28, 95), (62, 88)]]),
    "Y": (62, [[(0, -4), (16, 24), (32, 50)], [(66, -10), (48, 22), (30, 54), (24, 108)]]),
    "S": (56, [[(56, 8), (34, -4), (8, 14), (18, 42), (46, 58), (48, 84), (24, 102), (-4, 88)]]),
    "L": (54, [[(8, -6), (9, 50), (5, 98)], [(3, 96), (28, 96), (62, 86)]]),
    "A": (66, [[(34, -6), (20, 44), (-4, 104)], [(33, -4), (46, 48), (68, 106)], [(10, 66), (32, 62), (54, 60)]]),
    "R": (60, [[(8, 0), (9, 50), (4, 106)], [(4, 6), (34, -4), (54, 18), (36, 46), (10, 54)], [(24, 50), (42, 76), (70, 106)]]),
}
text, gap = "THE EYE SLAYER", 24
full = sum(GLYPH[ch][0] + gap if ch != " " else 44 for ch in text) - gap
x, y0, k = W / 2 - full / 2, 628, 0
for n, ch in enumerate(text):
    if ch == " ":
        x += 44
        continue
    red = 4 <= n <= 6
    big = 1.0
    for st in GLYPH[ch][1]:
        t0 = 0.79 + 0.2 * n / len(text)
        p = [(x + a * big, y0 + b * big) for a, b in st]
        stroke(ink, p, [(0, 4), (.1, 27), (.45, 17), (.8, 19), (1, 1)] if abs(st[-1][1] - st[0][1]) > 40 else [(0, 3), (.14, 20), (.5, 10), (.86, 15), (1, 1)], (t0, t0 + 0.014), (0.0, 0.42), RED if red else INK, seed=200 + k, skew=.5)
        k += 1
    x += GLYPH[ch][0] + gap
ink.save("title")
# ── 칼자국 ──
cut = Layer()
A, B = np.array([70, 486.0]), np.array([1586, 6.0])
way = np.arctan2(*(B - A)[::-1])
mid = (A + B) / 2 + (4, 8)
stroke(cut, [A, mid, B], [(0, 1), (.12, 9), (.55, 27), (.82, 18), (1, 1)], (0, 1), (0.0, 0.5), RED, seed=400, rough=.14)
stroke(cut, [A + (150, -24), mid + (60, 14), B + (-190, 74)], [(0, 1), (.5, 7), (1, 1)], (0.05, 1), (0.2, 0.7), RED, seed=420)
for u in (0.3, 0.45, 0.62, 0.8, 0.95):
    p = A + (B - A) * u
    splash(cut, *p, 10, 110, way + rng.choice([-0.5, 0.5]), u, RED, 7)
for u, long in ((0.612, 118), (0.642, 66), (0.355, 56)): # 흘러내린 붉은 먹
    p = A + (B - A) * u + (0, 8)
    stroke(cut, [p, p + (1, long / 2), p + (0, long)], [(0, 9), (.7, 5), (.9, 9), (1, 3)], (u, min(1, u + 0.2)), (0, 0.05), RED, seed=int(440 + long), rough=.03)
cut.save("title_cut")
# ── 엔딩의 마지막 장: 끝 ──
end = Layer()
stroke(end, [(596, 78), (628, 98), (730, 82), (770, 96), (752, 170), (690, 252)], [(0, 22), (.08, 58), (.36, 40), (.5, 66), (.75, 44), (1, 3)], (0.0, 0.14), (0.0, 0.6), seed=500, skew=.4)
stroke(end, [(812, 62), (846, 84), (962, 66), (1006, 82), (986, 166), (918, 254)], [(0, 24), (.08, 62), (.36, 42), (.5, 74), (.75, 48), (1, 3)], (0.16, 0.31), (0.0, 0.62), seed=520, skew=.4)
stroke(end, [(470, 322), (512, 342), (800, 318), (1080, 300), (1140, 322)], [(0, 26), (.06, 76), (.35, 50), (.75, 56), (.94, 84), (1, 8)], (0.36, 0.52), (0.0, 0.6), seed=540, skew=.5)
stroke(end, [(650, 416), (690, 430), (840, 410), (946, 402)], [(0, 18), (.1, 50), (.6, 38), (.9, 44), (1, 4)], (0.56, 0.65), (0.0, 0.55), seed=560, skew=.4)
stroke(end, [(690, 516), (820, 500), (922, 494)], [(0, 16), (.12, 42), (.6, 32), (1, 4)], (0.68, 0.75), (0.0, 0.6), seed=580, skew=.4)
stroke(end, [(664, 412), (676, 500), (672, 590), (720, 624), (860, 612), (1010, 566)], [(0, 28), (.1, 60), (.35, 52), (.5, 72), (.75, 56), (1, 4)], (0.78, 0.98), (0.0, 0.64), seed=600, skew=.35)
splash(end, 690, 252, 10, 60, 2.2, 0.14, big=6)
splash(end, 918, 254, 10, 60, 2.2, 0.31, big=6)
splash(end, 1136, 316, 14, 110, 0.0, 0.52, big=7)
splash(end, 1010, 566, 16, 130, -0.4, 0.97, big=8)
end.save("end")
