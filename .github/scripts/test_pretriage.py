#!/usr/bin/env python3
"""Tests for pretriage.py (v1.1.0-TODO-282): parsing the queue, retrieval, the drafting guard rails, scoring drafts."""
import datetime as dt
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pretriage as p  # noqa: E402

SEC_LIST = """### DECISION-v1.2.0-TODO-286: Ward or centroid?

- **TODO:** [v1.2.0-TODO-286](release_v1_2_0.md): **Remove hclust**
- **Context:** when n is not divisible by B ...
- **Options:**
  - (a) Exact: a native Ward. Identical blocks.
  - (b) Simpler: drop the Ward step. Blocks change.
- **Recommendation (Claude):** (a). Reproducible.
- **Raised:** 2026-12-14 by Claude."""

SEC_INLINE = """### DECISION-v4.0.0-TODO-5c: NPU adapter: pursue?

- **Options:** (a) defer together with GPU; (b) go; (c) no-go.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27."""


class Parse(unittest.TestCase):
    def test_options_list_and_inline(self):
        self.assertEqual([o[:3] for o in p.options_of(SEC_LIST)], ["(a)", "(b)"])
        self.assertEqual(p.options_of(SEC_INLINE), ["(a) defer together with GPU", "(b) go", "(c) no-go"])
        self.assertEqual(p.options_of("- **Context:** nothing to choose")[0], "accept the recommendation")

    def test_fields(self):
        self.assertEqual(p.raised_date(SEC_LIST), "2026-12-14")
        self.assertEqual(p.letter(p.field(SEC_INLINE, "Recommendation[^*]*")), "a")
        text = '<a id="DECISION-x-TODO-1"></a>\n' + SEC_INLINE + "\n\n## v1.1.0\n\nmore"
        self.assertNotIn("v1.1.0", p.sections(text)["DECISION-x-TODO-1"])


class Retrieval(unittest.TestCase):
    def test_top_prefers_similar_and_kind(self):
        docs = [{"ref": "A", "kind": "decision", "text": "GPU backend dispatch defer", "ruling": "(a)"},
                {"ref": "B", "kind": "audit", "text": "roxygen param mismatch in Rd", "ruling": "dismiss"},
                {"ref": "C", "kind": "audit", "text": "GPU backend benchmark", "ruling": "file"}]
        idx = p.Index(docs)
        self.assertEqual(idx.top("defer the GPU backend", k=1)[0][1]["ref"], "A")
        self.assertEqual(idx.top("GPU backend", k=1, prefer="audit")[0][1]["ref"], "C")
        self.assertEqual(idx.top("nothing in common zzz"), [])

    def test_prioritize_round_robins_audits(self):
        items = ([{"id": f"m{i}", "queue": "audit-mechanical", "audit": "big", "first_seen": f"2026-11-{i:02d}"}
                  for i in range(1, 20)]
                 + [{"id": "s1", "queue": "audit-mechanical", "audit": "small", "first_seen": "2026-12-01"},
                    {"id": "P", "queue": "pending-decision", "first_seen": "2026-12-20"}])
        got = [x["id"] for x in p.prioritize(items, cap=4)]
        self.assertEqual(got, ["P", "m1", "s1", "m2"])

    def test_due(self):
        now = dt.datetime(2026, 12, 22, tzinfo=dt.timezone.utc)
        it = {"id": "x", "text": "t", "options": ["a", "b"]}
        fresh = {"id": "x", "hash": p.item_hash(it), "drafted_at": "2026-12-20T00:00:00+00:00"}
        self.assertEqual(p.due([it], [fresh], now), [])
        self.assertEqual(len(p.due([it], [{**fresh, "drafted_at": "2026-09-01T00:00:00+00:00"}], now)), 1)
        self.assertEqual(len(p.due([{**it, "text": "changed"}], [fresh], now)), 1)


class Drafts(unittest.TestCase):
    BATCH = [{"id": "D1", "options": ["(a) Exact", "(b) Simpler"]}, {"id": "rd-d12345678", "options": p.AUDIT_OPTIONS}]

    def test_clean_drafts_keeps_only_listed_options(self):
        raw = {"drafts": [
            {"id": "D1", "option": "(b) Simpler: drop it", "reason": "r", "follows": ["X"], "confidence": "high"},
            {"id": "rd-d12345678", "option": "rewrite the package", "reason": "r", "follows": [], "confidence": "low"},
            {"id": "D1", "option": "(a) Exact", "reason": "dup", "follows": [], "confidence": "low"},
            {"id": "unknown", "option": "(a) Exact", "reason": "", "follows": [], "confidence": "low"}]}
        got = p.clean_drafts(raw, self.BATCH)
        self.assertEqual([(d["id"], d["option"]) for d in got], [("D1", "(b) Simpler")])
        self.assertEqual(p.clean_drafts(None, self.BATCH), [])

    def test_user_message_carries_rulings(self):
        idx = p.Index([{"ref": "DECISION-v1-TODO-9", "kind": "decision", "text": "Exact Ward clustering", "ruling": "(a)",
                        "reason": "reproducible"}])
        msg = p.user_message([{"id": "D1", "queue": "pending-decision", "text": "Ward clustering exact?",
                               "options": ["(a) Exact", "(b) Simpler"]}], idx)
        self.assertIn("ref `DECISION-v1-TODO-9`", msg)
        self.assertIn("why: reproducible", msg)


class Measure(unittest.TestCase):
    def state(self, **kw):
        s = {"completed": {"D1": "- **Ruling:** (b), 2026-12-20, owner."}, "dismissed": {"rd-d0000000a"},
             "cited": {"rd-d0000000b"}, "audit_open": {"rd-d0000000c"},
             "cal": {"g-open": {"pending": True}, "g-kept": {"pending": False}}, "cal_accepted_groups": {"cont/X/wald/size"}}
        s.update(kw)
        return s

    def test_outcomes(self):
        st = self.state()
        self.assertEqual(p.outcome_of("D1", "pending-decision", st), "(b), 2026-12-20, owner.")
        self.assertIsNone(p.outcome_of("D2", "pending-decision", st))
        self.assertEqual(p.outcome_of("rd-d0000000a", "audit-decision", st), p.AUDIT_OPTIONS[1])
        self.assertEqual(p.outcome_of("rd-d0000000b", "audit-decision", st), p.AUDIT_OPTIONS[0])
        self.assertIsNone(p.outcome_of("rd-d0000000c", "audit-decision", st))
        self.assertEqual(p.outcome_of("rd-d0000000d", "audit-mechanical", st), p.AUDIT_OPTIONS[2])
        self.assertIsNone(p.outcome_of("calibration:g-open", "calibration", st))
        self.assertEqual(p.outcome_of("calibration:g-kept", "calibration", st), p.CAL_OPTIONS[0])
        self.assertEqual(p.outcome_of("calibration:cont/X/wald/size", "calibration", st), p.CAL_OPTIONS[1])
        self.assertEqual(p.outcome_of("calibration:cont/Y/wald/size", "calibration", st), p.CAL_OPTIONS[2])

    def test_cal_group(self):
        self.assertEqual(p.cal_group({"response_type": "count", "inf_class": "InferenceCountZeroInflatedPoisson",
                                      "inf_procedure": "wald", "metric": "coverage"}),
                         "count/CountZeroInflatedPoisson/wald/coverage")

    def test_measure_uses_the_latest_draft(self):
        log = [{"id": "D1", "queue": "pending-decision", "option": "(b) Simpler", "confidence": "low"},
               {"id": "D1", "queue": "pending-decision", "option": "(a) Exact", "confidence": "high"},
               {"id": "rd-d0000000a", "queue": "audit-decision", "option": p.AUDIT_OPTIONS[1], "confidence": "high"},
               {"id": "rd-d0000000c", "queue": "audit-decision", "option": p.AUDIT_OPTIONS[0], "confidence": "low"},
               {"id": "D9", "queue": "pending-decision", "option": "accept the recommendation", "rec_letter": "b",
                "confidence": "medium"}]
        st = self.state(completed={"D1": "- **Ruling:** (b), owner.", "D9": "- **Ruling:** (b) go."})
        m = p.measure(log, st)
        self.assertEqual((m["drafted"], m["ruled"], m["accepted_unchanged"]), (4, 3, 2))
        self.assertEqual(m["by_confidence"]["high"], [2, 1])

    def test_render_lists_only_drafts(self):
        items = [{"id": "D1", "queue": "pending-decision"}, {"id": "D2", "queue": "pending-decision"}]
        md = p.render(items, [{"id": "D1", "option": "(a) Exact", "reason": "as before", "follows": ["X"],
                               "confidence": "high"}], [], {"ruled": 0, "drafted": 1}, (None, None),
                      dt.datetime(2026, 12, 22), 0.12)
        self.assertIn("(2; 1 drafted)", md)
        self.assertIn("`D1` · **(a) Exact** · high confidence", md)
        self.assertNotIn("`D2`", md)


if __name__ == "__main__":
    unittest.main()
