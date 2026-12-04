#!/usr/bin/env python3
"""Call Above All's operator RPC through its existing authenticated Edge API."""

import argparse
import getpass
import json
import os
import re
import sys
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

OPERATIONS = (
    "inspect_player", "diagnostics", "review_scores", "audit", "drafts", "schedule",
    "put_draft", "put_event", "create_raid", "reward_issue", "reward_revoke", "reward_history",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=OPERATIONS)
    parser.add_argument("--data", type=Path, help="JSON object with operation parameters")
    parser.add_argument("--project", default=os.environ.get("AA_PROJECT_URL"))
    args = parser.parse_args()
    if not args.project or not re.fullmatch(r"https://[a-z0-9]+\.supabase\.co/?", args.project):
        parser.error("Set AA_PROJECT_URL to the dedicated Above All project URL.")
    key = os.environ.get("AA_PUBLISHABLE_KEY", "")
    if not key.startswith("sb_publishable_"):
        parser.error("Set AA_PUBLISHABLE_KEY to the project publishable key.")
    try:
        data = json.loads(args.data.read_text(encoding="utf-8")) if args.data else {}
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    if not isinstance(data, dict):
        parser.error("Operation data must be a JSON object.")
    token = os.environ.get("AA_OPERATOR_SESSION") or getpass.getpass("Operator session token: ")
    if not re.fullmatch(r"[a-f0-9]{64}", token):
        parser.error("Enter a current Above All session token.")
    request = Request(
        args.project.rstrip("/") + "/functions/v1/above-all-api",
        data=json.dumps({"action": "reward_admin" if args.operation.startswith("reward_") else "admin",
        "payload": {"operation": args.operation.removeprefix("reward_"), "data": data}}).encode(),
        headers={"apikey": key, "Authorization": "Bearer " + token, "Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urlopen(request, timeout=15) as response:
            result = json.load(response)
    except HTTPError as exc:
        result = json.load(exc)
    except (URLError, ValueError):
        print("The Above All service could not be reached.", file=sys.stderr)
        return 1
    print(json.dumps(result, indent=2))
    return 0 if result.get("ok") else 1


if __name__ == "__main__":
    sys.exit(main())
