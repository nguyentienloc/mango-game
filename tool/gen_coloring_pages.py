"""Writes content/packs/coloring.json: the coloring game's ten pictures as fillable regions.

Usage: python3 tool/gen_coloring_pages.py content/packs/coloring.json

Coordinates are in the unit box (y down). Regions are painted in list order, so a later
region covers an earlier one and wins a tap where they overlap. Bump "version" here and
in content/manifest.json when the pictures change.
"""
import json, math, sys

def R(v):
    return round(v, 3)

def pt(x, y):
    return [R(x), R(y)]

def circle(cx, cy, r):
    return {"ellipse": [R(cx), R(cy), R(r), R(r)]}

def ell(cx, cy, rx, ry):
    return {"ellipse": [R(cx), R(cy), R(rx), R(ry)]}

def rect(x, y, w, h, r=0):
    v = [R(x), R(y), R(w), R(h)]
    if r:
        v.append(R(r))
    return {"rect": v}

def poly(pts, smooth=False):
    d = {"poly": [pt(x, y) for x, y in pts]}
    if smooth:
        d["smooth"] = True
    return d

def rot_ellipse(cx, cy, rx, ry, ang_deg, n=28):
    a = math.radians(ang_deg)
    pts = []
    for i in range(n):
        t = 2 * math.pi * i / n
        x, y = rx * math.cos(t), ry * math.sin(t)
        pts.append((cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)))
    return poly(pts)

def star(cx, cy, R1, r1, n=5, rot=-90):
    pts = []
    for i in range(2 * n):
        rr = R1 if i % 2 == 0 else r1
        a = math.radians(rot + 180 * i / n)
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return poly(pts)

def snowflake(cx, cy, R1, r1):
    return star(cx, cy, R1, r1, n=6, rot=-90)

def arch(x, y, w, h, n=12):
    # Rectangle with a semicircular top; (x, y) top-left of the bounding box.
    r = w / 2
    pts = [(x, y + h), (x, y + r)]
    for i in range(n + 1):
        a = math.pi + math.pi * i / n
        pts.append((x + r + r * math.cos(a), y + r + r * math.sin(a)))
    pts.append((x + w, y + h))
    return poly(pts)

def line(*pts):
    return [{"line": [pt(x, y) for x, y in pts]}]

def arc(cx, cy, rx, ry, start, sweep):
    return [{"arc": [R(cx), R(cy), R(rx), R(ry), start, sweep]}]

def region(id, vi, en, *shapes):
    return {"id": id, "vi": vi, "en": en, "shapes": list(shapes)}

def mirror(pts, axis=0.5):
    return [(2 * axis - x, y) for x, y in pts]

pages = []

# 1. Snowman ---------------------------------------------------------------
arm_l = [(0.30, 0.62), (0.10, 0.48), (0.08, 0.42), (0.13, 0.43), (0.15, 0.47), (0.33, 0.58)]
pages.append({
    "id": "snowman", "vi": "Người tuyết", "en": "Snowman",
    "regions": [
        region("ground", "mặt tuyết", "Snow", poly([(0, 0.88), (0.25, 0.86), (0.5, 0.875), (0.75, 0.86), (1, 0.88), (1, 1), (0, 1)])),
        region("arms", "cánh tay", "Arms", poly(arm_l), poly(mirror(arm_l))),
        region("body", "thân", "Body", ell(0.5, 0.70, 0.25, 0.21)),
        region("head", "cái đầu", "Head", ell(0.5, 0.36, 0.17, 0.16)),
        region("scarf", "cái khăn", "Scarf",
               poly([(0.32, 0.47), (0.5, 0.52), (0.68, 0.47), (0.69, 0.53), (0.5, 0.585), (0.31, 0.53)], smooth=False),
               poly([(0.56, 0.54), (0.66, 0.52), (0.70, 0.68), (0.60, 0.69)])),
        region("hat", "cái mũ", "Hat", rect(0.30, 0.20, 0.40, 0.055, 0.02), rect(0.37, 0.04, 0.26, 0.17, 0.015)),
        region("hatband", "dải mũ", "Hat band", rect(0.37, 0.155, 0.26, 0.05)),
        region("nose", "cái mũi", "Nose", poly([(0.50, 0.36), (0.66, 0.395), (0.50, 0.415)])),
        region("eyes", "đôi mắt", "Eyes", circle(0.44, 0.31, 0.03), circle(0.56, 0.31, 0.03)),
        region("buttons", "cúc áo", "Buttons", circle(0.5, 0.64, 0.032), circle(0.5, 0.735, 0.032), circle(0.5, 0.83, 0.032)),
    ],
    "lines": [arc(0.5, 0.40, 0.09, 0.06, 20, 140)],
})

# 2. Christmas tree --------------------------------------------------------
pages.append({
    "id": "christmas_tree", "vi": "Cây thông", "en": "Christmas tree",
    "regions": [
        region("trunk", "thân cây", "Trunk", rect(0.44, 0.74, 0.12, 0.10)),
        region("pot", "chậu cây", "Pot", poly([(0.32, 0.82), (0.68, 0.82), (0.63, 0.96), (0.37, 0.96)])),
        region("tree", "cây thông", "Tree",
               poly([(0.5, 0.42), (0.86, 0.77), (0.14, 0.77)]),
               poly([(0.5, 0.27), (0.78, 0.56), (0.22, 0.56)]),
               poly([(0.5, 0.13), (0.70, 0.36), (0.30, 0.36)])),
        region("star", "ngôi sao", "Star", star(0.5, 0.11, 0.095, 0.042)),
        region("balls", "quả châu", "Balls", circle(0.40, 0.33, 0.032), circle(0.58, 0.48, 0.035), circle(0.36, 0.53, 0.035),
               circle(0.66, 0.70, 0.038), circle(0.30, 0.71, 0.038), circle(0.50, 0.64, 0.035)),
        region("gift", "hộp quà", "Gift", rect(0.72, 0.84, 0.20, 0.13, 0.01)),
        region("ribbon", "ruy băng", "Ribbon", rect(0.80, 0.84, 0.04, 0.13)),
    ],
})

# 3. Gift box --------------------------------------------------------------
loop_l = [(0.49, 0.29), (0.38, 0.13), (0.26, 0.12), (0.24, 0.22), (0.33, 0.29)]
pages.append({
    "id": "gift", "vi": "Hộp quà", "en": "Gift",
    "regions": [
        region("box", "hộp quà", "Box", rect(0.18, 0.42, 0.64, 0.48, 0.02)),
        region("dots", "chấm bi", "Dots", circle(0.28, 0.54, 0.04), circle(0.32, 0.77, 0.04), circle(0.70, 0.52, 0.04),
               circle(0.68, 0.76, 0.04)),
        region("lid", "nắp hộp", "Lid", rect(0.13, 0.29, 0.74, 0.15, 0.02)),
        region("ribbon", "ruy băng", "Ribbon", rect(0.44, 0.29, 0.12, 0.15), rect(0.44, 0.44, 0.12, 0.46)),
        region("bow", "cái nơ", "Bow", poly(loop_l, smooth=True), poly(mirror(loop_l), smooth=True)),
        region("knot", "nút nơ", "Knot", ell(0.5, 0.27, 0.065, 0.05)),
    ],
})

# 4. Castle ---------------------------------------------------------------
def crenel(x, y, w, h, teeth):
    # Wall with crenellations on top; (x, y) top of the teeth.
    tw = w / (2 * teeth - 1)
    pts = [(x, y + h)]
    for i in range(2 * teeth - 1):
        top = y if i % 2 == 0 else y + 0.035
        pts += [(x + i * tw, top), (x + (i + 1) * tw, top)]
    pts.append((x + w, y + h))
    return poly(pts)

pages.append({
    "id": "castle", "vi": "Lâu đài", "en": "Castle",
    "regions": [
        region("hill", "ngọn đồi", "Hill", poly([(0, 0.86), (0.3, 0.82), (0.7, 0.82), (1, 0.86), (1, 1), (0, 1)])),
        region("middle", "tháp giữa", "Middle tower", rect(0.39, 0.30, 0.22, 0.30)),
        region("wall", "bức tường", "Wall", crenel(0.22, 0.46, 0.56, 0.40, 5)),
        region("towers", "tòa tháp", "Towers", crenel(0.08, 0.38, 0.18, 0.48, 3), crenel(0.74, 0.38, 0.18, 0.48, 3)),
        region("roofs", "mái nhọn", "Roofs", poly([(0.06, 0.38), (0.17, 0.17), (0.28, 0.38)]),
               poly([(0.72, 0.38), (0.83, 0.17), (0.94, 0.38)]), poly([(0.37, 0.30), (0.5, 0.08), (0.63, 0.30)])),
        region("flags", "lá cờ", "Flags", poly([(0.17, 0.06), (0.25, 0.09), (0.17, 0.12)]),
               poly([(0.83, 0.06), (0.91, 0.09), (0.83, 0.12)]), poly([(0.5, 0.0), (0.58, 0.03), (0.5, 0.06)])),
        region("gate", "cánh cổng", "Gate", arch(0.42, 0.64, 0.16, 0.22)),
        region("windows", "cửa sổ", "Windows", arch(0.13, 0.50, 0.08, 0.12), arch(0.79, 0.50, 0.08, 0.12),
               arch(0.46, 0.38, 0.08, 0.12), arch(0.29, 0.58, 0.07, 0.10), arch(0.64, 0.58, 0.07, 0.10)),
    ],
    "lines": [line((0.17, 0.17), (0.17, 0.06)), line((0.83, 0.17), (0.83, 0.06)), line((0.5, 0.08), (0.5, 0.005))],
})

# 5. Santa ----------------------------------------------------------------
pages.append({
    "id": "santa", "vi": "Ông già Noel", "en": "Santa",
    "regions": [
        region("boots", "đôi ủng", "Boots", rect(0.28, 0.86, 0.19, 0.11, 0.04), rect(0.53, 0.86, 0.19, 0.11, 0.04)),
        region("coat", "áo khoác", "Coat",
               poly([(0.36, 0.46), (0.64, 0.46), (0.76, 0.62), (0.80, 0.89), (0.20, 0.89), (0.24, 0.62)])),
        region("mittens", "đôi găng tay", "Mittens", circle(0.20, 0.70, 0.065), circle(0.80, 0.70, 0.065)),
        region("belt", "thắt lưng", "Belt", rect(0.22, 0.70, 0.56, 0.07)),
        region("buckle", "khóa thắt lưng", "Buckle", rect(0.44, 0.685, 0.12, 0.10, 0.01)),
        region("beard", "bộ râu", "Beard", poly([(0.30, 0.33), (0.70, 0.33), (0.72, 0.47), (0.62, 0.59), (0.5, 0.63), (0.38, 0.59), (0.28, 0.47)], smooth=True)),
        region("face", "khuôn mặt", "Face", ell(0.5, 0.33, 0.14, 0.10)),
        region("hat", "cái mũ", "Hat", poly([(0.33, 0.25), (0.45, 0.08), (0.60, 0.05), (0.76, 0.13), (0.67, 0.25)])),
        region("pompom", "quả bông", "Pompom", circle(0.79, 0.15, 0.055)),
        region("brim", "vành mũ", "Hat brim", rect(0.30, 0.22, 0.40, 0.07, 0.035)),
        region("nose", "cái mũi", "Nose", circle(0.5, 0.36, 0.035)),
    ],
    "lines": [arc(0.44, 0.335, 0.025, 0.02, 200, 140), arc(0.56, 0.335, 0.025, 0.02, 200, 140), arc(0.5, 0.46, 0.06, 0.03, 20, 140),
              line((0.5, 0.62), (0.5, 0.685)), line((0.5, 0.785), (0.5, 0.89))],
})

# 6. Reindeer -------------------------------------------------------------
antler_l = [(0.40, 0.25), (0.33, 0.13), (0.25, 0.11), (0.24, 0.04), (0.20, 0.04), (0.20, 0.12), (0.14, 0.14),
            (0.12, 0.08), (0.08, 0.09), (0.11, 0.18), (0.27, 0.19), (0.34, 0.28)]
ear_l = [(0.30, 0.33), (0.13, 0.27), (0.11, 0.33), (0.26, 0.40)]
pages.append({
    "id": "reindeer", "vi": "Tuần lộc", "en": "Reindeer",
    "regions": [
        region("neck", "cái cổ", "Neck", rect(0.37, 0.70, 0.26, 0.28)),
        region("antlers", "đôi gạc", "Antlers", poly(antler_l), poly(mirror(antler_l))),
        region("ears", "đôi tai", "Ears", poly(ear_l, smooth=True), poly(mirror(ear_l), smooth=True)),
        region("head", "cái đầu", "Head", poly([(0.5, 0.20), (0.69, 0.25), (0.73, 0.40), (0.66, 0.58), (0.62, 0.74), (0.5, 0.80), (0.38, 0.74), (0.34, 0.58), (0.27, 0.40), (0.31, 0.25)], smooth=True)),
        region("muzzle", "cái mõm", "Muzzle", ell(0.5, 0.67, 0.13, 0.10)),
        region("nose", "cái mũi", "Nose", ell(0.5, 0.60, 0.07, 0.05)),
        region("eyes", "đôi mắt", "Eyes", ell(0.42, 0.42, 0.035, 0.045), ell(0.58, 0.42, 0.035, 0.045)),
        region("collar", "vòng cổ", "Collar", rect(0.34, 0.84, 0.32, 0.06, 0.03)),
        region("bell", "cái chuông", "Bell", poly([(0.45, 0.96), (0.46, 0.91), (0.5, 0.88), (0.54, 0.91), (0.55, 0.96)], smooth=False), circle(0.5, 0.975, 0.02)),
    ],
    "lines": [arc(0.5, 0.71, 0.05, 0.03, 20, 140)],
})

# 7. Cat ------------------------------------------------------------------
tail = [(0.70, 0.86), (0.85, 0.80), (0.90, 0.62), (0.86, 0.48), (0.80, 0.50), (0.84, 0.63), (0.80, 0.76), (0.68, 0.80)]
ear_c = [(0.30, 0.30), (0.29, 0.08), (0.46, 0.22)]
pages.append({
    "id": "cat", "vi": "Con mèo", "en": "Cat",
    "regions": [
        region("tail", "cái đuôi", "Tail", poly(tail, smooth=True)),
        region("body", "thân mèo", "Body", poly([(0.5, 0.48), (0.68, 0.56), (0.75, 0.75), (0.72, 0.92), (0.28, 0.92), (0.25, 0.75), (0.32, 0.56)], smooth=True)),
        region("ears", "đôi tai", "Ears", poly(ear_c), poly(mirror(ear_c))),
        region("head", "cái đầu", "Head", ell(0.5, 0.34, 0.22, 0.17)),
        region("eyes", "đôi mắt", "Eyes", ell(0.41, 0.32, 0.04, 0.05), ell(0.59, 0.32, 0.04, 0.05)),
        region("nose", "cái mũi", "Nose", poly([(0.445, 0.38), (0.555, 0.38), (0.5, 0.44)])),
        region("bow", "cái nơ", "Bow", poly([(0.5, 0.53), (0.38, 0.48), (0.38, 0.58)]), poly([(0.5, 0.53), (0.62, 0.48), (0.62, 0.58)]),
               circle(0.5, 0.53, 0.03)),
        region("paws", "bàn chân", "Paws", ell(0.39, 0.92, 0.08, 0.045), ell(0.61, 0.92, 0.08, 0.045)),
    ],
    "lines": [arc(0.47, 0.44, 0.03, 0.025, 0, 150), arc(0.53, 0.44, 0.03, 0.025, 30, 150),
              line((0.36, 0.40), (0.20, 0.37)), line((0.36, 0.43), (0.20, 0.45)),
              line((0.64, 0.40), (0.80, 0.37)), line((0.64, 0.43), (0.80, 0.45))],
})

# 8. Flower ---------------------------------------------------------------
leaf_l = [(0.48, 0.66), (0.38, 0.58), (0.26, 0.58), (0.33, 0.66), (0.42, 0.69)]
petals = [rot_ellipse(0.5 + 0.13 * math.cos(math.radians(a)), 0.30 + 0.13 * math.sin(math.radians(a)), 0.10, 0.055, a)
          for a in range(0, 360, 45)]
pages.append({
    "id": "flower", "vi": "Bông hoa", "en": "Flower",
    "regions": [
        region("rays", "tia nắng", "Sun rays", *[poly([(0.14 + 0.07 * math.cos(math.radians(a - 16)), 0.14 + 0.07 * math.sin(math.radians(a - 16))),
                                                    (0.14 + 0.125 * math.cos(math.radians(a)), 0.14 + 0.125 * math.sin(math.radians(a))),
                                                    (0.14 + 0.07 * math.cos(math.radians(a + 16)), 0.14 + 0.07 * math.sin(math.radians(a + 16)))])
                                              for a in range(0, 360, 45)]),
        region("sun", "ông mặt trời", "Sun", circle(0.14, 0.14, 0.075)),
        region("stem", "cành hoa", "Stem", rect(0.475, 0.38, 0.05, 0.40)),
        region("leaves", "chiếc lá", "Leaves", poly(leaf_l, smooth=True), poly(mirror([(x, y - 0.06) for x, y in leaf_l]), smooth=True)),
        region("petals", "cánh hoa", "Petals", *petals),
        region("center", "nhụy hoa", "Center", circle(0.5, 0.30, 0.075)),
        region("pot", "chậu hoa", "Pot", poly([(0.30, 0.80), (0.70, 0.80), (0.64, 0.97), (0.36, 0.97)])),
        region("rim", "miệng chậu", "Pot rim", rect(0.26, 0.75, 0.48, 0.07, 0.02)),
    ],
})

# 9. House ----------------------------------------------------------------
pages.append({
    "id": "house", "vi": "Ngôi nhà", "en": "House",
    "regions": [
        region("grass", "bãi cỏ", "Grass", poly([(0, 0.88), (0.5, 0.86), (1, 0.88), (1, 1), (0, 1)])),
        region("smoke", "làn khói", "Smoke", circle(0.74, 0.12, 0.04), circle(0.80, 0.06, 0.045)),
        region("chimney", "ống khói", "Chimney", rect(0.66, 0.16, 0.10, 0.20)),
        region("wall", "bức tường", "Wall", rect(0.18, 0.48, 0.64, 0.40)),
        region("roof", "mái nhà", "Roof", poly([(0.10, 0.50), (0.5, 0.17), (0.90, 0.50)])),
        region("door", "cánh cửa", "Door", rect(0.42, 0.64, 0.16, 0.24, 0.02)),
        region("knob", "tay nắm cửa", "Doorknob", circle(0.53, 0.77, 0.03)),
        region("windows", "cửa sổ", "Windows", rect(0.23, 0.56, 0.14, 0.13, 0.01), rect(0.63, 0.56, 0.14, 0.13, 0.01)),
        region("roof_window", "cửa sổ tròn", "Round window", circle(0.5, 0.38, 0.06)),
    ],
    "lines": [line((0.30, 0.56), (0.30, 0.69)), line((0.23, 0.625), (0.37, 0.625)),
              line((0.70, 0.56), (0.70, 0.69)), line((0.63, 0.625), (0.77, 0.625))],
})

# 10. Elsa ----------------------------------------------------------------
arm_e = [(0.38, 0.47), (0.27, 0.62), (0.28, 0.66), (0.33, 0.65), (0.41, 0.53)]
pages.append({
    "id": "elsa", "vi": "Elsa", "en": "Elsa",
    "regions": [
        region("cape", "áo choàng", "Cape", poly([(0.40, 0.42), (0.60, 0.42), (0.86, 0.97), (0.14, 0.97)], smooth=False)),
        region("hair", "mái tóc", "Hair", poly([(0.5, 0.10), (0.66, 0.15), (0.70, 0.30), (0.68, 0.45), (0.32, 0.45), (0.30, 0.30), (0.34, 0.15)], smooth=True)),
        region("arms", "cánh tay", "Arms", poly(arm_e), poly(mirror(arm_e))),
        region("dress", "chiếc váy", "Dress", poly([(0.42, 0.42), (0.58, 0.42), (0.60, 0.56), (0.74, 0.94), (0.26, 0.94), (0.40, 0.56)])),
        region("face", "khuôn mặt", "Face", ell(0.5, 0.29, 0.10, 0.11)),
        region("braid", "bím tóc", "Braid", poly([(0.58, 0.32), (0.62, 0.40), (0.60, 0.50), (0.62, 0.58), (0.58, 0.60), (0.55, 0.50), (0.56, 0.40)], smooth=True)),
        region("crown", "vương miện", "Crown", poly([(0.42, 0.16), (0.42, 0.10), (0.46, 0.13), (0.5, 0.07), (0.54, 0.13), (0.58, 0.10), (0.58, 0.16)])),
        region("belt", "thắt lưng", "Belt", rect(0.39, 0.54, 0.22, 0.04, 0.01)),
        region("snowflakes", "bông tuyết", "Snowflakes", snowflake(0.14, 0.24, 0.07, 0.03), snowflake(0.86, 0.30, 0.07, 0.03),
               snowflake(0.16, 0.80, 0.055, 0.024), snowflake(0.86, 0.78, 0.055, 0.024)),
    ],
    "lines": [arc(0.46, 0.28, 0.018, 0.018, 200, 140), arc(0.54, 0.28, 0.018, 0.018, 200, 140), arc(0.5, 0.32, 0.035, 0.025, 20, 140)],
})

out = {"id": "coloring", "version": 1, "items": pages}
# One region per line keeps diffs readable.
text = json.dumps(out, ensure_ascii=False, indent=None, separators=(", ", ": "))
text = text.replace('{"id": "', '\n    {"id": "')
text = "\n".join(l.rstrip() for l in text.strip().split("\n"))
open(sys.argv[1], "w").write(text + "\n")
