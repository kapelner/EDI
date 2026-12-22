#!/usr/bin/env python3
"""Tests for audit_prompt_review.py (v1.1.0-TODO-279): freezing, the held-out split, scoring, the verdict."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audit_prompt_review as pr  # noqa: E402

RUL = {"cited": {}, "dismissed": {}}


def rec(i, run, unit, kind, status, source="claude", pr_no=None):
    r = {"id": i, "run": run, "unit": unit, "kind": kind, "status": status, "source": source, "text": f"t{i}"}
    if pr_no:
        r["pr"] = pr_no
    return r


class Freeze(unittest.TestCase):
    def test_freeze_copies_inputs_and_prunes(self):
        with tempfile.TemporaryDirectory() as td:
            work, notes = Path(td) / "work", Path(td) / "notes"
            (work / "batches").mkdir(parents=True)
            (work / "batches" / "b001.json").write_text('{"units": []}')
            (work / "decisions.md").write_text("d")
            (work / "plan.json").write_text(json.dumps({"batches": [{"id": "b001", "model": "m", "units": ["u1"]}]}))
            for run in range(1, pr.KEEP_FROZEN + 3):
                d = pr.freeze("rd", notes, work, str(run), "abc", "prompt")
            self.assertTrue((d / "batches" / "b001.json").is_file())
            meta = json.loads((d / "meta.json").read_text())
            self.assertEqual((meta["sha"], meta["batches"][0]["units"]), ("abc", ["u1"]))
            kept = sorted(int(p.name) for p in (notes / "rd" / "eval").iterdir())
            self.assertEqual(len(kept), pr.KEEP_FROZEN)
            self.assertEqual(kept[0], 3)                     # the oldest went first

    def test_freeze_needs_a_plan_with_batches(self):
        with tempfile.TemporaryDirectory() as td:
            (Path(td) / "plan.json").write_text('{"batches": []}')
            self.assertIsNone(pr.freeze("rd", td, td, "1", "abc"))
            self.assertIsNone(pr.freeze("rd", td, Path(td) / "none", "1", "abc"))


class Split(unittest.TestCase):
    def test_ruled_findings_only_claude_and_ruled(self):
        recs = [rec("a", "1", "u1", "k", "fixed", pr_no=3), rec("b", "1", "u2", "k", "rejected"),
                rec("c", "1", "u3", "k", "reported"), rec("d", "1", "u4", "k", "fixed", source="mechanical", pr_no=3)]
        got = pr.ruled_findings(recs, RUL)
        self.assertEqual(sorted((x["unit"], x["outcome"]) for x in got["1"]),
                         [("u1", "accepted"), ("u2", "dismissed")])

    def test_items_and_holdout_are_stable(self):
        frozen = {"1": {"sha": "s", "batches": [{"id": "b001", "model": "m", "units": ["u1", "u2"]},
                                               {"id": "b002", "model": "m", "units": ["u9"]}]}}
        ruled = {"1": [{"unit": "u1", "kind": "k", "outcome": "accepted", "text": ""}]}
        items = pr.build_items(frozen, ruled)
        self.assertEqual([it["item"] for it in items], ["1-b001"])       # b002 has no ruled finding
        self.assertEqual(items[0]["holdout"], pr.is_holdout("1", "b001"))
        share = sum(pr.is_holdout(str(r), "b001") for r in range(3000)) / 3000
        self.assertAlmostEqual(share, 1 / pr.HOLDOUT_MOD, delta=0.03)

    def test_enough_and_examples_hide_the_holdout(self):
        lab = lambda u, o: {"unit": u, "kind": "k", "outcome": o, "text": "x" + u}
        items = [{"item": "1-b1", "holdout": True, "labels": [lab("h1", "accepted"), lab("h2", "dismissed")]},
                 {"item": "2-b1", "holdout": False, "labels": [lab("e1", "accepted")] * 3}]
        ok, why = pr.enough(items)
        self.assertFalse(ok)
        self.assertIn("held out", why)
        items[0]["labels"] *= 2
        self.assertTrue(pr.enough(items)[0])
        md = pr.examples_md("rd", items)
        self.assertIn("`e1`", md)
        self.assertNotIn("`h1`", md)                       # never shown to the proposing agent

    def test_cap_holdout_keeps_the_richest(self):
        items = [{"item": str(i), "holdout": True, "labels": [0] * i} for i in range(10)]
        self.assertEqual([it["item"] for it in pr.cap_holdout(items, 3)], ["9", "8", "7"])


class Score(unittest.TestCase):
    ITEMS = [{"item": "1-b1", "holdout": True,
              "labels": [{"unit": "u1", "kind": "stale", "outcome": "accepted"},
                         {"unit": "u2", "kind": "stale", "outcome": "accepted"},
                         {"unit": "u3", "kind": "", "outcome": "dismissed"}]}]

    def test_raised_entries_skip_negative_verdicts(self):
        out = {"findings": [{"unit": "u1", "kind": "stale"}, {"unit": "u2", "verdict": "ok"},
                            {"file": "f.R", "verdict": "bug"}, "junk"]}
        self.assertEqual(pr.raised_entries(out), [("u1", "stale"), ("f.R", "bug")])

    def test_score_side(self):
        out = {"findings": [{"unit": "u1", "kind": "stale"}, {"unit": "u2", "kind": "other"},
                            {"unit": "u3", "kind": "x"}, {"unit": "u7", "kind": "x"}]}
        s = pr.score_side(self.ITEMS, {"1-b1": out})
        self.assertEqual((s["accepted_kept"], s["accepted_total"]), (1, 2))   # u2's kind differs
        self.assertEqual((s["dismissed_raised"], s["dismissed_total"]), (1, 1))
        self.assertEqual(s["unruled_raised"], 2)                               # u2/other and u7
        self.assertEqual(pr.score_side(self.ITEMS, {"1-b1": None})["not_run"], 1)

    def test_verdict(self):
        base = {"accepted_kept": 3, "dismissed_raised": 2, "not_run": 0}
        v = lambda **kw: pr.verdict(base, {**base, **kw})
        self.assertTrue(v(dismissed_raised=1)[0])
        self.assertTrue(v(accepted_kept=4)[0])
        self.assertFalse(v()[0])                                     # no better
        self.assertFalse(v(accepted_kept=5, dismissed_raised=3)[0])  # more dismissed: never traded
        self.assertFalse(v(accepted_kept=2, dismissed_raised=0)[0])
        self.assertIn("inconclusive", v(dismissed_raised=0, not_run=1)[1])

    def test_score_command(self):
        with tempfile.TemporaryDirectory() as td:
            sel, res = Path(td) / "sel", Path(td) / "res"
            sel.mkdir()
            (sel / "items.json").write_text(json.dumps(self.ITEMS))
            (sel / "settings.json").write_text(json.dumps({"audit": "rd", "holdout": ["1-b1"], "n_examples": 5}))
            for side, f in (("old", [{"unit": "u1", "kind": "stale"}, {"unit": "u3"}]),
                            ("new", [{"unit": "u1", "kind": "stale"}])):
                (res / side).mkdir(parents=True)
                (res / side / "1-b1.json").write_text(json.dumps({"findings": f}))
                (res / side / "1-b1.cost").write_text("0.75\n")
            gh_out = Path(td) / "out.txt"
            pr.main(["score", "--select", str(sel), "--results", str(res), "--out", str(Path(td) / "body.md"),
                     "--github-output", str(gh_out)])
            self.assertIn("accepted=true", gh_out.read_text())
            body = (Path(td) / "body.md").read_text()
            self.assertIn("| Dismissed findings raised again | 1/1 (100%) | 0/1 (0%) |", body)
            self.assertIn("| Cost of the rerun ($) | 0.75 | 0.75 |", body)


if __name__ == "__main__":
    unittest.main()
