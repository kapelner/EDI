---------------------------- MODULE PrePushHook ----------------------------
(***************************************************************************)
(* The parallel mode of scripts/pre-push: the EDI install beside the other  *)
(* prechecks and the python block, then the test blocks, one of which       *)
(* commits regenerated CSVs, while any of them may fail and signals arrive. *)
(* A failed push is tried again. It checks this model, not the shell script:*)
(* change one and update the other. Assumptions are listed in README.md.    *)
(***************************************************************************)
EXTENDS Naturals

CONSTANTS
    MaxPushes,
    Signals,           \* subset of {"int", "term", "hup", "kill"}, at most one
    CompareWithHead,   \* FALSE: `git diff` against the index (current)
    SeparateAdd,       \* TRUE: `git add`, then `git commit` (current)
    KillInstall,       \* TRUE: a failed precheck kills the install (old bug)
    TrapWaitsInstall,  \* TRUE: the INT/TERM trap waits for the install
    InstallIgnoresHup, \* TRUE: the install runs with SIGHUP ignored
    PyWatchesHook      \* TRUE: the python wait ends if hook or install is gone

VARIABLES
    push,      \* which attempt this is
    hook,      \* the hook's own shell
    inst,      \* R CMD INSTALL; "half" is a 00LOCK-EDI and a broken EDI
    check,     \* the other prechecks, as one
    py, rtests, comp,   \* the blocks; rtests stands for consistency too
    fixed,     \* comp committed a fix in this push
    wt, idx, head,      \* the drift CSVs in worktree, index and HEAD
    gitlock,   \* .git/index.lock exists
    signalled, \* the one signal was sent
    collided   \* a push's install met another one still running (history)

vars == <<push, hook, inst, check, py, rtests, comp, fixed, wt, idx, head,
          gitlock, signalled, collided>>
csv == <<wt, idx, head, gitlock>>
procs == <<inst, check, py, rtests, comp, fixed>>

HookOn == hook \in {"prechecks", "drain", "blocks", "trapwait"}
CompOn == comp \in {"regen", "check", "add", "commit", "committing"}
PyOn == py \in {"waiting", "running"}

Fresh ==
    /\ hook' = "prechecks" /\ inst' = "running" /\ check' = "running"
    /\ py' = "waiting" /\ rtests' = "off" /\ comp' = "off" /\ fixed' = FALSE

Init ==
    /\ push = 1 /\ hook = "prechecks"
    /\ inst = "running" /\ check = "running" /\ py = "waiting"
    /\ rtests = "off" /\ comp = "off" /\ fixed = FALSE
    /\ wt = "old" /\ idx = "old" /\ head = "old"   \* the generators give "new"
    /\ gitlock = FALSE /\ signalled = FALSE /\ collided = FALSE

(***************************************************************************)
(* Checks and blocks                                                        *)
(***************************************************************************)
InstallEnds ==       \* touches install.done only if it succeeded
    /\ inst = "running"
    /\ inst' \in {"ok", "failed"}
    /\ UNCHANGED <<push, hook, check, py, rtests, comp, fixed, csv, signalled,
                   collided>>

CheckEnds ==
    /\ check = "running"
    /\ check' \in {"ok", "failed"}
    /\ UNCHANGED <<push, hook, inst, py, rtests, comp, fixed, csv, signalled,
                   collided>>

PyGo ==              \* `while [ ! -e install.done ]; do sleep 2; done`
    /\ py = "waiting"
    /\ \/ inst = "ok" /\ py' = "running"
       \/ PyWatchesHook /\ (~HookOn \/ inst \in {"failed", "half"})
          /\ py' = "failed"
    /\ UNCHANGED <<push, hook, inst, check, rtests, comp, fixed, csv,
                   signalled, collided>>
PyEnds ==
    /\ py = "running"
    /\ py' \in {"ok", "failed"}
    /\ UNCHANGED <<push, hook, inst, check, rtests, comp, fixed, csv,
                   signalled, collided>>

RTestsEnd ==
    /\ rtests = "running"
    /\ rtests' \in {"ok", "failed"}
    /\ UNCHANGED <<push, hook, inst, check, py, comp, fixed, csv, signalled,
                   collided>>

Drifted == IF CompareWithHead THEN wt # head ELSE wt # idx

Regenerate ==
    /\ comp = "regen"
    /\ wt' = "new" /\ comp' = "check"
    /\ UNCHANGED <<push, hook, inst, check, py, rtests, fixed, idx, head,
                   gitlock, signalled, collided>>
CompareCsvs ==       \* no drift after a fix is "push again", a failure
    /\ comp = "check"
    /\ comp' = IF Drifted THEN IF SeparateAdd THEN "add" ELSE "commit"
               ELSE IF fixed THEN "failed" ELSE "ok"
    /\ UNCHANGED <<push, hook, inst, check, py, rtests, fixed, csv, signalled,
                   collided>>
GitAdd ==
    /\ comp = "add"
    /\ idx' = wt /\ comp' = "commit"
    /\ UNCHANGED <<push, hook, inst, check, py, rtests, fixed, wt, head,
                   gitlock, signalled, collided>>
CommitStart ==       \* fails when another session holds .git/index.lock
    /\ comp = "commit"
    /\ \/ comp' = "committing" /\ gitlock' = TRUE
       \/ comp' = "failed" /\ UNCHANGED gitlock
    /\ UNCHANGED <<push, hook, inst, check, py, rtests, fixed, wt, idx, head,
                   signalled, collided>>
CommitEnd ==
    /\ comp = "committing"
    /\ idx' = wt /\ head' = wt /\ gitlock' = FALSE
    /\ fixed' = TRUE /\ comp' = "regen"
    /\ UNCHANGED <<push, hook, inst, check, py, rtests, wt, signalled,
                   collided>>

Work == \/ InstallEnds \/ CheckEnds \/ PyGo \/ PyEnds \/ RTestsEnd
        \/ Regenerate \/ CompareCsvs \/ GitAdd \/ CommitStart \/ CommitEnd

(***************************************************************************)
(* The hook                                                                 *)
(***************************************************************************)
\* kill_tree on every block. A git commit that gets SIGTERM removes its lock
\* files; it has updated both HEAD and the index, or neither.
StopBlocks ==
    /\ py' = IF PyOn THEN "stopped" ELSE py
    /\ rtests' = IF rtests = "running" THEN "stopped" ELSE rtests
    /\ comp' = IF CompOn THEN "stopped" ELSE comp
    /\ IF comp = "committing"
       THEN /\ gitlock' = FALSE
            /\ \/ idx' = wt /\ head' = wt
               \/ UNCHANGED <<idx, head>>
       ELSE UNCHANGED <<gitlock, idx, head>>
    /\ UNCHANGED <<wt, fixed>>

PrecheckFailed ==    \* stop the other checks, let the install finish
    /\ hook = "prechecks" /\ (check = "failed" \/ inst = "failed")
    /\ hook' = "drain"
    /\ check' = IF check = "running" THEN "stopped" ELSE check
    /\ inst' = IF KillInstall /\ inst = "running" THEN "half" ELSE inst
    /\ UNCHANGED <<push, py, rtests, comp, fixed, csv, signalled, collided>>
Drained ==
    /\ hook = "drain" /\ inst # "running"
    /\ hook' = "aborted" /\ StopBlocks
    /\ UNCHANGED <<push, inst, check, signalled, collided>>

StartBlocks ==
    /\ hook = "prechecks" /\ check = "ok" /\ inst = "ok"
    /\ hook' = "blocks" /\ rtests' = "running" /\ comp' = "regen"
    /\ UNCHANGED <<push, inst, check, py, fixed, csv, signalled, collided>>
BlockFailed ==
    /\ hook = "blocks" /\ "failed" \in {py, rtests, comp}
    /\ hook' = "aborted" /\ StopBlocks
    /\ UNCHANGED <<push, inst, check, signalled, collided>>
AllPassed ==
    /\ hook = "blocks" /\ py = "ok" /\ rtests = "ok" /\ comp = "ok"
    /\ hook' = "passed"
    /\ UNCHANGED <<push, procs, csv, signalled, collided>>
TrapDone ==
    /\ hook = "trapwait" /\ inst # "running"
    /\ hook' = "interrupted"
    /\ UNCHANGED <<push, procs, csv, signalled, collided>>

Hook == PrecheckFailed \/ Drained \/ StartBlocks \/ BlockFailed \/ AllPassed
        \/ TrapDone

(***************************************************************************)
(* Signals and the next push                                                *)
(***************************************************************************)
Trapped == IF TrapWaitsInstall THEN "trapwait" ELSE "interrupted"

Signal(s) ==
    /\ s \in Signals /\ ~signalled /\ HookOn
    /\ signalled' = TRUE
    /\ CASE s = "int" ->      \* Ctrl-C: the whole group; R undoes the install
              /\ hook' = Trapped /\ StopBlocks
              /\ inst' = IF inst = "running" THEN "failed" ELSE inst
              /\ UNCHANGED check
         [] s = "term" ->     \* the hook alone
              hook' = Trapped /\ StopBlocks /\ UNCHANGED <<inst, check>>
         [] s = "hup" ->      \* terminal closed: the whole group, not trapped
              /\ hook' = "interrupted" /\ StopBlocks
              /\ inst' = IF inst = "running" /\ ~InstallIgnoresHup
                         THEN "half" ELSE inst
              /\ check' = IF check = "running" THEN "stopped" ELSE check
         [] s = "kill" ->     \* the hook alone, with no chance to clean up
              hook' = "killed" /\ UNCHANGED <<procs, wt, idx, head, gitlock>>
    /\ UNCHANGED <<push, collided>>

PushAgain ==
    /\ hook \in {"aborted", "interrupted"} /\ push < MaxPushes
    /\ push' = push + 1
    /\ IF inst = "running"   \* "failed to lock directory ... 00LOCK-EDI"
       THEN collided' = TRUE /\ hook' = "collided" /\ UNCHANGED procs
       ELSE Fresh /\ UNCHANGED collided
    /\ UNCHANGED <<csv, signalled>>

Next == Work \/ Hook \/ PushAgain \/ (\E s \in Signals : Signal(s))

Spec == Init /\ [][Next]_vars /\ WF_vars(Hook)
        /\ WF_vars(InstallEnds) /\ WF_vars(CheckEnds) /\ WF_vars(PyGo)
        /\ WF_vars(PyEnds) /\ WF_vars(RTestsEnd)
        /\ WF_vars(Regenerate \/ CompareCsvs \/ GitAdd \/ CommitStart
                   \/ CommitEnd)

(***************************************************************************)
(* Properties                                                               *)
(***************************************************************************)
Ended == ~HookOn

\* A push that passes the drift check has the regenerated CSVs committed.
PassedMeansCommitted == hook = "passed" => head = wt

\* The library is never left with a 00LOCK-EDI and no working EDI.
NoHalfInstall == inst # "half"

\* No .git/index.lock without a git command that will remove it.
NoStaleGitLock == gitlock => comp = "committing"

\* A push that ended leaves nothing staged that it did not commit.
NothingLeftStaged == (Ended /\ ~CompOn) => idx = head

\* A new push never meets the install of an earlier one.
NoInstallCollision == ~collided

\* In the end nothing is running: no block waits forever.
AllQuiet == <>[](Ended /\ ~PyOn /\ ~CompOn /\ rtests # "running"
                 /\ inst # "running" /\ check # "running")
============================================================================
