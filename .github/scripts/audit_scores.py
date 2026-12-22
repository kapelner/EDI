#!/usr/bin/env python3
"""Score every audit: findings accepted, cost per accepted finding, time to ruling and to merge.

v1.1.0-TODO-278 (owner request 2026-12-01). The yardstick v1.1.0-TODO-279 (prompt changes) and
v1.1.0-TODO-282 (pre-triage drafts) are measured with: without a score, a change to an audit cannot be
shown to be an improvement.

One row per audit run (`R/package_metadata/audits/audit_scores.csv`) and a report
(`R/package_metadata/audits/audit_scores.md`) that ranks the audits over the last 90 days by accepted
findings per dollar. Run monthly by `.github/workflows/audit-scores.yml` (an audit on the audit.yml
framework, module `audits/scores.py`), or by hand:

    python3 .github/scripts/audit_scores.py [--days 90] [--cache DIR] [--offline]

Sources (all read-only):
  - the runs and jobs of every `.github/workflows/audit-*.yml` (except audit-status.yml, the status
    table, which raises nothing) and of `algorithm-audit-drift.yml` (the algorithm research audit);
  - each agent job's log: the Claude Code result's `"total_cost_usd"` (claude-code-action prints it);
    docs-scenario jobs print it too, and older ones keep it in their transcript artifact (30 days);
    plan-consistency (Messages API) prints "cost about $X" in its finish log. GitHub keeps logs 90
    days, so the CSV keeps every cost it has read: a later run never loses it;
  - the `audit-notes` branch: each audit's `findings.jsonl` (one record per finding, with its run,
    status and settle time) and the history of its `decisions_open.json` / `mechanical_open.json`
    (one commit per run), which gives every "decision for you" the run raised and when it left;
  - the owner's rulings on main: release TODOs and `COMPLETED_DECISIONS.md` citing an id (accepted),
    `audits/DISMISSED_DECISIONS.md` (dismissed), `audits/research_triage.csv` (algorithm research);
  - the audit PRs (merged or closed, and when).

A finding is
  accepted   applied by a merged audit PR and still on main; filed (cited by a release TODO or a
             completed decision); a research finding triaged adopt or investigate;
  dismissed  rejected in its PR, or listed in DISMISSED_DECISIONS.md; research triaged reject;
  deferred   research triaged defer;
  resolved   no longer found by a later run, with no ruling naming it (code changed, or reworded);
             not counted as accepted, since nobody ruled on it;
  open       still waiting (in an open PR, an issue, or the open-decisions list).
"""
import argparse
import csv
import datetime as dt
import io
import json
import os
import re
import statistics
import subprocess
import sys
import zipfile
from pathlib import Path

REPO_SLUG = os.environ.get("GITHUB_REPOSITORY", "kapelner/EDI")
NOTES_REF = "origin/audit-notes"
MAIN_REF = "HEAD"   # the checkout: main in CI
CSV_PATH = "R/package_metadata/audits/audit_scores.csv"
REPORT_PATH = "R/package_metadata/audits/audit_scores.md"
TRIAGE = "R/package_metadata/audits/research_triage.csv"
FINDINGS_DIR = "R/package_metadata/audits/research_findings"
RULING_FILES = ["R/package_metadata/future_release_plans/release_v*.md",
                "R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md",
                "R/package_metadata/audits/DISMISSED_DECISIONS.md"]
DISMISSED = "R/package_metadata/audits/DISMISSED_DECISIONS.md"
SKIP_WORKFLOWS = {"audit.yml", "audit-status.yml"}
RESEARCH_WORKFLOW = "algorithm-audit-drift.yml"

# `<audit>-d<hex>` / `<audit>-m<hex>` (audit_common.DECISION_ID) and docs-scenario `ds-<area>-<run>-f<n>`.
RULED_ID = re.compile(r"\b([a-z][a-z0-9-]*-[dm][0-9a-f]{8}(?:-\d+)?|ds-[a-z0-9-]+-\d+-f\d+)\b")
AGENT_JOB = re.compile(r"(^|/ )(claude|research|scenario) \(")
COST_JSON = re.compile(r'"total_cost_usd"\s*:\s*([0-9.]+(?:[eE][-+]?\d+)?)')
COST_API = re.compile(r"cost about \$([0-9.]+) at list prices")
NOTES_SUBJECT = re.compile(r"^(\S+) audit: run (\d+)")

COLUMNS = ["audit", "workflow", "run_id", "created_at", "event", "conclusion", "head_sha", "wall_min",
           "runner_min", "agent_jobs", "costed_jobs", "cost_usd", "raised", "accepted", "dismissed",
           "deferred", "resolved", "open", "median_days_to_ruling", "pr", "pr_state", "days_to_merge"]
OUTCOME_COLS = ["raised", "accepted", "dismissed", "deferred", "resolved", "open", "median_days_to_ruling"]


# ---------------------------------------------------------------- small helpers

def parse_time(s):
    if not s:
        return None
    try:
        t = dt.datetime.fromisoformat(str(s).replace("Z", "+00:00"))
    except ValueError:
        try:
            t = dt.datetime.fromisoformat(str(s)[:10])
        except ValueError:
            return None
    return t if t.tzinfo else t.replace(tzinfo=dt.timezone.utc)


def days_between(a, b):
    ta, tb = parse_time(a), parse_time(b)
    if ta is None or tb is None:
        return None
    return max(0.0, (tb - ta).total_seconds() / 86400)


def median(xs):
    xs = [x for x in xs if x is not None]
    return round(statistics.median(xs), 2) if xs else None


def fmt(x):
    if x is None:
        return ""
    if isinstance(x, float):
        return f"{x:.4f}".rstrip("0").rstrip(".") if x else "0"
    return str(x)


def audit_of_workflow(wf):
    if wf == RESEARCH_WORKFLOW:
        return "algorithm-research"
    return re.sub(r"^audit-|\.ya?ml$", "", wf)


# ---------------------------------------------------------------- outcomes (pure)

def classify_finding(rec, rulings, link_ids=()):
    """Outcome of one findings.jsonl record and the time it was settled (or None).

    rulings: {"cited": {id: date}, "dismissed": {id: date}}. link_ids: ids that name this finding in
    the rulings (its own id, a docs-scenario id, the `-m` id of a mechanical finding with its text)."""
    st = rec.get("status") or ""
    for i in link_ids:
        if i in rulings["dismissed"]:
            return "dismissed", rulings["dismissed"][i]
    if st in ("rejected", "dismissed"):
        return "dismissed", rec.get("settled_at")
    for i in link_ids:
        if i in rulings["cited"]:
            return "accepted", rulings["cited"][i]
    if st in ("filed", "closed", "listed") or (st == "fixed" and rec.get("pr")):
        return "accepted", rec.get("settled_at")
    if st == "fixed":
        return "resolved", rec.get("settled_at")
    return "open", None


def classify_decision(did, still_open, rulings, left_at):
    """Outcome of one "decision for you" (an `<audit>-d<hex>` or `-m<hex>` id) from the notes history."""
    if did in rulings["dismissed"]:
        return "dismissed", rulings["dismissed"][did]
    if did in rulings["cited"]:
        return "accepted", rulings["cited"][did]
    if still_open:
        return "open", None
    return "resolved", left_at


def classify_research(decision):
    d = (decision or "").strip().lower()
    return {"adopt": "accepted", "investigate": "accepted", "reject": "dismissed",
            "defer": "deferred"}.get(d, "open")


def empty_outcome():
    return {"raised": 0, "accepted": 0, "dismissed": 0, "deferred": 0, "resolved": 0, "open": 0, "_days": []}


def add_outcome(acc, outcome, raised_at, settled_at):
    acc["raised"] += 1
    acc[outcome] += 1
    if outcome in ("accepted", "dismissed", "deferred"):
        acc["_days"].append(days_between(raised_at, settled_at))


def outcomes_by_run(findings, decision_hist, research, rulings):
    """{run_id: outcome counts}. findings: {audit: [records]}; decision_hist: {audit: {"raised": {id:
    (run, at)}, "left": {id: at}, "open": set, "texts": {id: text}}}; research: [(run, decision, decided,
    raised_at)] for the algorithm research audit."""
    out = {}
    for audit, recs in findings.items():
        hist = decision_hist.get(audit) or {}
        mtext = {}  # text of a mechanical finding -> its `-m` id(s), to follow a citation or dismissal
        for mid, text in (hist.get("texts") or {}).items():
            if re.search(r"-m[0-9a-f]{8}", mid):
                mtext.setdefault(text, []).append(mid)
        for r in recs:
            run = str(r.get("run") or "")
            if not run:
                continue
            links = [r.get("id", "")] + (mtext.get(r.get("text", ""), []) if r.get("source") == "mechanical" else [])
            outcome, at = classify_finding(r, rulings, links)
            add_outcome(out.setdefault(run, empty_outcome()), outcome, r.get("first_seen") or r.get("date"), at)
    for audit, hist in decision_hist.items():
        for did, (run, at) in (hist.get("raised") or {}).items():
            if re.search(r"-m[0-9a-f]{8}", did):
                continue   # the same finding is a findings.jsonl record, counted above
            outcome, settled = classify_decision(did, did in hist.get("open", set()), rulings,
                                                 (hist.get("left") or {}).get(did))
            add_outcome(out.setdefault(run, empty_outcome()), outcome, at, settled)
    for run, decision, decided, raised_at in research:
        add_outcome(out.setdefault(str(run), empty_outcome()), classify_research(decision), raised_at, decided)
    return out


def finish_outcome(acc):
    acc = dict(acc or empty_outcome())
    acc["median_days_to_ruling"] = median(acc.pop("_days", []))
    return acc


# ---------------------------------------------------------------- runs and cost (pure parts)

def run_times(jobs, created_at):
    """(wall minutes from the run's creation to its last job's end, runner minutes summed over jobs)."""
    ends = [parse_time(j.get("completed_at")) for j in jobs if j.get("completed_at")]
    t0 = parse_time(created_at)
    wall = round((max(ends) - t0).total_seconds() / 60, 1) if ends and t0 else None
    runner = 0.0
    for j in jobs:
        a, b = parse_time(j.get("started_at")), parse_time(j.get("completed_at"))
        if a and b and b > a:
            runner += (b - a).total_seconds() / 60
    return wall, round(runner, 1)


def agent_jobs(jobs):
    return [j for j in jobs if AGENT_JOB.search(j.get("name", "")) and j.get("conclusion") not in ("skipped", None)]


def cost_from_log(text):
    """Dollars a job's log reports, or None: the last Claude Code result in it (one per agent job),
    else the plan-consistency report line."""
    hits = COST_JSON.findall(text or "")
    if hits:
        return float(hits[-1])
    hits = COST_API.findall(text or "")
    return float(hits[-1]) if hits else None


def cost_from_transcript(text):
    """Dollars from a stream-json transcript: its last "result" message."""
    cost = None
    for line in (text or "").splitlines():
        if '"total_cost_usd"' not in line:
            continue
        try:
            msg = json.loads(line)
        except json.JSONDecodeError:
            continue
        if isinstance(msg, dict) and msg.get("total_cost_usd") is not None:
            cost = float(msg["total_cost_usd"])
    return cost


def pr_for_run(audit, run, runs_of_audit, prs):
    """The audit PR this run opened: a branch naming the run id, else the first PR of the audit's label
    created after this run started and before its next run."""
    rid = str(run["run_id"])
    for p in prs:
        if re.search(rf"(?<!\d){rid}(?!\d)", p.get("headRefName", "")):
            return p
    label = "algorithm-audit-research" if audit == "algorithm-research" else f"audit-{audit}"
    t0 = parse_time(run["created_at"])
    later = sorted(parse_time(r["created_at"]) for r in runs_of_audit if parse_time(r["created_at"]) > t0)
    t1 = later[0] if later else None
    best = None
    for p in prs:
        if label not in [x["name"] for x in p.get("labels", [])]:
            continue
        tc = parse_time(p["createdAt"])
        if tc >= t0 and (t1 is None or tc < t1) and (best is None or tc < parse_time(best["createdAt"])):
            best = p
    return best


def build_rows(runs, outcomes, prs, old_rows):
    """CSV rows: one per run. A run the API no longer lists (older than its log retention) keeps its old
    row; its outcome columns are refreshed, since rulings keep arriving."""
    rows, seen = [], set()
    by_audit = {}
    for r in runs:
        by_audit.setdefault(r["audit"], []).append(r)
    old = {str(r["run_id"]): r for r in old_rows}
    for r in runs:
        rid = str(r["run_id"])
        seen.add(rid)
        row = {k: r.get(k) for k in COLUMNS}
        prev = old.get(rid) or {}
        if (r.get("cost_usd") is None or (r.get("costed_jobs") or 0) < int(prev.get("costed_jobs") or 0)) \
                and prev.get("cost_usd") not in (None, ""):
            row["cost_usd"], row["costed_jobs"] = float(prev["cost_usd"]), int(prev.get("costed_jobs") or 0)
        p = pr_for_run(r["audit"], r, by_audit[r["audit"]], prs)
        if p:
            row["pr"], row["pr_state"] = p["number"], p["state"].lower()
            row["days_to_merge"] = round(days_between(p["createdAt"], p["mergedAt"]), 2) if p.get("mergedAt") else None
        row.update(finish_outcome(outcomes.get(rid)))
        rows.append(row)
    for rid, prev in old.items():
        if rid in seen:
            continue
        row = {k: prev.get(k) for k in COLUMNS}
        row.update(finish_outcome(outcomes.get(rid)))
        rows.append(row)
    rows.sort(key=lambda x: (x["audit"], str(x["created_at"]), str(x["run_id"])))
    return rows


# ---------------------------------------------------------------- report (pure)

def score_audits(rows, since):
    """Per audit over runs created at or after `since`: totals and accepted findings per dollar."""
    agg = {}
    for r in rows:
        t = parse_time(r.get("created_at"))
        if t is None or t < since:
            continue
        a = agg.setdefault(r["audit"], {"audit": r["audit"], "runs": 0, "cost": 0.0, "uncosted_runs": 0,
                                        "runner_min": 0.0, "raised": 0, "accepted": 0, "dismissed": 0,
                                        "deferred": 0, "resolved": 0, "open": 0, "_rul": [], "_merge": []})
        a["runs"] += 1
        a["cost"] += float(r.get("cost_usd") or 0)
        if int(r.get("agent_jobs") or 0) > int(r.get("costed_jobs") or 0):
            a["uncosted_runs"] += 1
        a["runner_min"] += float(r.get("runner_min") or 0)
        for k in ("raised", "accepted", "dismissed", "deferred", "resolved", "open"):
            a[k] += int(r.get(k) or 0)
        if r.get("median_days_to_ruling") not in (None, ""):
            a["_rul"].append(float(r["median_days_to_ruling"]))
        if r.get("days_to_merge") not in (None, ""):
            a["_merge"].append(float(r["days_to_merge"]))
    out = []
    for a in agg.values():
        a["days_to_ruling"] = median(a.pop("_rul"))
        a["days_to_merge"] = median(a.pop("_merge"))
        ruled = a["accepted"] + a["dismissed"]
        a["acceptance"] = round(a["accepted"] / ruled, 3) if ruled else None
        a["per_dollar"] = round(a["accepted"] / a["cost"], 3) if a["cost"] > 0 else None
        a["cost_per_accepted"] = round(a["cost"] / a["accepted"], 2) if a["accepted"] and a["cost"] > 0 else None
        a["cost"] = round(a["cost"], 2)
        a["runner_min"] = round(a["runner_min"], 1)
        out.append(a)
    return out


def render_report(scores, rows, since, generated):
    paid = sorted([s for s in scores if s["cost"] > 0], key=lambda s: (-(s["per_dollar"] or 0), -s["accepted"]))
    free = sorted([s for s in scores if s["cost"] <= 0], key=lambda s: (-s["accepted"], s["audit"]))
    n_runs = sum(s["runs"] for s in scores)

    def n(x):
        return "" if x is None else fmt(x)

    lines = ["# Audit scores", "",
             f"Generated {generated:%Y-%m-%d} by `.github/scripts/audit_scores.py` (v1.1.0-TODO-278) over the "
             f"runs since {since:%Y-%m-%d}: {n_runs} run(s) of {len(scores)} audit(s). One row per run is in "
             "[`audit_scores.csv`](audit_scores.csv). Do not edit by hand; the monthly "
             "`audit-scores.yml` job rewrites both files.", "",
             "**Accepted**: applied by a merged audit PR, cited by a release TODO or a completed decision, or "
             "research triaged adopt/investigate. **Dismissed**: rejected in the PR, listed in "
             "`DISMISSED_DECISIONS.md`, or triaged reject. **Resolved**: no longer found, with no ruling naming "
             "it (not counted as accepted). **Acceptance** = accepted / (accepted + dismissed). Days to ruling "
             "and to merge are medians of the per-run medians.", "",
             "## Audits with a model cost, by accepted findings per dollar", ""]
    head = ("| Audit | Runs | Cost ($) | Accepted | Per $ | $ per accepted | Dismissed | Acceptance | Resolved "
            "| Open | Days to ruling | Days to merge |")
    lines += [head, "|" + "---|" * 12]
    for s in paid:
        flag = f" ({s['uncosted_runs']} run(s) with a cost missing)" if s["uncosted_runs"] else ""
        lines.append(f"| `{s['audit']}` | {s['runs']} | {s['cost']:.2f}{flag} | {s['accepted']} | {n(s['per_dollar'])} "
                     f"| {n(s['cost_per_accepted'])} | {s['dismissed']} | {n(s['acceptance'])} | {s['resolved']} "
                     f"| {s['open']} | {n(s['days_to_ruling'])} | {n(s['days_to_merge'])} |")
    if not paid:
        lines.append("| (none) |" + " |" * 11)
    lines += ["", "## Audits with no model cost (mechanical checks), by accepted findings", "",
              "| Audit | Runs | Runner min | Accepted | Dismissed | Acceptance | Resolved | Open | Days to ruling "
              "| Days to merge | Uncosted agent runs |", "|" + "---|" * 11]
    for s in free:
        lines.append(f"| `{s['audit']}` | {s['runs']} | {s['runner_min']:.0f} | {s['accepted']} | {s['dismissed']} "
                     f"| {n(s['acceptance'])} | {s['resolved']} | {s['open']} | {n(s['days_to_ruling'])} "
                     f"| {n(s['days_to_merge'])} | {s['uncosted_runs']} |")
    missing = [r for r in rows if parse_time(r.get("created_at")) and parse_time(r["created_at"]) >= since
               and int(r.get("agent_jobs") or 0) > int(r.get("costed_jobs") or 0)]
    lines += ["", "## Caveats", "",
              f"- {len(missing)} run(s) had an agent job whose cost was not found (log expired, or the job "
              "stopped before Claude Code reported a result): their cost counts as $0, so these audits look "
              "cheaper than they were.",
              "- Costs are Claude Code's own `total_cost_usd` (list prices), also when the job ran on the "
              "subscription token.",
              "- A finding counts for the run that first raised it; a later run that re-reads it adds nothing.",
              ""]
    return "\n".join(lines)


# ---------------------------------------------------------------- data access (gh, git)

def sh(*args, cwd=None, check=True):
    r = subprocess.run(list(args), cwd=cwd, capture_output=True, text=True)
    if check and r.returncode:
        raise RuntimeError(f"{' '.join(args[:4])}: {r.stderr.strip()[:300]}")
    return r.stdout


def gh_json(path, cache=None, key=None):
    if cache and key:
        f = Path(cache) / key
        if f.is_file():
            return json.loads(f.read_text())
    data = json.loads(sh("gh", "api", path))
    if cache and key:
        Path(cache).mkdir(parents=True, exist_ok=True)
        (Path(cache) / key).write_text(json.dumps(data))
    return data


def list_runs(repo, since, cache=None):
    """Every audit run created since `since`, with its jobs."""
    wfs = sorted(p.name for p in (Path(repo) / ".github/workflows").glob("*.yml")
                 if (p.name.startswith("audit-") or p.name == RESEARCH_WORKFLOW) and p.name not in SKIP_WORKFLOWS)
    runs = []
    for wf in wfs:
        page = 1
        while True:
            try:
                d = gh_json(f"repos/{REPO_SLUG}/actions/workflows/{wf}/runs?per_page=100&page={page}"
                            f"&created=>={since:%Y-%m-%d}")
            except RuntimeError as e:
                if "404" not in str(e):
                    raise
                break   # a workflow not on GitHub yet (added in this checkout) has no runs
            for r in d.get("workflow_runs", []):
                if r.get("status") != "completed":
                    continue
                runs.append({"audit": audit_of_workflow(wf), "workflow": wf, "run_id": r["id"],
                             "created_at": r["created_at"], "event": r["event"], "conclusion": r["conclusion"],
                             "head_sha": r["head_sha"][:12]})
            if len(d.get("workflow_runs", [])) < 100:
                break
            page += 1
    for r in runs:
        r["jobs"] = gh_json(f"repos/{REPO_SLUG}/actions/runs/{r['run_id']}/jobs?per_page=100&filter=all",
                            cache, f"jobs-{r['run_id']}.json").get("jobs", [])
    return runs


def job_log(job_id, cache=None):
    f = Path(cache) / f"log-{job_id}.txt" if cache else None
    if f and f.is_file():
        return f.read_text(errors="replace")
    r = subprocess.run(["gh", "api", f"repos/{REPO_SLUG}/actions/jobs/{job_id}/logs"], capture_output=True)
    text = r.stdout.decode("utf-8", "replace") if not r.returncode else ""
    if f and text:
        # Keep only the lines that matter: logs can be megabytes.
        keep = "\n".join(l for l in text.splitlines() if "total_cost_usd" in l or "cost about $" in l)
        f.write_text(keep)
    return text


def transcript_cost(run_id, area):
    """docs-scenarios: the cost in the area's transcript artifact, while it is kept (30 days)."""
    try:
        arts = json.loads(sh("gh", "api", f"repos/{REPO_SLUG}/actions/runs/{run_id}/artifacts?per_page=100"))
    except RuntimeError:
        return None
    for a in arts.get("artifacts", []):
        if a["name"] != f"docs-scenarios-transcript-{area}" or a.get("expired"):
            continue
        r = subprocess.run(["gh", "api", f"repos/{REPO_SLUG}/actions/artifacts/{a['id']}/zip"], capture_output=True)
        if r.returncode:
            return None
        try:
            z = zipfile.ZipFile(io.BytesIO(r.stdout))
        except zipfile.BadZipFile:
            return None
        for name in z.namelist():
            if name.endswith(".jsonl"):
                return cost_from_transcript(z.read(name).decode("utf-8", "replace"))
    return None


def add_costs(runs, cache=None, known=None, workers=8):
    """Wall and runner time, agent jobs and their cost for each run. A run whose row in `known` (the previous
    CSV, by run id) already has every agent job's cost is not read again; the other logs are read in parallel."""
    from concurrent.futures import ThreadPoolExecutor
    known = known or {}
    todo = []
    for r in runs:
        wall, runner = run_times(r["jobs"], r["created_at"])
        r["wall_min"], r["runner_min"] = wall, runner
        agents = agent_jobs(r["jobs"])
        if r["audit"] == "plan-consistency":
            agents = [j for j in r["jobs"] if j.get("name", "").endswith("finish") and j.get("conclusion") != "skipped"]
        r["agent_jobs"], r["_agents"] = len(agents), agents
        prev = known.get(str(r["run_id"])) or {}
        if agents and prev.get("cost_usd") not in (None, "") and int(prev.get("costed_jobs") or 0) >= len(agents):
            r["cost_usd"], r["costed_jobs"] = float(prev["cost_usd"]), int(prev["costed_jobs"])
            continue
        todo.extend((r, j) for j in agents)

    def one(rj):
        r, j = rj
        c = cost_from_log(job_log(j["id"], cache))
        if c is None and j.get("name", "").startswith("scenario ("):
            c = transcript_cost(r["run_id"], j["name"][len("scenario ("):-1])
        return r["run_id"], c

    with ThreadPoolExecutor(max_workers=workers) as ex:
        got = list(ex.map(one, todo))
    acc = {}
    for rid, c in got:
        a = acc.setdefault(rid, [0.0, 0])
        if c is not None:
            a[0] += c
            a[1] += 1
    for r in runs:
        agents = r.pop("_agents")
        if "cost_usd" in r and r.get("costed_jobs") is not None:
            continue
        cost, costed = acc.get(r["run_id"], [0.0, 0])
        r["costed_jobs"] = costed
        r["cost_usd"] = round(cost, 4) if costed or not agents else None
    return runs


def list_prs():
    data = json.loads(sh("gh", "pr", "list", "--repo", REPO_SLUG, "--state", "all", "--limit", "1000", "--json",
                         "number,headRefName,labels,createdAt,mergedAt,closedAt,state"))
    return [p for p in data if any(l["name"].startswith(("audit-", "algorithm-audit")) for l in p.get("labels", []))]


def notes_findings(repo, ref=NOTES_REF):
    out = {}
    for path in sh("git", "ls-tree", "-r", "--name-only", ref, cwd=repo).split():
        if not path.endswith("/findings.jsonl") or path.count("/") != 1:
            continue
        audit = path.split("/")[0]
        recs = []
        for line in sh("git", "show", f"{ref}:{path}", cwd=repo).splitlines():
            try:
                recs.append(json.loads(line))
            except json.JSONDecodeError:
                continue
        out[audit] = recs
    return out


def decision_history(repo, ref=NOTES_REF):
    """Replay each audit's decisions_open.json / mechanical_open.json, one commit per run, oldest first."""
    out = {}
    log = sh("git", "log", "--reverse", "--format=%H%x09%cI%x09%s", ref, "--",
             "*/decisions_open.json", "*/mechanical_open.json", cwd=repo)
    for line in log.splitlines():
        sha, at, subject = line.split("\t", 2)
        m = NOTES_SUBJECT.match(subject)
        if not m:
            continue
        audit, run = m.group(1), m.group(2)
        h = out.setdefault(audit, {"raised": {}, "left": {}, "open": set(), "texts": {}, "_last": {}})
        for name in ("decisions_open.json", "mechanical_open.json"):
            r = subprocess.run(["git", "show", f"{sha}:{audit}/{name}"], cwd=repo, capture_output=True, text=True)
            if r.returncode:
                continue
            try:
                cur = json.loads(r.stdout or "{}")
            except json.JSONDecodeError:
                continue
            prev = h["_last"].get(name, {})
            for did, rec in cur.items():
                if did not in h["raised"]:
                    h["raised"][did] = (run, rec.get("first_seen") or at)
                h["texts"][did] = str(rec.get("text", ""))
                h["left"].pop(did, None)
            for did in set(prev) - set(cur):
                h["left"].setdefault(did, at)
            h["_last"][name] = cur
    for h in out.values():
        h["open"] = set().union(*[set(v) for v in h.pop("_last").values()]) if h.get("_last") else set()
    return out


def ruling_dates(repo, ref=MAIN_REF):
    """{"cited": {id: first date an id appeared in a release file or COMPLETED_DECISIONS.md},
    "dismissed": {id: first date in DISMISSED_DECISIONS.md}}, from the history of those files on main."""
    out = {"cited": {}, "dismissed": {}}
    log = sh("git", "log", "--reverse", "-p", "--unified=0", "--format=@@C %cI", ref, "--", *RULING_FILES, cwd=repo)
    at, path = None, ""
    for line in log.splitlines():
        if line.startswith("@@C "):
            at = line[4:]
        elif line.startswith("+++ "):
            path = line[4:]
        elif line.startswith("+") and not line.startswith("+++"):
            kind = "dismissed" if path.endswith(DISMISSED) else "cited"
            for i in RULED_ID.findall(line):
                out[kind].setdefault(i, at)
    # Only what the files say now counts: an id removed from the dismissed file is no longer dismissed.
    now = sh("git", "show", f"{ref}:{DISMISSED}", cwd=repo, check=False)
    still = set(RULED_ID.findall(now))
    out["dismissed"] = {k: v for k, v in out["dismissed"].items() if k in still}
    return out


def research_rows(repo, ref=MAIN_REF):
    """(run, decision, decided, raised_at) per triaged research finding, plus one ("open") per finding in a
    run's report that has no triage row."""
    text = sh("git", "show", f"{ref}:{TRIAGE}", cwd=repo, check=False)
    rows = list(csv.DictReader(io.StringIO(text))) if text else []
    by_run = {}
    for r in rows:
        by_run.setdefault(r["run"], []).append(r)
    out = []
    listing = sh("git", "ls-tree", "--name-only", f"{ref}:{FINDINGS_DIR}", cwd=repo, check=False).split()
    raised_n, raised_at = {}, {}
    for name in listing:
        m = re.match(r"(\d{4}-\d{2}-\d{2})-run(\d+)\.md$", name)
        if not m:
            continue
        body = sh("git", "show", f"{ref}:{FINDINGS_DIR}/{name}", cwd=repo, check=False)
        sec = body.split("\n## 2.")[0]
        raised_n[m.group(2)] = len(re.findall(r"^### ", sec, flags=re.M))
        raised_at[m.group(2)] = m.group(1)
    for run in set(by_run) | set(raised_n):
        tri = by_run.get(run, [])
        for r in tri:
            out.append((run, r.get("decision"), r.get("decided"), raised_at.get(run)))
        for _ in range(max(0, raised_n.get(run, 0) - len(tri))):
            out.append((run, "", None, raised_at.get(run)))
    return out


def read_csv(path):
    p = Path(path)
    return list(csv.DictReader(p.open())) if p.is_file() else []


def write_csv(path, rows):
    with open(path, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=COLUMNS, lineterminator="\n")
        w.writeheader()
        for r in rows:
            w.writerow({k: fmt(r.get(k)) for k in COLUMNS})


# ---------------------------------------------------------------- main

def compute(repo, days=90, cache=None, offline=False, now=None):
    """Rows and report text. offline: no GitHub API (refresh the outcome columns of the existing CSV)."""
    now = now or dt.datetime.now(dt.timezone.utc)
    since = now - dt.timedelta(days=days)
    old = read_csv(Path(repo) / CSV_PATH)
    if offline:
        runs, prs = [], []
    else:
        runs = add_costs(list_runs(repo, since, cache), cache, {str(r["run_id"]): r for r in old})
        prs = list_prs()
    rulings = ruling_dates(repo)
    outcomes = outcomes_by_run(notes_findings(repo), decision_history(repo), research_rows(repo), rulings)
    if offline:
        prs_by_run = {str(r["run_id"]): r for r in old}
        rows = build_rows([], outcomes, [], old)
        for r in rows:
            for k in ("pr", "pr_state", "days_to_merge"):
                r[k] = prs_by_run.get(str(r["run_id"]), {}).get(k)
    else:
        rows = build_rows(runs, outcomes, prs, old)
    report = render_report(score_audits(rows, since), rows, since, now)
    return rows, report


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--repo", default=".")
    ap.add_argument("--days", type=int, default=90)
    ap.add_argument("--cache", help="directory for API answers and trimmed logs (speeds up a re-run)")
    ap.add_argument("--offline", action="store_true", help="no GitHub API: refresh outcomes in the existing CSV")
    ap.add_argument("--csv", default=None, help=f"output CSV (default {CSV_PATH} in --repo)")
    ap.add_argument("--report", default=None, help=f"output report (default {REPORT_PATH} in --repo)")
    a = ap.parse_args(argv)
    rows, report = compute(a.repo, a.days, a.cache, a.offline)
    write_csv(a.csv or Path(a.repo) / CSV_PATH, rows)
    Path(a.report or Path(a.repo) / REPORT_PATH).write_text(report)
    print(f"{len(rows)} run row(s); report: {a.report or REPORT_PATH}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
