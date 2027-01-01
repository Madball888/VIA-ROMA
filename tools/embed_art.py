#!/usr/bin/env python3
"""Embed art/ sprites into VIA-ROMA.html as background-keyed data-URI frames.

Usage:
    pip install pillow
    python3 tools/embed_art.py [html_file] [art_dir]

Defaults: html_file=VIA-ROMA.html, art_dir=art
Reads art/<character>/<animation>[_<frame>].png, keys out solid green/black
backgrounds, trims and re-anchors each image feet-bottom-center, then replaces
the SPRITE_FRAMES manifest in the HTML with embedded data URIs so the game
stays a single standalone file.
"""
import base64
import io
import json
import re
import sys
from pathlib import Path

from PIL import Image


def key_background(im: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            is_green = g > 140 and r < 110 and b < 110 and g > r * 1.6 and g > b * 1.6
            is_black = r < 24 and g < 24 and b < 24
            if is_green or is_black:
                px[x, y] = (r, g, b, 0)
    return im


def normalize(im: Image.Image, max_dim: int = 512) -> Image.Image:
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    w, h = im.size
    scale = min(1.0, max_dim / max(w, h))
    if scale < 1.0:
        im = im.resize((max(1, int(w * scale)), max(1, int(h * scale))), Image.LANCZOS)
        w, h = im.size
    pad_x = max(2, int(w * 0.06))
    pad_top = max(2, int(h * 0.03))
    pad_bottom = max(2, int(h * 0.02))
    out = Image.new("RGBA", (w + 2 * pad_x, h + pad_top + pad_bottom), (0, 0, 0, 0))
    out.paste(im, (pad_x, pad_top), im)
    return out


def parse_name(name: str):
    if name == "reference.png":
        return None
    m = re.match(r"^([a-z]+)(?:_(\d+))?\.png$", name)
    if not m:
        return None
    return m.group(1), int(m.group(2) or 0)


def main() -> int:
    html_path = Path(sys.argv[1] if len(sys.argv) > 1 else "VIA-ROMA.html")
    art_dir = Path(sys.argv[2] if len(sys.argv) > 2 else "art")
    if not art_dir.is_dir():
        print(f"no art directory at {art_dir} — nothing to embed")
        return 1

    manifest = {}
    count = 0
    for char_dir in sorted(art_dir.iterdir()):
        if not char_dir.is_dir():
            continue
        anims = {}
        for png in sorted(char_dir.glob("*.png")):
            parsed = parse_name(png.name)
            if not parsed:
                print(f"skipping unrecognized name: {png}")
                continue
            anim, frame = parsed
            im = normalize(key_background(Image.open(png)))
            buf = io.BytesIO()
            im.save(buf, "PNG", optimize=True)
            uri = "data:image/png;base64," + base64.b64encode(buf.getvalue()).decode()
            anims.setdefault(anim, []).append((frame, uri))
            count += 1
        if anims:
            manifest[char_dir.name] = {
                anim: [uri for _, uri in sorted(frames)] for anim, frames in anims.items()
            }

    if not manifest:
        print(f"no usable PNG frames found under {art_dir}")
        return 1

    js = "const SPRITE_FRAMES: Record<string, Record<string, string[]>> = " + json.dumps(manifest, indent=2) + ";"
    text = html_path.read_text(encoding="utf-8")
    pattern = re.compile(r"const SPRITE_FRAMES: Record<string, Record<string, string\[\]>> = \{[\s\S]*?\};")
    new_text, n = pattern.subn(lambda _: js, text, count=1)
    if n != 1:
        print("could not find the SPRITE_FRAMES manifest in the HTML")
        return 1
    html_path.write_text(new_text, encoding="utf-8")
    print(f"embedded {count} frames for {len(manifest)} characters into {html_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
