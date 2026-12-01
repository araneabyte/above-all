#!/usr/bin/env python3
"""Import one to sixteen owner-approved RGBA PNG frames into the optional sprite bank.
No generation, resizing, network or external packages. Never overwrite without --replace.
Usage: python3 tools/import_sprites.py guardian_fairy /path/to/frames --state rush
"""
import argparse
import pathlib
import re
import shutil
import struct
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
MAX_BYTES = 8 * 1024 * 1024

def validate(path):
    data = path.read_bytes()
    if len(data) < 33 or len(data) > MAX_BYTES or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError(f"{path.name}: expected bounded PNG")
    w, h, depth, color, _, _, _ = struct.unpack(">IIBBBBB", data[16:29])
    if w != h or not 128 <= w <= 1024 or depth != 8 or color != 6:
        raise ValueError(f"{path.name}: expected square 128–1024px 8-bit RGBA PNG")
    return w, h

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("kind")
    parser.add_argument("folder", type=pathlib.Path)
    parser.add_argument("--state", default=None, help="Optional animation state, e.g. flight, idle, rush")
    parser.add_argument("--replace", action="store_true")
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z0-9_]+", args.kind):
        parser.error("invalid sprite ID")
    if args.state is not None and not re.fullmatch(r"[a-z0-9_]+", args.state):
        parser.error("invalid animation state")
    source = sorted(args.folder.glob("*.png"))
    if not 1 <= len(source) <= 16 or [p.name for p in source] != [f"{i:02d}.png" for i in range(len(source))]:
        parser.error("expected 1–16 consecutive PNG frames named 00.png, 01.png, ...")
    sizes = [validate(p) for p in source]
    if len(set(sizes)) != 1:
        parser.error("frames must have equal dimensions")
    dest = ROOT / "game" / "assets" / "sprites" / args.kind
    if args.state is not None:
        dest = dest / args.state
    if dest.exists() and any(dest.glob("*.png")) and not args.replace:
        parser.error("destination exists; use --replace deliberately")
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage = pathlib.Path(tmp)
        for f in source:
            shutil.copyfile(f, stage / f.name)
        dest.mkdir(exist_ok=True)
        if args.replace:
            for old in dest.glob("*.png"):
                if re.fullmatch(r"[0-9]{2}\.png", old.name):
                    old.unlink()
        for f in source:
            (stage / f.name).replace(dest / f.name)
    print(f"Imported {len(source)} frames: {dest.relative_to(ROOT)} ({sizes[0][0]} px)")
if __name__ == "__main__":
    main()
