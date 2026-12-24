#!/usr/bin/env python3
"""Query live X-Plane 12+ datarefs by regex via the Web API."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import urllib.request
from urllib.error import HTTPError, URLError


def fetch_json(url: str) -> object:
    req = urllib.request.Request(url, headers={"Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=3.0) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except HTTPError as exc:
        body = ""
        try:
            body = exc.read().decode("utf-8", errors="replace").strip()
        except Exception:
            pass
        detail = f": {body[:200]}" if body else ""
        raise RuntimeError(f"HTTP {exc.code} {exc.reason}{detail}") from exc


def copy_to_clipboard(text: str) -> tuple[bool, str]:
    if sys.platform == "win32":
        cmd = ["clip"]
    elif sys.platform == "darwin":
        cmd = ["pbcopy"]
    else:
        return False, "Clipboard copy not supported on this OS."

    try:
        proc = subprocess.run(
            cmd,
            input=text.encode("utf-8"),
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )
        if proc.returncode == 0:
            return True, "clipboard"
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        return False, err or f"exit {proc.returncode}"
    except OSError as exc:
        return False, str(exc)


def extract_value(payload: object) -> object:
    if isinstance(payload, dict) and "data" in payload:
        return payload["data"]
    return payload


def main() -> None:
    parser = argparse.ArgumentParser(description="Query X-Plane 12+ REST API datarefs by regex.")
    parser.add_argument("patterns", nargs="+", help="Regex patterns to match dataref names.")
    parser.add_argument("--base-url", default="http://127.0.0.1:8086/api/v2", help="X-Plane Web API base URL.")
    parser.add_argument("--copy", action="store_true", help="Copy output to the clipboard.")
    args = parser.parse_args()

    compiled = [re.compile(p) for p in args.patterns]

    try:
        listing = fetch_json(f"{args.base_url}/datarefs")
    except (URLError, RuntimeError, TimeoutError) as exc:
        print(f"Could not reach X-Plane Web API at {args.base_url}: {exc}", file=sys.stderr)
        sys.exit(1)

    items = listing.get("data", listing) if isinstance(listing, dict) else listing
    matched: list[tuple[str, object, object]] = []

    for entry in items or []:
        if isinstance(entry, dict) and "name" in entry:
            name = entry["name"]
            ref_id = entry.get("id")
            vtype = entry.get("value_type")
        elif isinstance(entry, str):
            name = entry
            ref_id = None
            vtype = None
        else:
            continue

        if any(rx.search(name) for rx in compiled):
            matched.append((name, ref_id, vtype))

    if not matched:
        print("No matching datarefs found.", file=sys.stderr)
        return

    lines: list[str] = []
    for name, ref_id, vtype in matched:
        row: dict[str, object] = {
            "name": name,
            "value_type": vtype,
        }
        if ref_id is not None:
            row["id"] = ref_id

        try:
            if ref_id is None:
                raise RuntimeError("no id")
            raw_val = fetch_json(f"{args.base_url}/datarefs/{ref_id}/value")
            val = extract_value(raw_val)
            row["value"] = val
            if isinstance(val, list):
                row["len"] = len(val)
        except (URLError, RuntimeError, TimeoutError) as exc:
            row["error"] = str(exc)

        lines.append(json.dumps(row, separators=(",", ":")))

    output = "\n".join(lines) + "\n"

    if args.copy:
        ok, info = copy_to_clipboard(output)
        if ok:
            print(f"Copied {len(matched)} datarefs to clipboard.", file=sys.stderr)
        else:
            print(f"Clipboard copy failed ({info}); printing to stdout.", file=sys.stderr)
            sys.stdout.write(output)
    else:
        sys.stdout.write(output)


if __name__ == "__main__":
    main()