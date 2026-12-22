#!/usr/bin/env python3
"""Auto-merge the agents' PRs that the agent PR gate cleared (v1.1.0-TODO-284..287).

Runs from .github/workflows/agent-auto-merge.yml on the default branch, so every
rule here is main's, never a PR's. For each open PR into main whose author is in
EDI_AGENT_PR_AUTHORS (the agents' bot identities; never the owner):

  1. The route is recomputed here, from main's scripts/agent_merge_route.py and
     main's .github/CODEOWNERS, for the PR's current head commit.
  2. owner        -> never merged here (a protected path, the NAMESPACE export
                     list or python/ changed); the owner reviews it.
     no-ci        -> may merge: package files byte-identical to main.
     help-pages   -> may merge once the gate's "help pages check" job passed on
                     this head commit.
     exact-match  -> may merge once the gate's "exact match" job passed on this
                     head commit (and "help pages check" too, when help text also
                     changed).
     The gate's job conclusions are read from the agent-pr-gate.yml run of this
     exact head commit, never from the exact-match label, which anyone with
     write access could set.
  3. To merge: approve as github-actions[bot] (branch protection wants one
     approving review; the author, an agent identity, cannot approve its own PR),
     then merge with EDI_AUTOMERGE_TOKEN, the token of a bot identity with no
     admin rights, pinned to the head commit that was checked. Branch protection
     still applies to that merge: every required check must be green, and with
     "Require review from Code Owners" on, a protected path would need the
     owner's review anyway.

Without --apply (or without the merge token) nothing is changed: the script only
reports what it would do. The owner turns it on by setting the repository
variable EDI_AGENT_AUTOMERGE to "on" and the secret EDI_AUTOMERGE_TOKEN, after
.github/CODEOWNERS is on main and "Require review from Code Owners" is on
(v1.1.0-TODO-286 must come before any auto-merge).

CLI:
  agent_auto_merge.py --repo OWNER/NAME --agents LOGIN[,LOGIN...]
                      [--pr N] [--apply] [--summary FILE]
Environment: GH_TOKEN (read, approve), EDI_AUTOMERGE_TOKEN (merge; --apply only).
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO_ROOT, "scripts"))
import agent_merge_route as amr  # noqa: E402

GATE_WORKFLOW = "agent-pr-gate.yml"
EXACT_JOB = "exact match"
HELP_JOB = "help pages check"


def plan(pr: dict, route: dict, gate_jobs: dict[str, str] | None, agents: set[str],
         main_package_moved: bool = False) -> tuple[str, str]:
    """('merge' | 'wait' | 'skip', reason) for one PR. Pure: no I/O.

    pr: {number, author, draft, base, head_sha}; route: agent_merge_route.decide()
    output for pr['head_sha']; gate_jobs: job name -> conclusion ('success',
    'failure', 'skipped', 'cancelled', None while running) from the gate run of
    pr['head_sha'], or None when there is no such run yet. main_package_moved: main's
    package files (R/EDI/, python/) changed since the base that gate run compared
    against, so its verdict no longer says the merge result matches main.
    """
    if pr["author"] not in agents:
        return "skip", f"author {pr['author']} is not an agent identity"
    if pr["draft"]:
        return "skip", "draft PR"
    if pr["base"] != "main":
        return "skip", f"base branch is {pr['base']}, not main"
    if route.get("head") and route["head"] != pr["head_sha"]:
        return "skip", "the route was computed for another head commit"
    r = route["route"]
    if r == "owner":
        return "skip", "route owner: " + "; ".join(route.get("reasons", [])[:2])
    if r == "no-ci":
        return "merge", "route no-ci: package files byte-identical to main"
    needed = []
    if "exact_match" in route.get("gates", []):
        needed.append(EXACT_JOB)
    if "cheap_check" in route.get("gates", []):
        needed.append(HELP_JOB)
    if r not in ("help-pages", "exact-match") or not needed:
        return "skip", f"unknown route {r}"
    if gate_jobs is None:
        return "wait", f"no {GATE_WORKFLOW} run for this head commit yet"
    if main_package_moved:
        return "wait", "main's package code changed since the gate's base; update the branch so the gate reruns against it"
    for job in needed:
        conclusion = gate_jobs.get(job)
        if conclusion is None:
            return "wait", f"gate job '{job}' has not finished"
        if conclusion != "success":
            return "skip", f"gate job '{job}' concluded {conclusion}: not an exact match / check failed; owner reviews"
    return "merge", f"route {r}: " + ", ".join(f"'{j}' passed" for j in needed)


def gh(*args: str, token: str | None = None) -> str:
    env = dict(os.environ)
    if token:
        env["GH_TOKEN"] = token
    res = subprocess.run(["gh", *args], capture_output=True, text=True, env=env)
    if res.returncode != 0:
        raise RuntimeError(f"gh {' '.join(args)}: {res.stderr.strip()}")
    return res.stdout


def git(*args: str) -> str:
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout


def gate_run_for(repo: str, head_sha: str) -> tuple[dict[str, str] | None, str | None]:
    """(job name -> conclusion, base commit the run compared against) for the latest
    agent-pr-gate.yml run of head_sha; (None, None) when there is none."""
    runs = json.loads(gh("api", f"repos/{repo}/actions/workflows/{GATE_WORKFLOW}/runs?head_sha={head_sha}&event=pull_request&per_page=20"))
    runs = [r for r in runs.get("workflow_runs", []) if r.get("head_sha") == head_sha]
    if not runs:
        return None, None
    latest = max(runs, key=lambda r: (r["created_at"], r.get("run_attempt", 1)))
    jobs = json.loads(gh("api", f"repos/{repo}/actions/runs/{latest['id']}/jobs?per_page=100"))
    out: dict[str, str] = {}
    for j in jobs.get("jobs", []):
        out[j["name"]] = j.get("conclusion") if j.get("status") == "completed" else None
    prs = latest.get("pull_requests") or []
    base_sha = prs[0].get("base", {}).get("sha") if prs else None
    return out, base_sha


def package_moved_since(base_sha: str | None) -> bool:
    """True when main's R/EDI/ or python/ differ from base_sha (or it is unknown)."""
    if not base_sha:
        return True
    res = subprocess.run(["git", "diff", "--quiet", base_sha, "origin/main", "--", "R/EDI", "python"],
                         capture_output=True, text=True)
    return res.returncode != 0


def open_prs(repo: str, only: int | None) -> list[dict]:
    fields = "number,author,isDraft,baseRefName,headRefOid"
    if only is not None:
        items = [json.loads(gh("pr", "view", str(only), "-R", repo, "--json", fields))]
    else:
        items = json.loads(gh("pr", "list", "-R", repo, "--state", "open", "--base", "main", "--limit", "100", "--json", fields))
    return [{"number": p["number"], "author": p["author"]["login"], "draft": p["isDraft"],
             "base": p["baseRefName"], "head_sha": p["headRefOid"]} for p in items]


def already_approved(repo: str, number: int, head_sha: str) -> bool:
    reviews = json.loads(gh("api", f"repos/{repo}/pulls/{number}/reviews?per_page=100"))
    return any(r.get("state") == "APPROVED" and r.get("commit_id") == head_sha
               and r.get("user", {}).get("login") == "github-actions[bot]" for r in reviews)


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--repo", required=True)
    ap.add_argument("--agents", default="")
    ap.add_argument("--pr", type=int, default=None)
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--summary", default=None)
    args = ap.parse_args(argv)
    agents = {a.strip() for a in args.agents.split(",") if a.strip()}
    merge_token = os.environ.get("EDI_AUTOMERGE_TOKEN", "")
    apply = args.apply and bool(merge_token)

    lines = ["## Agent auto-merge", ""]
    if not agents:
        lines.append("No agent identities configured (repository variable EDI_AGENT_PR_AUTHORS): nothing to do.")
    lines.append("Mode: " + ("**merging**" if apply else "dry run (EDI_AGENT_AUTOMERGE is not 'on' or EDI_AUTOMERGE_TOKEN is unset): nothing is changed"))
    lines += ["", "| PR | author | route | action | reason |", "|---|---|---|---|---|"]

    git("fetch", "--quiet", "origin", "main")
    status = 0
    for pr in (open_prs(args.repo, args.pr) if agents else []):
        if pr["author"] not in agents:
            continue
        try:
            git("fetch", "--quiet", "origin", f"+refs/pull/{pr['number']}/head:refs/remotes/pr/{pr['number']}")
            route = amr.decide(".", "origin/main", pr["head_sha"], codeowners_rev="origin/main")
            jobs, moved = None, False
            if route["route"] in ("help-pages", "exact-match"):
                jobs, gate_base = gate_run_for(args.repo, pr["head_sha"])
                if jobs is not None:
                    git("fetch", "--quiet", "origin", gate_base or "main")
                    moved = package_moved_since(gate_base)
            action, reason = plan(pr, route, jobs, agents, moved)
        except Exception as e:  # noqa: BLE001 - any failure means: do not merge
            route, action, reason = {"route": "?"}, "skip", f"error while checking: {e}"
            status = 1
        if action == "merge" and apply:
            try:
                if not already_approved(args.repo, pr["number"], pr["head_sha"]):
                    gh("pr", "review", str(pr["number"]), "-R", args.repo, "--approve",
                       "--body", f"Agent PR gate cleared head {pr['head_sha'][:12]} ({reason}).")
                gh("pr", "merge", str(pr["number"]), "-R", args.repo, "--squash",
                   "--match-head-commit", pr["head_sha"], token=merge_token)
                action, reason = "merged", reason
            except RuntimeError as e:
                action, reason = "wait", f"merge refused (required checks or reviews pending?): {e}"
        elif action == "merge":
            action = "would merge"
        lines.append(f"| #{pr['number']} | {pr['author']} | {route['route']} | {action} | {reason.replace('|', '/')} |")

    text = "\n".join(lines) + "\n"
    print(text)
    if args.summary:
        with open(args.summary, "a") as fh:
            fh.write(text)
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
