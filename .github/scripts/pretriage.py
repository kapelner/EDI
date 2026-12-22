#!/usr/bin/env python3
"""Pre-triage the owner's queue: draft each pending decision from the owner's past rulings.

v1.1.0-TODO-282 (owner request 2026-12-01). Workflow: `.github/workflows/pretriage.yml`. The owner
confirms or overrides each draft; a draft never rules on its own.

Queue (every item the owner works through):
  audit-decision   open "decisions for you" of every audit (`<audit>/decisions_open.json` on audit-notes)
  audit-mechanical open mechanical findings (`<audit>/mechanical_open.json`)
  docs-scenario    open docs-scenario findings (`docs-scenarios/findings.jsonl`)
  pending-decision every section of `PENDING_DECISIONS.md`
  calibration      every TODO `triage_calibration_study.R` drafted (a `<!-- triage: <group> -->` marker under a
                   "## Drafted from calibration campaign ... (review)" heading of a release file)

Past rulings it drafts from: `COMPLETED_DECISIONS.md` (question, ruling, why), `audits/DISMISSED_DECISIONS.md`
(id and reason, with the dismissed item's text from the notes history), audit ids cited by release TODOs (the
TODO), `audits/research_triage.csv` (finding, decision, reason) and `calibration_study_accepted.csv` (one ruling
per class, metric and reason). For each item the most similar rulings (TF-IDF cosine) go to Claude (Sonnet,
Messages API) with the item, which drafts: the option, a one-line reason, the past rulings it follows and its
confidence.

Measured (the report's first section): each draft is logged on the audit-notes branch
(`pretriage/drafts.jsonl`). Once the owner rules on an item, the draft counts as accepted unchanged when the
ruling is the drafted option (the same option letter for a pending decision; filed / dismissed / fixed for an
audit item; kept / accepted / dropped for a calibration draft). Owner time is not observable; its proxy is
the median days from an item's first appearance to its ruling, for drafted items against items ruled before
the first draft.

    python3 .github/scripts/pretriage.py [--repo .] [--notes DIR] [--out report.md] [--no-api] [--limit N]
"""
import argparse
import csv
import datetime as dt
import hashlib
import io
import json
import math
import os
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audit_scores  # noqa: E402

NOTES_REF = "origin/audit-notes"
PENDING = "R/package_metadata/future_release_plans/PENDING_DECISIONS.md"
COMPLETED = "R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md"
DISMISSED = "R/package_metadata/audits/DISMISSED_DECISIONS.md"
TRIAGE = "R/package_metadata/audits/research_triage.csv"
CAL_ACCEPTED = "R/package_tests/calibration/calibration_study_accepted.csv"
RELEASE_GLOB = "R/package_metadata/future_release_plans/release_v*.md"
NOTES_DIR = "pretriage"
MODEL = "claude-sonnet-5-5"
PRICE = (2.00, 10.00, 0.10)    # $ per million input, output, cache-read tokens (plan_consistency.py PRICES)
K_RULINGS = 6
BATCH = 6
ITEM_CHARS = 2500
RULING_CHARS = 700
REDRAFT_DAYS = 60
AUDIT_OPTIONS = ["file as a release TODO", "dismiss (DISMISSED_DECISIONS.md)", "fix now"]
CAL_OPTIONS = ["keep the TODO", "accept the calibration (calibration_study_accepted.csv)", "drop the TODO"]
SCHEMA = {
    "type": "object", "required": ["drafts"],
    "properties": {"drafts": {"type": "array", "items": {
        "type": "object", "required": ["id", "option", "reason", "follows", "confidence"],
        "properties": {
            "id": {"type": "string"},
            "option": {"type": "string", "description": "one of the item's options, copied exactly"},
            "reason": {"type": "string", "description": "one line"},
            "follows": {"type": "array", "items": {"type": "string"},
                        "description": "refs of the past rulings this follows"},
            "confidence": {"type": "string", "enum": ["high", "medium", "low"]}}}}}}
SYSTEM = """You pre-triage the owner's queue for the EDI R package. For each item, draft the decision the owner \
would most likely make, judged only from the owner's past rulings shown with it. Pick exactly one of the item's \
options (copy it verbatim). Give a one-line reason in the owner's terms, and the refs of the past rulings you \
follow. Confidence: high when a past ruling is on the same question or the same kind of finding and points one \
way; medium when similar rulings agree but none is on the same question; low when the rulings conflict or none \
is close. Never invent a ruling or a ref. You draft; the owner decides."""


# ---------------------------------------------------------------- reading

def sh(*args, cwd=None, check=False):
    r = subprocess.run(list(args), cwd=cwd, capture_output=True, text=True)
    if check and r.returncode:
        raise RuntimeError(f"{' '.join(args[:4])}: {r.stderr.strip()[:300]}")
    return r.stdout if not r.returncode else ""


def read(repo, rel):
    p = Path(repo) / rel
    return p.read_text(errors="replace") if p.is_file() else ""


def sections(text):
    """{DECISION id: section text} from a decisions file."""
    out = {}
    parts = re.split(r'^<a id="(DECISION-[^"]+)"></a>\s*$', text, flags=re.M)
    for i in range(1, len(parts) - 1, 2):
        out[parts[i]] = parts[i + 1].split("\n## ")[0].strip()
    return out


def field(sec, name):
    m = re.search(rf"^- \*\*{name}:\*\*\s*(.+?)(?=^- \*\*|\Z)", sec, flags=re.M | re.S)
    return re.sub(r"\s+", " ", m.group(1)).strip() if m else ""


def options_of(sec):
    """The option labels of a pending decision ("(a) Exact: ...") or generic ones when it lists none."""
    body = field(sec, "Options") or field(sec, "Question") or sec
    marks = list(re.finditer(r"(?:^|[\s;:])\(([a-z])\)\s*", body))
    opts = []
    for i, m in enumerate(marks):
        end = marks[i + 1].start() if i + 1 < len(marks) else len(body)
        label = body[m.end():end].strip(" ;.")
        if label and m.group(1) not in [o[1] for o in opts]:
            opts.append(f"({m.group(1)}) {label[:90]}")
    return opts if len(opts) >= 2 else ["accept the recommendation", "reject it", "defer"]


def raised_date(sec):
    m = re.search(r"\*\*Raised:\*\*\s*(\d{4}-\d{2}-\d{2})", sec)
    return m.group(1) if m else ""


def letter(text):
    m = re.search(r"\(([a-z])\)", text or "")
    return m.group(1) if m else None


def queue_pending(repo):
    out = []
    for did, sec in sections(read(repo, PENDING)).items():
        out.append({"id": did, "queue": "pending-decision", "text": sec[:ITEM_CHARS], "options": options_of(sec),
                    "first_seen": raised_date(sec), "rec_letter": letter(field(sec, "Recommendation[^*]*"))})
    return out


def queue_audits(repo, notes_ref=NOTES_REF):
    out = []
    names = sh("git", "ls-tree", "-r", "--name-only", notes_ref, cwd=repo).split()
    dismissed = set(audit_scores.RULED_ID.findall(read(repo, DISMISSED)))
    cited = cited_now(repo)
    for path in names:
        audit, _, name = path.partition("/")
        if name not in ("decisions_open.json", "mechanical_open.json"):
            continue
        try:
            recs = json.loads(sh("git", "show", f"{notes_ref}:{path}", cwd=repo) or "{}")
        except json.JSONDecodeError:
            continue
        q = "audit-decision" if name.startswith("decisions") else "audit-mechanical"
        for did, rec in recs.items():
            if did in dismissed or did in cited:
                continue
            out.append({"id": did, "queue": q, "audit": audit, "text": f"[{audit}] " + str(rec.get("text", ""))[:ITEM_CHARS],
                        "options": AUDIT_OPTIONS, "first_seen": str(rec.get("first_seen", ""))[:10]})
    for line in sh("git", "show", f"{notes_ref}:docs-scenarios/findings.jsonl", cwd=repo).splitlines():
        try:
            r = json.loads(line)
        except json.JSONDecodeError:
            continue
        if r.get("status") != "open" or r["id"] in dismissed or r["id"] in cited:
            continue
        out.append({"id": r["id"], "queue": "docs-scenario", "audit": "docs-scenarios",
                    "text": f"[docs-scenarios/{r.get('area', '')}] {r.get('kind', '')}: {r.get('title', '')}"[:ITEM_CHARS],
                    "options": AUDIT_OPTIONS, "first_seen": str(r.get("date", ""))[:10]})
    return out


def calibration_markers(repo):
    """{group: {"pending": bool, "text": the drafted TODO, "file": release file}}."""
    out = {}
    for rel in sorted(Path(repo).glob(RELEASE_GLOB)):
        heading = ""
        lines = rel.read_text(errors="replace").splitlines()
        for i, line in enumerate(lines):
            if line.startswith("## "):
                heading = line
            m = re.search(r"<!-- triage: ([^ ]+) -->", line)
            if m:
                j = i
                while j > 0 and not lines[j].startswith("- ["):
                    j -= 1
                block = [lines[j]] + [l for l in lines[j + 1:j + 12] if l.startswith("  ")]
                out[m.group(1)] = {"pending": "(review)" in heading, "text": "\n".join(block)[:ITEM_CHARS],
                                   "file": rel.name}
    return out


def queue_calibration(repo):
    return [{"id": f"calibration:{g}", "queue": "calibration", "text": v["text"], "options": CAL_OPTIONS,
             "first_seen": ""} for g, v in calibration_markers(repo).items() if v["pending"]]


def cited_now(repo):
    out = set()
    for rel in Path(repo).glob(RELEASE_GLOB):
        out.update(audit_scores.RULED_ID.findall(rel.read_text(errors="replace")))
    return out


def todo_blocks_citing(repo):
    """{audit id: the first line of the release TODO that cites it}."""
    out = {}
    for rel in sorted(Path(repo).glob(RELEASE_GLOB)):
        ver = rel.stem.replace("release_", "").replace("_", ".")
        for block in re.split(r"\n(?=- \[[ xX]\] )", rel.read_text(errors="replace")):
            ids = audit_scores.RULED_ID.findall(block)
            if not ids:
                continue
            head = block.splitlines()[0]
            m = re.search(r"TODO-(\d+)", head)
            title = re.search(r"\*\*(.+?)\*\*", head)
            ref = f"{ver}-TODO-{m.group(1)}" if m else rel.name
            for i in ids:
                out.setdefault(i, f"{ref}: {title.group(1) if title else head[:120]}")
    return out


def past_rulings(repo, notes_ref=NOTES_REF):
    """[{ref, kind, text, ruling, reason}]."""
    out = []
    for did, sec in sections(read(repo, COMPLETED)).items():
        head = sec.splitlines()[0].replace("### ", "") if sec else did
        out.append({"ref": did, "kind": "decision", "text": head + " " + field(sec, "Context")[:400]
                    + " " + field(sec, "Question")[:300],
                    "ruling": field(sec, "Ruling")[:400], "reason": field(sec, "Why")[:400]})
    texts = {}
    for h in audit_scores.decision_history(repo, notes_ref).values():
        texts.update(h.get("texts") or {})
    for m in re.finditer(r"^- `([^`]+)`:\s*(.+?)(?=^- `|\Z)", read(repo, DISMISSED), flags=re.M | re.S):
        did, reason = m.group(1), re.sub(r"\s+", " ", m.group(2)).strip()
        out.append({"ref": did, "kind": "audit", "text": texts.get(did, did)[:600], "ruling": AUDIT_OPTIONS[1],
                    "reason": reason[:400]})
    for did, todo in todo_blocks_citing(repo).items():
        if did in texts:
            out.append({"ref": did, "kind": "audit", "text": texts[did][:600], "ruling": AUDIT_OPTIONS[0],
                        "reason": todo[:300]})
    tri = read(repo, TRIAGE)
    for r in csv.DictReader(io.StringIO(tri)) if tri else []:
        out.append({"ref": r["finding_id"], "kind": "research", "text": r.get("finding", ""),
                    "ruling": r.get("decision", ""), "reason": (r.get("reason") or "")[:400]})
    cal = read(repo, CAL_ACCEPTED)
    seen = Counter()
    for r in csv.DictReader(io.StringIO(cal)) if cal else []:
        key = (r.get("inf_class"), r.get("metric"), r.get("reason"))
        seen[key] += 1
        if seen[key] == 1:
            out.append({"ref": f"calibration-accepted:{r.get('inf_class')}/{r.get('metric')}", "kind": "calibration",
                        "text": f"{r.get('inf_class')} {r.get('inf_procedure')} {r.get('metric')} {r.get('response_type')}",
                        "ruling": CAL_OPTIONS[1], "reason": (r.get("reason") or "")[:400]})
    return out


# ---------------------------------------------------------------- retrieval (pure)

TOKEN = re.compile(r"[A-Za-z][A-Za-z0-9_]{2,}")
STOP = set("the and for with that this from are not but was were has have its into than then when which while "
           "only also any all one two can may must should would could does did done each per via".split())


def tokens(text):
    return [t.lower() for t in TOKEN.findall(text or "") if t.lower() not in STOP]


class Index:
    def __init__(self, docs):
        self.docs = docs
        self.tf = [Counter(tokens(d["text"] + " " + d.get("reason", ""))) for d in docs]
        df = Counter(t for tf in self.tf for t in tf)
        n = max(1, len(docs))
        self.idf = {t: math.log((1 + n) / (1 + c)) + 1 for t, c in df.items()}
        self.norm = [math.sqrt(sum((c * self.idf[t]) ** 2 for t, c in tf.items())) or 1.0 for tf in self.tf]

    def top(self, text, k=K_RULINGS, prefer=None):
        q = Counter(tokens(text))
        qn = math.sqrt(sum((c * self.idf.get(t, 0)) ** 2 for t, c in q.items())) or 1.0
        scored = []
        for i, tf in enumerate(self.tf):
            dot = sum(c * self.idf.get(t, 0) * tf.get(t, 0) * self.idf.get(t, 0) for t, c in q.items())
            s = dot / (qn * self.norm[i])
            if prefer and self.docs[i]["kind"] == prefer:
                s *= 1.25
            if s > 0:
                scored.append((s, i))
        scored.sort(key=lambda x: (-x[0], x[1]))
        return [(round(s, 3), self.docs[i]) for s, i in scored[:k]]


PREFER = {"pending-decision": "decision", "audit-decision": "audit", "audit-mechanical": "audit",
          "docs-scenario": "audit", "calibration": "calibration"}


QUEUE_ORDER = ["pending-decision", "calibration", "audit-decision", "docs-scenario", "audit-mechanical"]
MAX_ITEMS = 150


def prioritize(items, cap=MAX_ITEMS):
    """Pending decisions and calibration drafts first, then audit decisions, docs-scenario findings and mechanical
    findings; within a queue, round-robin over the audits (oldest first in each), so one audit's thousand
    mechanical findings cannot crowd out the rest. At most `cap` items (0 = all)."""
    out = []
    for q in QUEUE_ORDER:
        by_audit = {}
        for it in sorted((x for x in items if x["queue"] == q), key=lambda x: (x.get("first_seen") or "", x["id"])):
            by_audit.setdefault(it.get("audit", ""), []).append(it)
        lanes = [by_audit[k] for k in sorted(by_audit)]
        i = 0
        while any(lanes):
            for lane in lanes:
                if len(lane) > i:
                    out.append(lane[i])
            i += 1
            lanes = [l for l in lanes if len(l) > i]
    return out[:cap] if cap else out


def item_hash(item):
    return hashlib.sha256((item["text"] + "|".join(item["options"])).encode()).hexdigest()[:16]


def due(items, log, now, redraft_days=REDRAFT_DAYS):
    """Items with no draft, a changed text, or a draft older than redraft_days."""
    last = {}
    for d in log:
        last[d["id"]] = d
    out = []
    for it in items:
        d = last.get(it["id"])
        age = audit_scores.days_between(d.get("drafted_at"), now.isoformat()) if d else None
        if d is None or d.get("hash") != item_hash(it) or (age is not None and age > redraft_days):
            out.append(it)
    return out


def user_message(batch, index):
    parts = ["Draft a decision for each item below. Answer JSON matching the schema, one draft per item id.\n"]
    for it in batch:
        parts.append(f"## Item `{it['id']}` ({it['queue']})\n\n{it['text']}\n\nOptions:\n"
                     + "\n".join(f"- {o}" for o in it["options"]))
        parts.append("\nPast rulings (most similar first):")
        for score, r in index.top(it["text"], prefer=PREFER.get(it["queue"])):
            parts.append(f"- ref `{r['ref']}` ({r['kind']}, similarity {score}): {r['text'][:RULING_CHARS]} "
                         f"→ ruling: {r['ruling'][:300]}" + (f"; why: {r['reason'][:300]}" if r.get("reason") else ""))
        parts.append("")
    return "\n".join(parts)


def clean_drafts(raw, batch):
    """Keep one well-formed draft per item of the batch; an option not among the item's is dropped."""
    by_id = {it["id"]: it for it in batch}
    out = {}
    for d in (raw or {}).get("drafts") or []:
        it = by_id.get(d.get("id"))
        if not it or d["id"] in out:
            continue
        opt = str(d.get("option", "")).strip()
        match = next((o for o in it["options"] if o == opt or (letter(opt) and letter(o) == letter(opt))
                      or o.split(" (")[0] == opt.split(" (")[0]), None)
        if not match:
            continue
        out[d["id"]] = {"id": d["id"], "option": match, "reason": str(d.get("reason", ""))[:300],
                        "follows": [str(x) for x in d.get("follows") or []][:6],
                        "confidence": d.get("confidence") if d.get("confidence") in ("high", "medium", "low") else "low"}
    return list(out.values())


# ---------------------------------------------------------------- measuring the drafts (pure)

def outcome_of(item_id, queue, state):
    """The owner's ruling on an item, as one of its options, or None while undecided.
    state: {"completed": {id: section}, "dismissed": set, "cited": set, "audit_open": set, "cal": {group: marker},
    "cal_accepted_groups": set}."""
    if queue == "pending-decision":
        sec = state["completed"].get(item_id)
        if sec is None:
            return None
        return field(sec, "Ruling") or "ruled"
    if queue == "calibration":
        g = item_id.split(":", 1)[1]
        m = state["cal"].get(g)
        if m is None:
            return CAL_OPTIONS[1] if g in state["cal_accepted_groups"] else CAL_OPTIONS[2]
        return None if m["pending"] else CAL_OPTIONS[0]
    if item_id in state["dismissed"]:
        return AUDIT_OPTIONS[1]
    if item_id in state["cited"]:
        return AUDIT_OPTIONS[0]
    if item_id not in state["audit_open"]:
        return AUDIT_OPTIONS[2]
    return None


def agrees(draft_option, ruling, queue, rec_letter=None):
    if queue == "pending-decision":
        a, b = letter(draft_option), letter(ruling)
        if draft_option == "accept the recommendation" and rec_letter and b:
            return rec_letter == b
        if draft_option == "reject it" and rec_letter and b:
            return rec_letter != b
        if a and b:
            return a == b
        return draft_option.split(" ")[0].lower() in (ruling or "").lower()
    return draft_option == ruling


def measure(log, state):
    """Share of drafts the owner accepted unchanged, over items ruled since their (latest) draft."""
    latest = {}
    for d in log:
        latest[d["id"]] = d
    ruled = agree = 0
    by_conf = {}
    for d in latest.values():
        r = outcome_of(d["id"], d["queue"], state)
        if r is None:
            continue
        ruled += 1
        ok = agrees(d["option"], r, d["queue"], d.get("rec_letter"))
        agree += ok
        c = by_conf.setdefault(d.get("confidence", "low"), [0, 0])
        c[0] += 1
        c[1] += ok
    return {"drafted": len(latest), "ruled": ruled, "accepted_unchanged": agree,
            "share": round(agree / ruled, 3) if ruled else None, "by_confidence": by_conf}


# ---------------------------------------------------------------- report

def render(items, drafts_now, log, metrics, days, generated, cost):
    by_id = {d["id"]: d for d in log}
    by_id.update({d["id"]: d for d in drafts_now})
    lines = ["# Pre-triage drafts", "",
             f"Updated {generated:%Y-%m-%d %H:%M} UTC by `.github/workflows/pretriage.yml` (v1.1.0-TODO-282). Each item "
             "of your queue has a drafted decision, made only from your past rulings, with the rulings it follows "
             "and its confidence. **A draft never rules:** decide each item as usual (move a pending decision to "
             "`COMPLETED_DECISIONS.md`, cite an audit id in a release TODO, list it in `DISMISSED_DECISIONS.md`, ...). "
             "Edited in place; do not edit by hand.", "",
             "## How the drafts are doing", ""]
    if metrics["ruled"]:
        lines.append(f"- You have ruled on {metrics['ruled']} drafted item(s) so far and took the drafted option "
                     f"unchanged on {metrics['accepted_unchanged']} ({100 * metrics['share']:.0f}%).")
        for c in ("high", "medium", "low"):
            n, ok = metrics["by_confidence"].get(c, [0, 0])
            if n:
                lines.append(f"  - {c} confidence: {ok}/{n}")
    else:
        lines.append("- No drafted item has been ruled on yet.")
    d0, d1 = days
    lines.append(f"- Median days from an item's first appearance to your ruling: {fmt_days(d1)} for drafted items, "
                 f"{fmt_days(d0)} for items ruled before the first draft (a proxy for your time per item, which "
                 "cannot be observed).")
    lines.append(f"- This update cost about ${cost:.2f} (Sonnet, list prices).")
    order = ["pending-decision", "audit-decision", "audit-mechanical", "docs-scenario", "calibration"]
    titles = {"pending-decision": "Pending decisions (PENDING_DECISIONS.md)", "audit-decision": "Audit decisions",
              "audit-mechanical": "Audit mechanical findings", "docs-scenario": "Docs-scenario findings",
              "calibration": "Calibration drafts awaiting review"}
    for q in order:
        mine = [it for it in items if it["queue"] == q]
        if not mine:
            continue
        drafted = [it for it in mine if it["id"] in by_id]
        lines += ["", f"## {titles[q]} ({len(mine)}; {len(drafted)} drafted)", "",
                  "<details><summary>drafts</summary>", ""]
        for it in sorted(drafted, key=lambda x: x["id"]):
            d = by_id[it["id"]]
            follows = ", ".join(f"`{f}`" for f in d.get("follows") or []) or "none"
            lines.append(f"- `{it['id']}` · **{d['option']}** · {d.get('confidence', 'low')} confidence · "
                         f"{d.get('reason', '')} (follows {follows})")
        lines += ["", "</details>"]
    return "\n".join(lines) + "\n"


def fmt_days(x):
    return "n/a" if x is None else f"{x:.1f}"


# ---------------------------------------------------------------- the API

def call(client, user):
    resp = client.messages.create(
        model=MODEL, max_tokens=8000, system=SYSTEM, messages=[{"role": "user", "content": user}],
        output_config={"format": {"type": "json_schema", "schema": SCHEMA}})
    u = resp.usage
    cost = ((getattr(u, "input_tokens", 0) or 0) * PRICE[0] + (getattr(u, "output_tokens", 0) or 0) * PRICE[1]
            + (getattr(u, "cache_read_input_tokens", 0) or 0) * PRICE[2]) / 1e6
    text = next((b.text for b in resp.content if getattr(b, "type", "") == "text"), "")
    try:
        return json.loads(text), cost
    except ValueError:
        return None, cost


# ---------------------------------------------------------------- the issue

LABEL = "pretriage"
TITLE = "Pre-triage drafts"
MAX_BODY = 60000


def publish(repo_slug, body, run_link=""):
    """One pinned issue (label `pretriage`), edited in place."""
    import audit_common as ac
    body = ac.fit_body(body, run_link, MAX_BODY)
    gh = lambda *x, **kw: subprocess.run(["gh", *x, "--repo", repo_slug], capture_output=True, text=True, **kw)
    num = gh("issue", "list", "--label", LABEL, "--state", "all", "--limit", "1", "--json", "number",
             "--jq", ".[0].number // empty").stdout.strip()
    if num:
        gh("issue", "edit", num, "--body-file", "-", input=body, check=True)
        gh("issue", "reopen", num)
        return num
    gh("label", "create", LABEL, "--color", "0E8A16", "--description", "Drafted decisions for the owner's queue")
    r = gh("issue", "create", "--title", TITLE, "--label", LABEL, "--body-file", "-", input=body, check=True)
    num = r.stdout.strip().rstrip("/").split("/")[-1]
    gh("issue", "pin", num)
    return num


# ---------------------------------------------------------------- main

def read_log(notes):
    p = Path(notes) / NOTES_DIR / "drafts.jsonl" if notes else None
    if not p or not p.is_file():
        return []
    out = []
    for line in p.read_text().splitlines():
        try:
            out.append(json.loads(line))
        except json.JSONDecodeError:
            continue
    return out


def state_now(repo, items):
    cal_acc = read(repo, CAL_ACCEPTED)
    groups = {cal_group(r) for r in csv.DictReader(io.StringIO(cal_acc))} if cal_acc else set()
    return {"completed": sections(read(repo, COMPLETED)),
            "dismissed": set(audit_scores.RULED_ID.findall(read(repo, DISMISSED))),
            "cited": cited_now(repo),
            "audit_open": {it["id"] for it in items if it["queue"].startswith(("audit", "docs"))},
            "cal": calibration_markers(repo), "cal_accepted_groups": groups}


def cal_group(r):
    """A calibration_study_accepted.csv row's triage group id (`<response type>/<class without Inference>/
    <procedure>/<metric>`, as triage_calibration_study.R writes it in its marker)."""
    cls = re.sub(r"^Inference", "", r.get("inf_class") or "")
    return f"{r.get('response_type')}/{cls}/{r.get('inf_procedure')}/{r.get('metric')}"


def ruling_latency(repo, log):
    """(median days to ruling before the first draft, median for drafted items since): audit items only, whose
    first appearance and ruling dates are known (audit_scores.ruling_dates and the notes history)."""
    first = min(d["drafted_at"] for d in log) if log else "9999"   # no draft yet: every ruling is "before"
    drafted = {d["id"] for d in log}
    rul = audit_scores.ruling_dates(repo)
    raised = {}
    for h in audit_scores.decision_history(repo).values():
        for did, (_run, at) in (h.get("raised") or {}).items():
            raised[did] = at
    before, after = [], []
    for kind in ("cited", "dismissed"):
        for did, at in rul[kind].items():
            if did not in raised:
                continue
            d = audit_scores.days_between(raised[did], at)
            if str(at) < first:
                before.append(d)
            elif did in drafted:
                after.append(d)
    return audit_scores.median(before), audit_scores.median(after)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--repo", default=".")
    ap.add_argument("--notes-ref", default=NOTES_REF)
    ap.add_argument("--notes", help="audit-notes checkout: drafts are logged in <notes>/pretriage/drafts.jsonl")
    ap.add_argument("--out", default="pretriage.md")
    ap.add_argument("--no-api", action="store_true", help="no drafting: the queue, the retrieval and the measures")
    ap.add_argument("--limit", type=int, default=MAX_ITEMS, help="draft at most this many items a run (0 = all due)")
    ap.add_argument("--publish", action="store_true", help="edit the pinned `pretriage` issue (CI)")
    ap.add_argument("--show-prompt", action="store_true", help="print the first batch's message (with --no-api)")
    a = ap.parse_args(argv)
    now = dt.datetime.now(dt.timezone.utc)
    items = queue_pending(a.repo) + queue_audits(a.repo, a.notes_ref) + queue_calibration(a.repo)
    log = read_log(a.notes)
    todo = prioritize(due(items, log, now), a.limit)
    index = Index(past_rulings(a.repo, a.notes_ref))
    print(f"{len(items)} item(s) in the queue, {len(todo)} due for a draft; {len(index.docs)} past ruling(s)")
    new, cost = [], 0.0
    batches = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    if a.no_api:
        if a.show_prompt and batches:
            print(user_message(batches[0], index))
    else:
        import anthropic
        client = anthropic.Anthropic()
        for b in batches:
            raw, c = call(client, user_message(b, index))
            cost += c
            stamp = now.isoformat(timespec="seconds")
            for d in clean_drafts(raw, b):
                it = next(x for x in b if x["id"] == d["id"])
                new.append({**d, "queue": it["queue"], "hash": item_hash(it), "drafted_at": stamp, "model": MODEL,
                            "rec_letter": it.get("rec_letter"),
                            "run": os.environ.get("GITHUB_RUN_ID", "")})
    if a.notes and new:
        p = Path(a.notes) / NOTES_DIR / "drafts.jsonl"
        p.parent.mkdir(parents=True, exist_ok=True)
        with p.open("a") as fh:
            for d in new:
                fh.write(json.dumps(d, sort_keys=True) + "\n")
    full_log = log + new
    metrics = measure(full_log, state_now(a.repo, items))
    report = render(items, new, log, metrics, ruling_latency(a.repo, full_log), now, cost)
    Path(a.out).write_text(report)
    if a.publish:
        server = os.environ.get("GITHUB_SERVER_URL", "https://github.com")
        slug = os.environ.get("GITHUB_REPOSITORY", "kapelner/EDI")
        link = f"{server}/{slug}/actions/runs/{os.environ.get('GITHUB_RUN_ID', '')}"
        print(f"issue #{publish(slug, report, link)}")
    print(f"{len(new)} new draft(s); ${cost:.2f}; drafts accepted unchanged: {metrics['accepted_unchanged']}/{metrics['ruled']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
