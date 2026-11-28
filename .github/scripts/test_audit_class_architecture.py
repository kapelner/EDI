#!/usr/bin/env python3
"""Checks for the class-architecture audit (audits/class_architecture.py; v1.1.0-TODO-272).

Stdlib only, no R: a small class graph in the exporter's format (fixture_graph()) stands in for
class_architecture_export.R, with one instance of each shape the checks look for, and a fixture repo
holds the R sources the module scans for definition lines, component sources and mixin hosts. The
main paired-override fixture is the 2026-10-12 KK Wilcox shape: a class redefines its randomization
statistic and inherits a bootstrap-worker hook that does not compute it.

Run: python3 .github/scripts/test_audit_class_architecture.py
"""
import contextlib
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import audit_common as ac  # noqa: E402
from audits import class_architecture as ca  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
STAT = "compute_treatment_estimate_during_randomization_inference"
WORKER = "compute_bootstrap_worker_estimate"
HELPER = "compute_bootstrap_worker_estimate_via_compute_treatment_estimate"


@contextlib.contextmanager
def patched(obj, name, value):
    old = getattr(obj, name)
    setattr(obj, name, value)
    try:
        yield
    finally:
        setattr(obj, name, old)


class GraphBuilder:
    """Builds a graph in class_architecture_export.R's format."""

    def __init__(self):
        self.classes, self.texts = {}, {}

    def text(self, body, lines=None, calls=(), private_calls=(), super_calls=(), bare_stop=False, single=False):
        tid = f"t{len(self.texts) + 1:05d}"
        # `single`: write one-element lists as bare strings, the way jsonlite's auto_unbox would.
        fix = (lambda v: v[0] if single and len(v) == 1 else list(v))
        self.texts[tid] = {"text": body, "lines": lines or body.count("\n") + 1, "calls": fix(list(calls)),
                           "private_calls": fix(list(private_calls)), "self_calls": [],
                           "super_calls": fix(list(super_calls)), "bare_stop": bare_stop}
        return tid

    def cls(self, name, parent=None, components=(), public=None, private=None):
        def meths(d):
            out = {}
            for m, v in (d or {}).items():
                tid, origin, comp, sup = v if isinstance(v, tuple) else (v, "own", None, False)
                out[m] = {"origin": origin, "component": comp, "unresolved": False, "text": tid, "super_only": sup}
            return out
        self.classes[name] = {"parent": parent, "declared": True, "components": list(components),
                              "declared_components": list(components), "active": [],
                              "methods": {"public": meths(public), "private": meths(private)}}

    def data(self, mixins=None, compositions=None, allowed=None):
        return {"edi_version": "9.9.9", "classes": self.classes, "texts": self.texts, "mixins": mixins or {},
                "compositions": compositions or {}, "allowed_collisions": allowed or {}, "seconds": 0.1}


def fixture_graph():
    b = GraphBuilder()
    stat_root = b.text("function() rand_stat()", 3, calls=["rand_stat"])
    worker_plain = b.text("function(ws) fit_on_sample(ws)", 3, calls=["fit_on_sample"])
    worker_deleg = b.text("function(ws) private$via(ws)", 3, private_calls=[HELPER], single=True)
    stat_wilcox = b.text("function() wilcox_W()", 3, calls=["wilcox_W"])
    shared6 = b.text("function(x) {\n a\n b\n c\n d\n e\n}", 7, calls=["a"])
    noop = b.text("function(a, b) super$initialize(a, b)", 1, super_calls=["initialize"])
    stop_txt = b.text('function() stop("not supported")', 1, calls=["stop"], bare_stop=True)
    est_root = b.text("function() 1", 1)
    est_kid = [b.text(f"function() {i + 2}", 1) for i in range(3)]
    init_root = b.text("function(a, b) setup(a, b)", 2, calls=["setup"])
    ci_root = b.text("function() ci()", 1, calls=["ci"])

    b.cls("Inference", public={"compute_estimate": est_root, "initialize": init_root, "compute_ci": ci_root},
          private={STAT: stat_root, WORKER: worker_plain})
    # Wilcox shape: redefines the statistic, inherits a worker that does not call it.
    b.cls("InferenceWilcoxBad", "Inference", private={STAT: stat_wilcox})
    # Same, but its parent's worker delegates to the statistic: fine.
    b.cls("InferenceDelegating", "Inference", private={WORKER: worker_deleg})
    b.cls("InferenceWilcoxGood", "InferenceDelegating", private={STAT: stat_wilcox})
    # Pull-up: two siblings under an intermediate class share a body their parent lacks.
    b.cls("InferenceMidAbstract", "Inference")
    b.cls("InferenceSibA", "InferenceMidAbstract", private={"shared_helper": shared6})
    b.cls("InferenceSibB", "InferenceMidAbstract", private={"shared_helper": shared6},
          public={"initialize": (noop, "own", None, True)})
    # Redundant override: redefines exactly what it inherits.
    b.cls("InferenceRedundant", "Inference", public={"compute_ci": ci_root})
    # Defeat-parent: every child of the family overrides compute_estimate.
    b.cls("InferenceFamilyAbstract", "Inference")
    for i in range(3):
        b.cls(f"InferenceFamily{i}", "InferenceFamilyAbstract", public={"compute_estimate": est_kid[i]})
    b.classes["InferenceFamilyAbstract"]["methods"]["public"]["compute_estimate"] = {
        "origin": "own", "component": None, "unresolved": False, "text": b.text("function() 0", 1), "super_only": False}
    # Stop override.
    b.cls("InferenceRefuses", "Inference", public={"compute_ci": stop_txt})
    # Thin abstracts: none and one child; a component source with no child is not one.
    b.cls("InferenceLonelyAbstract", "Inference")
    b.cls("InferenceSourceAbstract", "Inference")
    b.cls("InferenceOnlyChildAbstract", "Inference")
    b.cls("InferenceOnlyChild", "InferenceOnlyChildAbstract")
    # Frozen legacy class: never a candidate, even with the same bad shape.
    b.cls("InferenceWilcoxIVWC", "Inference", private={STAT: stat_wilcox})
    # Component set repeated across 4 classes defined with the generic factory.
    for i in range(4):
        b.cls(f"InferenceComp{i}", "Inference", components=["Jackknife", "Wald"])
    mixins = {
        "InferenceMixinUsed": {"file": "inference_mixin_used.R", "exists": True, "public": ["m1"], "private": ["p1"],
                               "private_fields": [], "contract_methods": ["host_a", "host_unused"],
                               "contract_state": ["n"], "private_used": ["host_a", "n", "host_missing", "maybe"],
                               "private_guarded": ["maybe"]},
        "InferenceMixinA": {"file": "a.R", "exists": True, "public": [], "private": ["shared_x"], "private_fields": [],
                            "contract_methods": [], "contract_state": [], "private_used": []},
        "InferenceMixinB": {"file": "b.R", "exists": True, "public": [], "private": ["other"], "private_fields": [],
                            "contract_methods": [], "contract_state": [], "private_used": []},
    }
    return b.data(mixins=mixins, compositions={"InferenceHost": ["InferenceMixinA", "InferenceMixinB"]},
                  allowed={"InferenceHost": {"public": [], "private": "shared_x"}})


SOURCES = {
    "R/EDI/R/inference_all_abstract.R": "Inference = R6::R6Class(\"Inference\",\n\tpublic = list(\n"
                                        "\t\tcompute_ci = function() ci()\n\t)\n)\n",
    "R/EDI/R/inference_wilcox.R": "InferenceWilcoxBad = define_inference_class(\n\tclassname = \"InferenceWilcoxBad\",\n"
                                  "\tprivate = list(\n\t\t" + STAT + " = function() wilcox_W()\n\t)\n)\n",
    "R/EDI/R/inference_sibs.R": "InferenceSibA = define_inference_class(\"InferenceSibA\",\n\tprivate = list(\n"
                                "\t\tshared_helper = function(x) {\n\t\t}\n\t)\n)\n"
                                "InferenceSibB = define_inference_class(\"InferenceSibB\",\n\tprivate = list(\n"
                                "\t\tshared_helper = function(x) {\n\t\t}\n\t)\n)\n",
    "R/EDI/R/inference_source.R": "InferenceSourceAbstract = R6::R6Class(\"InferenceSourceAbstract\")\n"
                                  "SourceParts = inference_component_source_parts(InferenceSourceAbstract)\n",
    "R/EDI/R/inference_mixin_used.R": "InferenceMixinUsed = list(public = list(), private = list())\n",
    "R/EDI/R/inference_host.R": "InferenceOnlyChild = R6::R6Class(\"InferenceOnlyChild\",\n"
                                "\tpublic = c(InferenceMixinUsed$public, list())\n)\n",
}


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.repo = self.tmp / "repo"
        for rel, text in SOURCES.items():
            p = self.repo / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text)
        for rel in (ca.RULES_FILE, ca.PAIRS_FILE):
            p = self.repo / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(REPO / rel, p)
        self.rules = ca.load_rules(self.repo)
        self.g = ca.Graph(fixture_graph(), self.repo, self.rules)

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def detect(self):
        return ca.detect(self.g, ca.load_pairs(self.repo))

    def of(self, cands, check):
        return [c for c in cands.values() if c["check"] == check]


class TestGraph(Base):
    def test_structure(self):
        g = self.g
        self.assertEqual(g.ancestors("InferenceWilcoxGood"), ["InferenceDelegating", "Inference"])
        self.assertEqual(g.depth("InferenceSibA"), 2)
        self.assertEqual(g.lca(["InferenceSibA", "InferenceSibB"]), "InferenceMidAbstract")
        self.assertEqual(g.nearest("InferenceWilcoxGood", ("private", WORKER))[0], "InferenceDelegating")
        self.assertTrue(g.frozen("InferenceWilcoxIVWC"))
        self.assertIn("InferenceSourceAbstract", g.component_sources)

    def test_one_element_lists_written_as_strings(self):
        # jsonlite's auto_unbox wrote ["x"] as "x"; a set of that string is its characters.
        info = self.g.nearest("InferenceDelegating", ("private", WORKER))[1]
        self.assertIn(HELPER, self.g.calls(info))
        self.assertEqual(ca._aslist("abc"), ["abc"])
        self.assertEqual(ca._aslist(None), [])

    def test_definition_lines_from_source(self):
        self.assertEqual(self.g.loc("InferenceWilcoxBad"), "R/EDI/R/inference_wilcox.R:1")
        self.assertEqual(self.g.loc("InferenceWilcoxBad", ("private", STAT)), "R/EDI/R/inference_wilcox.R:4")
        self.assertEqual(self.g.loc("InferenceSibB", ("private", "shared_helper")), "R/EDI/R/inference_sibs.R:9")

    def test_ignored_methods(self):
        self.g.classes["InferenceRedundant"]["methods"]["public"]["clone"] = dict(
            self.g.classes["InferenceRedundant"]["methods"]["public"]["compute_ci"])
        self.assertNotIn(("public", "clone"), self.g.own("InferenceRedundant"))


class TestChecks(Base):
    def test_paired_rule_flags_the_wilcox_shape_only(self):
        _, mech, _ = self.detect()
        units = [f["unit"] for f in mech if f["kind"] == "paired-rule"]
        # Not InferenceWilcoxGood (its inherited worker delegates) and not Inference (defines both). The
        # frozen IVWC class IS reported: the real 2026-10-12 bug was in one, and this is a correctness
        # rule (the pre-push test checks every class too), not a refactor suggestion.
        self.assertEqual(units, ["InferenceWilcoxBad", "InferenceWilcoxIVWC"])
        self.assertIn("is inherited from `Inference` and does not call it", mech[0]["text"])

    def test_pull_up_targets_the_common_ancestor(self):
        c = self.of(self.detect()[0], "pull-up")
        self.assertEqual(len(c), 1)
        self.assertEqual(c[0]["classes"], ["InferenceSibA", "InferenceSibB"])
        self.assertEqual(c[0]["target"], "InferenceMidAbstract")

    def test_pull_up_skips_two_unrelated_classes_under_the_root(self):
        g = self.g
        g.classes["InferenceSibB"]["parent"] = "Inference"
        g.children.clear()
        for c, info in g.classes.items():
            if info.get("parent") in g.classes:
                g.children[info["parent"]].append(c)
        self.assertEqual(self.of(ca.detect(g, [])[0], "pull-up"), [])   # code-duplication's domain

    def test_redundant_noop_defeat_stop(self):
        cands = self.detect()[0]
        red = self.of(cands, "redundant-override")
        self.assertEqual([(c["classes"], c["methods"]) for c in red], [(["Inference", "InferenceRedundant"], ["compute_ci"])])
        self.assertEqual([c["classes"] for c in self.of(cands, "noop-override")], [["InferenceSibB"]])
        defeat = self.of(cands, "defeat-parent")
        self.assertEqual(len(defeat), 1)
        self.assertEqual(defeat[0]["methods"], ["compute_estimate"])
        self.assertIn("InferenceFamilyAbstract", defeat[0]["classes"])
        self.assertEqual([c["classes"] for c in self.of(cands, "stop-override")], [["InferenceRefuses"]])

    def test_redundant_override_skips_spliced_and_documented_copies(self):
        # No source for InferenceRedundant: the fixture's copy counts. A source that defines the class but not
        # the method means it is spliced in; a source with a roxygen block above it means it is documented.
        def red():
            g = ca.Graph(fixture_graph(), self.repo, self.rules)
            return self.of(ca.detect(g, [])[0], "redundant-override")
        self.assertEqual(len(red()), 1)
        p = self.repo / "R/EDI/R/inference_redundant.R"
        p.write_text("InferenceRedundant = define_inference_class(\"InferenceRedundant\",\n\tpublic = c(SharedList, list())\n)\n")
        self.assertEqual(red(), [])
        p.write_text("InferenceRedundant = define_inference_class(\"InferenceRedundant\",\n\tpublic = list(\n"
                     "\t\t#' @description Its own help text.\n\t\tcompute_ci = function() ci()\n\t)\n)\n")
        self.assertEqual(red(), [])
        p.write_text("InferenceRedundant = define_inference_class(\"InferenceRedundant\",\n\tpublic = list(\n"
                     "\t\tcompute_ci = function() ci()\n\t)\n)\n")
        self.assertEqual(len(red()), 1)   # written in the class, undocumented: a real copy

    def test_stop_override_skips_abstract_contracts(self):
        g = ca.Graph(fixture_graph(), self.repo, self.rules)
        tid = g.own("InferenceRefuses")[("public", "compute_ci")]["text_id"]
        self.assertEqual(len(self.of(ca.detect(g, [])[0], "stop-override")), 1)
        for msg in ('stop(class(self)[1], " must implement compute_ci().")', 'stop("compute_ci must be implemented by a subclass")',
                    'stop("abstract method")'):
            g.texts[tid]["text"] = f"function () \n{{\n    {msg}\n}}"
            self.assertEqual(self.of(ca.detect(g, [])[0], "stop-override"), [], msg)
        g.texts[tid]["text"] = 'function () \n{\n    stop("compute_ci is not supported for this design")\n}'
        self.assertEqual(len(self.of(ca.detect(g, [])[0], "stop-override")), 1)

    def test_defeat_parent_ignores_abstract_stubs(self):
        info = self.g.classes["InferenceFamilyAbstract"]["methods"]["public"]["compute_estimate"]
        self.g.texts[info["text"]]["bare_stop"] = True
        self.assertEqual(self.of(self.detect()[0], "defeat-parent"), [])

    def test_pull_up_skips_one_list_spliced_into_each_class(self):
        # The fixture sources write shared_helper in both classes; remove it from one class's source and it
        # still counts (one written copy), remove it from both and it is one spliced list: no candidate.
        p = self.repo / "R/EDI/R/inference_sibs.R"
        p.write_text(p.read_text().replace("\t\tshared_helper = function(x) {\n\t\t}\n", "", 1))
        g = ca.Graph(fixture_graph(), self.repo, self.rules)
        self.assertEqual(len(self.of(ca.detect(g, [])[0], "pull-up")), 1)
        p.write_text(p.read_text().replace("\t\tshared_helper = function(x) {\n\t\t}\n", ""))
        g = ca.Graph(fixture_graph(), self.repo, self.rules)
        self.assertEqual(self.of(ca.detect(g, [])[0], "pull-up"), [])

    def test_documented_initialize_is_not_a_noop(self):
        p = self.repo / "R/EDI/R/inference_sibs.R"
        p.write_text(p.read_text().replace(
            "InferenceSibB = define_inference_class(\"InferenceSibB\",\n",
            "InferenceSibB = define_inference_class(\"InferenceSibB\",\n\tpublic = list(\n"
            "\t\t#' @description Initialize a SibB.\n\t\tinitialize = function(a, b) super$initialize(a, b)\n\t),\n"))
        g = ca.Graph(fixture_graph(), self.repo, self.rules)
        self.assertEqual(self.of(ca.detect(g, [])[0], "noop-override"), [])

    def test_defeat_parent_ignores_overrides_that_call_super(self):
        for i in range(3):
            info = self.g.classes[f"InferenceFamily{i}"]["methods"]["public"]["compute_estimate"]
            self.g.texts[info["text"]]["super_calls"] = ["compute_estimate"]
        self.assertEqual(self.of(self.detect()[0], "defeat-parent"), [])

    def test_thin_abstracts_skip_component_sources(self):
        thin = {tuple(c["classes"]) for c in self.of(self.detect()[0], "thin-abstract")}
        self.assertIn(("InferenceLonelyAbstract",), thin)
        self.assertIn(("InferenceOnlyChild", "InferenceOnlyChildAbstract"), thin)
        self.assertNotIn(("InferenceSourceAbstract",), thin)

    def test_component_set_and_frozen_never_candidates(self):
        cands = self.detect()[0]
        sets = self.of(cands, "component-set")
        self.assertEqual(len(sets), 1)
        self.assertEqual(len(sets[0]["classes"]), 4)
        self.assertFalse(any("InferenceWilcoxIVWC" in c["classes"] for c in cands.values()))

    def test_mixin_contract_drift_and_stale_collisions(self):
        _, mech, _ = self.detect()
        texts = " | ".join(f["text"] for f in mech if f["kind"].startswith("mixin"))
        self.assertIn("`host_unused`, which no method of the mixin calls", texts)
        self.assertIn("`host_missing`", texts)
        self.assertNotIn("`maybe`", texts)                 # guarded: optional, not a requirement
        self.assertIn("EDI_MIXIN_ALLOWED_COLLISIONS$InferenceHost$private", texts)

    def test_single_host_mixin(self):
        single = self.of(self.detect()[0], "single-host-mixin")
        self.assertEqual(len(single), 1)
        self.assertIn("InferenceOnlyChild", single[0]["classes"])

    def test_ids_are_stable_and_order_free(self):
        self.assertEqual(ca.cand_id("pull-up", ["B", "A"], ["m"]), ca.cand_id("pull-up", ["A", "B"], ["m"]))
        a = set(self.detect()[0])
        self.assertEqual(a, set(self.detect()[0]))
        self.assertTrue(all(x.startswith("arch-") and len(x) == 17 for x in a))

    def test_mined_pairs(self):
        b = GraphBuilder()
        root_a, root_b = b.text("function() a0()", 2, calls=["a0"]), b.text("function() b0()", 2, calls=["b0"])
        b.cls("Inference", private={"stat": root_a, "work": root_b})
        for i in range(6):
            b.cls(f"InferenceK{i}", "Inference", private={"stat": b.text(f"function() a{i}()", 2),
                                                          "work": b.text(f"function() b{i}()", 2)})
        b.cls("InferenceOdd", "Inference", private={"stat": b.text("function() odd()", 2)})
        b.cls("InferenceOddButDelegates", "Inference", private={"stat": b.text("function() odd()", 2)})
        g = ca.Graph(b.data(), self.repo, self.rules)
        g.texts[g.own("Inference")[("private", "work")]["text_id"]]["private_calls"] = []
        mined = ca.check_mined_pairs(g, {"mined_pair_min_classes": 5, "mined_pair_rate": 0.7})
        self.assertEqual(len(mined), 1)
        self.assertEqual(set(mined[0]["classes"]), {"InferenceOdd", "InferenceOddButDelegates"})
        # An outlier whose inherited `work` calls `stat` is fine.
        g.texts[g.own("Inference")[("private", "work")]["text_id"]]["private_calls"] = ["stat"]
        self.assertEqual(ca.check_mined_pairs(g, {"mined_pair_min_classes": 5, "mined_pair_rate": 0.7}), [])


class TestDiff(unittest.TestCase):
    def test_diff_summary(self):
        old = {"A": {"parent": None, "depth": 0, "own": ["x"], "components": []},
               "B": {"parent": "A", "depth": 1, "own": [], "components": []}}
        new = {"A": {"parent": None, "depth": 0, "own": ["x", "y"], "components": []},
               "C": {"parent": "A", "depth": 1, "own": [], "components": ["Wald"]}}
        d = " | ".join(ca.diff_summary(old, new))
        self.assertIn("Classes added since the last run (1): `C`", d)
        self.assertIn("Classes removed (1): `B`", d)
        self.assertIn("`A`: new own methods `y`", d)
        self.assertEqual(ca.diff_summary({}, new), [])


class TestStages(Base):
    def setUp(self):
        super().setUp()
        self.notes = ac.Notes(self.tmp / "notes", "class-architecture")
        self.spec = ac.spec_of(ca)
        self.work = self.tmp / "work"
        self.work.mkdir()
        (self.work / "graph.json").write_text(json.dumps(fixture_graph()))

    def ctx(self, scope="auto", now=None):
        c = ac.Context(self.spec, self.repo, self.notes, self.work, scope=scope, sha="abc123", now=now)
        c.manifest = self.notes.manifest()
        return c

    def test_spec_prompt_schema(self):
        self.assertEqual(self.spec["report"], "issue")
        prompts = REPO / ".github/prompts"
        schema = (prompts / "audit_class_architecture.schema.json").read_text()
        self.assertNotIn("'", schema)
        items = json.loads(schema)["properties"]["findings"]["items"]["properties"]
        self.assertEqual(items["verdict"]["enum"], list(ca.VERDICTS))
        self.assertIn("test_code", items)
        prompt = (prompts / "audit_class_architecture.md").read_text()
        for check in ca.CHECK_TITLES:
            if check not in ("thin-abstract", "deep-chain", "component-set", "large-class", "single-host-mixin"):
                self.assertIn(f"`{check}`", prompt, check)

    def test_units_include_one_opus_subtree(self):
        with patched(ca, "code_changed_since", lambda ctx, sha: True):
            units = ca.units(self.ctx())
        subs = [u for u in units if u.startswith(ca.SUBTREE_PREFIX)]
        self.assertEqual(len(subs), 1)
        self.assertEqual(units[subs[0]]["model"], ac.OPUS)
        self.assertEqual(units[subs[0]]["context"]["kind"], "subtree")
        cands = [u for u in units if u.startswith("arch-")]
        self.assertGreater(len(cands), 5)
        # Priority: the coupled-override and redundant checks run before shape checks.
        order = sorted(cands, key=lambda u: units[u]["priority"])
        self.assertIn(units[order[0]]["context"]["check"], ("redundant-override", "noop-override"))

    def test_subtree_rotates_by_week(self):
        import datetime as dt
        seen = set()
        for w in range(len(self.rules["subtrees"])):
            now = dt.datetime(2026, 1, 5, tzinfo=dt.timezone.utc) + dt.timedelta(weeks=w)
            seen.add(ca.subtree_of_week(self.rules, now)["name"])
        self.assertEqual(len(seen), len(self.rules["subtrees"]))

    def test_real_subtrees_cover_every_class(self):
        # 2026-11-27 (owner: "ensure the subtree patterns cover the entire codebase"): the first six
        # patterns left incidence, continuous and the shared base classes out of the Opus rotation.
        # The pattern subtrees take the families; the `rest` subtree takes everything else, so every
        # non-frozen class is in at least one subtree, including a class added later.
        import json, types
        rules = json.loads((REPO / "R/package_metadata/audits/class_architecture_rules.json").read_text())
        subs = rules["subtrees"]
        self.assertEqual(sum(1 for s in subs if s.get("rest")), 1)
        names = ["InferenceIncidLogRegr", "InferenceContinOLS", "InferenceCountPoisson", "InferenceOrdinalCloglogRegr",
                 "InferencePropBetaRegr", "InferenceSurvivalWeibullRegr", "InferenceIncidKKClogit", "Inference",
                 "InferenceAsympLik", "InferenceRandCI", "InferenceNonParamBootstrap", "InferenceAllSimpleWilcox",
                 "DesignFixedBlocking", "DesignSeqOneByOneKK21", "SimulationFramework", "InferenceSomeFutureClass",
                 "InferenceAllKKWilcoxIVWC"]
        g = types.SimpleNamespace(classes={n: {} for n in names}, rules=rules,
                                  frozen=lambda c: c.endswith("IVWC"))
        covered = set()
        for sub in subs:
            covered |= set(ca.subtree_members(g, sub, subs))
        self.assertEqual(covered, {n for n in names if not n.endswith("IVWC")})
        base = ca.subtree_members(g, next(s for s in subs if s.get("rest")), subs)
        for n in ("Inference", "InferenceAsympLik", "InferenceRandCI", "SimulationFramework", "InferenceSomeFutureClass"):
            self.assertIn(n, base)
        self.assertNotIn("InferenceIncidLogRegr", base)

    def test_skip_when_nothing_changed_and_no_backlog(self):
        self.notes.save_manifest({"units": {}, "code_sha": "abc123", "backlog": 0})
        with patched(ca, "code_changed_since", lambda ctx, sha: False):
            ctx = self.ctx()
            self.assertEqual(ca.units(ctx), {})
            self.assertIn("no R code change", ctx._arch["skipped"])
            self.assertTrue(ca.units(self.ctx(scope="all")))

    def test_verdicts_decisions_and_unconfirmed_bug(self):
        with patched(ca, "code_changed_since", lambda ctx, sha: True):
            ctx = self.ctx()
            units = ca.units(ctx)
        pull = next(u for u in units if units[u].get("context", {}).get("check") == "pull-up")
        noop = next(u for u in units if units[u].get("context", {}).get("check") == "noop-override")
        thin = next(u for u in units if units[u].get("context", {}).get("check") == "thin-abstract")
        sub = next(u for u in units if u.startswith(ca.SUBTREE_PREFIX))
        res = [{"_units": [pull, noop, thin], "units_checked": [pull, noop, thin], "findings": [
            {"unit": pull, "verdict": "refactor", "text": "Move shared_helper to InferenceMidAbstract.",
             "evidence": ["R/EDI/R/inference_sibs.R:3"], "target": "InferenceMidAbstract", "moves": ["shared_helper"],
             "affected": ["InferenceSibA", "InferenceSibB"], "tests": ["test-sibs.R"]},
            {"unit": noop, "verdict": "bug", "text": "claims a bug but gives no test", "evidence": ["x:1"]},
            {"unit": thin, "verdict": "intentional", "text": "kept for a planned family", "evidence": []}]},
               {"_units": [sub], "units_checked": [sub], "findings": [
                   {"unit": sub, "verdict": "refactor", "text": "Merge two levels.", "evidence": [], "target": "X",
                    "moves": ["a"], "affected": ["Y"]},
                   {"unit": sub, "verdict": "refactor", "text": "Second.", "evidence": [], "target": "Z"},
                   {"unit": sub, "verdict": "refactor", "text": "Third is over the cap.", "evidence": []}]}]
        parts = ca.apply(ctx, res, [])
        human = [h["text"] for h in parts["human"]]
        self.assertEqual(sum("Refactor candidate" in h for h in human), 2)   # pull-up + the unconfirmed bug
        self.assertTrue(any("bug claim not confirmed: no test given" in h for h in human))
        self.assertTrue(any("target `InferenceMidAbstract`" in h for h in human))
        self.assertEqual(sum("Restructuring proposal" in h for h in human), 2)   # capped at 2 per subtree
        self.assertIn("judged intentional: 1", parts["summary"])
        v = json.loads((self.notes.dir / "verdicts.json").read_text())
        self.assertEqual(v[noop]["verdict"], "refactor")
        # Next run: judged candidates are not units again; the decisions stay listed.
        with patched(ca, "code_changed_since", lambda ctx, sha: True):
            ctx = self.ctx()
            units2 = ca.units(ctx)
            parts2 = ca.apply(ctx, [], [])
        self.assertNotIn(pull, units2)
        self.assertEqual(len(parts2["human"]), len(parts["human"]))
        self.assertTrue((self.notes.dir / "graph_summary.json").exists())

    def test_confirmed_bug_keeps_its_test(self):
        import audits._testthat_verify as tv
        with patched(ca, "code_changed_since", lambda ctx, sha: True):
            ctx = self.ctx()
            units = ca.units(ctx)
        uid = next(u for u in units if u.startswith("arch-"))
        fake_run = {"counts": {"fail": 1, "error": 0, "skip": 0, "warning": 0, "pass": 0},
                    "messages": [("fail", "W statistic differs")], "timed_out": False, "seconds": 1.0, "path": "x"}
        with patched(tv, "r_available", lambda load_edi=True: (True, "")), \
                patched(tv, "run_test", lambda *a, **k: fake_run):
            parts = ca.apply(ctx, [{"_units": [uid], "findings": [
                {"unit": uid, "verdict": "bug", "text": "worker uses the wrong statistic", "evidence": ["a:1", "b:2"],
                 "test_code": "expect_equal(1, 2)"}]}], [])
        self.assertTrue(parts["human"][0]["text"].startswith("**Bug (test fails)**"))
        self.assertIn("failing test", parts["human"][0]["text"])

    def test_export_failure_resolves_nothing(self):
        (self.work / "graph.json").unlink()
        with patched(ca, "run_export", lambda repo, out: (_ for _ in ()).throw(RuntimeError("no R"))):
            ctx = self.ctx()
            mech = ca.mechanical(ctx)
            self.assertEqual(mech[0]["kind"], "tool")
            self.assertEqual(ca.units(ctx), {})
            parts = ca.apply(ctx, [], [])
        self.assertIn("was not built", parts["summary"])


class TestWorkflow(unittest.TestCase):
    def test_caller_and_status(self):
        wf = (REPO / ".github/workflows/audit-class-architecture.yml").read_text()
        self.assertIn('cron: "7 7 * * 6"', wf)
        self.assertIn("name: audit · weekly · class-architecture", wf)
        self.assertIn("install_edi: true", wf)
        self.assertIn("finish_install_edi: true", wf)
        self.assertIn('"audit · weekly · class-architecture"', (REPO / ".github/workflows/audit-status.yml").read_text())

    def test_pairs_file_is_shared_with_the_prepush_test(self):
        test = (REPO / "R/EDI/tests/testthat/test-class-architecture-paired-overrides.R").read_text()
        self.assertIn(Path(ca.PAIRS_FILE).name, test)
        rows = ca.load_pairs(REPO)
        self.assertTrue(any(r["statistic"] == STAT and r["coupled"] == WORKER for r in rows))


if __name__ == "__main__":
    unittest.main(verbosity=1)
