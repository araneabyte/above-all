#!/usr/bin/env python3
"""Attach local RGBA sprite frames or a packed grid to an Above All clip."""
import argparse
import pathlib
import re
import shutil
import struct
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1] / "game" / "assets" / "sprites"
MAX_BYTES = 16 * 1024 * 1024
MAX_FRAMES = 64
FRAME_NAME = re.compile(r"[0-9]{2}\.png")
ID = re.compile(r"[a-z0-9_]+")


def validate(path, limit):
    with path.open("rb") as file:
        header = file.read(33)
    if (len(header) != 33 or path.stat().st_size > MAX_BYTES
            or header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR"):
        raise ValueError(f"{path.name}: expected bounded PNG")
    w, h, depth, color, _, _, _ = struct.unpack(">IIBBBBB", header[16:29])
    if not (16 <= w <= limit and 16 <= h <= limit and depth == 8 and color == 6):
        raise ValueError(f"{path.name}: expected 16–{limit}px 8-bit RGBA PNG")
    return w, h


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind")
    parser.add_argument("source", type=pathlib.Path)
    parser.add_argument("--state")
    parser.add_argument("--layer", choices=["underlay", "overlay"])
    parser.add_argument("--sheet", nargs=2, type=int, metavar=("CELL_WIDTH", "CELL_HEIGHT"))
    parser.add_argument("--frames", type=int)
    parser.add_argument("--durations", type=int, nargs="+", metavar="TICKS")
    parser.add_argument("--pivot", type=float, nargs=2, metavar=("X", "Y"))
    parser.add_argument("--scale", type=float)
    parser.add_argument("--once", action="store_true")
    parser.add_argument("--next", dest="next_state")
    parser.add_argument("--replace", action="store_true")
    a = parser.parse_args()

    for value in [a.kind, a.state, a.next_state]:
        if value is not None and not ID.fullmatch(value):
            parser.error("invalid object ID or state")
    if a.next_state and not a.once:
        parser.error("--next requires --once")
    if a.pivot and not all(0 <= value <= 1 for value in a.pivot):
        parser.error("pivot coordinates must be between 0 and 1")
    if a.scale is not None and not 0.1 <= a.scale <= 4:
        parser.error("scale must be between 0.1 and 4")
    if a.layer and (not a.state or a.durations or a.pivot or a.scale or a.once or a.next_state):
        parser.error("layers require --state and inherit the base clip layout and timing")

    clip = ROOT / a.kind
    if a.state:
        clip /= a.state
    dest = clip / a.layer if a.layer else clip
    try:
        if a.sheet:
            w, h = validate(a.source, 4096)
            cell_w, cell_h = a.sheet
            if not (16 <= cell_w <= min(w, 1024) and 16 <= cell_h <= min(h, 1024)):
                parser.error("sheet cells must be 16–1024px and fit inside the sheet")
            available = (w // cell_w) * (h // cell_h)
            count = a.frames if a.frames is not None else available
            if not 1 <= count <= min(available, MAX_FRAMES):
                parser.error("choose a frame count that fits the sheet and is at most 64")
            files = {"sheet.png": a.source}
        else:
            if a.frames is not None:
                parser.error("--frames applies to sprite sheets")
            sources = sorted(a.source.glob("*.png"))
            count = len(sources)
            if not 1 <= count <= MAX_FRAMES or [p.name for p in sources] != [f"{i:02d}.png" for i in range(count)]:
                parser.error("expected 1–64 consecutive PNG frames starting at 00.png")
            if len({validate(p, 1024) for p in sources}) != 1:
                parser.error("frames must have equal dimensions")
            files = {p.name: p for p in sources}
    except (OSError, ValueError) as error:
        parser.error(str(error))
    if a.durations and (len(a.durations) not in (1, count) or not all(1 <= tick <= 240 for tick in a.durations)):
        parser.error("supply one duration or one duration per frame, each 1–240 ticks")

    if a.layer:
        base_cfg = clip / "clip.cfg"
        if a.sheet:
            if not (clip / "sheet.png").is_file() or not base_cfg.is_file() or validate(clip / "sheet.png", 4096) != (w, h):
                parser.error("attach the base sheet first and use matching dimensions")
            layout = dict(re.findall(r"^(width|height|frames)=(\d+)$", base_cfg.read_text(), re.MULTILINE))
            if layout and tuple(map(int, (layout.get("width", 0), layout.get("height", 0), layout.get("frames", 0)))) != (cell_w, cell_h, count):
                parser.error("layer cells and frame count must match the base clip")
        elif not all((clip / name).is_file() for name in files) or (clip / f"{count:02d}.png").is_file():
            parser.error("attach the base sequence first and use matching frame count")

    old_files = []
    if dest.exists():
        old_files = [p for p in dest.iterdir() if FRAME_NAME.fullmatch(p.name) or p.name in ("sheet.png", "clip.cfg")]
    if old_files and not a.replace:
        parser.error("clip already exists; use --replace deliberately")

    config = ["[clip]"]
    if a.sheet:
        config.extend([f"width={cell_w}", f"height={cell_h}", f"frames={count}"])
    if a.durations:
        config.append(f"frame_ticks={a.durations[0]}" if len(a.durations) == 1 else f"durations={a.durations}")
    if a.pivot:
        config.extend([f"pivot_x={a.pivot[0]}", f"pivot_y={a.pivot[1]}"])
    if a.scale is not None:
        config.append(f"scale={a.scale}")
    if a.once:
        config.append("loop=false")
    if a.next_state:
        config.append(f'next="{a.next_state}"')

    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage = pathlib.Path(tmp)
        for name, source in files.items():
            shutil.copyfile(source, stage / name)
        if not a.layer and len(config) > 1:
            (stage / "clip.cfg").write_text("\n".join(config) + "\n")
        dest.mkdir(exist_ok=True)
        for old in old_files:
            if not (stage / old.name).exists():
                old.unlink()
        for asset in stage.iterdir():
            asset.replace(dest / asset.name)
    print(f"Attached {count} frames to {dest.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
