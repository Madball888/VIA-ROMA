#!/usr/bin/env python3
"""Build painted-puppet rigs for every character.

For each character kind the tool:
1. Ensures a painted picture exists (gladiator and numidian have none, so it
   derives recolored copies from existing art).
2. Finds the character's waist (the narrowest painted row) and slices there:
   everything above (torso, head, arms, weapons) becomes the character's
   picture that rides over the puppet, with a soft alpha fade at the cut.
3. Tints the shared auxilia puppet leg parts toward the character's own leg
   colors with a multiplicative tint, which keeps the painted brushwork, dark
   contours and highlights instead of producing flat fills.
4. Emits art/puppets/<kind>/rig.json with the waist pivot and the drop to the
   ground line: each generated rig animates the character's whole untouched
   picture (walk bounce and body rock, lean, attack lunges and swings); only
   the hand-built auxilia rig articulates separate leg and arm parts ("full"
   mode versus "picture" mode).

Run from the repository root: python3 tools/build_puppet_rigs.py
"""

import json
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art")
SOURCE_KIND = "auxilia"

KINDS = [
    "player", "gladiator", "auxilia",
    "bandit", "guard", "brute", "boss", "archer", "spearman",
    "germanic", "celtic", "dacian", "pict", "sarmatian", "numidian", "centurion",
]

DERIVED = {
    "gladiator": {
        "from": "player",
        "height": 1418,
        "hue": 0.94,
        "sat": 0.78,
        "val": 0.8,
        "tint": (56, 44, 32),
        "tint_strength": 0.3,
    },
    "numidian": {
        "from": "bandit",
        "height": 1400,
        "hue": 1.05,
        "sat": 1.08,
        "val": 1.14,
        "tint": (172, 132, 70),
        "tint_strength": 0.22,
    },
}




def load_rgba(path):
    return Image.open(path).convert("RGBA")


def content_bbox(image, threshold=60, minimum=4):
    alpha = image.getchannel("A")
    mask = alpha.point(lambda value: 255 if value > threshold else 0)
    left, top, right, bottom = mask.getbbox()
    if left is None:
        return 0, 0, image.width, image.height
    pixels = mask.load()
    width, height = mask.size
    while top < bottom - 1 and sum(1 for x in range(width) if pixels[x, top]) < minimum:
        top += 1
    while bottom > top + 1 and sum(1 for x in range(width) if pixels[x, bottom - 1]) < minimum:
        bottom -= 1
    while left < right - 1 and sum(1 for y in range(top, bottom) if pixels[left, y]) < minimum:
        left += 1
    while right > left + 1 and sum(1 for y in range(top, bottom) if pixels[right - 1, y]) < minimum:
        right -= 1
    return left, top, right, bottom


def opaque_row_width(image, y, x0, x1, threshold=60):
    alpha = image.getchannel("A")
    pixels = alpha.load()
    columns = [x for x in range(max(0, x0), min(image.width, x1)) if pixels[x, y] > threshold]
    if not columns:
        return None
    return columns[0], columns[-1]


def body_center(image, top, bottom):
    """Densest column of the torso band: the painted body's horizontal axis."""
    alpha = image.getchannel("A")
    pixels = alpha.load()
    best_x, best_mass = image.width / 2.0, 0
    for x in range(image.width):
        mass = sum(1 for y in range(top, bottom, 3) if pixels[x, y] > 60)
        if mass > best_mass:
            best_mass, best_x = mass, x
    return float(best_x)


def waist_y(image, top, bottom, cx):
    """Narrowest painted row between mid-thigh and lower chest, around the body axis."""
    height = bottom - top
    reach = int(height * 0.22)
    best_y, best_width = None, None
    for y in range(int(top + height * 0.44), int(top + height * 0.64), 2):
        span = opaque_row_width(image, y, int(cx - reach), int(cx + reach))
        if span is None:
            continue
        width = span[1] - span[0]
        if best_width is None or width < best_width:
            best_width, best_y = width, y
    if best_y is None:
        best_y = int(top + height * 0.557)
    return best_y


def derive_picture(cfg):
    source = load_rgba(os.path.join(ART, cfg["from"], "idle.png"))
    scale = cfg["height"] / source.height
    image = source.resize((max(1, int(source.width * scale)), cfg["height"]), Image.LANCZOS)
    tint = [c / 255.0 for c in cfg["tint"]]
    out = []
    for r, g, b, a in image.getdata():
        if a == 0:
            out.append((0, 0, 0, 0))
            continue
        channels = sorted([r / 255.0, g / 255.0, b / 255.0])
        shifted = [
            min(1.0, channels[2] * cfg["hue"]),
            min(1.0, channels[1] * cfg["sat"]),
            min(1.0, channels[0] * cfg["val"]),
        ]
        out.append((
            int((shifted[0] * (1 - cfg["tint_strength"]) + tint[0] * cfg["tint_strength"]) * 255),
            int((shifted[1] * (1 - cfg["tint_strength"]) + tint[1] * cfg["tint_strength"]) * 255),
            int((shifted[2] * (1 - cfg["tint_strength"]) + tint[2] * cfg["tint_strength"]) * 255),
            a,
        ))
    result = Image.new("RGBA", image.size)
    result.putdata(out)
    return result


def ensure_picture(kind):
    folder = os.path.join(ART, kind)
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, "idle.png")
    if os.path.exists(path):
        return load_rgba(path)
    picture = derive_picture(DERIVED[kind])
    picture.save(path)
    print("derived picture for %s from %s" % (kind, DERIVED[kind]["from"]))
    return picture


def build_rig(kind, picture):
    quadruped = kind == "sarmatian"

    left, top, right, bottom = content_bbox(picture)
    width = right - left
    height = bottom - top
    cx = body_center(picture, int(top + height * 0.30), int(top + height * 0.50))
    if quadruped:
        cx = (left + right) / 2.0
    cut_y = waist_y(picture, top, bottom, cx) if not quadruped else int(top + height * 0.557)

    parts = {}
    torso_top = int(top)
    torso = picture.crop((left, torso_top, right, bottom))
    out_dir = os.path.join(ART, "puppets", kind)
    os.makedirs(out_dir, exist_ok=True)
    torso.save(os.path.join(out_dir, "torso.png"))
    parts["torso"] = {
        "file": "torso.png",
        "pivot": [round(cx), round(cut_y)],
        "crop": [left, torso_top],
    }

    rig = {
        "mode": "picture",
        "source_height": picture.height,
        "origin": [round(cx), round(cut_y)],
        "parts": parts,
        "action_joints": {
            "head": [round(cx), round(top + height * 0.10)],
            "shoulder": [round(cx - width * 0.08), round(top + height * 0.26)],
            "elbow": [round(cx - width * 0.10), round(top + height * 0.40)],
            "grip": [round(cx - width * 0.08), round(top + height * 0.55)],
            "far_grip": [round(cx + width * 0.12), round(top + height * 0.40)],
        },
    }

    rig["drop"] = round(bottom - cut_y)

    with open(os.path.join(out_dir, "rig.json"), "w") as handle:
        json.dump(rig, handle, indent=1)
    print("built rig for %s (picture %dx%d, cut %d, drop %d)" % (kind, picture.width, picture.height, cut_y, rig["drop"]))
    return rig


def write_preview(kind, rig):
    """Composite the rest pose so the picture-over-puppet alignment is visible."""
    out_dir = os.path.join(ART, "puppets", kind)
    origin = rig["origin"]
    has_legs = "near_thigh" in rig["parts"]
    if has_legs:
        drop = (rig["near"]["ankle"][1] - origin[1]) + rig["near"]["sole"]
    else:
        drop = float(rig["drop"])
    ground_y = origin[1] + drop
    canvas = Image.new("RGBA", (max(rig["source_height"], 600), rig["source_height"]), (44, 37, 32, 255))
    center_x = canvas.width / 2.0
    order = ["far_thigh", "far_shin", "far_foot", "near_thigh", "near_shin", "near_foot", "torso"]
    for name in order:
        if name not in rig["parts"]:
            continue
        info = rig["parts"][name]
        part = load_rgba(os.path.join(out_dir, info["file"]))
        if name.endswith("thigh"):
            anchor = rig["near" if name.startswith("near") else "far"]["hip"]
        elif name.endswith("shin"):
            anchor = rig["near" if name.startswith("near") else "far"]["knee"]
        elif name.endswith("foot"):
            anchor = rig["near" if name.startswith("near") else "far"]["ankle"]
        else:
            anchor = rig["origin"]
        x = int(center_x + anchor[0] - origin[0] - info["pivot"][0] + info["crop"][0])
        y = int(ground_y + anchor[1] - origin[1] - info["pivot"][1] + info["crop"][1])
        canvas.alpha_composite(part, (x, y))
    preview_dir = os.path.join(ROOT, "docs", "previews")
    os.makedirs(preview_dir, exist_ok=True)
    if canvas.height > 560:
        scale = 560.0 / canvas.height
        canvas = canvas.resize((int(canvas.width * scale), 560), Image.LANCZOS)
    canvas.save(os.path.join(preview_dir, "%s-puppet.png" % kind))


def main():
    for kind in KINDS:
        if kind == "auxilia":
            continue
        rig = build_rig(kind, ensure_picture(kind))
        write_preview(kind, rig)


if __name__ == "__main__":
    main()
