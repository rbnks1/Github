#!/usr/bin/env python3
"""Tiny run ledger for the harness-refine skill.

  ledger.py add <slug> <run> --score N [--note TEXT] [--root DIR]
  ledger.py show <slug> [--root DIR]
"""
import argparse
import datetime as dt
import json
import pathlib
import sys


def path_for(root, slug):
    p = pathlib.Path(root) / slug
    p.mkdir(parents=True, exist_ok=True)
    return p / "ledger.jsonl"


def add(a):
    if not 0 <= a.score <= 10:
        sys.exit("score must be between 0 and 10")
    row = {
        "run": a.run,
        "score": a.score,
        "note": a.note,
        "at": dt.datetime.now().isoformat(timespec="seconds"),
    }
    with path_for(a.root, a.slug).open("a") as f:
        f.write(json.dumps(row) + "\n")
    print(f"recorded {a.run}: {a.score}")


def show(a):
    p = path_for(a.root, a.slug)
    rows = [json.loads(l) for l in p.read_text().splitlines() if l.strip()] if p.exists() else []
    if not rows:
        print("no runs yet")
        return
    latest = {}
    for r in rows:  # last entry per run wins
        latest[r["run"]] = r
    base = latest.get("base", {}).get("score")
    print(f"{'run':<12}{'score':>6}{'vs base':>9}  note")
    for r in latest.values():
        delta = "" if base is None or r["run"] == "base" else f"{r['score'] - base:+.1f}"
        print(f"{r['run']:<12}{r['score']:>6.1f}{delta:>9}  {r['note']}")
    best = max(latest.values(), key=lambda r: r["score"])
    print(f"\nhighest rubric score: {best['run']} ({best['score']}). Select still decides blind.")


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    pa = sub.add_parser("add")
    pa.add_argument("slug")
    pa.add_argument("run")
    pa.add_argument("--score", type=float, required=True)
    pa.add_argument("--note", default="")
    ps = sub.add_parser("show")
    ps.add_argument("slug")
    for p in (pa, ps):
        p.add_argument("--root", default=".harness-refine")
    a = ap.parse_args()
    (add if a.cmd == "add" else show)(a)


if __name__ == "__main__":
    main()
