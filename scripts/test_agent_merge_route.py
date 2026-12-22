#!/usr/bin/env python3
"""Tests for scripts/agent_merge_route.py (v1.1.0-TODO-284..287).

Each case builds a throwaway git repo with this checkout's real .github/CODEOWNERS
on the base commit, makes one PR-like commit on a branch, and checks the route.
The three routes named in v1.1.0-TODO-287's "Done when" are here: a README typo
merges without CI, an @examples edit gets the cheap check, and a one-line edit to
significant_changes.py waits for the owner.

Run: python3 scripts/test_agent_merge_route.py
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import agent_merge_route as amr  # noqa: E402

REPO_ROOT = os.path.dirname(HERE)
with open(os.path.join(REPO_ROOT, ".github", "CODEOWNERS")) as fh:
    REAL_CODEOWNERS = fh.read()

BASE_FILES = {
    ".github/CODEOWNERS": REAL_CODEOWNERS,
    "README.md": "# EDI\n\nExperimental design and inference.\n",
    "R/EDI/DESCRIPTION": "Package: EDI\nVersion: 1.0.0\n",
    "R/EDI/NAMESPACE": "export(foo)\nexport(bar)\nimportFrom(stats,rnorm)\n",
    "R/EDI/R/foo.R": "#' Foo\n#'\n#' @examples\n#' foo(1)\n#' @export\nfoo = function(x) {\n\tx + 1 # add one\n}\n",
    "R/EDI/man/foo.Rd": "\\name{foo}\n\\title{Foo}\n\\examples{\nfoo(1)\n}\n",
    "R/EDI/src/kernel.cpp": "double k(double x) { return x * 2.0; }\n",
    "R/EDI/inst/CITATION": "citation\n",
    "R/EDI/tests/testthat/test-foo.R": "expect_equal(foo(1), 2)\n",
    "R/package_tests/exact_match/datasets/MANIFEST.csv": "name,md5\n",
    "R/package_metadata/future_release_plans/release_v1_1_0.md": "- [ ] TODO-1\n",
    "R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md": "rulings\n",
    "scripts/significant_changes.py": "print('gate')\n",
    "python/src/edi.cpp": "// py\n",
    "docs/guide/CLAUDE.md": "nested agent notes\n",
    "AGENTS.md": "agents\n",
}


def run(cwd, *args):
    subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True, text=True)


class RouteTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = self.tmp.name
        run(self.repo, "init", "-q", "-b", "main")
        run(self.repo, "config", "user.email", "t@example.com")
        run(self.repo, "config", "user.name", "t")
        run(self.repo, "config", "commit.gpgsign", "false")
        for path, text in BASE_FILES.items():
            self.write(path, text)
        run(self.repo, "add", "-A")
        run(self.repo, "commit", "-q", "-m", "base")
        run(self.repo, "switch", "-q", "-c", "pr")

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, path, text):
        full = os.path.join(self.repo, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w") as fh:
            fh.write(text)

    def edit(self, path, old, new):
        full = os.path.join(self.repo, path)
        with open(full) as fh:
            text = fh.read()
        self.assertIn(old, text)
        self.write(path, text.replace(old, new))

    def route(self, edits):
        for path, old, new in edits:
            if old is None:
                self.write(path, new)
            else:
                self.edit(path, old, new)
        run(self.repo, "add", "-A")
        run(self.repo, "commit", "-q", "-m", "pr")
        return amr.decide(self.repo, "main", "pr")

    # The three test PRs of v1.1.0-TODO-287's "Done when".
    def test_readme_typo_merges_without_ci(self):
        d = self.route([("README.md", "Experimental", "Experimantal")])
        self.assertEqual(d["route"], "no-ci")
        self.assertEqual(d["gates"], [])

    def test_examples_edit_gets_cheap_check(self):
        d = self.route([("R/EDI/R/foo.R", "#' foo(1)", "#' foo(2) +"),
                        ("R/EDI/man/foo.Rd", "foo(1)", "foo(2) +")])
        self.assertEqual(d["route"], "help-pages")
        self.assertEqual(d["gates"], ["cheap_check"])
        self.assertEqual(sorted(d["help_changes"]), ["R/EDI/R/foo.R", "R/EDI/man/foo.Rd"])

    def test_significant_changes_edit_waits_for_owner(self):
        d = self.route([("scripts/significant_changes.py", "print('gate')", "print('no gate')")])
        self.assertEqual(d["route"], "owner")
        self.assertIn("scripts/significant_changes.py", d["protected"])

    # Everything else.
    def test_code_change_needs_exact_match(self):
        d = self.route([("R/EDI/src/kernel.cpp", "2.0", "2.0000000000000004")])
        self.assertEqual(d["route"], "exact-match")
        self.assertEqual(d["gates"], ["exact_match"])

    def test_plain_comment_in_package_code_is_not_exempt(self):
        # Owner ruling 2026-12-01: no exception for comments or whitespace.
        d = self.route([("R/EDI/R/foo.R", "# add one", "# add 1")])
        self.assertEqual(d["route"], "exact-match")

    def test_whitespace_in_package_code_is_not_exempt(self):
        d = self.route([("R/EDI/src/kernel.cpp", "return x", "return  x")])
        self.assertEqual(d["route"], "exact-match")

    def test_roxygen_plus_code_gets_both_gates(self):
        d = self.route([("R/EDI/R/foo.R", "#' Foo\n", "#' Foo, better\n"),
                        ("R/EDI/R/foo.R", "x + 1", "x + 1L")])
        self.assertEqual(d["route"], "exact-match")
        # foo.R has a code line changed, so the whole file counts as code; no help-only file.
        self.assertEqual(d["gates"], ["exact_match"])

    def test_roxygen_file_and_code_file_get_both_gates(self):
        d = self.route([("R/EDI/R/foo.R", "#' Foo\n", "#' Foo, better\n"),
                        ("R/EDI/src/kernel.cpp", "2.0", "3.0")])
        self.assertEqual(d["route"], "exact-match")
        self.assertEqual(d["gates"], ["cheap_check", "exact_match"])

    def test_namespace_export_change_goes_to_owner(self):
        d = self.route([("R/EDI/NAMESPACE", "export(bar)\n", "export(bar)\nexport(baz)\n")])
        self.assertEqual(d["route"], "owner")
        self.assertTrue(any("export list" in r for r in d["reasons"]))

    def test_namespace_import_change_needs_exact_match(self):
        d = self.route([("R/EDI/NAMESPACE", "importFrom(stats,rnorm)", "importFrom(stats,rnorm,runif)")])
        self.assertEqual(d["route"], "exact-match")

    def test_inst_change_needs_exact_match(self):
        d = self.route([("R/EDI/inst/CITATION", "citation", "citation 2")])
        self.assertEqual(d["route"], "exact-match")

    def test_new_r_file_with_code_needs_exact_match(self):
        d = self.route([("R/EDI/R/new.R", None, "#' New\nnew = function() 1\n")])
        self.assertEqual(d["route"], "exact-match")

    def test_test_file_goes_to_owner(self):
        d = self.route([("R/EDI/tests/testthat/test-foo.R", "2)", "2, tolerance = 1)")])
        self.assertEqual(d["route"], "owner")

    def test_harness_dataset_goes_to_owner(self):
        d = self.route([("R/package_tests/exact_match/datasets/MANIFEST.csv", "md5", "md5x")])
        self.assertEqual(d["route"], "owner")

    def test_description_goes_to_owner(self):
        d = self.route([("R/EDI/DESCRIPTION", "1.0.0", "1.0.1")])
        self.assertEqual(d["route"], "owner")

    def test_nested_claude_md_goes_to_owner(self):
        d = self.route([("docs/guide/CLAUDE.md", "nested", "edited")])
        self.assertEqual(d["route"], "owner")

    def test_agents_md_goes_to_owner(self):
        d = self.route([("AGENTS.md", "agents", "agents!")])
        self.assertEqual(d["route"], "owner")

    def test_owner_rulings_go_to_owner(self):
        d = self.route([("R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md", "rulings", "rulings!")])
        self.assertEqual(d["route"], "owner")

    def test_release_plan_edit_merges_without_ci(self):
        d = self.route([("R/package_metadata/future_release_plans/release_v1_1_0.md", "TODO-1", "TODO-1 note")])
        self.assertEqual(d["route"], "no-ci")

    def test_python_change_goes_to_owner(self):
        d = self.route([("python/src/edi.cpp", "// py", "// py2")])
        self.assertEqual(d["route"], "owner")

    def test_pr_cannot_unprotect_a_path(self):
        # The PR deletes the scripts/ line from CODEOWNERS and edits a script in the
        # same commit: the base's CODEOWNERS still decides.
        d = self.route([(".github/CODEOWNERS", "/scripts/ @kapelner\n", ""),
                        ("scripts/significant_changes.py", "gate", "x")])
        self.assertEqual(d["route"], "owner")
        self.assertIn("scripts/significant_changes.py", d["protected"])

    def test_deleting_a_protected_file_goes_to_owner(self):
        os.remove(os.path.join(self.repo, "R/EDI/tests/testthat/test-foo.R"))
        d = self.route([])
        self.assertEqual(d["route"], "owner")

    def test_renaming_into_package_counts_both_paths(self):
        run(self.repo, "mv", "README.md", "R/EDI/README.md")
        d = self.route([])
        self.assertEqual(d["route"], "exact-match")
        self.assertIn("README.md", d["changed"])

    def test_main_moving_on_does_not_count(self):
        # Changes on main after the branch point are not the PR's (merge base).
        run(self.repo, "switch", "-q", "main")
        self.edit("scripts/significant_changes.py", "gate", "gate2")
        run(self.repo, "commit", "-q", "-am", "main moves")
        run(self.repo, "switch", "-q", "pr")
        d = self.route([("README.md", "Experimental", "Experimantal")])
        self.assertEqual(d["route"], "no-ci")

    def test_no_codeowners_on_base_goes_to_owner(self):
        run(self.repo, "rm", "-q", ".github/CODEOWNERS")
        run(self.repo, "commit", "-q", "-m", "drop")
        base = subprocess.run(["git", "rev-parse", "HEAD"], cwd=self.repo, capture_output=True, text=True).stdout.strip()
        run(self.repo, "switch", "-q", "-c", "pr2")
        self.edit("README.md", "Experimental", "Experimantal")
        run(self.repo, "commit", "-q", "-am", "typo")
        d = amr.decide(self.repo, base, "pr2")
        self.assertEqual(d["route"], "owner")

    def test_cli_github_output(self):
        self.edit("README.md", "Experimental", "Experimantal")
        run(self.repo, "commit", "-q", "-am", "typo")
        out = os.path.join(self.repo, "gh_out")
        rc = amr.main(["-C", self.repo, "--github-output", out, "main", "pr"])
        self.assertEqual(rc, 0)
        with open(out) as fh:
            text = fh.read()
        self.assertIn("route=no-ci\n", text)
        self.assertIn("exact_match=false\n", text)

    def test_cli_git_failure_exits_2(self):
        self.assertEqual(amr.main(["-C", self.repo, "main", "no-such-branch"]), 2)


class PatternTest(unittest.TestCase):
    def match(self, pattern, path):
        return bool(amr.codeowners_patterns(pattern + " @o")[0][1].match(path))

    def test_patterns(self):
        self.assertTrue(self.match("/.github/", ".github/workflows/x.yml"))
        self.assertFalse(self.match("/.github/", "R/.github/x"))
        self.assertTrue(self.match("CLAUDE.md", "a/b/CLAUDE.md"))
        self.assertTrue(self.match("CLAUDE.md", "CLAUDE.md"))
        self.assertFalse(self.match("CLAUDE.md", "XCLAUDE.md"))
        self.assertTrue(self.match("/R/package_metadata/audits/*allowlist*", "R/package_metadata/audits/untested_code_allowlist.csv"))
        self.assertFalse(self.match("/R/package_metadata/audits/*allowlist*", "R/package_metadata/audits/sub/allowlist.csv"))
        self.assertTrue(self.match("/R/EDI/DESCRIPTION", "R/EDI/DESCRIPTION"))
        self.assertFalse(self.match("/R/EDI/DESCRIPTION", "R/EDI/DESCRIPTION.bak"))
        self.assertTrue(self.match("/docs", "docs/a/b.md"))
        self.assertTrue(self.match("/a/**/z.txt", "a/z.txt"))
        self.assertTrue(self.match("/a/**/z.txt", "a/b/c/z.txt"))

    def test_real_codeowners_protects_the_listed_paths(self):
        pats = amr.codeowners_patterns(REAL_CODEOWNERS)
        must = ["R/EDI/tests/testthat/test-x.R", "R/EDI/tests/testthat/fixtures/cross_platform_digests.csv",
                "R/package_tests/exact_match/run_exact_match_outputs.R", "cpp_tests/CMakeLists.txt",
                "python/tests/test_x.py", ".github/workflows/agent-pr-gate.yml", ".github/scripts/x.py",
                ".github/prompts/x.md", ".github/CODEOWNERS", "CLAUDE.md", "AGENTS.md", ".claude/settings.json",
                "R/EDI/DESCRIPTION", "scripts/significant_changes.py", "scripts/test_significant_changes.py",
                "scripts/agent_merge_route.py", "scripts/pre-push"]
        for p in must:
            self.assertTrue(amr.protected_matches([p], pats), p)
        free = ["README.md", "R/EDI/R/foo.R", "R/EDI/src/k.cpp", "R/EDI/man/foo.Rd", "R/EDI/NAMESPACE",
                "R/package_metadata/future_release_plans/release_v1_1_0.md"]
        for p in free:
            self.assertFalse(amr.protected_matches([p], pats), p)

    def test_every_codeowners_line_names_an_owner(self):
        for raw in REAL_CODEOWNERS.splitlines():
            line = raw.split("#", 1)[0].strip()
            if line:
                self.assertGreaterEqual(len(line.split()), 2, f"no owner on: {raw}")


if __name__ == "__main__":
    unittest.main()
