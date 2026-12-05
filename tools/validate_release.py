#!/usr/bin/env python3
"""One pinned local validation run. Never deploy, install, or erase a save."""
import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
SUITES = [
    ("foundation_smoke", "PASS: foundation smoke tests"),
    ("combat_smoke", "PASS: combat smoke tests"),
    ("progression_smoke", "PASS: progression and boss smoke tests"),
    ("advanced_smoke", "PASS: advanced mechanics and adaptive progression tests"),
    ("systems_smoke", "PASS: replay, economy and offline systems tests"),
    ("online_smoke", "PASS: online contract and multi-seed simulation tests"),
    ("integration_smoke", "PASS: account UI and trusted replay integration tests"),
    ("raid_smoke", "PASS: raid damage and durable online attempt tests"),
    ("visual_smoke", "PASS: mobile presentation and benchmark tests"),
    ("boss_pacing_smoke", "PASS: boss entrance, telegraph and victory pacing tests"),
    ("boost_smoke", "PASS: rush, blast and power-up mechanics tests"),
    ("studio_smoke", "PASS: Content Studio, objective periods, backup recovery and formation regressions"),
    ("roster_smoke", "PASS: original boss roster, elemental combat, gem poses and market journal"),
    ("layered_combat_smoke", "PASS: layered boss schedules, dodge routes and legacy replay compatibility"),
    ("continuous_flight_smoke", "PASS: continuous flight, contact Rush, targeting and all 15 boss rehearsals"),
    ("combat_balance_smoke", "PASS: measured practice balance and Guardian-speed dodge routes"),
    ("companion_smoke", "PASS: companion abilities, slot independence and 0.8.5 save migration"),
    ("aime_smoke", "PASS: AIME policy and continuation tests"),
    ("expanded_flight_smoke", "PASS: expanded flight powers, roster and journal recovery"),
    ("survival_flight_smoke", "PASS: hidden survival, delayed boss tracking and flight replay"),
]
BAD = re.compile(r"SCRIPT ERROR|Parse Error|FAIL:|ERROR: Failed to load script|ObjectDB instances were leaked|resources still in use at exit", re.I)

def source(path):
    return (ROOT / path).read_text(encoding="utf-8")

def field(text, pattern):
    match = re.search(pattern, text, re.M)
    if not match:
        raise ValueError("Missing field: " + pattern)
    return match.group(1)

def check_contract():
    ruleset = field(source("game/scripts/intelligence/run_replay.gd"), r'const RULESET\s*:=\s*"([^"]+)"')
    issued = field(source("backend/sql/above_all_schema.sql"), r"active_ruleset constant text\s*:=\s*'([^']+)'")
    if issued != ruleset:
        raise ValueError("Replay and issuer rulesets differ")
    version = field(source("game/project.godot"), r'^config/version="([^"]+)"')
    preset = source("game/export_presets.cfg")
    if field(preset, r'^version/name="([^"]+)"') != version:
        raise ValueError("App and export version differ")
    code = int(field(preset, r'^version/code=(\d+)'))
    if code != int(field(source("game/scripts/intelligence/aime/policy_store.gd"), r"const APP_CODE: int=(\d+)")):
        raise ValueError("Export and policy app codes differ")
    if 'const BUNDLED_PUBLIC_KEY=""' not in source("game/scripts/intelligence/aime/policy_store.gd"):
        raise ValueError("Unexpected live policy key; requires separate launch review")
    for suite, marker in SUITES:
        if marker not in source("game/tests/" + suite + ".gd"):
            raise ValueError("Missing suite marker: " + suite)
    # Static path check, not a GDScript parser. Dynamic sprite paths are not checked.
    for path in GAME.rglob("*.gd"):
        if ".godot" in path.parts:
            continue
        for resource in re.findall(r'(?:preload|load)\(\s*"res://([^"]+)"\s*\)', path.read_text(encoding="utf-8")):
            if not (GAME / resource).is_file():
                raise ValueError(str(path.relative_to(ROOT)) + ": missing " + resource)
    return {"ruleset": ruleset, "version": version, "android_code": code, "static_checks": "passed"}

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()

def godot_path():
    explicit = os.getenv("GODOT")
    if explicit:
        path = shutil.which(explicit)
    elif Path("/Applications/Godot.app/Contents/MacOS/Godot").is_file():
        path = "/Applications/Godot.app/Contents/MacOS/Godot"
    else:
        path = shutil.which("godot") or shutil.which("godot4")
    if not path:
        raise RuntimeError("Godot executable unavailable. Set GODOT to your Godot 4.7 binary.")
    return path

def stage(log_dir, name, command, timeout, marker=None, env=None):
    print("\n=== " + name + " ===", flush=True)
    try:
        p = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, timeout=timeout, env=env)
        raw = p.stdout or b""
        code = p.returncode
    except subprocess.TimeoutExpired as exc:
        raw = (exc.output or b"") + b"\nVALIDATION TIMEOUT\n"
        code = 124
    output = raw.decode("utf-8", errors="replace")
    (log_dir / (name + ".log")).write_text(output, encoding="utf-8")
    print(output, end="" if output.endswith("\n") else "\n", flush=True)
    ok = code == 0 and not BAD.search(output) and (marker is None or marker in output.splitlines())
    print(("PASS" if ok else "FAIL") + ": stage " + name, flush=True)
    return {"stage": name, "exit_code": code, "passed": bool(ok)}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--smoke-only", action="store_true")
    parser.add_argument("--android", action="store_true", help="Export one debug APK after all gates pass")
    parser.add_argument("--static-only", action="store_true", help="Only source-contract checks; no runtime claim")
    args = parser.parse_args()
    if args.static_only and args.android:
        parser.error("static checks cannot authorize an APK build")
    sha = git("rev-parse", "HEAD")
    dirty = bool(git("status", "--porcelain", "--untracked-files=no"))
    if dirty and not args.smoke_only and not args.static_only:
        raise RuntimeError("Tracked changes detected; commit or restore them before candidate validation.")
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    log_dir = ROOT / "build" / "validation" / (sha[:12] + "-" + stamp)
    log_dir.mkdir(parents=True, exist_ok=False)
    manifest = {"commit": sha, "tracked_dirty": dirty, "checks": [],
                "runtime_verified": False, "android_device_verified": False}
    result = 1
    try:
        manifest.update(check_contract())
        print("Source contract:", json.dumps({k: manifest[k] for k in ("commit", "ruleset", "version", "android_code", "static_checks")}), flush=True)
        if args.static_only:
            result = 0
            return result
        godot = godot_path()
        version = subprocess.check_output([godot, "--version"], text=True, timeout=30).strip()
        manifest["godot"] = version
        if not version.startswith("4.7"):
            raise RuntimeError("Validation requires Godot 4.7.x and matching export templates.")
        base = [godot, "--headless", "--path", str(GAME)]
        imported = stage(log_dir, "import", base + ["--editor", "--import"], 600)
        manifest["checks"].append(imported)
        if not imported["passed"]:
            # Import may report only cascading preload failures in the main scene.
            # Parse the dependencies directly so the next receipt includes the
            # originating file/line rather than requiring a second manual run.
            for dependency in (
                "scripts/data/catalog.gd",
                "scripts/combat/flight_tuning.gd",
                "scripts/combat/combat_world.gd",
                "scripts/intelligence/run_replay.gd",
                "scripts/progression/profile.gd",
                "scripts/intelligence/aime/policy_registry.gd",
                "scripts/intelligence/aime/policy_store.gd",
                "scripts/intelligence/aime/revive_director.gd",
                "scripts/online/online_panel.gd",
                "scripts/core/game_root.gd",
            ):
                label = "parse_" + Path(dependency).stem
                manifest["checks"].append(stage(
                    log_dir, label,
                    base + ["--check-only", "--script", "res://" + dependency],
                    60,
                ))
            return 1
        smoke = []
        for suite, marker in SUITES:
            receipt = stage(log_dir, suite, base + ["--script", "res://tests/" + suite + ".gd"], 600, marker)
            smoke.append(receipt)
        manifest["checks"].extend(smoke)
        passed = sum(int(r["passed"]) for r in smoke)
        print(f"\nConsolidated results: {passed}/{len(SUITES)} suites passed", flush=True)
        manifest["smoke_passed"] = passed
        manifest["smoke_total"] = len(SUITES)
        if passed != len(SUITES):
            return 1
        print("PASS: all consolidated smoke suites", flush=True)
        if not args.smoke_only:
            for mode, ticks, seeds in (("flight", "3600", ["42","77","109"]),
                                        ("assist", "3600", ["42","77"]),
                                        ("raids", "1800", ["42"])):
                receipt = stage(log_dir, "simulation_" + mode, base + [
                    "--script", "res://scripts/intelligence/simulate.gd", "--", mode, ticks, *seeds], 1200)
                manifest["checks"].append(receipt)
                if not receipt["passed"]:
                    return 1
        manifest["runtime_verified"] = True
        manifest["extended_simulations"] = not args.smoke_only
        if args.android:
            if args.smoke_only:
                raise RuntimeError("Use full validation for Android export.")
            if git("rev-parse", "HEAD") != sha or git("status", "--porcelain", "--untracked-files=no"):
                raise RuntimeError("Source changed during validation; APK not exported.")
            env = dict(os.environ, GODOT=godot)
            receipt = stage(log_dir, "android_export", ["bash", "tools/build_android.sh"], 1200, env=env)
            manifest["checks"].append(receipt)
            if not receipt["passed"]:
                return 1
            apk = ROOT / "build" / "above-all-debug.apk"
            if not apk.is_file() or apk.stat().st_size == 0:
                raise RuntimeError("Export did not produce an APK.")
            with apk.open("rb") as handle:
                digest = hashlib.file_digest(handle, "sha256").hexdigest()
            manifest["apk"] = {"path": str(apk.relative_to(ROOT)), "bytes": apk.stat().st_size, "sha256": digest}
        result = 0
        return result
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
        manifest["blocker"] = str(exc)
        print("VALIDATION BLOCKED:", exc, file=sys.stderr)
        return 1
    finally:
        manifest["completed_successfully"] = result == 0
        (log_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
        print("Validation receipt:", log_dir / "manifest.json", flush=True)

if __name__ == "__main__":
    sys.exit(main())
