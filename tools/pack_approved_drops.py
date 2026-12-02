#!/usr/bin/env python3
"""Pack the 27 approved source PNGs from the Above All drop archives (requires Pillow)."""
import argparse
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "game" / "assets" / "sprites"
CELL = 96
COLUMNS = 8
COIN_CUTS = (0, 346, 632, 906, 1113, 1287, 1539, 1823, 2172)
NAMES = (
    "coin", "gem_green", "gem_blue", "gem_purple", "gem_red", "diamond",
    "meteor", "magnet", "clover", "mushroom", "shield", "kaboom", "double_shot",
    "lightning", "freeze", "star", "treasure_chest", "fruit_common", "fruit_rare",
    "fruit_epic", "fruit_legendary", "boss_chest", "heart", "xp_orb", "evolution_stone",
    "guardian_shard", "companion_shard",
)


def source_frames(image, name):
    if name == "coin":
        if image.width != COIN_CUTS[-1]:
            raise ValueError("Unexpected coin sheet. Verify frame boundaries.")
        cuts = COIN_CUTS
    elif name.startswith("gem_") or name == "diamond":
        # Green is an exact three-cell sheet. The other variants have offset dividers.
        cuts = (0, 320, 640, 960) if image.width == 960 else (0, 785, 1430, image.width)
    elif name.endswith("chest"):
        cuts = (0, image.width // 2, image.width)
    else:
        return [image]
    return [image.crop((left, 0, right, image.height)) for left, right in zip(cuts, cuts[1:])]


def trim(image):
    alpha = image.getchannel("A")
    if alpha.getextrema() != (0, 255):
        raise ValueError("Expected opaque subject on transparent background")
    x0, y0, x1, y1 = alpha.point(lambda value: 255 if value >= 145 else 0).getbbox()
    if x1 - x0 < 16 or y1 - y0 < 16:
        raise ValueError("Frame contains no usable subject")
    return image.crop((max(0, x0 - 5), max(0, y0 - 5), min(image.width, x1 + 5), min(image.height, y1 + 5)))


def pack(source):
    frames = []
    clips = {}
    for number, name in enumerate(NAMES, 1):
        path = source / f"{number:02d}_{name}.png"
        with Image.open(path) as image:
            if image.mode != "RGBA":
                raise ValueError(f"{path.name}: expected RGBA")
            poses = [trim(frame) for frame in source_frames(image, name)]
        scale = (CELL - 10) / max(max(frame.size) for frame in poses)
        start = len(frames)
        for frame in poses:
            frames.append(frame.resize(tuple(round(length * scale) for length in frame.size), Image.Resampling.LANCZOS))
        if name.endswith("chest"):
            clips[name] = [start]
            clips[name + ":open"] = [start + 1]
        elif name.startswith("gem_") or name == "diamond":
            clips[name] = [start, start + 1, start + 2, start + 1]
        else:
            clips[name] = list(range(start, len(frames)))
        print(f"{path.name}: {len(poses)} source frame(s)")
    atlas = Image.new("RGBA", (COLUMNS * CELL, math.ceil(len(frames) / COLUMNS) * CELL))
    for index, image in enumerate(frames):
        atlas.paste(image, ((index % COLUMNS) * CELL + (CELL - image.width) // 2,
                            (index // COLUMNS) * CELL + (CELL - image.height) // 2))
    ROOT.mkdir(parents=True, exist_ok=True)
    atlas.save(ROOT / "approved_drops.png", optimize=True)
    text = ["[atlas]", f"cell={CELL}", f"columns={COLUMNS}", "", "[frames]"]
    text.extend(f'"{name}"={indices}' for name, indices in clips.items())
    (ROOT / "approved_drops.cfg").write_text("\n".join(text) + "\n", encoding="utf-8")
    print(f"Packed {len(frames)} source frames into {atlas.width} × {atlas.height}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Directory containing the three extracted source ZIPs")
    pack(parser.parse_args().source)
