#!/usr/bin/env python3
"""Tests for audit_scores.py (v1.1.0-TODO-278): outcome rules, cost parsing, PR matching, the ranking."""
import datetime as dt
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audit_scores as s  # noqa: E402

RUL = {"cited": {"rd-d0123abcd": "2026-12-03T00:00:00Z", "ds-count-44883784401-f4": "2026-11-25T00:00:00Z"},
       "dismissed": {"rd-d99999999": "2026-12-04T00:00:00Z", "rd-m11111111": "2026-12-05T00:00:00Z"}}
UTC = dt.timezone.utc


class Outcomes(unittest.TestCase):
    def test_finding_statuses(self):
        c = lambda rec, links=(): s.classify_finding(rec, RUL, links)[0]
        self.assertEqual(c({"status": "fixed", "pr": 24}), "accepted")
        self.assertEqual(c({"status": "listed", "pr": 24}), "accepted")
        self.assertEqual(c({"status": "fixed"}), "resolved")            # no longer found, nobody ruled
        self.assertEqual(c({"status": "rejected"}), "dismissed")
        self.assertEqual(c({"status": "proposed", "pr": 30}), "open")
        self.assertEqual(c({"status": "reported"}), "open")
        self.assertEqual(c({"status": "filed"}), "accepted")
        self.assertEqual(c({"status": "dismissed"}), "dismissed")

    def test_a_ruling_beats_the_status(self):
        out, at = s.classify_finding({"status": "reported"}, RUL, ["x", "rd-m11111111"])
        self.assertEqual((out, at), ("dismissed", "2026-12-05T00:00:00Z"))
        out, at = s.classify_finding({"status": "open"}, RUL, ["ds-count-44883784401-f4"])
        self.assertEqual(out, "accepted")

    def test_decisions(self):
        self.assertEqual(s.classify_decision("rd-d0123abcd", True, RUL, None)[0], "accepted")
        self.assertEqual(s.classify_decision("rd-d99999999", False, RUL, None)[0], "dismissed")
        self.assertEqual(s.classify_decision("rd-dfeedbeef", True, RUL, None)[0], "open")
        self.assertEqual(s.classify_decision("rd-dfeedbeef", False, RUL, "2026-12-09")[0], "resolved")

    def test_research(self):
        self.assertEqual([s.classify_research(x) for x in ("adopt", "investigate", "reject", "defer", "")],
                         ["accepted", "accepted", "dismissed", "deferred", "open"])

    def test_by_run_counts_each_finding_once(self):
        findings = {"rd": [
            {"id": "a", "run": "1", "status": "fixed", "pr": 5, "first_seen": "2026-12-01", "settled_at": "2026-12-03"},
            {"id": "b", "run": "1", "status": "rejected", "first_seen": "2026-12-01", "settled_at": "2026-12-02"},
            {"id": "c", "run": "2", "status": "reported", "source": "mechanical", "text": "T",
             "first_seen": "2026-12-08"},
            {"id": "d", "run": "", "status": "fixed"}]}        # no run: not counted
        hist = {"rd": {"raised": {"rd-d0123abcd": ("2", "2026-12-01"), "rd-m11111111": ("2", "2026-12-08")},
                       "left": {}, "open": {"rd-d0123abcd", "rd-m11111111"},
                       "texts": {"rd-m11111111": "T", "rd-d0123abcd": "x"}}}
        research = [("3", "adopt", "2026-12-10", "2026-12-01"), ("3", "", None, "2026-12-01")]
        out = s.outcomes_by_run(findings, hist, research, RUL)
        r1 = s.finish_outcome(out["1"])
        self.assertEqual((r1["raised"], r1["accepted"], r1["dismissed"]), (2, 1, 1))
        self.assertEqual(r1["median_days_to_ruling"], 1.5)
        r2 = s.finish_outcome(out["2"])
        # the mechanical finding is one record (its -m id is not counted again), dismissed via its -m id
        self.assertEqual((r2["raised"], r2["dismissed"], r2["accepted"]), (2, 1, 1))
        r3 = s.finish_outcome(out["3"])
        self.assertEqual((r3["raised"], r3["accepted"], r3["open"]), (2, 1, 1))


class CostsAndRuns(unittest.TestCase):
    def test_cost_from_log(self):
        log = ('2026-12-12T22:03:04Z   "num_turns": 43,\n2026-12-12T22:03:04Z   "total_cost_usd": 1.4397532,\n')
        self.assertAlmostEqual(s.cost_from_log(log), 1.4397532)
        self.assertAlmostEqual(s.cost_from_log("x cost about $3.21 at list prices."), 3.21)
        self.assertIsNone(s.cost_from_log("no agent ran"))
        self.assertAlmostEqual(s.cost_from_log('"total_cost_usd": 2.5e-1'), 0.25)

    def test_cost_from_transcript(self):
        lines = [json.dumps({"type": "assistant"}), json.dumps({"type": "result", "total_cost_usd": 0.9}), "junk {"]
        self.assertAlmostEqual(s.cost_from_transcript("\n".join(lines)), 0.9)

    def test_agent_jobs_and_times(self):
        jobs = [{"name": "audit / prepare", "conclusion": "success", "started_at": "2026-12-12T21:58:58Z",
                 "completed_at": "2026-12-12T21:59:58Z"},
                {"name": "audit / claude (b001, claude-opus-5-5)", "conclusion": "success",
                 "started_at": "2026-12-12T22:00:00Z", "completed_at": "2026-12-12T22:04:00Z"},
                {"name": "audit / claude (b002, x)", "conclusion": "skipped"},
                {"name": "research (row-3)", "conclusion": "failure", "started_at": "2026-12-12T22:00:00Z",
                 "completed_at": "2026-12-12T22:01:00Z"},
                {"name": "scenario (count)", "conclusion": "success"}]
        self.assertEqual(len(s.agent_jobs(jobs)), 3)
        wall, runner = s.run_times(jobs, "2026-12-12T21:58:00Z")
        self.assertEqual((wall, runner), (6.0, 6.0))

    def test_pr_for_run(self):
        runs = [{"run_id": 1, "created_at": "2026-12-01T00:00:00Z"}, {"run_id": 2, "created_at": "2026-12-08T00:00:00Z"}]
        prs = [{"number": 10, "headRefName": "audit/rd", "labels": [{"name": "audit-rd"}],
                "createdAt": "2026-12-01T01:00:00Z", "mergedAt": "2026-12-02T01:00:00Z", "state": "MERGED"},
               {"number": 11, "headRefName": "audit/docs-scenarios/2026-12-08-run2", "labels": [{"name": "x"}],
                "createdAt": "2026-12-08T03:00:00Z", "state": "OPEN"}]
        self.assertEqual(s.pr_for_run("rd", runs[0], runs, prs)["number"], 10)
        self.assertEqual(s.pr_for_run("rd", runs[1], runs, prs)["number"], 11)   # run id in the branch
        self.assertIsNone(s.pr_for_run("dead-code", runs[0], runs, prs[:1]))

    def test_build_rows_keeps_old_costs_and_rows(self):
        run = {"audit": "rd", "workflow": "audit-rd.yml", "run_id": 7, "created_at": "2026-12-10T00:00:00Z",
               "agent_jobs": 2, "costed_jobs": 0, "cost_usd": None}
        old = [{"audit": "rd", "run_id": "7", "cost_usd": "4.5", "costed_jobs": "2", "created_at": "2026-12-10"},
               {"audit": "rd", "run_id": "3", "cost_usd": "1", "costed_jobs": "1", "created_at": "2026-08-01"}]
        rows = s.build_rows([run], {"7": {**s.empty_outcome(), "raised": 1, "accepted": 1}}, [], old)
        by = {str(r["run_id"]): r for r in rows}
        self.assertEqual(by["7"]["cost_usd"], 4.5)           # the log expired; the CSV kept the cost
        self.assertEqual(by["7"]["accepted"], 1)
        self.assertIn("3", by)                                 # an old run keeps its row


class AddCosts(unittest.TestCase):
    def test_known_runs_are_not_read_again(self):
        jobs = [{"id": 1, "name": "audit / claude (b001, m)", "conclusion": "success"},
                {"id": 2, "name": "audit / claude (b002, m)", "conclusion": "success"}]
        runs = [{"run_id": 7, "audit": "rd", "created_at": "2026-12-01T00:00:00Z", "jobs": jobs},
                {"run_id": 8, "audit": "rd", "created_at": "2026-12-08T00:00:00Z", "jobs": jobs},
                {"run_id": 9, "audit": "rd", "created_at": "2026-12-09T00:00:00Z", "jobs": []}]
        read = []
        orig = s.job_log
        s.job_log = lambda jid, cache=None: read.append(jid) or ('"total_cost_usd": 0.5' if jid == 1 else "")
        try:
            out = s.add_costs(runs, known={"7": {"cost_usd": "3", "costed_jobs": "2"}}, workers=2)
        finally:
            s.job_log = orig
        by = {r["run_id"]: r for r in out}
        self.assertEqual((by[7]["cost_usd"], by[7]["costed_jobs"]), (3.0, 2))     # from the CSV, not re-read
        self.assertEqual((by[8]["cost_usd"], by[8]["costed_jobs"], by[8]["agent_jobs"]), (0.5, 1, 2))
        self.assertEqual((by[9]["cost_usd"], by[9]["agent_jobs"]), (0.0, 0))       # no agent: costs nothing
        self.assertEqual(sorted(read), [1, 2])


class Report(unittest.TestCase):
    def test_ranking(self):
        since = dt.datetime(2026, 10, 1, tzinfo=UTC)
        rows = [{"audit": "a", "created_at": "2026-12-01", "cost_usd": 10, "accepted": 5, "dismissed": 5,
                 "agent_jobs": 1, "costed_jobs": 1},
                {"audit": "b", "created_at": "2026-12-01", "cost_usd": 2, "accepted": 4, "dismissed": 0,
                 "agent_jobs": 2, "costed_jobs": 1},
                {"audit": "c", "created_at": "2026-12-01", "cost_usd": 0, "accepted": 9, "runner_min": 3},
                {"audit": "a", "created_at": "2026-01-01", "cost_usd": 100, "accepted": 0}]   # outside the window
        sc = {x["audit"]: x for x in s.score_audits(rows, since)}
        self.assertEqual(sc["a"]["per_dollar"], 0.5)
        self.assertEqual(sc["a"]["acceptance"], 0.5)
        self.assertEqual(sc["b"]["per_dollar"], 2.0)
        self.assertEqual(sc["b"]["uncosted_runs"], 1)
        self.assertIsNone(sc["c"]["per_dollar"])
        md = s.render_report(list(sc.values()), rows, since, dt.datetime(2026, 12, 22, tzinfo=UTC))
        paid = md.split("## Audits with a model cost")[1].split("## Audits with no model cost")[0]
        self.assertLess(paid.index("`b`"), paid.index("`a`"))     # more accepted per dollar ranks first
        self.assertIn("`c`", md.split("## Audits with no model cost")[1])


if __name__ == "__main__":
    unittest.main()
