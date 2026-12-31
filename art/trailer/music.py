# 트레일러 음악을 계산으로 만든다(150BPM, 한 박 0.4초, 한 마디 1.6초). 사용: python art/trailer/music.py 나올파일.wav
# 0~5 두루마리(가야금 같은 줄, 낮은 울림) · 6~7 깨어남(차오름) · 8~15 무기 · 16~19 연계 · 20~23 회피 · 24~25 숨 고르기 · 26~34 보스 · 35~ 로고
import sys, wave
import numpy as np
SR = 48000; BEAT = 0.4; BAR = 1.6; BARS = 41
rng = np.random.default_rng(3)
N = int(SR * (BARS * BAR + 2)); L = np.zeros(N); R = np.zeros(N); DL = np.zeros(N); DR = np.zeros(N) # D는 북. 다른 소리가 북에 눌리게 따로 둔다
T = lambda s: np.arange(int(SR * s)) / SR
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

def put(x, at, vol=1.0, pan=0.0, drum=False):
    i = int(round(at * SR))
    if i >= N: return
    x = x[:N - i] * vol
    a, b = (DL, DR) if drum else (L, R)
    a[i:i + len(x)] += x * np.cos((pan + 1) * np.pi / 4) * 1.414; b[i:i + len(x)] += x * np.sin((pan + 1) * np.pi / 4) * 1.414

def band(x, lo, hi):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(F / (1 + (f / hi) ** 4) * (1 - 1 / (1 + (f / max(lo, 1)) ** 4)), len(x))

noise = lambda s: rng.standard_normal(int(SR * s))
def fade(x, a=0.004, r=0.02):
    n = len(x); e = np.ones(n); i = max(1, int(a * SR)); j = max(1, int(r * SR)); e[:i] = np.linspace(0, 1, i); e[-j:] *= np.linspace(1, 0, j); return x * e

def pluck(m, s=1.4, bright=0.5): # 줄 뜯는 소리(카플러스-스트롱)
    f = hz(m); p = int(SR / f); n = int(SR * s); buf = band(noise(p / SR + 0.001)[:p], 60, 2500 + 6000 * bright); out = np.zeros(n)
    for i in range(0, n, p):
        k = min(p, n - i); out[i:i + k] = buf[:k]; buf = (buf + np.roll(buf, 1)) * 0.5 * 0.995
    t = T(s)[:n]; bend = 1 # 끝을 살짝 떤다
    return fade(out / (np.abs(out).max() + 1e-9) * np.exp(-t * 1.6), 0.001, 0.1)

def saw(f, s, voices=(-9, 0, 8), phase=None):
    t = T(s); y = np.zeros(len(t))
    for c in voices:
        ff = f * 2 ** (c / 1200); k = np.arange(1, max(2, min(40, int(15000 / ff))))
        ph = rng.random() * 6.28
        for h in k: y += np.sin(2 * np.pi * ff * h * t + ph * h) / h
    return y / len(voices) * 0.6

_c = {}
def cached(key, make):
    if key not in _c: _c[key] = make()
    return _c[key]

def guitar(m, s): # 찌그러진 기타: 근음+5도
    def make():
        x = saw(hz(m), s, (-6, 7)) + saw(hz(m + 7), s, (-7, 5)) * 0.8 + saw(hz(m + 12), s, (0,)) * 0.4
        x = np.tanh(band(x, 90, 6000) * 4.5); x = band(x, 80, 4300)
        return fade(x * np.exp(-T(s) * (0.6 if s > 0.5 else 6)), 0.003, 0.02)
    return cached(("g", m, round(s, 3)), make)

def bass(m, s):
    return cached(("b", m, round(s, 3)), lambda: fade(np.tanh(band(saw(hz(m), s, (0,)), 30, 900) * 2.2) * np.exp(-T(s) * 1.5), 0.003, 0.02))

def lead(m, s): # 노래하는 줄. 소리가 이어지다 떨린다
    t = T(s); vib = 1 + 0.006 * np.sin(2 * np.pi * 5.6 * t) * np.clip((t - 0.14) * 5, 0, 1); ph = 2 * np.pi * np.cumsum(hz(m) * vib) / SR
    y = sum(np.sin(ph * h) / h ** 0.9 for h in range(1, 12)) + 0.5 * sum(np.sin(ph * 1.005 * h) / h for h in range(1, 9))
    return fade(band(np.tanh(y * 1.1), 200, 6500) * (0.75 + 0.25 * np.exp(-t * 6)), 0.008, min(0.06, s * 0.3))

def choir(m, s, a=0.25):
    t = T(s); y = sum(saw(hz(m) * (1 + 0.003 * np.sin(2 * np.pi * (4.5 + i * 0.4) * t[0])), s, (-11 + i * 3, 9 - i * 2)) for i in range(2)); F = 0
    for f0, w, g in ((650, 130, 1), (1080, 160, 0.7), (2650, 300, 0.25)):
        X = np.fft.rfft(y); f = np.fft.rfftfreq(len(y), 1 / SR); F = F + np.fft.irfft(X * np.exp(-((f - f0) / w) ** 2 / 2), len(y)) * g
    return fade(F, a, min(0.4, s * 0.4))

kick = lambda: cached("k", lambda: np.tanh((np.sin(2 * np.pi * np.cumsum(46 + 150 * np.exp(-T(0.34) * 38)) / SR) * np.exp(-T(0.34) * 9) * 1.5 + np.pad(band(noise(0.012), 1500, 9000) * 0.5, (0, int(SR * 0.34) - int(SR * 0.012)))) * 1.4))
snare = lambda: cached("s", lambda: np.tanh((band(noise(0.24), 900, 9500) * np.exp(-T(0.24) * 17) * 0.75 + np.sin(2 * np.pi * np.cumsum(175 + 90 * np.exp(-T(0.24) * 40)) / SR) * np.exp(-T(0.24) * 20) * 0.9) * 1.5))
hat = lambda op=0: cached(("h", op), lambda: band(noise(0.3 if op else 0.06), 7000, 16000) * np.exp(-T(0.3 if op else 0.06) * (12 if op else 70)))
taiko = lambda f=62: cached(("t", f), lambda: np.tanh((np.sin(2 * np.pi * np.cumsum(f + f * 0.9 * np.exp(-T(1.1) * 26)) / SR) * np.exp(-T(1.1) * 4.6) * 1.4 + np.pad(band(noise(0.06), 100, 2200) * np.exp(-T(0.06) * 50) * 1.0, (0, int(SR * 1.1) - int(SR * 0.06)))) * 1.3))
crash = lambda: cached("c", lambda: band(noise(2.4), 3500, 15000) * np.exp(-T(2.4) * 2.2))
boom = lambda: cached("bm", lambda: np.tanh(np.sin(2 * np.pi * np.cumsum(30 + 60 * np.exp(-T(2.6) * 5)) / SR) * np.exp(-T(2.6) * 1.7) * 2) + np.pad(band(noise(0.8), 40, 900) * np.exp(-T(0.8) * 7) * 0.7, (0, int(SR * 2.6) - int(SR * 0.8))))
def riser(s): x = noise(s); t = T(s) / s; return band(x, 600, 9000) * t ** 2.6 * 0.5 + np.sin(2 * np.pi * np.cumsum(180 * 2 ** (t * 2.4)) / SR) * t ** 2.2 * 0.35
def rev(s): return (band(noise(s), 2500, 14000) * np.exp(-T(s) * 3.4))[::-1]

bar = lambda b, beat=0.0: b * BAR + beat * BEAT
# ── 두루마리: 라단조, 계면조 느낌의 가락
for i in range(6): put(choir(38, BAR * 1.15, 0.6), bar(i), 0.16 + 0.02 * i); put(choir(45, BAR * 1.15, 0.6), bar(i), 0.10 + 0.02 * i, 0.2)
for b, beat, m, v in ((0,0,62,.8),(0,2,69,.7),(0,3,67,.6),(1,0,65,.8),(1,1.5,62,.5),(1,2.5,60,.6),(2,0,57,.8),(2,2,62,.6),(2,3,65,.6),(3,0,64,.9),(3,1,65,.6),(3,2,64,.6),(3,3,60,.6),(4,0,62,.9),(4,1,65,.6),(4,2,69,.7),(4,3,72,.7),(5,0,74,.9),(5,1.5,72,.6),(5,2.5,69,.7)):
    put(pluck(m, 1.9), bar(b, beat), v * 0.55, -0.25); put(pluck(m - 12, 1.9, 0.2), bar(b, beat), v * 0.25, 0.3)
put(boom(), bar(2), 0.5); put(taiko(55), bar(2), 0.6, drum=True) # 하늘이 눈을 뜬다
for b in (3, 4, 5):
    put(taiko(58), bar(b), 0.45, drum=True)
    if b > 3: put(taiko(70), bar(b, 2.5), 0.3, drum=True); put(taiko(62), bar(b, 3), 0.35, drum=True)
# ── 깨어남: 심장 박동과 차오름, 마지막 한 박은 비운다
for b in (6, 7):
    for beat in ((0, 0.4, 2, 2.4) if b == 6 else (0, 0.4, 1, 1.4, 2, 2.4)): put(taiko(50), bar(b, beat), 0.7 if beat % 1 == 0 else 0.42, drum=True)
put(choir(50, BAR * 1.7, 1.2), bar(6), 0.3); put(choir(57, BAR * 1.7, 1.2), bar(6), 0.24)
put(riser(BAR * 1.72), bar(6), 0.42)
for i in range(12): put(pluck(74 if i % 2 else 69, 0.5, 0.8), bar(7) + i * 0.1, 0.1 + 0.02 * i, 0.4 - 0.8 * (i % 2))

CH = [38, 34, 41, 36] # 레 시♭ 파 도
def groove(b, root, hard=1.0, half=False, fill=False, last=1):
    if half: ks, ss = (0, 1.5, 2.5), (2,)
    else: ks, ss = (0, 0.75, 1.5, 2, 2.75, 3.25), (1, 3)
    for k in ks: put(kick(), bar(b, k), 0.95 * hard, drum=True)
    for s in ss: put(snare(), bar(b, s), 0.62 * hard, drum=True)
    for i in range(8): put(hat(i % 4 == 2), bar(b, i / 2), (0.16 if i % 2 == 0 else 0.1) * hard, 0.35, True)
    pat = [(0, .5), (.5, .25), (.75, .25), (1, .5), (1.5, .5), (2, .25), (2.25, .25), (2.5, .5), (3, .5), (3.5, .25), (3.75, .25)] if not half else [(0, 1.5), (1.5, 1), (2.5, 1.5)]
    for at, ln in pat:
        g = guitar(root + 12 if root < 36 else root, ln * BEAT * 0.92)
        put(g, bar(b, at), 0.17 * hard, -0.75); put(g, bar(b, at) + 0.011, 0.17 * hard, 0.75)
        put(bass(root, ln * BEAT * 0.95), bar(b, at), 0.34 * hard)
    if fill:
        for i in range(8): put(snare() if i % 2 else taiko(90 - i * 5), bar(b, 2 + i / 4), 0.3 + 0.05 * i, drum=True)
def hitall(b, beat=0.0, v=1.0): put(crash(), bar(b, beat), 0.3 * v, drum=True); put(boom(), bar(b, beat), 0.55 * v); put(taiko(55), bar(b, beat), 0.8 * v, drum=True)
def sing(b, notes, up=0, v=0.15):
    for at, ln, m in notes:
        put(lead(m + up, ln * BEAT), bar(b, at), v, 0.12); put(lead(m + up, ln * BEAT), bar(b, at) + 0.24, v * 0.28, -0.6)

M1 = [(0, .75, 74), (.75, .75, 77), (1.5, .5, 76), (2, 1, 74), (3, .5, 72), (3.5, .5, 74)]
M2 = [(0, .75, 70), (.75, .75, 74), (1.5, .5, 77), (2, 1, 79), (3, .5, 77), (3.5, .5, 76)]
M3 = [(0, 1.5, 81), (1.5, .5, 79), (2, .75, 77), (2.75, .75, 76), (3.5, .5, 72)]
M4 = [(0, .75, 76), (.75, .75, 79), (1.5, .5, 76), (2, 1.5, 72), (3.5, .5, 73)]
MEL = [M1, M2, M3, M4]
# ── 무기 여덟
for b in range(8, 16):
    groove(b, CH[b % 4], 0.92, fill=b == 15); sing(b, MEL[b % 4], 0 if b < 12 else 0, 0.10 if b < 12 else 0.135)
    if b >= 12: put(choir(CH[b % 4] + 24, BAR, 0.05), bar(b), 0.13)
hitall(8, v=1.1); hitall(12, v=0.7)
# ── 연계: 가락이 한 옥타브 위에서 겹친다
for b in range(16, 20):
    groove(b, CH[b % 4], 1.0, fill=b == 19); sing(b, MEL[b % 4], 0, 0.13); sing(b, MEL[b % 4], -12, 0.09)
    for i in range(16): put(pluck(CH[b % 4] + 36 + (0, 7, 12, 15)[i % 4], 0.3, 0.9), bar(b, i / 4), 0.13, 0.5 if i % 2 else -0.5)
hitall(16)
# ── 회피: 반으로 느려진 박자
for b in range(20, 24):
    groove(b, (38, 38, 34, 33)[b - 20], 0.95, half=True, fill=b == 23); put(choir((38, 38, 34, 33)[b - 20] + 24, BAR, 0.1), bar(b), 0.24)
    for i in range(8): put(pluck((62, 65, 69, 68)[b - 20] + (0, 12)[i % 2], 0.4, 0.7), bar(b, i / 2), 0.17, -0.4 + 0.8 * (i % 2))
hitall(20)
# ── 숨 고르기: 마왕이 나온다
for b, m in ((24, 26), (25, 25)): put(boom(), bar(b), 0.95); put(taiko(48), bar(b), 1.0, drum=True); put(choir(m + 24, BAR * 1.05, 0.15), bar(b), 0.42); put(choir(m + 31, BAR * 1.05, 0.15), bar(b), 0.3)
for beat in (2, 3): put(taiko(60), bar(24, beat), 0.5, drum=True)
for i in range(8): put(taiko(60 + i * 3), bar(25, 2 + i / 4), 0.35 + 0.06 * i, drum=True)
put(riser(BAR * 0.98), bar(25), 0.4)
# ── 보스
for b in range(26, 35):
    k = b - 26; groove(b, CH[k % 4] if k < 8 else 33, 1.08, fill=k in (3, 7)); sing(b, MEL[k % 4] if k < 8 else [(0, 1, 81), (1, 1, 80), (2, 1, 81), (3, .5, 85)], 0, 0.15); sing(b, MEL[k % 4] if k < 8 else [], -12, 0.09)
    put(choir((CH[k % 4] if k < 8 else 33) + 24, BAR, 0.04), bar(b), 0.24); put(choir((CH[k % 4] if k < 8 else 33) + 31, BAR, 0.04), bar(b), 0.18)
    for q in (0, 1.5, 2.5): put(taiko(58), bar(b, q), 0.4, drum=True)
hitall(26, v=1.2); hitall(30, v=0.9); put(rev(BAR), bar(34), 0.35)
# ── 로고: 멈췄다가 칼이 지나가는 순간 크게 친다(37마디)
put(boom(), bar(35), 1.0); put(crash(), bar(35), 0.35, drum=True); put(taiko(50), bar(35), 1.0, drum=True); put(guitar(38, 3.0), bar(35), 0.13, -0.7); put(guitar(38, 3.0), bar(35), 0.13, 0.7)
for b, beat, m in ((35, 1, 62), (35, 2, 65), (35, 3, 69), (36, 0, 74), (36, 1, 72), (36, 2, 69)): put(pluck(m, 1.8), bar(b, beat), 0.42, -0.2)
put(rev(BAR * 0.9), bar(36, 0.4), 0.3)
hitall(37, v=1.4); put(guitar(38, 5.0), bar(37), 0.2, -0.75); put(guitar(38, 5.0), bar(37) + .01, 0.2, 0.75); put(bass(26, 4.0), bar(37), 0.4)
for m, v in ((62, .3), (65, .22), (69, .24), (74, .16)): put(choir(m, BAR * 3, 0.03), bar(37), v)
for b, beat, m in ((38, 0, 62), (38, 1, 69), (38, 2, 74), (39, 0, 77), (39, 2, 74), (40, 0, 62)): put(pluck(m, 2.0), bar(b, beat), 0.34, 0.2)

# 북이 칠 때 나머지를 살짝 누르고, 방의 울림을 더한다
env = np.abs(DL) + np.abs(DR); w = int(SR * 0.09); k = np.exp(-np.arange(w * 3) / w); step = 48
e = np.maximum.reduceat(env, np.arange(0, N, step)); f = np.zeros_like(e); g = 0.0; d = np.exp(-step / SR / 0.11)
for i, v in enumerate(e): g = max(v, g * d); f[i] = g
duck = 1 - 0.42 * np.clip(np.interp(np.arange(N), np.arange(len(f)) * step, f), 0, 1.4) / 1.4
L *= duck; R *= duck
def room(x, seed):
    r = np.random.default_rng(seed); s = 2.2; ir = r.standard_normal(int(SR * s)) * np.exp(-T(s) * 3.6); ir = band(ir, 250, 6000); ir /= np.sqrt((ir ** 2).sum()); n = len(x) + len(ir)
    return np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n)[:len(x)]
wet = (L + R) / 2 + (DL + DR) * 0.16
A = L + DL + room(wet, 5) * 0.2; B = R + DR + room(wet, 9) * 0.2
def eq(x): # 저음을 덜고 가락이 있는 가운데를 살린다. 휴대폰 스피커에서도 들리게
    F = np.fft.rfft(x); f = np.maximum(np.fft.rfftfreq(len(x), 1 / SR), 1)
    return np.fft.irfft(F * 10 ** (np.interp(np.log2(f), np.log2([20, 45, 90, 180, 350, 800, 1500, 3000, 6000, 14000]), [-9, -5, -2.5, 0, 5, 6, 8, 6, 3, 1]) / 20), len(x))
m = np.stack([eq(A), eq(B)]); m = np.tanh(m / np.percentile(np.abs(m), 99.7) * 0.95) * 0.9
m[:, -int(SR * 1.5):] *= np.linspace(1, 0, int(SR * 1.5))
with wave.open(sys.argv[1], "wb") as o: o.setnchannels(2); o.setsampwidth(2); o.setframerate(SR); o.writeframes((m.T * 32767).astype("<i2").tobytes())
r = [np.sqrt((m[:, int(bar(b) * SR):int(bar(b + 1) * SR)] ** 2).mean()) for b in range(BARS)]
print("길이 %.1f초" % (m.shape[1] / SR), "마디 크기", " ".join("%.2f" % v for v in r))
