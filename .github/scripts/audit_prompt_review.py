#!/usr/bin/env python3
"""Prompt review for the Claude audits: a change is accepted only if it agrees better with the owner's rulings.

v1.1.0-TODO-279 (owner request 2026-12-01). Workflow: `.github/workflows/audit-prompt-review.yml`.

    freeze  (called by audit_run.py finish) keep a Claude audit run's inputs on the audit-notes branch,
            `<audit>/eval/<run>/`: its batches, settled decisions and mechanical findings, and the commit.
            The work artifact itself is gone after 30 days; rulings take longer than that to arrive.
    select  build the eval set for one audit: the frozen runs whose findings the owner has since ruled on
            (accepted or dismissed, as v1.1.0-TODO-278's audit_scores.py classifies them). Each batch with
            a ruled finding is an item; items are split by a hash of (run, batch) into the examples the
            proposing agent is shown (two in three) and a held-out set it never sees (one in three), so a
            prompt is not tuned to the examples it was shown. Writes the matrix the evaluation runs.
    score   compare the old and new prompt's outputs on the held-out items: a ruled finding counts as
            raised when an output finding names the same unit (and kind, when both have one). The new
            prompt is accepted only if it keeps at least as many accepted findings, raises at most as
            many dismissed ones, and is strictly better on one of the two, with every item run on both
            sides. Writes the scores and the cost of the rerun for the PR.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audit_scores  # noqa: E402

NOTES_REF = "origin/audit-notes"
EVAL_DIR = "eval"
KEEP_FROZEN = 20               # frozen runs kept per audit (oldest dropped first)
MAX_FROZEN_BYTES = 3_000_000   # a run whose inputs are larger is not frozen (the notes branch stays small)
HOLDOUT_MOD = 3                # one item in three is held out
MIN_HOLDOUT_RULED = 4          # fewer ruled findings in the held-out set: no review (the score would be noise)
MIN_EXAMPLES_RULED = 3         # the proposing agent needs something to learn from
MAX_HOLDOUT_ITEMS = 6          # each held-out item is run twice (old and new prompt): this caps the cost
NEGATIVE_VERDICTS = {"ok", "clean", "none", "no", "no_issue", "no-issue", "not_a_finding", "false_positive",
                     "keep", "fine", "consistent", "pass", "passes", "not-duplicate", "not_duplicate"}


# ---------------------------------------------------------------- freeze

def freeze(audit, notes_root, work, run, sha, prompt_text=""):
    """Copy a Claude audit run's inputs to <notes_root>/<audit>/eval/<run>/. Returns the folder or None."""
    work = Path(work)
    plan_p = work / "plan.json"
    if not run or not plan_p.is_file():
        return None
    plan = json.loads(plan_p.read_text())
    batches = plan.get("batches") or []
    if not batches:
        return None
    files = [work / "batches" / f"{b['id']}.json" for b in batches]
    files = [f for f in files if f.is_file()]
    extra = [work / n for n in ("decisions.md", "mechanical.json") if (work / n).is_file()]
    size = sum(f.stat().st_size for f in files + extra)
    if size > MAX_FROZEN_BYTES:
        print(f"freeze: run {run} inputs are {size} bytes, over {MAX_FROZEN_BYTES}; not frozen")
        return None
    dest = Path(notes_root) / audit / EVAL_DIR / str(run)
    (dest / "batches").mkdir(parents=True, exist_ok=True)
    for f in files:
        shutil.copy2(f, dest / "batches" / f.name)
    for f in extra:
        shutil.copy2(f, dest / f.name)
    meta = {"run": str(run), "sha": sha, "batches": [{"id": b["id"], "model": b["model"], "units": b["units"]}
                                                     for b in batches],
            "prompt_hash": hashlib.sha256(prompt_text.encode()).hexdigest()[:16] if prompt_text else ""}
    (dest / "meta.json").write_text(json.dumps(meta, indent=1) + "\n")
    prune(Path(notes_root) / audit / EVAL_DIR)
    return dest


def prune(eval_root, keep=KEEP_FROZEN):
    runs = sorted((p for p in Path(eval_root).iterdir() if p.is_dir() and p.name.isdigit()), key=lambda p: int(p.name))
    for p in runs[:-keep] if len(runs) > keep else []:
        shutil.rmtree(p)


# ---------------------------------------------------------------- labels and the split (pure)

def ruled_findings(records, rulings):
    """{run: [{unit, kind, outcome, text}]}: the Claude findings the owner has accepted or dismissed."""
    out = {}
    for r in records:
        if r.get("source") != "claude" or not r.get("run"):
            continue
        outcome, _ = audit_scores.classify_finding(r, rulings, [r.get("id", "")])
        if outcome not in ("accepted", "dismissed"):
            continue
        out.setdefault(str(r["run"]), []).append({"unit": str(r.get("unit", "")), "kind": str(r.get("kind", "")),
                                                  "outcome": outcome, "text": str(r.get("text", ""))[:400]})
    return out


def is_holdout(run, batch, mod=HOLDOUT_MOD):
    h = int(hashlib.sha256(f"{run}/{batch}".encode()).hexdigest()[:8], 16)
    return h % mod == 0


def build_items(frozen, ruled):
    """frozen: {run: meta}; ruled: {run: [ruled findings]}. Items: one per frozen batch that holds a ruled
    finding's unit, each with its labels and whether it is held out."""
    items = []
    for run, meta in sorted(frozen.items()):
        labels = ruled.get(run) or []
        for b in meta.get("batches", []):
            units = set(b.get("units") or [])
            mine = [l for l in labels if l["unit"] in units]
            if not mine:
                continue
            items.append({"item": f"{run}-{b['id']}", "run": run, "batch": b["id"], "model": b.get("model", ""),
                          "sha": meta.get("sha", ""), "units": sorted(units), "labels": mine,
                          "holdout": is_holdout(run, b["id"])})
    return items


def enough(items):
    """(ok, reason): is there enough ruled material on both sides of the split?"""
    hold = [l for it in items if it["holdout"] for l in it["labels"]]
    train = [l for it in items if not it["holdout"] for l in it["labels"]]
    if len(hold) < MIN_HOLDOUT_RULED:
        return False, f"{len(hold)} ruled finding(s) held out; need {MIN_HOLDOUT_RULED}"
    if len(train) < MIN_EXAMPLES_RULED:
        return False, f"{len(train)} ruled finding(s) to show as examples; need {MIN_EXAMPLES_RULED}"
    return True, f"{len(train)} ruled finding(s) as examples, {len(hold)} held out"


def cap_holdout(items, n=MAX_HOLDOUT_ITEMS):
    """The held-out items to run: those with the most ruled findings first, at most n."""
    hold = sorted((it for it in items if it["holdout"]), key=lambda it: (-len(it["labels"]), it["item"]))
    return hold[:n]


def examples_md(audit, items):
    lines = [f"# Past rulings on the `{audit}` audit's findings (examples)", "",
             "Each line is a finding an earlier run raised and how the owner ruled: **accepted** (merged, or "
             "filed as a TODO) or **dismissed** (rejected in the PR, or listed in DISMISSED_DECISIONS.md). "
             "A good prompt keeps the accepted kind and stops raising the dismissed kind.", ""]
    for it in items:
        if it["holdout"]:
            continue
        for l in it["labels"]:
            lines.append(f"- **{l['outcome']}** · unit `{l['unit']}` · kind `{l['kind']}` · {l['text']}")
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------- score (pure)

def raised_entries(output):
    """(unit, kind) of each finding an agent output raises."""
    out = []
    for f in (output or {}).get("findings") or []:
        if not isinstance(f, dict):
            continue
        verdict = str(f.get("verdict") or f.get("status") or "").strip().lower()
        if verdict in NEGATIVE_VERDICTS:
            continue
        unit = str(f.get("unit") or f.get("file") or "")
        kind = str(f.get("kind") or f.get("verdict") or "")
        out.append((unit, kind))
    return out


def matches(label, entry):
    unit, kind = entry
    return unit == label["unit"] and (not kind or not label["kind"] or kind == label["kind"])


def score_side(items, outputs):
    """outputs: {item: structured output or None (not run)}. Counts over the held-out items."""
    s = {"accepted_total": 0, "accepted_kept": 0, "dismissed_total": 0, "dismissed_raised": 0,
         "unruled_raised": 0, "not_run": 0}
    for it in items:
        out = outputs.get(it["item"])
        if out is None:
            s["not_run"] += 1
            continue
        entries = raised_entries(out)
        used = set()
        for l in it["labels"]:
            hit = [i for i, e in enumerate(entries) if matches(l, e)]
            used.update(hit)
            if l["outcome"] == "accepted":
                s["accepted_total"] += 1
                s["accepted_kept"] += bool(hit)
            else:
                s["dismissed_total"] += 1
                s["dismissed_raised"] += bool(hit)
        s["unruled_raised"] += len(entries) - len(used)
    return s


def verdict(old, new):
    """(accepted, reason) for the new prompt against the old one on the same held-out items."""
    if old["not_run"] or new["not_run"]:
        return False, (f"inconclusive: {old['not_run']} item(s) did not run with the old prompt and "
                       f"{new['not_run']} with the new one")
    better_a = new["accepted_kept"] - old["accepted_kept"]
    better_d = old["dismissed_raised"] - new["dismissed_raised"]
    if better_a < 0:
        return False, f"keeps {-better_a} fewer accepted finding(s)"
    if better_d < 0:
        return False, f"raises {-better_d} more dismissed finding(s)"
    if better_a == 0 and better_d == 0:
        return False, "agrees with the rulings no better than the current prompt"
    return True, (f"keeps {better_a} more accepted and raises {better_d} fewer dismissed finding(s) "
                  "on the held-out rulings")


def render_scores(audit, old, new, ok, reason, cost_old, cost_new, n_items, n_examples):
    def pct(a, b):
        return f"{a}/{b}" + (f" ({100 * a / b:.0f}%)" if b else "")
    return "\n".join([
        f"## Prompt review: `{audit}`", "",
        f"**{'Accepted' if ok else 'Not accepted'}**: {reason}.", "",
        f"Held-out set: {n_items} batch(es) of frozen past runs, never shown to the proposing agent; "
        f"{n_examples} other ruled finding(s) were its examples. Each held-out batch was rerun with the "
        "current prompt and with the proposed one, at the commit the original run audited.", "",
        "| | Current prompt | Proposed prompt |", "|---|---|---|",
        f"| Accepted findings kept | {pct(old['accepted_kept'], old['accepted_total'])} "
        f"| {pct(new['accepted_kept'], new['accepted_total'])} |",
        f"| Dismissed findings raised again | {pct(old['dismissed_raised'], old['dismissed_total'])} "
        f"| {pct(new['dismissed_raised'], new['dismissed_total'])} |",
        f"| Findings nobody has ruled on yet | {old['unruled_raised']} | {new['unruled_raised']} |",
        f"| Batches that did not run | {old['not_run']} | {new['not_run']} |",
        f"| Cost of the rerun ($) | {cost_old:.2f} | {cost_new:.2f} |", "",
        "The owner merges or closes this; the agent never merges. Scored as in "
        "`.github/scripts/audit_prompt_review.py` (v1.1.0-TODO-279) with the rulings of "
        "`.github/scripts/audit_scores.py` (v1.1.0-TODO-278).", ""])


# ---------------------------------------------------------------- git / gh access

def git(repo, *args, check=True):
    r = subprocess.run(["git", *args], cwd=repo, capture_output=True, text=True)
    if check and r.returncode:
        raise RuntimeError(f"git {' '.join(args[:3])}: {r.stderr.strip()[:300]}")
    return r.stdout


def frozen_runs(repo, audit, ref=NOTES_REF):
    out = {}
    names = git(repo, "ls-tree", "-r", "--name-only", ref, "--", f"{audit}/{EVAL_DIR}/", check=False).split()
    for path in names:
        m = re.match(rf"{re.escape(audit)}/{EVAL_DIR}/(\d+)/meta\.json$", path)
        if m:
            try:
                out[m.group(1)] = json.loads(git(repo, "show", f"{ref}:{path}"))
            except (RuntimeError, json.JSONDecodeError):
                continue
    return out


def audit_findings(repo, audit, ref=NOTES_REF):
    out = []
    for line in git(repo, "show", f"{ref}:{audit}/findings.jsonl", check=False).splitlines():
        try:
            out.append(json.loads(line))
        except json.JSONDecodeError:
            continue
    return out


def out_kv(path, **kv):
    if not path:
        for k, v in kv.items():
            print(f"{k}={v}")
        return
    with open(path, "a") as fh:
        for k, v in kv.items():
            fh.write(f"{k}={v}\n")


# ---------------------------------------------------------------- commands

def cmd_select(a):
    sys.path.insert(0, str(Path(a.repo) / ".github/scripts"))
    import audit_common as ac
    spec = ac.spec_of(ac.load_audit(a.audit))
    if not spec["claude"] or spec.get("runner") == "api":
        out_kv(a.github_output, run="false", reason=f"{a.audit} has no Claude agent stage with one prompt")
        return 0
    stem = spec["name"].replace("-", "_")
    prompt = Path(a.repo) / ".github/prompts" / f"audit_{stem}.md"
    schema = Path(a.repo) / ".github/prompts" / f"audit_{stem}.schema.json"
    rulings = audit_scores.ruling_dates(a.repo)
    items = build_items(frozen_runs(a.repo, spec["name"], a.notes_ref),
                        ruled_findings(audit_findings(a.repo, spec["name"], a.notes_ref), rulings))
    ok, reason = enough(items)
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "items.json").write_text(json.dumps(items, indent=1))
    if not ok:
        out_kv(a.github_output, run="false", reason=reason)
        print(f"no review: {reason}")
        return 0
    hold = cap_holdout(items)
    n_examples = sum(len(it["labels"]) for it in items if not it["holdout"])
    for it in hold:
        d = out / "items" / it["item"]
        (d / "batches").mkdir(parents=True, exist_ok=True)
        base = f"{spec['name']}/{EVAL_DIR}/{it['run']}"
        for name, dest in ((f"{base}/batches/{it['batch']}.json", d / "batches" / f"{it['batch']}.json"),
                           (f"{base}/decisions.md", d / "decisions.md"),
                           (f"{base}/mechanical.json", d / "mechanical.json")):
            dest.write_text(git(a.repo, "show", f"{a.notes_ref}:{name}", check=False) or
                            ("(no settled decisions yet)\n" if name.endswith(".md") else "[]"))
    shutil.copy2(prompt, out / "prompt_old.md")
    shutil.copy2(schema, out / "schema.json")
    (out / "examples.md").write_text(examples_md(spec["name"], items))
    settings = {"audit": spec["name"], "tools": spec["tools"], "max_turns": spec["max_turns"],
                "effort": spec["effort"] or "", "prompt_path": str(prompt.relative_to(a.repo)),
                "holdout": [it["item"] for it in hold], "n_examples": n_examples}
    (out / "settings.json").write_text(json.dumps(settings, indent=1))
    matrix = [{"item": it["item"], "side": side, "sha": it["sha"], "batch": it["batch"], "model": it["model"]}
              for it in hold for side in ("old", "new")]
    out_kv(a.github_output, run="true", reason=reason, matrix=json.dumps(matrix, separators=(",", ":")),
           schema=json.dumps(json.loads(schema.read_text()), separators=(",", ":")), tools=spec["tools"],
           turns=str(spec["max_turns"]), effort=(f"--effort {spec['effort']}" if spec["effort"] else ""))
    print(f"review {spec['name']}: {reason}; {len(hold)} held-out batch(es) to rerun")
    return 0


def cmd_score(a):
    sel = Path(a.select)
    items = [it for it in json.loads((sel / "items.json").read_text()) if it["holdout"]]
    settings = json.loads((sel / "settings.json").read_text())
    items = [it for it in items if it["item"] in set(settings["holdout"])]
    res = Path(a.results)
    outs, costs = {"old": {}, "new": {}}, {"old": 0.0, "new": 0.0}
    for side in ("old", "new"):
        for it in items:
            p = res / side / f"{it['item']}.json"
            outs[side][it["item"]] = json.loads(p.read_text()) if p.is_file() else None
            c = res / side / f"{it['item']}.cost"
            if c.is_file():
                try:
                    costs[side] += float(c.read_text().strip() or 0)
                except ValueError:
                    pass
    old, new = score_side(items, outs["old"]), score_side(items, outs["new"])
    ok, reason = verdict(old, new)
    md = render_scores(settings["audit"], old, new, ok, reason, costs["old"], costs["new"], len(items),
                       settings["n_examples"])
    Path(a.out).write_text(md)
    out_kv(a.github_output, accepted="true" if ok else "false")
    print(md)
    return 0


def cmd_freeze(a):
    prompt = Path(a.prompt).read_text() if a.prompt and Path(a.prompt).is_file() else ""
    d = freeze(a.audit, a.notes, a.work, a.run, a.sha, prompt)
    print(f"froze {d}" if d else "nothing frozen")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    f = sub.add_parser("freeze")
    f.add_argument("--audit", required=True)
    f.add_argument("--notes", required=True)
    f.add_argument("--work", required=True)
    f.add_argument("--run", default=os.environ.get("GITHUB_RUN_ID", ""))
    f.add_argument("--sha", default=os.environ.get("GITHUB_SHA", ""))
    f.add_argument("--prompt", default="")
    s = sub.add_parser("select")
    s.add_argument("--audit", required=True)
    s.add_argument("--repo", default=".")
    s.add_argument("--notes-ref", default=NOTES_REF)
    s.add_argument("--out", required=True)
    s.add_argument("--github-output", default=os.environ.get("GITHUB_OUTPUT"))
    c = sub.add_parser("score")
    c.add_argument("--select", required=True, help="the select step's --out folder")
    c.add_argument("--results", required=True, help="folder with old/<item>.json and new/<item>.json (+ .cost)")
    c.add_argument("--out", required=True, help="markdown with the scores (the PR body)")
    c.add_argument("--github-output", default=os.environ.get("GITHUB_OUTPUT"))
    a = ap.parse_args(argv)
    return {"freeze": cmd_freeze, "select": cmd_select, "score": cmd_score}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
