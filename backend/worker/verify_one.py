#!/usr/bin/env python3
"""One lease per invocation. Run from an isolated trusted host, never game client.
Use a service-role credential only in the worker environment. No secrets passed
to the Godot subprocess. Network failure leaves lease for retry."""
import json
import os
import pathlib
import subprocess
import tempfile
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[2]
URL = os.environ["AA_SUPABASE_URL"].rstrip("/")
KEY = os.environ["AA_SERVICE_ROLE_KEY"]
GODOT = os.environ.get("GODOT", "godot")

def rpc(name, payload):
    request = urllib.request.Request(
        URL + "/rest/v1/rpc/" + name, json.dumps(payload).encode(),
        {"apikey": KEY, "Authorization": "Bearer " + KEY, "Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(request, timeout=15) as response:
        return json.load(response)

def verify(job):
    with tempfile.TemporaryDirectory() as tmp:
        file = pathlib.Path(tmp) / "attempt.json"
        file.write_text(json.dumps({"spec": job["spec"], "record": job["record"]}), encoding="utf-8")
        safe_env = {k: v for k, v in os.environ.items() if k in ("PATH", "HOME", "LANG", "LC_ALL", "TMPDIR")}
        process = subprocess.run(
            [GODOT, "--headless", "--path", str(ROOT / "game"), "--script",
             "res://scripts/intelligence/server_verify.gd", "--", str(file)],
            env=safe_env, capture_output=True, text=True, timeout=45, check=True,
        )
        combined = process.stdout + "\n" + process.stderr
        if any(marker in combined for marker in ("SCRIPT ERROR", "Parse Error", "ERROR: Failed to load script")):
            raise RuntimeError("verifier runtime error")
        markers = [line[len("AA_VERIFY "):] for line in process.stdout.splitlines() if line.startswith("AA_VERIFY ")]
        if len(markers) != 1:
            raise RuntimeError("missing verifier result")
        return json.loads(markers[0])

def main():
    job = rpc("aa_worker_lease", {})
    if job.get("empty"):
        print("No queued replay")
        return
    if not job.get("ok"):
        raise RuntimeError("lease failed")
    result = verify(job)
    finish = rpc("aa_worker_finish", {"p_attempt": job["attempt_id"], "p_lease": job["lease"],
                                     "p_ok": result.get("ok") is True, "p_result": result.get("actual", {})})
    if not finish.get("ok"):
        raise RuntimeError("finalization failed")
    print("Replay finalized:", "verified" if result.get("ok") else "rejected")

if __name__ == "__main__":
    main()
