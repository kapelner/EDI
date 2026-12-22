#!/usr/bin/env python3
"""Tests for .github/scripts/agent_auto_merge.py's plan(): which agent PRs may merge.

Run: python3 .github/scripts/test_agent_auto_merge.py
"""
from __future__ import annotations

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import agent_auto_merge as aam  # noqa: E402

AGENTS = {"edi-agent[bot]"}
SHA = "a" * 40


def pr(**kw):
    base = {"number": 7, "author": "edi-agent[bot]", "draft": False, "base": "main", "head_sha": SHA}
    base.update(kw)
    return base


def route(r, gates=(), head=SHA):
    return {"route": r, "gates": list(gates), "head": head, "reasons": [f"because {r}"]}


class PlanTest(unittest.TestCase):
    def test_owner_route_never_merges(self):
        jobs = {aam.EXACT_JOB: "success", aam.HELP_JOB: "success"}
        self.assertEqual(aam.plan(pr(), route("owner"), jobs, AGENTS)[0], "skip")

    def test_non_agent_never_merges(self):
        self.assertEqual(aam.plan(pr(author="kapelner"), route("no-ci"), None, AGENTS)[0], "skip")

    def test_draft_and_other_base_never_merge(self):
        self.assertEqual(aam.plan(pr(draft=True), route("no-ci"), None, AGENTS)[0], "skip")
        self.assertEqual(aam.plan(pr(base="release"), route("no-ci"), None, AGENTS)[0], "skip")

    def test_no_ci_merges_without_gate_jobs(self):
        self.assertEqual(aam.plan(pr(), route("no-ci"), None, AGENTS)[0], "merge")

    def test_exact_match_needs_its_job(self):
        r = route("exact-match", ["exact_match"])
        self.assertEqual(aam.plan(pr(), r, None, AGENTS)[0], "wait")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: None}, AGENTS)[0], "wait")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "failure"}, AGENTS)[0], "skip")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "cancelled"}, AGENTS)[0], "skip")
        # A skipped job is not a pass here (branch protection would count it as one).
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "skipped"}, AGENTS)[0], "skip")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "success"}, AGENTS)[0], "merge")

    def test_exact_match_with_help_text_needs_both(self):
        r = route("exact-match", ["cheap_check", "exact_match"])
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "success"}, AGENTS)[0], "wait")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "success", aam.HELP_JOB: "failure"}, AGENTS)[0], "skip")
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "success", aam.HELP_JOB: "success"}, AGENTS)[0], "merge")

    def test_help_pages_need_the_cheap_check(self):
        r = route("help-pages", ["cheap_check"])
        self.assertEqual(aam.plan(pr(), r, {aam.HELP_JOB: "failure"}, AGENTS)[0], "skip")
        self.assertEqual(aam.plan(pr(), r, {aam.HELP_JOB: "success"}, AGENTS)[0], "merge")

    def test_main_moving_waits(self):
        r = route("exact-match", ["exact_match"])
        self.assertEqual(aam.plan(pr(), r, {aam.EXACT_JOB: "success"}, AGENTS, main_package_moved=True)[0], "wait")

    def test_route_for_another_head_is_refused(self):
        self.assertEqual(aam.plan(pr(), route("no-ci", head="b" * 40), None, AGENTS)[0], "skip")

    def test_unknown_route_is_refused(self):
        self.assertEqual(aam.plan(pr(), route("mystery", ["exact_match"]), {aam.EXACT_JOB: "success"}, AGENTS)[0], "skip")


if __name__ == "__main__":
    unittest.main()
