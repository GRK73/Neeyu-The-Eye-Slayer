# 웹에는 PC 글꼴이 없으니, 게임에 나오는 글자만 추린 Noto 글꼴(SIL Open Font License 1.1)을 game/fonts에 만든다.
# 사용(프로젝트 맨 위 폴더에서): python web/font_subset.py    새 글자를 쓴 뒤에는 다시 돌린다(web/build.py가 알아서 부른다)
import glob, os, re, struct
FONTS = "C:/Windows/Fonts"
KEEP = {"OS/2", "avar", "cmap", "fvar", "gvar", "glyf", "head", "hhea", "hmtx", "HVAR", "loca", "maxp", "name", "post", "STAT"}


def used(files):
    text = "".join(open(f, encoding="utf-8").read() for f in files)
    return {ord(c) for c in text if ord(c) > 32} | set(range(32, 127)) | {0xA0}


def common():
    """자주 쓰는 한글 2,350자(KS X 1001). 나중에 글귀를 고쳐도 빠지는 글자가 거의 없다"""
    return {ord(bytes([a, b]).decode("euc-kr")) for a in range(0xB0, 0xC9) for b in range(0xA1, 0xFF)}


def cmap_of(b, o):
    best = {}
    for i in range(struct.unpack_from(">H", b, o + 2)[0]):
        p, e, at = struct.unpack_from(">HHI", b, o + 4 + 8 * i)
        if struct.unpack_from(">H", b, o + at)[0] == 12:
            for g in range(struct.unpack_from(">I", b, o + at + 12)[0]):
                a, z, gid = struct.unpack_from(">III", b, o + at + 16 + 12 * g)
                for c in range(a, z + 1):
                    best[c] = gid + c - a
    return best


def subset(src, dst, chars):
    b = open(src, "rb").read()
    tables = {b[12 + 16 * i:16 + 16 * i].decode(): struct.unpack_from(">II", b, 20 + 16 * i) for i in range(struct.unpack_from(">H", b, 4)[0])}
    raw = {k: b[o:o + n] for k, (o, n) in tables.items() if k in KEEP}
    count = struct.unpack_from(">H", raw["maxp"], 4)[0]
    wide = struct.unpack_from(">h", raw["head"], 50)[0]
    loca = [v * (1 if wide else 2) for v in struct.unpack(">%d%s" % (count + 1, "I" if wide else "H"), raw["loca"][:(count + 1) * (4 if wide else 2)])]
    table = {c: g for c, g in cmap_of(b, tables["cmap"][0]).items() if c in chars}
    glyphs, todo = {0}, list(table.values())
    while todo: # 다른 글리프를 모아 만든 것은 그 조각도 남긴다
        g = todo.pop()
        if g in glyphs:
            continue
        glyphs.add(g)
        d = raw["glyf"][loca[g]:loca[g + 1]]
        if len(d) > 10 and struct.unpack_from(">h", d)[0] < 0:
            at = 10
            while True:
                flag, part = struct.unpack_from(">HH", d, at)
                todo.append(part)
                at += 4 + (4 if flag & 1 else 2) + (2 if flag & 8 else 4 if flag & 0x40 else 8 if flag & 0x80 else 0)
                if not flag & 0x20:
                    break
    out, offs = bytearray(), []
    for g in range(count):
        offs.append(len(out))
        if g in glyphs:
            out += raw["glyf"][loca[g]:loca[g + 1]]
            out += b"\0" * (-len(out) % 4)
    raw["glyf"], raw["loca"] = bytes(out), struct.pack(">%dI" % (count + 1), *offs, len(out))
    raw["head"] = raw["head"][:50] + struct.pack(">h", 1) + raw["head"][52:]
    gv = raw["gvar"] # 굵기 변화도 남긴 글리프 것만
    shared_n, shared_at, n, flags, data_at = struct.unpack_from(">HIHHI", gv, 6)
    axes = struct.unpack_from(">H", gv, 4)[0]
    at = [v * (1 if flags & 1 else 2) for v in struct.unpack_from(">%d%s" % (n + 1, "I" if flags & 1 else "H"), gv, 20)]
    data, offs = bytearray(), []
    for g in range(n):
        offs.append(len(data))
        if g in glyphs:
            data += gv[data_at + at[g]:data_at + at[g + 1]]
            data += b"\0" * (-len(data) % 4)
    shared = gv[shared_at:shared_at + shared_n * axes * 2]
    head = 20 + 4 * (n + 1)
    raw["gvar"] = gv[:8] + struct.pack(">IHHI", head, n, flags | 1, head + len(shared)) + struct.pack(">%dI" % (n + 1), *offs, len(data)) + shared + bytes(data)
    runs = []
    for c in sorted(table):
        if runs and c == runs[-1][1] + 1 and table[c] == runs[-1][2] + c - runs[-1][0]:
            runs[-1][1] = c
        else:
            runs.append([c, c, table[c]])
    raw["cmap"] = struct.pack(">HHHHI", 0, 1, 3, 10, 12) + struct.pack(">HHIII", 12, 0, 16 + 12 * len(runs), 0, len(runs)) + b"".join(struct.pack(">III", *r) for r in runs)
    raw["head"] = raw["head"][:8] + b"\0\0\0\0" + raw["head"][12:]
    names = sorted(raw)
    k = 1
    while k * 2 <= len(names):
        k *= 2
    file = bytearray(struct.pack(">IHHHH", 0x10000, len(names), k * 16, k.bit_length() - 1, len(names) * 16 - k * 16))
    body, where = bytearray(), 12 + 16 * len(names)
    add = lambda d: sum(struct.unpack(">%dI" % ((len(d) + 3) // 4), d + b"\0" * (-len(d) % 4))) & 0xFFFFFFFF
    for t in names:
        file += t.encode() + struct.pack(">III", add(raw[t]), where + len(body), len(raw[t]))
        body += raw[t] + b"\0" * (-len(raw[t]) % 4)
    file += body
    spot = where + sum(len(raw[t]) + (-len(raw[t]) % 4) for t in names[:names.index("head")]) + 8
    file[spot:spot + 4] = struct.pack(">I", (0xB1B0AFBA - add(bytes(file))) & 0xFFFFFFFF)
    open(dst, "wb").write(file)
    lost = sorted(c for c in chars if c not in table and c > 126)
    print("%s 글자 %d · %.1fMB%s" % (os.path.basename(dst), len(table), len(file) / 1e6, " · 글꼴에 없는 글자 " + " ".join("%s(%x)" % (chr(c), c) for c in lost) if lost else ""))


if __name__ == "__main__":
    code = [f for f in glob.glob("game/**/*.gd", recursive=True) if not re.search(r"[\\/](test|tools)[\\/]", f)]
    os.makedirs("game/fonts", exist_ok=True)
    # 주석에만 있는 글자는 상관없지만 따로 가리지 않는다
    subset(FONTS + "/NotoSansKR-VF.ttf", "game/fonts/sans.ttf", used(code) | common())
    subset(FONTS + "/NotoSerifKR-VF.ttf", "game/fonts/serif.ttf", used([f for f in code if "story" in f]))
