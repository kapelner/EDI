"""Plan-consistency audit: do the release TODOs, their plans and the owner's rulings agree?

Plan: R/package_metadata/new_feature_plans/v1_1_0/plan_consistency_audit.md (v1.1.0-TODO-273).
Rulings: DECISION-v1.1.0-TODO-273a (issue plus one PR with the mechanical decision-file fixes) and
DECISION-v1.1.0-TODO-273b (weekly cascade over every cluster not in the content-hash cache; Haiku and
Sonnet both screen since the 2026-11-29 amendment), both in R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md.

Two stages.

Mechanical (no API, whole corpus, every run): decision pointers and anchors (M1), the ordering rule
of the two decision files (M2), ticked TODOs that still carry a pending decision (M3), plans scheduled
in two releases or filed in the wrong release folder (M4), open TODOs that depend on a TODO of a later
release (M5), citations of TODOs that no release file has (M6). The M1/M2 cases with one right answer
are fixed in the work tree (the PR); the rest are reported.

Cascade (`SPEC["runner"] == "api"`): units are clusters, one per open release TODO (the TODO, the
plan sections it links, the rulings it cites, its release's standing constraints, the open TODOs that
share a plan, a class or a citation with it), plus one unit per standing-constraint bullet (the bullet
against its release's open TODO titles). A unit's hash leaves out the TODO's own number and the
standing constraints, so a renumbering or an edit to "Standing constraints" does not re-check
unchanged clusters; the prompt, schema and model ids are in every hash, so changing them re-checks
everything once. `run_batch` calls the Messages API per unit: Haiku 5.5 and Sonnet 5.5 screen it
independently, Sonnet 5.5 verifies the union of their candidates, Opus 5.5 rules on what the verify confirms
(DECISION-v1.1.0-TODO-273b as amended 2026-11-29). `apply` keeps a finding only if both of
its quotes are found at (or within 3 lines of) the lines it cites.

Stdlib only, except `run_batch`, which imports the `anthropic` SDK (installed in the batch job).
"""
import json
import os
import re
from pathlib import Path

import audit_common as ac
from audits import todo_status as ts

SPEC = {
    "name": "plan-consistency",
    "title": "Plan-consistency audit",
    "report": "pr",
    "issue_with_pr": True,       # the standing issue every run, plus a PR when there are fixes
    "claude": True,
    "runner": "api",             # audit.yml runs run_batch() instead of a Claude Code agent
    "model": "cascade",
    "batch_size": 20,            # units per matrix job; each unit is 2-4 sequential API calls (two screens, then
                                 # verify and rule when flagged), so 40 could near the 55-minute job limit
    "cycle_weeks": 1000000,      # no rotation: only units whose content hash changed are re-checked
    "max_batches": 80,           # 1600 units: no practical cap (DECISION-v1.1.0-TODO-273b)
    "timeout_minutes": 50,
    "tools": "",
    "max_turns": 1,
}

META = "R/package_metadata"
RELEASES_DIR = f"{META}/future_release_plans"
PENDING = f"{RELEASES_DIR}/PENDING_DECISIONS.md"
COMPLETED = f"{RELEASES_DIR}/COMPLETED_DECISIONS.md"
PLAN_DIRS = (f"{META}/new_feature_plans/", f"{META}/bug_fix_plans/")
MASTER = f"{META}/new_feature_plans/_master.md"
PROMPT = ".github/prompts/audit_plan_consistency.md"
SCHEMA = ".github/prompts/audit_plan_consistency.schema.json"

CLUSTER_RULES = "2026-11-29.2"   # bump when a unit's contents or the cascade change; .2 = Haiku + Sonnet screens
MAX_PLAN_LINES = 600             # whole plan up to this; longer plans: header + named sections
MAX_UNIT_CHARS = 240_000         # ~60k tokens: stays under Haiku's 100K-token price step
MAX_NEIGHBOURS = 15
QUOTE_WINDOW = 3                 # a quote may sit this many lines from the line it cites
MIN_QUOTE = 12

KINDS = ("against-ruling", "against-standing-constraint", "incompatible-open-items", "todo-vs-plan",
         "ordering", "superseded-unmarked")

# List prices per million tokens (2026-11): input, output, cache read; cache writes are 1.25x input.
# Haiku 5.5 costs 5x above HAIKU_LONG_PROMPT prompt tokens (see price()).
PRICES = {
    ac.HAIKU: (0.10, 0.50, 0.01),
    ac.SONNET: (2.00, 10.00, 0.10),
    ac.OPUS: (4.00, 20.00, 0.20),
}
HAIKU_LONG_PROMPT = 100_000      # above this many prompt tokens Haiku 5.5 costs $0.50 / $2.50
# Two independent screens per unit (DECISION-v1.1.0-TODO-273b, amended 2026-11-29: in the trial Haiku alone caught
# 14 and Sonnet alone 19 of the 22 real contradictions the two found together); the union of their candidates goes
# to one Sonnet verify, then to Opus.
SCREENS = (("screen_haiku", ac.HAIKU, "medium"), ("screen_sonnet", ac.SONNET, "medium"))
STAGES = (("verify", ac.SONNET, "medium"), ("rule", ac.OPUS, "high"))

DECISION_ANCHOR = re.compile(r'^<a id="(DECISION-v(\d+(?:\.\d+)*)-TODO-(\d+)([a-z]?))"></a>\s*$')
DECISION_REF = re.compile(r"DECISION-v\d+(?:\.\d+)*-TODO-\d+[a-z]?")
ROW = re.compile(r"^\| \[(DECISION-[^\]]+)\]\(#\1\) \|")
PENDING_PTR = re.compile(r"^(\s*)- Owner decision pending: \[(DECISION-[^\]]+)\]\((\w+_DECISIONS\.md)#\2\)(.*)$")
DECIDED_PTR = re.compile(r"^(\s*)- Decided [^\n]*?\[(DECISION-[^\]]+)\]\((\w+_DECISIONS\.md)#\2\)")
RULING = re.compile(r"\*\*Ruling:\*\*\s*(.*?),\s*([^,]+?),\s*(\d{4}-\d{2}-\d{2})\s*:")
TODO_CITE = re.compile(r"(?<![\w-])v(\d+\.\d+\.\d+)-TODO-(\d+[a-z]?)\b")
DEP_EDGE = re.compile(r"\b(follows|after|blocked by|depends on|requires)\s+\[?v(\d+\.\d+\.\d+)-TODO-(\d+[a-z]?)", re.I)
PLAN_LINE = re.compile(r"^\s*-\s*Plans?:\s*(.*)$", re.M)
MD_PATH = re.compile(r"[\w./-]+\.md")
CLASS_NAME = re.compile(r"\b(?:Inference|Design)[A-Z]\w{3,}")
HEADING = re.compile(r"^(#{1,6}) (.*)$")
HISTORICAL = re.compile(r"historical|superseded|\bmoved\b|archive", re.I)
STATUS_HEAD = re.compile(r"status|as built|decided|ruling", re.I)
PLAN_RELEASE = re.compile(r"\*\*Release:\*\*\s*v(\d+\.\d+\.\d+)-TODO-(\d+[a-z]?)")
TODO_ID_LINE = re.compile(r"^\s*[-*+] \[[ xX]\]\s*(?:~~)?TODO-(\d+[a-z]?(?:\.\d+[a-z]?)?)(?![\w])")


# ---------------------------------------------------------------- small helpers

def _norm(s):
    return re.sub(r"\s+", " ", s or "").strip()


def _vt(label):
    return tuple(int(x) for x in re.findall(r"\d+", label))


def _release_label(relfile):
    m = ts.RELEASE_FILE.search(relfile)
    return "v" + ".".join(m.groups()) if m else None


def _release_file(version):
    return f"{RELEASES_DIR}/release_v{version.replace('.', '_')}.md"


def _id_free(body):
    """A TODO's text without its own number and the audit notes, so a renumbering is not an edit."""
    body = ts.strip_notes(body)
    return re.sub(r"^(\s*[-*+] \[[ xX]\]\s*)TODO-\S+", r"\1", body, count=1)


def _title(first_line):
    """The bold title of a TODO line, else the line without its checkbox and number."""
    m = re.search(r"\*\*(.+?)\*\*", first_line)
    t = m.group(1) if m else re.sub(r"^\s*[-*+] \[[ xX]\]\s*(?:~~)?TODO-\S+\s*", "", first_line)
    return _norm(t)


def _numbered(path, lines, start=1):
    """Lines with their file line numbers, the form the agents cite (`path:line`)."""
    return "\n".join(f"{start + i:>5}| {ln}" for i, ln in enumerate(lines))


def version_hash(repo):
    """Prompt, schema, models and cluster rules: changing any of them re-checks every unit once."""
    parts = [CLUSTER_RULES, ac.HAIKU, ac.SONNET, ac.OPUS]
    for p in (PROMPT, SCHEMA):
        try:
            parts.append(Path(repo, p).read_text())
        except OSError:
            parts.append("missing")
    return ac.text_hash(*parts)


# ---------------------------------------------------------------- decision files

def order_key(did):
    """The ordering rule's key: release, then TODO number. Suffix letters are left in the file's own order
    (PENDING lists f, e, d...; COMPLETED mostly a, b...; the rule does not say), so sorting is stable."""
    k = decision_key(did)
    return (k[0], k[1])


def decision_key(did):
    m = re.match(r"DECISION-v(\d+(?:\.\d+)*)-TODO-(\d+)([a-z]?)$", did)
    if not m:
        return ((), 0, "")
    return (_vt(m.group(1)), int(m.group(2)), m.group(3))


def parse_decisions(text):
    """{"lines": [...], "rows": [(line_no, id)], "blocks": [{"label", "start", "end", "sections":
    [{"id", "start", "end"}]}], "sections": {id: (start, end)}} with 0-based line indices; a block or
    section runs to the line before the next one starts."""
    lines = text.splitlines()
    rows, blocks, sections = [], [], {}
    cur = None
    for i, ln in enumerate(lines):
        m = ROW.match(ln)
        if m:
            rows.append((i, m.group(1)))
            continue
        hm = re.match(r"^## (v\d+(?:\.\d+)*)\s*$", ln)
        if hm:
            if cur:
                cur["end"] = i
            cur = {"label": hm.group(1), "start": i, "end": len(lines), "sections": []}
            blocks.append(cur)
            continue
        am = DECISION_ANCHOR.match(ln)
        if am and cur:
            if cur["sections"]:
                cur["sections"][-1]["end"] = i
            cur["sections"].append({"id": am.group(1), "start": i, "end": cur["end"]})
    for b in blocks:
        if b["sections"]:
            b["sections"][-1]["end"] = b["end"]
        for s in b["sections"]:
            sections[s["id"]] = (s["start"], s["end"])
    return {"lines": lines, "rows": rows, "blocks": blocks, "sections": sections}


def section_text(parsed, did):
    se = parsed["sections"].get(did)
    return "\n".join(parsed["lines"][se[0]:se[1]]).rstrip() if se else ""


def section_heading(parsed, did):
    se = parsed["sections"].get(did)
    if not se:
        return ""
    for ln in parsed["lines"][se[0]:se[1]]:
        m = re.match(r"^###\s+" + re.escape(did) + r":\s*(.*)$", ln)
        if m:
            return m.group(1).strip()
    return ""


def row_cells(parsed, did):
    for i, rid in parsed["rows"]:
        if rid == did:
            return [c.strip() for c in parsed["lines"][i].strip().strip("|").split("|")]
    return None


def reorder(parsed):
    """The file text with release blocks (newest first), their sections and the summary rows put in the
    ordering rule (TODO numbers highest first, suffix letters last first); None when already in order."""
    lines = parsed["lines"]
    out = list(lines)
    changed = False
    # rows: one contiguous table expected
    if parsed["rows"]:
        idx = [i for i, _ in parsed["rows"]]
        if idx == list(range(idx[0], idx[-1] + 1)):
            want = sorted(parsed["rows"], key=lambda r: order_key(r[1]), reverse=True)
            if [r[1] for r in want] != [r[1] for r in parsed["rows"]]:
                for slot, (i, _) in zip(idx, want):
                    out[slot] = lines[i]
                changed = True
    blocks = parsed["blocks"]
    if blocks:
        bstart, bend = blocks[0]["start"], blocks[-1]["end"]
        rebuilt = []
        order = sorted(blocks, key=lambda b: _vt(b["label"]), reverse=True)
        for b in order:
            secs = b["sections"]
            head_end = secs[0]["start"] if secs else b["end"]
            rebuilt += lines[b["start"]:head_end]
            for s in sorted(secs, key=lambda s: order_key(s["id"]), reverse=True):
                chunk = lines[s["start"]:s["end"]]
                while chunk and not chunk[-1].strip():
                    chunk = chunk[:-1]
                rebuilt += chunk + [""]
        orig = lines[bstart:bend]
        if [l for l in rebuilt if l.strip()] != [l for l in orig if l.strip()]:
            # keep a trailing blank line structure close to the original
            out = out[:bstart] + rebuilt + out[bend:]
            changed = True
    if not changed:
        return None
    text = "\n".join(out).rstrip("\n") + "\n"
    return re.sub(r"\n{3,}", "\n\n", text)


# ---------------------------------------------------------------- corpus

_STATE = {}


def corpus(repo):
    """Everything both stages read, parsed once per process."""
    repo = Path(repo)
    key = str(repo.resolve())
    if key in _STATE:
        return _STATE[key]
    st = ts.load_todo_state(repo)
    read = lambda p: (repo / p).read_text(errors="replace") if (repo / p).is_file() else ""
    rel_text = {r["file"]: read(r["file"]) for r in st["releases"]}
    pend, comp = read(PENDING), read(COMPLETED)
    plans = {}
    for f in ac.tracked_files(*PLAN_DIRS, cwd=repo):
        if f.endswith(".md") and "/graft/" not in f:
            plans.setdefault(os.path.basename(f), []).append(f)
    # every TODO id per release file, nested checkboxes and moved stubs included
    todo_ids = {}
    for f, t in rel_text.items():
        ids = set()
        for ln in t.splitlines():
            m = TODO_ID_LINE.match(ln)
            if m:
                ids.add(m.group(1))
        todo_ids[f] = ids
    out = {"repo": repo, "state": st, "rel_text": rel_text, "pending_text": pend, "completed_text": comp,
           "pending": parse_decisions(pend), "completed": parse_decisions(comp), "plans": plans,
           "todo_ids": todo_ids, "read": read}
    _STATE[key] = out
    return out


def open_items(c, unreleased_only=True):
    """(release state, item) for each open, non-pointer, top-level TODO."""
    out = []
    for r in c["state"]["releases"]:
        if unreleased_only and r["released"]:
            continue
        for it in c["state"]["items"].get(r["file"], []):
            if it["checked"] or it["pointer"] or not it["todo"]:
                continue
            out.append((r, it))
    return out


def resolve_plan(c, tok, release_label=None):
    base = os.path.basename(tok)
    opts = c["plans"].get(base, [])
    if "/" in tok:
        for o in opts:
            if o.endswith(tok.lstrip("./").replace("../", "")):
                return o
    if len(opts) == 1:
        return opts[0]
    if release_label:
        own = [o for o in opts if f"/{release_label.replace('.', '_')}/" in o]
        if len(own) == 1:
            return own[0]
    return None


def linked_plans(c, body, release_label):
    out = []
    for tok in set(MD_PATH.findall(body)):
        p = resolve_plan(c, tok, release_label)
        if p and p != MASTER:
            out.append(p)
    return sorted(set(out))


def plan_of(c, body, release_label):
    """Plans named on the TODO's own `Plan:` line(s)."""
    out = []
    for m in PLAN_LINE.finditer(body):
        for tok in MD_PATH.findall(m.group(1)):
            p = resolve_plan(c, tok, release_label)
            if p:
                out.append(p)
    return sorted(set(out))


# ---------------------------------------------------------------- mechanical stage

def _mf(unit, kind, key, text, fix=None):
    f = {"unit": unit, "kind": kind, "key": key, "text": text}
    if fix:
        f["fix"] = fix
    return f


def _enclosing_item(items, line_no):
    for it in items:
        if it["line"] <= line_no <= it["end_line"]:
            return it
    return None


def check_decisions(c):
    """M1 and M2."""
    out = []
    pend, comp = c["pending"], c["completed"]
    pointed = set()
    for r in c["state"]["releases"]:
        f = r["file"]
        for i, ln in enumerate(c["rel_text"][f].splitlines(), 1):
            m = PENDING_PTR.match(ln)
            if m:
                did, target = m.group(2), m.group(3)
                pointed.add(did)
                loc = f"`{f}:{i}`"
                in_p, in_c = did in pend["sections"], did in comp["sections"]
                if in_p and target == "PENDING_DECISIONS.md":
                    pass
                elif in_c and not in_p:
                    cells = row_cells(comp, did)
                    rm = RULING.search(section_text(comp, did))
                    if cells and len(cells) >= 4 and rm:
                        new = (f"{m.group(1)}- Decided {rm.group(3)} ({rm.group(2).strip()}): {cells[2]}; see "
                               f"[{did}](COMPLETED_DECISIONS.md#{did}).")
                        out.append(_mf(f, "pointer-ruled", did,
                                       f"{loc}: `{did}` is ruled (in `COMPLETED_DECISIONS.md`) but the TODO still "
                                       "says \"Owner decision pending\"; replaced by the Decided line.",
                                       {"file": f, "line": i, "old": ln, "new": new}))
                    else:
                        out.append(_mf(f, "pointer-ruled-unparsed", did,
                                       f"{loc}: `{did}` is in `COMPLETED_DECISIONS.md` but the TODO still says "
                                       "\"Owner decision pending\"; its Ruling line or summary row could not be "
                                       "read, so the Decided line needs writing by hand."))
                elif in_p and target != "PENDING_DECISIONS.md":
                    out.append(_mf(f, "pointer-wrong-file", did,
                                   f"{loc}: the pending pointer for `{did}` links `{target}`, but the section is in "
                                   "`PENDING_DECISIONS.md`.",
                                   {"file": f, "line": i, "old": ln,
                                    "new": ln.replace(f"]({target}#", "](PENDING_DECISIONS.md#")}))
                else:
                    out.append(_mf(f, "pointer-dangling", did,
                                   f"{loc}: `{did}` is pointed to as pending but has no section in either "
                                   "decision file."))
                continue
            m = DECIDED_PTR.match(ln)
            if m:
                did, target = m.group(2), m.group(3)
                pointed.add(did)
                loc = f"`{f}:{i}`"
                in_p, in_c = did in pend["sections"], did in comp["sections"]
                if in_c and target != "COMPLETED_DECISIONS.md":
                    out.append(_mf(f, "decided-wrong-file", did,
                                   f"{loc}: the Decided line for `{did}` links `{target}`; the ruling is in "
                                   "`COMPLETED_DECISIONS.md`.",
                                   {"file": f, "line": i, "old": ln,
                                    "new": ln.replace(f"]({target}#", "](COMPLETED_DECISIONS.md#")}))
                elif in_p and not in_c:
                    out.append(_mf(f, "decided-but-pending", did,
                                   f"{loc}: the TODO says `{did}` is decided, but its section is still in "
                                   "`PENDING_DECISIONS.md`."))
                elif not in_c and not in_p:
                    out.append(_mf(f, "decided-dangling", did,
                                   f"{loc}: the Decided line cites `{did}`, which has no section in either "
                                   "decision file."))
    both = set(pend["sections"]) & set(comp["sections"])
    for did in sorted(both):
        out.append(_mf(PENDING, "in-both-files", did,
                       f"`{did}` has a section in both `PENDING_DECISIONS.md` and `COMPLETED_DECISIONS.md`."))
    for name, parsed, path in (("PENDING", pend, PENDING), ("COMPLETED", comp, COMPLETED)):
        rows = {rid for _, rid in parsed["rows"]}
        for did in sorted(parsed["sections"]):
            if did in rows:
                continue
            if name == "PENDING":
                todo = re.match(r"DECISION-(v[\d.]+-TODO-\d+)", did).group(1)
                ver = re.match(r"v([\d.]+)-", todo).group(1)
                q = section_heading(parsed, did) or "(question missing)"
                row = (f"| [{did}](#{did}) | [{todo}](release_v{ver.replace('.', '_')}.md) | {q} |")
                out.append(_mf(path, "row-missing", did,
                               f"`{did}` has a section in `PENDING_DECISIONS.md` but no summary row; added.",
                               {"file": path, "add_row": row, "id": did}))
            else:
                out.append(_mf(path, "row-missing-completed", did,
                               f"`{did}` has a section in `COMPLETED_DECISIONS.md` but no summary row (the row "
                               "needs a one-line ruling, so it is not written automatically)."))
        for _, rid in parsed["rows"]:
            if rid not in parsed["sections"]:
                out.append(_mf(path, "row-orphan", rid,
                               f"the summary row for `{rid}` in `{os.path.basename(path)}` has no section; removed.",
                               {"file": path, "drop_row": rid}))
        for b in parsed["blocks"]:
            for s in b["sections"]:
                ver = "v" + ".".join(map(str, decision_key(s["id"])[0]))
                if ver != b["label"]:
                    out.append(_mf(path, "section-wrong-release", s["id"],
                                   f"`{s['id']}` sits under `## {b['label']}` in `{os.path.basename(path)}`."))
        if reorder(parsed) is not None:
            out.append(_mf(path, "order", "order",
                           f"`{os.path.basename(path)}` breaks the ordering rule (releases newest first, TODO "
                           "numbers highest first, in the table and the sections); reordered (suffix letters "
                           "keep their order).",
                           {"file": path, "reorder": True}))
    for did in sorted(set(pend["sections"]) - pointed):
        out.append(_mf(PENDING, "pending-unpointed", did,
                       f"`{did}` is pending but no release TODO points to it."))
    return out


def check_ticked_pending(c):
    """M3: a ticked TODO that still carries a pending decision."""
    out = []
    for r in c["state"]["releases"]:
        for it in c["state"]["items"].get(r["file"], []):
            if it["checked"] and not it["pointer"]:
                for ln in it["text"].splitlines():
                    m = PENDING_PTR.match(ln)
                    if m:
                        out.append(_mf(r["file"], "ticked-with-pending", f"{it['todo']}:{m.group(2)}",
                                       f"`{r['file']}:{it['line']}`: {r['label']}-{it['todo']} is ticked but "
                                       f"still has `{m.group(2)}` pending."))
    return out


def check_placement(c):
    """M4: one plan, two homes; plan header and folder against the release that links it."""
    out = []
    homes = {}
    for r, it in open_items(c):
        for p in plan_of(c, it["text"], r["label"]):
            homes.setdefault(p, set()).add((r["label"], it["todo"]))
    for p, hs in sorted(homes.items()):
        rels = sorted({h[0] for h in hs}, key=_vt)
        if len(rels) > 1:
            out.append(_mf(p, "plan-two-releases", p,
                           f"`{p}` is the `Plan:` of open TODOs in {len(rels)} releases: "
                           + ", ".join(f"{a}-{b}" for a, b in sorted(hs, key=lambda h: (_vt(h[0]), h[1])))
                           + "."))
    for base, paths in sorted(c["plans"].items()):
        for p in paths:
            fm = re.search(r"/v(\d+)_(\d+)_(\d+)/", p)
            head = "\n".join(c["read"](p).splitlines()[:15])
            hm = PLAN_RELEASE.search(head)
            if hm:
                ver, num = hm.group(1), hm.group(2)
                rf = _release_file(ver)
                items = c["state"]["items"].get(rf)
                if items is None:
                    out.append(_mf(p, "plan-header-release-missing", p,
                                   f"`{p}` says `Release: v{ver}-TODO-{num}`, but there is no `{os.path.basename(rf)}`."))
                else:
                    hit = [it for it in items if it["todo"] and ts.todo_number(it["todo"]) == num]
                    if not hit:
                        out.append(_mf(p, "plan-header-todo-missing", p,
                                       f"`{p}` says `Release: v{ver}-TODO-{num}`, but `{os.path.basename(rf)}` has no "
                                       f"TODO-{num}."))
                    elif not any(base in it["text"] for it in hit):
                        out.append(_mf(p, "plan-header-no-backlink", p,
                                       f"`{p}` says `Release: v{ver}-TODO-{num}`, but that TODO does not link the plan."))
            if fm and p in homes:
                folder = "v" + ".".join(fm.groups())
                rels = {h[0] for h in homes[p]}
                if folder not in rels:
                    out.append(_mf(p, "plan-wrong-folder", p,
                                   f"`{p}` is in the `{folder}` folder, but only "
                                   + ", ".join(sorted(rels, key=_vt)) + " TODOs name it as their plan."))
    return out


def _item_index(c):
    """(version label, todo number) -> (release state, item) over every release file."""
    idx = {}
    for r in c["state"]["releases"]:
        for it in c["state"]["items"].get(r["file"], []):
            if it["todo"]:
                idx.setdefault((r["label"], ts.todo_number(it["todo"])), (r, it))
    return idx


def check_order_and_citations(c):
    """M5 (dependency on a later release) and M6 (citation of a TODO no release file has)."""
    out = []
    idx = _item_index(c)
    files = {r["label"]: r["file"] for r in c["state"]["releases"]}
    for r, it in open_items(c):
        body = ts.strip_notes(it["text"])
        own = r["version"]
        for m in DEP_EDGE.finditer(body):
            ver, num = "v" + m.group(2), m.group(3)
            tgt = idx.get((ver, num))
            if tgt and _vt(ver) > own and not tgt[1]["checked"] and not tgt[1]["pointer"]:
                out.append(_mf(r["file"], "depends-on-later", f"{r['label']}-{it['todo']}>{ver}-TODO-{num}",
                               f"`{r['file']}:{it['line']}`: {r['label']}-{it['todo']} {m.group(1).lower()} "
                               f"{ver}-TODO-{num}, which is open in a later release."))
        seen = set()
        for m in TODO_CITE.finditer(body):
            if body[max(0, m.start() - 9):m.start()].endswith("DECISION-"):
                continue
            ver, num = "v" + m.group(1), m.group(2)
            if (ver, num) in seen or ver not in files:
                continue
            seen.add((ver, num))
            if num not in c["todo_ids"].get(files[ver], set()):
                out.append(_mf(r["file"], "dead-citation", f"{r['label']}-{it['todo']}>{ver}-TODO-{num}",
                               f"`{r['file']}:{it['line']}`: {r['label']}-{it['todo']} cites {ver}-TODO-{num}, "
                               f"which `{os.path.basename(files[ver])}` does not have."))
    return out


def mechanical(ctx):
    _STATE.pop(str(Path(ctx.repo).resolve()), None)
    c = corpus(ctx.repo)
    return (check_decisions(c) + check_ticked_pending(c) + check_placement(c)
            + check_order_and_citations(c))


# ---------------------------------------------------------------- units (clusters)

def _sections(lines):
    """[(start, end, heading)] for a Markdown file, 0-based, `end` exclusive; the header is ("", 0, first)."""
    heads = [i for i, ln in enumerate(lines) if HEADING.match(ln)]
    out = []
    # the header: everything before the first level-2 heading
    h2 = next((i for i in heads if lines[i].startswith("## ")), len(lines))
    out.append((0, h2, "(header)"))
    for k, i in enumerate(heads):
        if i < h2:
            continue
        j = heads[k + 1] if k + 1 < len(heads) else len(lines)
        out.append((i, j, HEADING.match(lines[i]).group(2)))
    return out


def plan_excerpt(c, path, todo_text):
    """(text with line numbers, hash parts, truncated?) for a plan, as much as the TODO needs."""
    lines = c["read"](path).splitlines()
    if len(lines) <= MAX_PLAN_LINES:
        return f"=== {path} (whole file) ===\n" + _numbered(path, lines), [_norm("\n".join(lines))]
    keep = []
    tnorm = todo_text.lower()
    for s, e, head in _sections(lines):
        h = head.lower()
        tokens = re.findall(r"(?:§\s*\d+|part \d+|phase \d+|todo-\d+[a-z]?|step \d+)", h)
        named = head == "(header)" or STATUS_HEAD.search(head) or any(t in tnorm for t in tokens) or (
            len(h) > 8 and re.sub(r"[^a-z0-9 ]", "", h).strip() in tnorm)
        if named:
            keep.append((s, e))
    text, parts = [], []
    for s, e in keep:
        text.append(f"=== {path} lines {s + 1}-{e} ===\n" + _numbered(path, lines[s:e], s + 1))
        parts.append(_norm("\n".join(lines[s:e])))
    return "\n".join(text), parts


def standing_section(text):
    lines = text.splitlines()
    s = next((i for i, ln in enumerate(lines) if ln.strip() == "## Standing constraints"), None)
    if s is None:
        return None, []
    e = next((i for i in range(s + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return s, lines[s:e]


def standing_bullets(text):
    """[(first line number, [lines])]: the paragraphs and top-level bullets under "## Standing constraints",
    without the TODO checkboxes some release files file under that heading (with their indented lines)."""
    s, sec = standing_section(text)
    if s is None:
        return []
    out, cur, in_todo = [], None, False
    for k, ln in enumerate(sec[1:], s + 2):
        starts_item = bool(re.match(r"^[-*+] ", ln))
        if ts.CHECKBOX.match(ln) and not ln.startswith(" "):
            if cur:
                out.append(cur)
            cur, in_todo = None, True
            continue
        if in_todo:
            if not ln.strip() or ln.startswith((" ", "\t")):
                continue
            in_todo = False
        if not ln.strip():
            if cur:
                out.append(cur)
            cur = None
            continue
        if starts_item and cur:
            out.append(cur)
            cur = None
        if cur is None:
            cur = (k, [])
        cur[1].append(ln)
    if cur:
        out.append(cur)
    return [(k, b) for k, b in out if len(_norm("\n".join(b))) >= 40]


def units(ctx):
    c = corpus(ctx.repo)
    ver = version_hash(ctx.repo)
    items = open_items(c)
    plans_by_item, classes_by_item, cites_by_item = {}, {}, {}
    for r, it in items:
        k = (r["label"], it["todo"])
        body = ts.strip_notes(it["text"])
        plans_by_item[k] = linked_plans(c, body, r["label"])
        classes_by_item[k] = set(CLASS_NAME.findall(it["first_line"]))
        cites_by_item[k] = {("v" + m.group(1), "TODO-" + m.group(2)) for m in TODO_CITE.finditer(body)}
    out = {}
    used = {}
    for r, it in items:
        k = (r["label"], it["todo"])
        body = ts.strip_notes(it["text"])
        title = _title(it["first_line"])
        base = "todo-" + ac.text_hash(title)[:10]
        n = used.get(base, 0) + 1
        used[base] = n
        uid = base if n == 1 else f"{base}-{n}"
        blocks, hash_parts = [], []
        tlines = it["text"].splitlines()
        blocks.append(f"=== {r['file']} lines {it['line']}-{it['end_line']} (the TODO under review: "
                      f"{r['label']}-{it['todo']}) ===\n" + _numbered(r["file"], tlines, it["line"]))
        for p in plans_by_item[k]:
            t, parts = plan_excerpt(c, p, body)
            blocks.append(t)
            hash_parts += [p] + parts
        for did in sorted(set(DECISION_REF.findall(body))):
            for name, parsed, path in (("completed", c["completed"], COMPLETED), ("pending", c["pending"], PENDING)):
                se = parsed["sections"].get(did)
                if se:
                    blocks.append(f"=== {path} lines {se[0] + 1}-{se[1]} ({name} decision {did}) ===\n"
                                  + _numbered(path, parsed["lines"][se[0]:se[1]], se[0] + 1))
                    hash_parts.append(_norm(section_text(parsed, did)))
        for line_no, blines in standing_bullets(c["rel_text"][r["file"]]):
            blocks.append(f"=== {r['file']} lines {line_no}-{line_no + len(blines) - 1} (a standing constraint of "
                          f"{r['label']}; not part of this unit's hash) ===\n" + _numbered(r["file"], blines, line_no))
        neigh = []
        for r2, it2 in items:
            k2 = (r2["label"], it2["todo"])
            if k2 == k:
                continue
            shared = (set(plans_by_item[k]) & set(plans_by_item[k2])) or (classes_by_item[k] & classes_by_item[k2])
            cited = (r2["label"], it2["todo"]) in cites_by_item[k] or (r["label"], it["todo"]) in cites_by_item[k2]
            if shared or cited:
                neigh.append((r2, it2))
        neigh = neigh[:MAX_NEIGHBOURS]
        if neigh:
            blocks.append("=== Related open TODOs (title lines only) ===\n" + "\n".join(
                f"{r2['file']}:{it2['line']}: {r2['label']}-{it2['todo']}: {_title(it2['first_line'])}"
                for r2, it2 in neigh))
            hash_parts += sorted(_title(it2["first_line"]) for _, it2 in neigh)
        text = "\n\n".join(blocks)
        truncated = False
        if len(text) > MAX_UNIT_CHARS:
            text = text[:MAX_UNIT_CHARS] + "\n[... cut to fit the unit size limit ...]"
            truncated = True
        out[uid] = {
            "hash": ac.text_hash(ver, _norm(_id_free(it["text"])), hash_parts),
            "priority": 0 if r["version"] in c["state"]["opus"] else 1,
            "context": {"kind": "todo", "release": r["label"], "file": r["file"], "line": it["line"],
                        "todo": f"{r['label']}-{it['todo']}", "title": title, "truncated": truncated,
                        "text": text},
        }
    for r in c["state"]["releases"]:
        if r["released"]:
            continue
        t = c["rel_text"][r["file"]]
        rel_titles = [f"{r['file']}:{it['line']}: {r['label']}-{it['todo']}: {_title(it['first_line'])}"
                      for r2, it in items if r2["file"] == r["file"]]
        for line_no, blines in standing_bullets(t):
            norm = _norm("\n".join(blines))
            uid = "standing-" + ac.text_hash(r["label"], norm)[:10]
            text = (f"=== {r['file']} lines {line_no}-{line_no + len(blines) - 1} (the standing constraint under "
                    f"review, {r['label']}) ===\n" + _numbered(r["file"], blines, line_no)
                    + "\n\n=== Open TODOs of this release (title lines only) ===\n"
                    + "\n".join(rel_titles))
            out[uid] = {"hash": ac.text_hash(ver, norm), "priority": 2,
                        "context": {"kind": "standing", "release": r["label"], "file": r["file"],
                                    "line": line_no, "title": _norm(blines[0])[:120], "text": text[:MAX_UNIT_CHARS]}}
    return out


# ---------------------------------------------------------------- cascade (batch job)

def _prompts(repo):
    text = Path(repo, PROMPT).read_text()
    parts = re.split(r"^## Stage: (\w+)\s*$", text, flags=re.M)
    shared = parts[0]
    stages = {parts[i]: parts[i + 1] for i in range(1, len(parts) - 1, 2)}
    return shared, stages


def price(model, usage):
    """Dollars for one response's usage."""
    pin, pout, pcache = PRICES.get(model, (0, 0, 0))
    inp = getattr(usage, "input_tokens", 0) or 0
    out = getattr(usage, "output_tokens", 0) or 0
    cr = getattr(usage, "cache_read_input_tokens", 0) or 0
    cw = getattr(usage, "cache_creation_input_tokens", 0) or 0
    if model == ac.HAIKU and inp + cr + cw > HAIKU_LONG_PROMPT:
        pin, pout, pcache = pin * 5, pout * 5, pcache * 5
    return (inp * pin + out * pout + cr * pcache + cw * pin * 1.25) / 1e6


def _call(client, model, effort, system, user, schema):
    kwargs = dict(model=model, max_tokens=16000, system=system,
                  messages=[{"role": "user", "content": user}],
                  output_config={"effort": effort, "format": {"type": "json_schema", "schema": schema}})
    if model == ac.HAIKU:
        resp = client.messages.create(**kwargs)
    else:
        # Server-side refusal fallback (on by default for Opus 5.5 / Sonnet 5.5 code; see the plan's As built).
        resp = client.beta.messages.create(betas=["server-side-fallback-2026-07-01"], fallbacks="default", **kwargs)
    cost = price(model, resp.usage)
    if resp.stop_reason == "refusal":
        return None, cost, "refused"
    if resp.stop_reason == "max_tokens":
        return None, cost, "output cut at max_tokens"
    text = next((b.text for b in resp.content if getattr(b, "type", "") == "text"), "")
    try:
        data = json.loads(text)
    except ValueError:
        return None, cost, "output was not JSON"
    return data.get("findings") or [], cost, None


def _same_candidate(a, b):
    """Two screen candidates are the same when they cite the same file pair, lines within 5, either order."""
    def sides(f):
        return [((f.get(s) or {}).get("file"), int((f.get(s) or {}).get("line") or 0)) for s in ("side_a", "side_b")]
    def near(x, y):
        return x[0] == y[0] and abs(x[1] - y[1]) <= 5
    sa, sb = sides(a), sides(b)
    return (near(sa[0], sb[0]) and near(sa[1], sb[1])) or (near(sa[0], sb[1]) and near(sa[1], sb[0]))


def cascade_unit(client, unit, shared, stages, schema, call=_call):
    """Haiku and Sonnet screen the unit independently; the union of their candidates goes to a Sonnet verify,
    and Opus rules on what the verify confirms. A unit with no candidate from either screen costs two calls.
    Returns {"findings": [...], "cost": $, "calls": {stage: n}, "error": str|None, "reached": stage,
    "screened_by": {"haiku": n, "sonnet": n, "both": n}} (candidates per screen, after merging)."""
    res = {"findings": [], "cost": 0.0, "calls": {}, "error": None, "reached": None,
           "screened_by": {"haiku": 0, "sonnet": 0, "both": 0}}
    head = f"Unit `{unit['id']}` ({unit.get('kind')}, {unit.get('todo') or unit.get('title')}).\n\n" + unit["text"]

    def run(stage, model, effort, prev):
        user = head
        if prev is not None:
            user += "\n\n=== Candidates from the previous stage (JSON) ===\n" + json.dumps(prev, indent=1)
        found, cost, err = call(client, model, effort, shared + "\n\n" + stages[stage.split("_")[0]], user, schema)
        res["cost"] += cost
        res["calls"][stage] = res["calls"].get(stage, 0) + 1
        res["reached"] = stage
        if err:
            res["error"] = f"{stage} ({model}): {err}"
        return [f for f in (found or []) if f.get("verdict") != "rejected"]

    merged = []
    for stage, model, effort in SCREENS:
        who = "haiku" if model == ac.HAIKU else "sonnet"
        for f in run(stage, model, effort, None):
            hit = next((m for m in merged if _same_candidate(m, f)), None)
            if hit is None:
                merged.append({**f, "_by": {who}})
            else:
                hit["_by"].add(who)
        if res["error"]:
            return res
    for m in merged:
        by = m.pop("_by")
        res["screened_by"]["both" if len(by) == 2 else next(iter(by))] += 1
    prev = merged
    for stage, model, effort in STAGES:
        if not prev:
            return res
        prev = run(stage, model, effort, prev)
        if res["error"]:
            return res
    res["findings"] = prev or []
    return res


def run_batch(ctx, payload):
    """One matrix job: every unit of the batch through the cascade. Returns the results file's content."""
    import anthropic  # the batch job installs the SDK; nothing else in this module needs it

    client = anthropic.Anthropic(max_retries=4)
    shared, stages = _prompts(ctx.repo)
    schema = json.loads(Path(ctx.repo, SCHEMA).read_text())
    out = {"units_checked": [], "findings": [], "errors": [], "cost_usd": 0.0, "calls": {}}
    for u in payload["units"]:
        try:
            res = cascade_unit(client, u, shared, stages, schema)
        except anthropic.AuthenticationError as e:
            out["errors"].append(f"authentication failed: {e}")
            break
        except anthropic.RateLimitError as e:
            out["errors"].append(f"{u['id']}: rate limited after retries ({e})")
            break
        except (anthropic.APIStatusError, anthropic.APIConnectionError) as e:
            out["errors"].append(f"{u['id']}: {type(e).__name__}: {e}")
            continue
        out["cost_usd"] += res["cost"]
        for k, v in res["calls"].items():
            out["calls"][k] = out["calls"].get(k, 0) + v
        for k, v in res.get("screened_by", {}).items():
            out.setdefault("screened_by", {})[k] = out.get("screened_by", {}).get(k, 0) + v
        if res["error"]:
            out["errors"].append(f"{u['id']}: {res['error']}")
            continue
        out["units_checked"].append(u["id"])
        for f in res["findings"]:
            out["findings"].append({**f, "unit": u["id"]})
    out["cost_usd"] = round(out["cost_usd"], 4)
    return out


# ---------------------------------------------------------------- finish: verify, fix, report

def quote_found(repo, side, window=QUOTE_WINDOW):
    """True if the quote is in the file within `window` lines of the cited line (whitespace-normalised)."""
    q = _norm(side.get("quote", "")).strip("`\"' ")
    if len(q) < MIN_QUOTE:
        return False
    try:
        lines = Path(repo, side.get("file", "")).read_text(errors="replace").splitlines()
    except OSError:
        return False
    ln = int(side.get("line") or 0)
    if ln < 1 or ln > len(lines):
        return False
    lo, hi = max(0, ln - 1 - window), min(len(lines), ln + window)
    return q in _norm("\n".join(lines[lo:hi]))


def in_historical(repo, side):
    """True if the cited line sits under a heading marked historical, superseded or moved."""
    try:
        lines = Path(repo, side.get("file", "")).read_text(errors="replace").splitlines()
    except OSError:
        return False
    ln = min(int(side.get("line") or 1), len(lines))
    for i in range(ln - 1, -1, -1):
        m = HEADING.match(lines[i])
        if m:
            return bool(HISTORICAL.search(m.group(2)))
    return False


def verify(repo, f):
    """None if the finding survives, else the reason it was dropped."""
    a, b = f.get("side_a") or {}, f.get("side_b") or {}
    if not quote_found(repo, a):
        return "side A's quote is not at its line"
    if not quote_found(repo, b):
        return "side B's quote is not at its line"
    if a.get("file") == b.get("file") and int(a.get("line") or 0) == int(b.get("line") or 0):
        return "both sides cite the same line"
    if in_historical(repo, a) and in_historical(repo, b):
        return "both sides are in historical or superseded sections"
    return None


def _render(f):
    a, b = f["side_a"], f["side_b"]
    side = {"a": "A", "b": "B"}.get(f.get("current_side"), "unclear")
    head = ("**Needs an owner ruling.** " if f.get("needs_owner_ruling") else "") + \
        f"**{f.get('kind', 'contradiction')}**: {_norm(f.get('summary', ''))}"
    lines = [head,
             f"  - A: `{a['file']}:{a['line']}`: \"{_norm(a['quote'])[:300]}\"",
             f"  - B: `{b['file']}:{b['line']}`: \"{_norm(b['quote'])[:300]}\"",
             f"  - Current side: {side}" + (f" ({_norm(f.get('current_reason', ''))})" if f.get("current_reason") else "")]
    if f.get("proposed_edit"):
        lines.append(f"  - Proposed edit: {_norm(f['proposed_edit'])}")
    if f.get("needs_owner_ruling") and f.get("owner_question"):
        lines.append(f"  - Suggested `PENDING_DECISIONS.md` question: {_norm(f['owner_question'])}")
    return "\n".join(lines)


def _apply_fixes(repo, fixes):
    """Apply the fixable mechanical findings; returns the ones applied with their applied_text."""
    applied = []
    by_file = {}
    for f in fixes:
        by_file.setdefault(f["fix"]["file"], []).append(f)
    for path, fs in by_file.items():
        p = Path(repo, path)
        text = p.read_text()
        lines = text.splitlines()
        for f in fs:
            fx = f["fix"]
            if "old" in fx:
                i = fx["line"] - 1
                if 0 <= i < len(lines) and lines[i] == fx["old"]:
                    lines[i] = fx["new"]
                    applied.append((f, fx["new"].strip()))
            elif "drop_row" in fx:
                rid = fx["drop_row"]
                keep = [l for l in lines if not (ROW.match(l) and ROW.match(l).group(1) == rid)]
                if len(keep) != len(lines):
                    lines = keep
                    applied.append((f, ""))
            elif "add_row" in fx:
                rows = [i for i, l in enumerate(lines) if ROW.match(l)]
                at = (rows[-1] + 1) if rows else None
                if at is not None:
                    lines.insert(at, fx["add_row"])
                    applied.append((f, fx["add_row"]))
        text = "\n".join(lines) + "\n"
        if any(f["fix"].get("reorder") for f in fs):
            new = reorder(parse_decisions(text))
            if new is not None:
                text = new
                applied += [(f, "") for f in fs if f["fix"].get("reorder")]
        else:
            # added rows go to the end of the table; put them in order
            if any("add_row" in f["fix"] for f in fs):
                new = reorder(parse_decisions(text))
                text = new if new is not None else text
        p.write_text(text)
    return applied


def apply(ctx, results, mech):
    repo = ctx.repo
    parts = {"applied": [], "mechanical": [], "human": [], "info": [], "proposed": []}
    fixable = [f for f in mech if f.get("fix")]
    for f, applied_text in _apply_fixes(repo, fixable):
        parts["applied"].append(f["text"])
        parts["proposed"].append({"id": f["id"], "unit": f["unit"], "kind": f["kind"], "text": f["text"],
                                  "applied_file": f["fix"]["file"], "applied_text": applied_text,
                                  "source": "mechanical"})
    for f in mech:
        if not f.get("fix"):
            parts["mechanical"].append({"text": f["text"], "unit": f["unit"], "kind": f["kind"], "key": f["key"]})
    cost, calls, dropped, errors, seen, screened = 0.0, {}, [], [], set(), {}
    for r in results:
        cost += float(r.get("cost_usd") or 0)
        for k, v in (r.get("screened_by") or {}).items():
            screened[k] = screened.get(k, 0) + v
        for k, v in (r.get("calls") or {}).items():
            calls[k] = calls.get(k, 0) + v
        errors += r.get("errors") or []
        for f in r.get("findings") or []:
            why = verify(repo, f)
            if why:
                dropped.append(f"`{f.get('unit')}`: {why}")
                continue
            key = ac.text_hash(f.get("kind"), _norm(f["side_a"]["quote"]), _norm(f["side_b"]["quote"]))[:12]
            if key in seen:
                continue
            seen.add(key)
            parts["human"].append(ac.decision(_render(f), unit=f["unit"], key=key))
    n_units = sum(len(r.get("units_checked") or []) for r in results)
    if results:
        parts["info"].append(
            f"Cascade: {n_units} unit(s) checked; calls " + (", ".join(f"{k} {v}" for k, v in sorted(calls.items()))
                                                             or "none")
            + f"; cost about ${cost:.2f} at list prices."
            + (f" Screen candidates: {screened.get('haiku', 0)} only Haiku, {screened.get('sonnet', 0)} only Sonnet, "
               f"{screened.get('both', 0)} both." if screened else ""))
    if dropped:
        parts["info"].append(f"{len(dropped)} finding(s) dropped by the quote check: " + "; ".join(dropped[:20]))
    if errors:
        parts["info"].append(f"{len(errors)} unit(s) not finished (they stay due): " + "; ".join(errors[:10]))
    parts["summary"] = ("Release TODOs, their plans and the owner's rulings read against each other. Fixes with "
                        "one right answer are applied; every contradiction is reported for the owner.")
    return parts
