"""Audit scores (monthly, PR, no Claude): v1.1.0-TODO-278.

Rewrites `R/package_metadata/audits/audit_scores.csv` (one row per audit run: findings raised, accepted,
dismissed, resolved and still open; model cost; wall and runner time; days to ruling and to merge) and
`R/package_metadata/audits/audit_scores.md` (the audits ranked by accepted findings per dollar over the
last 90 days). The work is `.github/scripts/audit_scores.py`; this module runs it in the finish stage,
so the framework opens or updates ONE PR (label `audit-scores`) with the two files.

Runs in `apply`, not `mechanical`: it reads every audit's job logs, which needs the finish job's
`actions` permission, and it must run once per run, not in prepare and again in finish.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import audit_scores  # noqa: E402

SPEC = {
    "name": "scores",
    "title": "Audit scores",
    "report": "pr",
    "claude": False,
}


def apply(ctx, results, mech):
    rows, report = audit_scores.compute(str(ctx.repo))
    audit_scores.write_csv(ctx.path(audit_scores.CSV_PATH), rows)
    ctx.path(audit_scores.REPORT_PATH).write_text(report)
    section = report.split("\n## ", 2)[1] if report.count("\n## ") >= 1 else ""
    summary = (f"{len(rows)} run row(s) in `{audit_scores.CSV_PATH}`; full ranking in "
               f"`{audit_scores.REPORT_PATH}`.\n\n#### " + section.strip())
    return {"summary": summary, "applied": [f"rewrote `{audit_scores.CSV_PATH}` and `{audit_scores.REPORT_PATH}`"]}
