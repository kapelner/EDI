#!/usr/bin/env python3
"""Checks for the plan-consistency audit (audits/plan_consistency.py; v1.1.0-TODO-273).

Stdlib only, no API calls: a small fixture repo (two release files, two plans, both decision files) holds
one planted case per mechanical check and the near-misses that must not be flagged; the cascade runs on
a fake `call` that stands in for the Messages API.

Run: python3 .github/scripts/test_audit_plan_consistency.py
"""
import collections
import json
import shutil
import subprocess
import sys
import tempfile
import textwrap
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import audit_common as ac  # noqa: E402
from audits import plan_consistency as pc  # noqa: E402

REL = "R/package_metadata/future_release_plans"
NFP = "R/package_metadata/new_feature_plans"

PENDING = textwrap.dedent("""\
    # Pending owner decisions

    ## Summary

    | Decision | TODO | Question |
    |---|---|---|
    | [DECISION-v1.1.0-TODO-9](#DECISION-v1.1.0-TODO-9) | [v1.1.0-TODO-9](release_v1_1_0.md) | Gone? |
    | [DECISION-v1.1.0-TODO-5](#DECISION-v1.1.0-TODO-5) | [v1.1.0-TODO-5](release_v1_1_0.md) | Pick a default? |
    | [DECISION-v1.0.6-TODO-3](#DECISION-v1.0.6-TODO-3) | [v1.0.6-TODO-3](release_v1_0_6.md) | Old question? |

    ## v1.1.0

    <a id="DECISION-v1.1.0-TODO-7"></a>
    ### DECISION-v1.1.0-TODO-7: Which threshold?

    - **TODO:** [v1.1.0-TODO-7](release_v1_1_0.md): **Thresholds.**

    <a id="DECISION-v1.1.0-TODO-5"></a>
    ### DECISION-v1.1.0-TODO-5: Pick a default?

    - **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md): **Defaults.**

    ## v1.0.6

    <a id="DECISION-v1.0.6-TODO-3"></a>
    ### DECISION-v1.0.6-TODO-3: Old question?

    - **TODO:** [v1.0.6-TODO-3](release_v1_0_6.md): **Old.**
    """)

COMPLETED = textwrap.dedent("""\
    # Completed owner decisions

    ## Summary

    | Decision | TODO | Ruling in one line | Date |
    |---|---|---|---|
    | [DECISION-v1.1.0-TODO-4](#DECISION-v1.1.0-TODO-4) | [v1.1.0-TODO-4](release_v1_1_0.md) | (a) weekly | 2026-11-21 |
    | [DECISION-v1.1.0-TODO-4b](#DECISION-v1.1.0-TODO-4b) | [v1.1.0-TODO-4](release_v1_1_0.md) | (c) issue | 2026-11-21 |
    | [DECISION-v1.1.0-TODO-2](#DECISION-v1.1.0-TODO-2) | [v1.1.0-TODO-2](release_v1_1_0.md) | (b) keep chaining off | 2026-11-20 |

    ## v1.1.0

    <a id="DECISION-v1.1.0-TODO-4"></a>
    ### DECISION-v1.1.0-TODO-4: Cadence?

    - **Ruling:** (a), owner, 2026-11-21: weekly.

    <a id="DECISION-v1.1.0-TODO-4b"></a>
    ### DECISION-v1.1.0-TODO-4b: Report form?

    - **Ruling:** (c), owner, 2026-11-21: issue.

    <a id="DECISION-v1.1.0-TODO-2"></a>
    ### DECISION-v1.1.0-TODO-2: Chain warm starts?

    - **Ruling:** (b), owner, 2026-11-20: never chain warm starts between redraws.
    """)

R110 = textwrap.dedent("""\
    # Release Scope: v1.1.0

    > **Status:** not yet released.

    ## Implementation TODOs

    - [ ] TODO-2 (added 2026-11-01): **Warm starts for the randomization redraws.**
      - Plan: `../new_feature_plans/v1_1_0/warm_starts.md`.
      - Owner decision pending: [DECISION-v1.1.0-TODO-2](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-2) (chain?).
    - [ ] TODO-4 (added 2026-11-02): **Weekly audit for InferenceAbstractThing.**
      - Plan: `../new_feature_plans/v1_1_0/shared_plan.md`.
      - Decided 2026-11-21 (owner): (a) weekly; see [DECISION-v1.1.0-TODO-4](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-4).
      - Follows v1.2.0-TODO-1 (the harness).
    - [ ] TODO-5 (added 2026-11-03): **Defaults for InferenceAbstractThing.**
      - Owner decision pending: [DECISION-v1.1.0-TODO-5](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-5) (pick?).
      - Cites v1.0.6-TODO-99, which does not exist, and v1.0.6-TODO-1, which does.
    - [x] TODO-6 (added 2026-11-04): **Done, but a decision is still open.**
      - Owner decision pending: [DECISION-v1.1.0-TODO-7](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-7) (which?).
    - [ ] TODO-8 (added 2026-11-05): **Dangling pointer.**
      - Owner decision pending: [DECISION-v1.1.0-TODO-8](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-8) (gone).

    ## Standing constraints

    Every default must reproduce 1.0.0 under the numerical-equivalence rule, not bit-for-bit.

    - [ ] TODO-10 (added 2026-11-06): **A TODO filed under the standing constraints.**
      - It is not a constraint.
    """)

R106 = textwrap.dedent("""\
    # Release Scope: v1.0.6

    > **Status:** not yet released.

    - [ ] TODO-1 (added 2026-10-01): **Old work.**
      - Owner decision pending: [DECISION-v1.0.6-TODO-3](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-3) (old?).
    """)

R120 = textwrap.dedent("""\
    # Release Scope: v1.2.0

    > **Status:** not yet released.

    - [ ] TODO-1 (added 2026-11-01): **The harness.**
      - Plan: `../new_feature_plans/v1_1_0/shared_plan.md`.
    """)

WARM = textwrap.dedent("""\
    # Warm starts

    > **Release:** v1.1.0-TODO-2.

    ## Design

    Chain the warm start from the previous redraw to save time.

    ## Historical notes (superseded)

    We once chained warm starts between redraws.
    Chaining was the default back then.
    """)

SHARED = textwrap.dedent("""\
    # Shared plan

    > **Release:** v1.1.0-TODO-3.

    ## Body

    Something both releases schedule.
    """)


class Fixture(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        files = {
            f"{REL}/PENDING_DECISIONS.md": PENDING, f"{REL}/COMPLETED_DECISIONS.md": COMPLETED,
            f"{REL}/release_v1_1_0.md": R110, f"{REL}/release_v1_0_6.md": R106, f"{REL}/release_v1_2_0.md": R120,
            f"{NFP}/v1_1_0/warm_starts.md": WARM, f"{NFP}/v1_1_0/shared_plan.md": SHARED,
            "R/EDI/DESCRIPTION": "Package: EDI\nVersion: 1.0.5\n",
            pc.PROMPT: Path(Path(__file__).parents[2], pc.PROMPT).read_text(),
            pc.SCHEMA: Path(Path(__file__).parents[2], pc.SCHEMA).read_text(),
        }
        for rel, text in files.items():
            p = self.tmp / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text)
        self.git("init", "-q")
        self.git("add", "-A")
        pc._STATE.clear()
        self.ctx = ac.Context(ac.spec_of(pc), self.tmp, ac.Notes(self.tmp / "notes", "plan-consistency"),
                              self.tmp / "work")

    def tearDown(self):
        pc._STATE.clear()
        shutil.rmtree(self.tmp, ignore_errors=True)

    def git(self, *a):
        subprocess.run(["git", *a], cwd=self.tmp, check=True, capture_output=True)

    def edit(self, rel, old, new):
        p = self.tmp / rel
        t = p.read_text()
        self.assertIn(old, t)
        p.write_text(t.replace(old, new, 1))
        pc._STATE.clear()

    def kinds(self, found):
        return collections.Counter(f["kind"] for f in found)


class Mechanical(Fixture):
    def test_planted_cases(self):
        found = pc.mechanical(self.ctx)
        k = self.kinds(found)
        self.assertEqual(k["pointer-ruled"], 1)            # TODO-2 pending, but ruled in COMPLETED
        self.assertEqual(k["decided-wrong-file"], 1)       # TODO-4 Decided line links PENDING
        self.assertEqual(k["pointer-dangling"], 1)         # TODO-8
        self.assertEqual(k["row-orphan"], 1)               # row TODO-9 with no section
        self.assertEqual(k["row-missing"], 1)              # section TODO-7 with no row
        self.assertEqual(k["ticked-with-pending"], 1)      # TODO-6
        self.assertEqual(k["plan-two-releases"], 1)        # shared_plan.md in v1.1.0 and v1.2.0
        self.assertEqual(k["plan-header-todo-missing"], 1) # shared_plan.md says v1.1.0-TODO-3: no such TODO
        self.assertEqual(k["depends-on-later"], 1)         # v1.1.0-TODO-4 follows v1.2.0-TODO-1
        self.assertEqual(k["dead-citation"], 1)            # v1.0.6-TODO-99
        self.assertNotIn("order", k)                       # both fixture files follow the ordering rule
        self.assertNotIn("pending-unpointed", k)           # every pending section is pointed to (TODO-7 by TODO-6)

    def test_decided_line_from_ruling(self):
        f = next(f for f in pc.mechanical(self.ctx) if f["kind"] == "pointer-ruled")
        self.assertEqual(f["fix"]["new"], "  - Decided 2026-11-20 (owner): (b) keep chaining off; see "
                                          "[DECISION-v1.1.0-TODO-2](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-2).")

    def test_no_false_alarms_on_a_clean_tree(self):
        self.edit(f"{REL}/release_v1_1_0.md", "  - Follows v1.2.0-TODO-1 (the harness).\n", "")
        found = pc.mechanical(self.ctx)
        self.assertNotIn("depends-on-later", self.kinds(found))
        # a citation inside a DECISION id is not a TODO citation
        self.assertFalse([f for f in found if f["kind"] == "dead-citation" and "TODO-3" in f["text"]])

    def test_reorder_keeps_every_line_and_suffix_order(self):
        text = (self.tmp / f"{REL}/PENDING_DECISIONS.md").read_text()
        # put v1.0.6 above v1.1.0 and swap two rows
        parsed = pc.parse_decisions(text)
        self.assertIsNone(pc.reorder(parsed))   # the fixture file is in order
        lines = text.splitlines()
        i, j = lines.index("## v1.1.0"), lines.index("## v1.0.6")
        swapped = "\n".join(lines[:i] + lines[j:] + [""] + lines[i:j]) + "\n"
        new = pc.reorder(pc.parse_decisions(swapped))
        self.assertIsNotNone(new)
        nonblank = lambda s: collections.Counter(l for l in s.splitlines() if l.strip())
        self.assertEqual(nonblank(new), nonblank(swapped))
        self.assertLess(new.index("## v1.1.0"), new.index("## v1.0.6"))
        comp = pc.parse_decisions(COMPLETED)
        self.assertIsNone(pc.reorder(comp))     # 4 then 4b: suffix order is left alone

    def test_apply_fixes_and_records_them(self):
        mech = [ac.normalise_finding("plan-consistency", f, "mechanical") for f in pc.mechanical(self.ctx)]
        parts = pc.apply(self.ctx, [], mech)
        rel = (self.tmp / f"{REL}/release_v1_1_0.md").read_text()
        self.assertIn("Decided 2026-11-20 (owner): (b) keep chaining off; see [DECISION-v1.1.0-TODO-2]"
                      "(COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-2).", rel)
        self.assertIn("[DECISION-v1.1.0-TODO-4](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-4)", rel)
        pend = (self.tmp / f"{REL}/PENDING_DECISIONS.md").read_text()
        self.assertNotIn("DECISION-v1.1.0-TODO-9", pend)
        self.assertIn("| [DECISION-v1.1.0-TODO-7](#DECISION-v1.1.0-TODO-7) | [v1.1.0-TODO-7](release_v1_1_0.md) | "
                      "Which threshold? |", pend)
        rows = [l for l in pend.splitlines() if pc.ROW.match(l)]
        self.assertEqual([pc.ROW.match(l).group(1) for l in rows],
                         ["DECISION-v1.1.0-TODO-7", "DECISION-v1.1.0-TODO-5", "DECISION-v1.0.6-TODO-3"])
        self.assertTrue(all(p.get("applied_file") for p in parts["proposed"]))
        self.assertEqual(len(parts["applied"]), len(parts["proposed"]))
        # the judgment cases are reported, not fixed
        texts = " ".join(m["text"] for m in parts["mechanical"])
        self.assertIn("TODO-8", texts)
        self.assertIn("is ticked but", texts)
        # a second run finds nothing left to fix
        pc._STATE.clear()
        again = [f for f in pc.mechanical(self.ctx) if f.get("fix")]
        self.assertEqual(again, [])


class Units(Fixture):
    def units(self):
        pc._STATE.clear()
        return pc.units(self.ctx)

    def by_title(self, us, start):
        return next(v for v in us.values() if v["context"].get("title", "").startswith(start))

    def test_clusters_and_standing_units(self):
        us = self.units()
        kinds = collections.Counter(v["context"]["kind"] for v in us.values())
        self.assertEqual(kinds["standing"], 1)       # the paragraph; the TODO under the heading is not one
        warm = self.by_title(us, "Warm starts")["context"]["text"]
        self.assertIn("warm_starts.md (whole file)", warm)
        self.assertIn("completed decision DECISION-v1.1.0-TODO-2", warm)
        self.assertIn("a standing constraint of v1.1.0", warm)
        self.assertNotIn("A TODO filed under the standing constraints", warm.split("standing constraint")[1])
        weekly = self.by_title(us, "Weekly audit")["context"]["text"]
        self.assertIn("Defaults for InferenceAbstractThing", weekly)     # shares a class name
        self.assertIn("The harness", weekly)                              # shares a plan

    def test_hash_survives_renumbering_and_standing_edits(self):
        before = {k: v["hash"] for k, v in self.units().items() if v["context"]["kind"] == "todo"}
        self.edit(f"{REL}/release_v1_1_0.md", "- [ ] TODO-5 (added", "- [ ] TODO-15 (added")
        self.edit(f"{REL}/release_v1_1_0.md", "Every default must reproduce", "Every default must still reproduce")
        after = self.units()
        self.assertEqual(before, {k: v["hash"] for k, v in after.items() if v["context"]["kind"] == "todo"})
        self.assertEqual(sum(v["context"]["kind"] == "standing" for v in after.values()), 1)

    def test_hash_changes_with_plan_ruling_or_prompt(self):
        us = self.units()
        warm = next(k for k, v in us.items() if v["context"].get("title", "").startswith("Warm starts"))
        h0 = us[warm]["hash"]
        self.edit(f"{NFP}/v1_1_0/warm_starts.md", "to save time", "to save a little time")
        h1 = self.units()[warm]["hash"]
        self.assertNotEqual(h0, h1)
        self.edit(f"{REL}/COMPLETED_DECISIONS.md", "never chain warm starts", "never, ever chain warm starts")
        h2 = self.units()[warm]["hash"]
        self.assertNotEqual(h1, h2)
        self.edit(pc.PROMPT, "# Plan-consistency audit", "# Plan-consistency audit (v2)")
        self.assertNotEqual(h2, self.units()[warm]["hash"])


def finding(a_file, a_line, a_quote, b_file, b_line, b_quote, verdict="confirmed", kind="against-ruling"):
    return {"kind": kind, "summary": "s", "verdict": verdict,
            "side_a": {"file": a_file, "line": a_line, "quote": a_quote, "date": ""},
            "side_b": {"file": b_file, "line": b_line, "quote": b_quote, "date": ""},
            "current_side": "b", "current_reason": "later ruling", "proposed_edit": "mark A superseded",
            "needs_owner_ruling": False, "owner_question": ""}


WARM_F = f"{NFP}/v1_1_0/warm_starts.md"
COMP_F = f"{REL}/COMPLETED_DECISIONS.md"
RULE_LINE = next(i for i, l in enumerate(COMPLETED.splitlines(), 1) if "never chain warm starts" in l)


class Verify(Fixture):
    def test_quotes(self):
        good = finding(WARM_F, 7, "Chain the warm start from the previous redraw", COMP_F, RULE_LINE,
                       "never chain warm starts between redraws")
        self.assertIsNone(pc.verify(self.tmp, good))
        near = dict(good, side_a=dict(good["side_a"], line=9))          # 2 lines off: still found
        self.assertIsNone(pc.verify(self.tmp, near))
        far = dict(good, side_a=dict(good["side_a"], line=1))           # 6 lines off
        self.assertIn("side A", pc.verify(self.tmp, far))
        made_up = dict(good, side_b=dict(good["side_b"], quote="chaining is required for speed"))
        self.assertIn("side B", pc.verify(self.tmp, made_up))
        short = dict(good, side_a=dict(good["side_a"], quote="Chain"))
        self.assertIsNotNone(pc.verify(self.tmp, short))

    def test_both_historical_is_dropped(self):
        same = finding(WARM_F, 11, "We once chained warm starts between redraws.", WARM_F, 11,
                       "We once chained warm starts between redraws.")
        self.assertIn("same line", pc.verify(self.tmp, same))
        hist = finding(WARM_F, 11, "We once chained warm starts between redraws.", WARM_F, 12,
                       "Chaining was the default back then.")
        self.assertIn("historical", pc.verify(self.tmp, hist))
        one = finding(WARM_F, 7, "Chain the warm start from the previous redraw", WARM_F, 11,
                      "We once chained warm starts between redraws.")
        self.assertIsNone(pc.verify(self.tmp, one))   # only one side historical: kept

    def test_apply_reports_verified_findings_only(self):
        good = finding(WARM_F, 7, "Chain the warm start from the previous redraw", COMP_F, RULE_LINE,
                       "never chain warm starts between redraws")
        bad = finding(WARM_F, 7, "Chain the warm start from the previous redraw", COMP_F, RULE_LINE, "invented text here")
        res = [{"units_checked": ["u1", "u2"], "findings": [dict(good, unit="u1"), dict(bad, unit="u2"),
                                                            dict(good, unit="u2")],
                "cost_usd": 0.5, "calls": {"screen": 2, "verify": 2, "rule": 1}, "errors": []}]
        parts = pc.apply(self.ctx, res, [])
        self.assertEqual(len(parts["human"]), 1)                          # dup of `good` collapsed
        self.assertIn("warm_starts.md:7", parts["human"][0]["text"])
        self.assertTrue(any("dropped by the quote check" in x for x in parts["info"]))


class Cascade(unittest.TestCase):
    UNIT = {"id": "todo-x", "kind": "todo", "todo": "v1.1.0-TODO-2", "text": "unit text"}

    def run_with(self, replies):
        calls, seen = [], []

        def call(client, model, effort, system, user, schema):
            calls.append(model)
            seen.append(user)
            return replies[len(calls) - 1], 0.01, None
        res = pc.cascade_unit(None, self.UNIT, "shared", {"screen": "s", "verify": "v", "rule": "r"}, {}, call)
        return res, calls, seen

    @staticmethod
    def cand(line_a, line_b, verdict="candidate"):
        return {"verdict": verdict, "kind": "against-ruling",
                "side_a": {"file": "a.md", "line": line_a, "quote": "q", "date": ""},
                "side_b": {"file": "b.md", "line": line_b, "quote": "q", "date": ""}}

    def test_clean_unit_costs_two_screen_calls(self):
        res, calls, _ = self.run_with([[], []])
        self.assertEqual(calls, [ac.HAIKU, ac.SONNET])
        self.assertEqual(res["findings"], [])

    def test_screens_are_merged_before_verify(self):
        # Haiku and Sonnet flag the same pair (lines 2 apart) and Sonnet adds one more: verify sees two.
        res, calls, seen = self.run_with([[self.cand(10, 20)], [self.cand(12, 20), self.cand(50, 60)], []])
        self.assertEqual(calls, [ac.HAIKU, ac.SONNET, ac.SONNET])
        sent = json.loads(seen[2].split("(JSON) ===\n", 1)[1])
        self.assertEqual(len(sent), 2)
        self.assertEqual(res["screened_by"], {"haiku": 0, "sonnet": 1, "both": 1})
        self.assertEqual(res["findings"], [])

    def test_haiku_only_candidate_still_reaches_verify(self):
        res, calls, _ = self.run_with([[self.cand(10, 20)], [], []])
        self.assertEqual(calls, [ac.HAIKU, ac.SONNET, ac.SONNET])
        self.assertEqual(res["screened_by"]["haiku"], 1)

    def test_full_chain(self):
        final = dict(self.cand(10, 20, "confirmed"))
        res, calls, _ = self.run_with([[self.cand(10, 20)], [], [self.cand(10, 20, "confirmed")], [final]])
        self.assertEqual(calls, [ac.HAIKU, ac.SONNET, ac.SONNET, ac.OPUS])
        self.assertEqual(res["findings"], [final])
        self.assertAlmostEqual(res["cost"], 0.04)

    def test_error_stops_the_unit(self):
        def call(client, model, effort, system, user, schema):
            return None, 0.0, "refused"
        res = pc.cascade_unit(None, self.UNIT, "s", {"screen": "", "verify": "", "rule": ""}, {}, call)
        self.assertIn("refused", res["error"])

    def test_price(self):
        U = lambda i, o: type("U", (), {"input_tokens": i, "output_tokens": o, "cache_read_input_tokens": 0,
                                        "cache_creation_input_tokens": 0})()
        self.assertAlmostEqual(pc.price(ac.HAIKU, U(10_000, 2_000)), 0.002)
        self.assertAlmostEqual(pc.price(ac.HAIKU, U(200_000, 2_000)), 0.105)   # past the 100K price step
        self.assertAlmostEqual(pc.price(ac.OPUS, U(10_000, 2_000)), 0.08)

    def test_prompt_has_every_stage(self):
        repo = Path(__file__).parents[2]
        shared, stages = pc._prompts(repo)
        self.assertEqual(set(stages), {"screen", "verify", "rule"})
        schema = json.loads((repo / pc.SCHEMA).read_text())
        kinds = schema["properties"]["findings"]["items"]["properties"]["kind"]["enum"]
        self.assertEqual(tuple(kinds), pc.KINDS)


if __name__ == "__main__":
    unittest.main()
