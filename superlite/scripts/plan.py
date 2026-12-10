#!/usr/bin/env python3
"""Superlite plan validator and wave scheduler.

Usage: plan.py PLAN.json [--max-parallel N]

PLAN.json: {"spec": str, "tasks": [{"id","title","tier","files":[],"deps":[],"check"?,"contract"?}]}
tier is "haiku" or "sonnet". Prints JSON: {"ok", "errors", "waves", "summary"}.
Exit code 0 if valid, 1 otherwise. Stdlib only.
"""
import json
import sys

TIERS = {"haiku": 1, "sonnet": 3}  # relative cost weights (Opus orchestrates, not a task tier)


def schedule(plan, max_parallel=18):
    errors = []
    tasks = plan.get("tasks")
    if not isinstance(tasks, list) or not tasks:
        return {"ok": False, "errors": ["plan has no tasks"], "waves": [], "summary": {}}

    by_id = {}
    for t in tasks:
        tid = t.get("id")
        if not tid or not isinstance(tid, str):
            errors.append("task missing string id: %r" % (t,))
            continue
        if tid in by_id:
            errors.append("duplicate task id: %s" % tid)
        by_id[tid] = t
        if t.get("tier") not in TIERS:
            errors.append("%s: tier must be one of %s" % (tid, sorted(TIERS)))
        if not t.get("files"):
            errors.append("%s: must own at least one file" % tid)
    for tid, t in by_id.items():
        for d in t.get("deps", []):
            if d not in by_id:
                errors.append("%s: unknown dependency %s" % (tid, d))
            elif d == tid:
                errors.append("%s: depends on itself" % tid)
    if errors:
        return {"ok": False, "errors": errors, "waves": [], "summary": {}}

    # Kahn layering, then split layers so no two tasks in a wave share a file
    # and no wave exceeds max_parallel.
    remaining = {tid: set(t.get("deps", [])) for tid, t in by_id.items()}
    done, waves = set(), []
    while remaining:
        ready = sorted(tid for tid, deps in remaining.items() if deps <= done)
        if not ready:
            return {"ok": False,
                    "errors": ["dependency cycle among: " + ", ".join(sorted(remaining))],
                    "waves": [], "summary": {}}
        pending = list(ready)
        while pending:
            wave, used, rest = [], set(), []
            for tid in pending:
                files = set(by_id[tid]["files"])
                if len(wave) < max_parallel and not (files & used):
                    wave.append(tid)
                    used |= files
                else:
                    rest.append(tid)
            waves.append(wave)
            pending = rest
        for tid in ready:
            done.add(tid)
            del remaining[tid]

    cost = sum(TIERS[t["tier"]] for t in by_id.values())
    all_sonnet = len(by_id) * TIERS["sonnet"]
    summary = {
        "tasks": len(by_id),
        "waves": len(waves),
        "max_parallel_used": max(len(w) for w in waves),
        "by_tier": {k: sum(1 for t in by_id.values() if t["tier"] == k) for k in TIERS},
        "relative_cost": cost,
        "relative_cost_all_sonnet": all_sonnet,
        "saving_vs_all_sonnet_pct": round(100 * (1 - cost / all_sonnet)),
    }
    return {"ok": True, "errors": [], "waves": waves, "summary": summary}


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    mp = 18
    if "--max-parallel" in argv:
        mp = int(argv[argv.index("--max-parallel") + 1])
    with open(argv[1]) as f:
        plan = json.load(f)
    result = schedule(plan, mp)
    print(json.dumps(result, indent=2))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
