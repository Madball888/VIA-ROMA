#!/usr/bin/env python3
"""Build painted-puppet rigs for every character.

For each character kind the tool:
1. Ensures a painted picture exists (gladiator and numidian have none, so it
   derives recolored copies from existing art).
2. Slices the picture at the hip line: everything above the hips (torso, head,
   arms, weapons) becomes the character's picture that rides over the puppet.
3. Recolors the auxilia puppet leg parts toward the character's own palette
   (dominant colors sampled from its hip, shin and boot regions).
4. Emits art/puppets/<kind>/rig.json with measured leg geometry in the same
   schema the auxilia rig uses, plus a "mode" field ("full" for the hand-built
   auxilia rig, "picture" for the generated ones).

Run from the repository root: python3 tools/build_puppet_rigs.py
"""

import json
import os
from collections import Counter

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

LEG_PARTS = ["far_shin", "far_foot", "far_thigh", "near_shin", "near_foot", "near_thigh"]

HIP_FRACTION = 790.0 / 1418.0

QUADRUPED_KINDS = {"sarmatian"}


def column_mass(image, top, bottom, step=3):
    alpha = image.getchannel("A")
    pixels = alpha.load()
    width = image.width
    masses = []
    for x in range(width):
        mass = 0
        for y in range(top, bottom, step):
            if pixels[x, y] > 60:
                mass += 1
        masses.append(mass)
    return masses


def body_center(image, top, bottom):
    """Densest column of the torso band: the painted body's horizontal axis."""
    masses = column_mass(image, top, bottom)
    best_x = max(range(len(masses)), key=lambda x: masses[x])
    if masses[best_x] == 0:
        return image.width / 2.0
    return float(best_x)


def leg_span(image, cx, height):
    """Width of the painted feet stance around the body axis."""
    top, bottom = int(height * 0.84), int(height * 0.92)
    masses = column_mass(image, top, bottom)
    reach = int(height * 0.28)
    left = max(0, int(cx - reach))
    right = min(image.width, int(cx + reach))
    columns = [x for x in range(left, right) if masses[x] > 0]
    if len(columns) < 2:
        return 0.0
    return float(columns[-1] - columns[0])


def load_rgba(path):
    return Image.open(path).convert("RGBA")


def dominant_color(image, box, exclude_light=True):
    region = image.crop(box)
    counts = Counter()
    fallback = Counter()
    for r, g, b, a in region.getdata():
        if a < 128:
            continue
        if exclude_light and r > 235 and g > 235 and b > 235:
            continue
        quantized = (r // 24 * 24 + 12, g // 24 * 24 + 12, b // 24 * 24 + 12)
        fallback[quantized] += 1
        luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b
        if 55 <= luminance <= 215:
            counts[quantized] += 1
    source = counts if counts else fallback
    if not source:
        return (128, 108, 88)
    total = sum(source.values())
    top_colors = source.most_common(3)
    color, weight = top_colors[0]
    if weight / total < 0.08:
        blended = [0, 0, 0]
        for (candidate, count) in top_colors:
            for i in range(3):
                blended[i] += candidate[i] * count
        color = tuple(int(value / total) for value in blended)
    return clamp_color(color)


def clamp_color(color):
    channels = list(color)
    peak = max(channels)
    if peak < 90:
        scale = 90.0 / peak
        channels = [min(200, int(c * scale)) for c in channels]
    return tuple(channels)


def recolor_part(part_image, target_color):
    """Keep painted shading (luminance + alpha), swap color toward the target."""
    target = [c / 255.0 for c in target_color]
    pixels = list(part_image.getdata())
    luminances = [0.2126 * r + 0.7152 * g + 0.0722 * b for r, g, b, a in pixels if a > 40]
    mean_lum = (sum(luminances) / max(len(luminances), 1)) / 255.0
    out = []
    for r, g, b, a in pixels:
        if a == 0:
            out.append((0, 0, 0, 0))
            continue
        lum = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
        shade = 0.35 + 0.65 * (lum / max(mean_lum, 0.05))
        out.append((
            min(255, int(target[0] * 255 * shade)),
            min(255, int(target[1] * 255 * shade)),
            min(255, int(target[2] * 255 * shade)),
            a,
        ))
    result = Image.new("RGBA", part_image.size)
    result.putdata(out)
    return result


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


def build_rig(kind, picture):
    source_rig = json.load(open(os.path.join(ART, "puppets", SOURCE_KIND, "rig.json")))
    source_height = float(source_rig["source_height"])
    factor = picture.height / source_height

    left, top, right, bottom = content_bbox(picture)
    width = right - left
    height = bottom - top
    cx = body_center(picture, int(top + height * 0.30), int(top + height * 0.50))
    hip_y = top + height * HIP_FRACTION
    quadruped = kind in QUADRUPED_KINDS

    if quadruped:
        cx = (left + right) / 2.0

    stance_ratio = 1.0
    if not quadruped:
        auxilia_picture = load_rgba(os.path.join(ART, SOURCE_KIND, "idle.png"))
        auxilia_bbox = content_bbox(auxilia_picture)
        auxilia_height = auxilia_bbox[3] - auxilia_bbox[1]
        auxilia_cx = body_center(auxilia_picture, int(auxilia_height * 0.30), int(auxilia_height * 0.50))
        auxilia_span = leg_span(auxilia_picture, auxilia_cx, auxilia_height)
        character_span = leg_span(picture, cx, height)
        if auxilia_span > 0 and character_span > 0:
            stance_ratio = min(2.4, max(0.7, character_span / auxilia_span))

    out_dir = os.path.join(ART, "puppets", kind)
    os.makedirs(out_dir, exist_ok=True)

    torso_top = int(top)
    torso_bottom = int(min(picture.height, bottom if quadruped else hip_y + height * 0.055))
    torso = picture.crop((left, torso_top, right, torso_bottom))
    torso.save(os.path.join(out_dir, "torso.png"))

    parts = {}
    if not quadruped:
        y_shift = hip_y - source_rig["near"]["hip"][1] * factor

        def to_picture(coord):
            return (cx + (coord[0] - source_rig["origin"][0]) * factor * stance_ratio,
                    coord[1] * factor + y_shift)

        colors = {
            "thigh": dominant_color(picture, (int(cx - width * 0.18), int(hip_y - height * 0.08), int(cx + width * 0.18), int(hip_y + height * 0.04))),
            "shin": dominant_color(picture, (int(cx - width * 0.16), int(hip_y + height * 0.18), int(cx + width * 0.16), int(hip_y + height * 0.30))),
            "foot": dominant_color(picture, (int(cx - width * 0.2), max(0, bottom - int(height * 0.07)), int(cx + width * 0.2), bottom), exclude_light=False),
        }
        for name in LEG_PARTS:
            segment = "thigh" if name.endswith("thigh") else ("shin" if name.endswith("shin") else "foot")
            source_info = source_rig["parts"][name]
            source_image = load_rgba(os.path.join(ART, "puppets", SOURCE_KIND, source_info["file"]))
            size = (max(1, int(source_image.width * factor * stance_ratio)), max(1, int(source_image.height * factor)))
            recolor_part(source_image.resize(size, Image.LANCZOS), colors[segment]).save(os.path.join(out_dir, "%s.png" % name))
            pivot = to_picture(source_info["pivot"])
            crop = to_picture(source_info["crop"])
            parts[name] = {
                "file": "%s.png" % name,
                "pivot": [round(pivot[0]), round(pivot[1])],
                "crop": [round(crop[0]), round(crop[1])],
            }

    parts["torso"] = {
        "file": "torso.png",
        "pivot": [round(cx), round(hip_y)],
        "crop": [left, torso_top],
    }

    rig = {
        "mode": "picture",
        "source_height": picture.height,
        "origin": [round(cx), round(hip_y)],
        "parts": parts,
        "action_joints": {
            "head": [round(cx), round(top + height * 0.10)],
            "shoulder": [round(cx - width * 0.08), round(top + height * 0.26)],
            "elbow": [round(cx - width * 0.10), round(top + height * 0.40)],
            "grip": [round(cx - width * 0.08), round(top + height * 0.55)],
            "far_grip": [round(cx + width * 0.12), round(top + height * 0.40)],
        },
    }

    if quadruped:
        rig["drop"] = round(bottom - hip_y)
    else:
        def shifted_leg(prefix):
            data = source_rig[prefix]
            return {
                "hip": [round(cx + (data["hip"][0] - source_rig["origin"][0]) * factor * stance_ratio), round(data["hip"][1] * factor + (hip_y - source_rig["near"]["hip"][1] * factor))],
                "knee": [round(cx + (data["knee"][0] - source_rig["origin"][0]) * factor * stance_ratio), round(data["knee"][1] * factor + (hip_y - source_rig["near"]["hip"][1] * factor))],
                "ankle": [round(cx + (data["ankle"][0] - source_rig["origin"][0]) * factor * stance_ratio), round(data["ankle"][1] * factor + (hip_y - source_rig["near"]["hip"][1] * factor))],
                "sole": round(data["sole"] * factor),
            }
        rig["near"] = shifted_leg("near")
        rig["far"] = shifted_leg("far")

    with open(os.path.join(out_dir, "rig.json"), "w") as handle:
        json.dump(rig, handle, indent=1)
    print("built rig for %s (picture %dx%d, stance %.2f, colors %s)" % (kind, picture.width, picture.height, stance_ratio, colors if not quadruped else "quadruped"))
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
