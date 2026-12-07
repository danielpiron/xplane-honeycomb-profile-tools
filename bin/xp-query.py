#!/usr/bin/env python3
"""Query live X-Plane datarefs matching regexes via X-Plane 12's built-in REST API."""

from __future__ import annotations

import argparse
import json
import re
import urllib.request
from urllib.error import URLError


def fetch_json(url: str) -> object:
    with urllib.request.urlopen(url, timeout=3.0) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> None:
    parser = argparse.ArgumentParser(description="Query X-Plane REST API datarefs by regex.")
    parser.add_argument("patterns", nargs="+", help="Regex patterns to match dataref names.")
    parser.add_argument("--base-url", default="http://127.0.0.1:8086/api/v2", help="X-Plane Web API base URL.")
    args = parser.parse_args()

    compiled = [re.compile(p) for p in args.patterns]

    try:
        listing = fetch_json(f"{args.base_url}/datarefs")
    except URLError as exc:
        print(f"Could not reach X-Plane Web API at {args.base_url}: {exc}")
        return

    # Normalize common list shapes (list of dicts with 'name' or list of strings)
    items = listing.get("data", listing) if isinstance(listing, dict) else listing
    matched: list[tuple[str, object]] = []

    for entry in items or []:
        if isinstance(entry, dict) and "name" in entry:
            name = entry["name"]
            ref_id = entry.get("id")
        elif isinstance(entry, str):
            name = entry
            ref_id = None
        else:
            continue

        if any(rx.search(name) for rx in compiled):
            matched.append((name, ref_id))

    if not matched:
        print("No matching datarefs found.")
        return

    for name, ref_id in matched:
        try:
            target = f"{args.base_url}/datarefs/{ref_id}/value" if ref_id is not None else None
            val = fetch_json(target) if target else "<no id>"
            print(f"  {name} = {val}")
        except URLError as exc:
            print(f"  {name} = <error: {exc}>")


if __name__ == "__main__":
    main()