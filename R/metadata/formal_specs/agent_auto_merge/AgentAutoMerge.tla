-------------------------- MODULE AgentAutoMerge --------------------------
(***************************************************************************)
(* .github/scripts/agent_auto_merge.py merging agents' PRs whose exact-     *)
(* match gate (.github/workflows/agent-pr-gate.yml) passed, while main and  *)
(* the PR branches move. A tree is the set of package changes it contains.  *)
(* It checks this model, not the Python: change one and update the other.   *)
(* Assumptions about GitHub are listed in README.md.                        *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

CONSTANTS
    PRs,              \* agent PRs on the exact-match route
    MaxOwnerPushes,   \* direct pushes of package changes to main
    MaxCodePushes,    \* new code pushed to a PR's branch
    RefetchPerPR,     \* FALSE: origin/main is fetched once, before the PR loop
    CheckBranchHasBase, \* TRUE adds a check that the PR's branch contains main
    StrictUpToDate,   \* branch protection "require branches to be up to date"
    PinHead           \* --match-head-commit

VARIABLES
    main,      \* package changes on GitHub's main
    owner,     \* direct pushes so far
    code,      \* code[p]: version of p's own change (its head commit)
    has,       \* has[p]: main's changes contained in p's branch
    base,      \* base[p]: main when p's head was pushed, the gate's BASE_SHA
    passed,    \* passed[p]: the gate passed for p's current head
    pushes,    \* code pushes so far
    pc,        \* the auto-merge job
    seen,      \* the job's origin/main
    todo,      \* PRs left in the job's loop
    listed,    \* head versions as `gh pr list` returned them
    cur,       \* PR about to be merged
    bad        \* what was wrong with merges so far (history)

vars == <<main, owner, code, has, base, passed, pushes, pc, seen, todo, listed,
          cur, bad>>

None == 0
Merged(p) == p \in main

Init ==
    /\ main = {} /\ owner = 0 /\ pushes = 0
    /\ code = [p \in PRs |-> 1]
    /\ has = [p \in PRs |-> {}]
    /\ base = [p \in PRs |-> {}]
    /\ passed = [p \in PRs |-> FALSE]
    /\ pc = "idle" /\ seen = {} /\ todo = {} /\ cur = None
    /\ listed = code
    /\ bad = {}

(***************************************************************************)
(* The auto-merge job. Its concurrency group allows one run at a time.      *)
(***************************************************************************)
StartRun ==      \* git fetch origin main, then gh pr list
    /\ pc = "idle"
    /\ \E p \in PRs : ~Merged(p)
    /\ pc' = "loop"
    /\ seen' = main
    /\ todo' = {p \in PRs : ~Merged(p)}
    /\ listed' = code
    /\ UNCHANGED <<main, owner, code, has, base, passed, pushes, cur, bad>>

\* gate_run_for, package_moved_since and plan(), for the listed head commit.
Check(p) ==
    /\ pc = "loop" /\ p \in todo
    /\ LET now == IF RefetchPerPR THEN main ELSE seen
           ok  == /\ listed[p] = code[p] /\ passed[p]
                  /\ base[p] = now
                  /\ CheckBranchHasBase => has[p] = now
       IN /\ seen' = now
          /\ todo' = todo \ {p}
          /\ IF ok THEN pc' = "merge" /\ cur' = p
                   ELSE pc' = pc /\ cur' = cur
    /\ UNCHANGED <<main, owner, code, has, base, passed, pushes, listed, bad>>

\* gh pr merge --squash: GitHub applies p's change to whatever main is now.
Merge ==
    /\ pc = "merge"
    /\ LET p == cur
           accepted == /\ PinHead => code[p] = listed[p]
                       /\ StrictUpToDate => has[p] = main
       IN IF accepted
          THEN /\ main' = main \cup {p}
               /\ bad' = bad
                    \cup (IF ~passed[p] THEN {"ungated head"} ELSE {})
                    \cup (IF base[p] # main THEN {"stale base"} ELSE {})
                    \cup (IF has[p] # main THEN {"untested tree"} ELSE {})
          ELSE UNCHANGED <<main, bad>>
    /\ pc' = "loop" /\ cur' = None
    /\ UNCHANGED <<owner, code, has, base, passed, pushes, seen, todo, listed>>

EndRun ==
    /\ pc = "loop" /\ todo = {}
    /\ pc' = "idle"
    /\ UNCHANGED <<main, owner, code, has, base, passed, pushes, seen, todo,
                   listed, cur, bad>>

Job == StartRun \/ (\E p \in PRs : Check(p)) \/ Merge \/ EndRun

(***************************************************************************)
(* Everyone else                                                            *)
(***************************************************************************)
Gate(p) ==
    /\ ~Merged(p) /\ ~passed[p]
    /\ passed' = [passed EXCEPT ![p] = TRUE]
    /\ UNCHANGED <<main, owner, code, has, base, pushes, pc, seen, todo,
                   listed, cur, bad>>

\* A push to the PR's branch: GitHub sets the PR's base to main's tip and the
\* gate starts over. Merging main into the branch first is what "update the
\* branch" means; pushing code alone leaves the branch behind main.
NewHead(p, contains) ==
    /\ ~Merged(p)
    /\ code' = [code EXCEPT ![p] = @ + 1]
    /\ has' = [has EXCEPT ![p] = contains]
    /\ base' = [base EXCEPT ![p] = main]
    /\ passed' = [passed EXCEPT ![p] = FALSE]
    /\ UNCHANGED <<main, owner, pc, seen, todo, listed, cur, bad>>

UpdateBranch(p) == has[p] # main /\ NewHead(p, main) /\ UNCHANGED pushes

PushCode(p) ==
    /\ pushes < MaxCodePushes
    /\ pushes' = pushes + 1
    /\ NewHead(p, has[p])

OwnerPush ==
    /\ owner < MaxOwnerPushes
    /\ owner' = owner + 1
    /\ main' = main \cup {100 + owner}
    /\ UNCHANGED <<code, has, base, passed, pushes, pc, seen, todo, listed,
                   cur, bad>>

Next == \/ Job \/ OwnerPush
        \/ \E p \in PRs : Gate(p) \/ UpdateBranch(p) \/ PushCode(p)

Spec == Init /\ [][Next]_vars /\ WF_vars(Job)
        /\ \A p \in PRs : WF_vars(Gate(p)) /\ WF_vars(UpdateBranch(p))

(***************************************************************************)
(* Properties                                                               *)
(***************************************************************************)
TypeOK ==
    /\ pc \in {"idle", "loop", "merge"}
    /\ (pc = "merge") = (cur # None)
    /\ \A p \in PRs : has[p] \subseteq base[p] /\ base[p] \subseteq main

\* Only a head commit the gate passed is merged.
HeadGated == "ungated head" \notin bad

\* main's package code is still what the gate compared the PR against.
BaseCurrent == "stale base" \notin bad

\* The tree main ends up with is the tree the gate ran.
MergedTreeTested == "untested tree" \notin bad

\* The rules do not stop merging: every PR is merged in the end.
AllMerged == <>(\A p \in PRs : Merged(p))
============================================================================
