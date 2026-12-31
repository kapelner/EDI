--------------------- MODULE ComprehensiveResultsLock ---------------------
(***************************************************************************)
(* Runs of R/dev_tests/comprehensive_tests.R appending to one results CSV   *)
(* under its "<file>.lock" directory, each with its own watchdog            *)
(* (comprehensive_tests_watchdog.R), while either may be killed. A run that *)
(* ends early is started again by the user and resumes from the CSV.        *)
(* It checks this model, not the R code: change one and update the other.   *)
(* Assumptions are listed in README.md.                                     *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Runs,            \* concurrent runs, each with its own calls (row keys)
    Calls,           \* calls per run
    MaxOutsideKills, \* SIGKILLs from outside: OOM killer, a supervisor's timeout
    MaxWatchdogKills,\* watchdog kills for a call past its limit or a suspend
    PromptWatchdog,  \* TRUE: reading the marker and killing are one step
    Recovery,        \* "none" (current), "naive", "guarded" or "kernel"
    RepairTail,      \* TRUE: drop a partial last line before appending
    OldSchema,       \* the CSV lacks a column at the start
    NoLock           \* TRUE: append without the lock, as before 2026-09-11

VARIABLES
    pc,          \* pc[r]: where run r's worker is
    call,        \* call[r]: the call in progress
    rows,        \* keys with a whole row in the CSV
    tail,        \* the CSV ends in a partial line
    glued,       \* a row was appended onto a partial line (history)
    recorded,    \* keys whose row was ever written (history)
    oldFile,     \* the CSV still lacks the column
    snap,        \* snap[r]: rows as r read them at startup
    lock,        \* <<>> when free, else <<owner, "live" or "dead">>
    guard,       \* the same, for the recovery guard of "guarded"
    armed,       \* the watchdog has read a live marker and is about to kill
    outside, wkills,  \* kills so far
    blockedByDead     \* a run gave up on a lock whose owner is dead (history)

vars == <<pc, call, rows, tail, glued, recorded, oldFile, snap, lock, guard,
          armed, outside, wkills, blockedByDead>>
file == <<rows, tail, glued, recorded, oldFile>>
kills == <<outside, wkills>>

Free == <<>>
Holds(r, l) == l = <<r, "live">>
DeadOwner(l) == l # Free /\ l[2] = "dead"
Key(r) == <<r, call[r]>>
Set(r, s) == pc' = [pc EXCEPT ![r] = s]

\* In a call the in-flight marker is on disk; only then may the watchdog kill.
Marked(r) == pc[r] = "call"
Alive(r) == pc[r] \notin {"dead", "stopped", "finished"}
Writing(r) == pc[r] \in {"write", "unlock"}

Init ==
    /\ pc = [r \in Runs |-> "read"]
    /\ call = [r \in Runs |-> 0]
    /\ rows = {} /\ tail = FALSE /\ glued = FALSE /\ recorded = {}
    /\ oldFile = OldSchema
    /\ snap = [r \in Runs |-> {}]
    /\ lock = Free /\ guard = Free
    /\ armed = [r \in Runs |-> FALSE]
    /\ outside = 0 /\ wkills = 0
    /\ blockedByDead = FALSE

(***************************************************************************)
(* The worker                                                               *)
(***************************************************************************)
\* Startup reads the CSV without the lock; if a column is missing,
\* ensure_existing_results_schema() rewrites the whole file, also without it.
Read(r) ==
    /\ pc[r] = "read"
    /\ snap' = [snap EXCEPT ![r] = rows]
    /\ Set(r, IF oldFile THEN "upgrade" ELSE "next")
    /\ UNCHANGED <<call, file, lock, guard, armed, kills, blockedByDead>>

Upgrade(r) ==
    /\ pc[r] = "upgrade"
    /\ rows' = snap[r]
    /\ oldFile' = FALSE
    /\ Set(r, "next")
    /\ UNCHANGED <<call, tail, glued, recorded, snap, lock, guard, armed,
                   kills, blockedByDead>>

\* The next call with no row yet; its marker is written.
NextCall(r) ==
    /\ pc[r] = "next"
    /\ LET left == {c \in 1..Calls : <<r, c>> \notin (snap[r] \cup recorded)}
       IN IF left = {}
          THEN Set(r, "finished") /\ UNCHANGED call
          ELSE /\ call' = [call EXCEPT ![r] = CHOOSE c \in left :
                                                 \A d \in left : c <= d]
               /\ Set(r, "call")
    /\ UNCHANGED <<file, snap, lock, guard, armed, kills, blockedByDead>>

\* The call returns (or its earlier outcome is replayed); marker unlinked.
CallDone(r) ==
    /\ pc[r] = "call"
    /\ Set(r, IF NoLock THEN "write" ELSE "acquire")
    /\ UNCHANGED <<call, file, snap, lock, guard, armed, kills, blockedByDead>>

\* The lock appears together with its owner's identity (README.md).
Acquire(r) ==
    /\ pc[r] = "acquire" /\ lock = Free
    /\ lock' = <<r, "live">>
    /\ Set(r, "write")
    /\ UNCHANGED <<call, file, snap, guard, armed, kills, blockedByDead>>

\* Timed out after 30 s: stop() ends the run outside any call. A live owner is
\* assumed to finish within the 30 s.
GiveUp(r) ==
    /\ pc[r] = "acquire" /\ Recovery = "none" /\ DeadOwner(lock)
    /\ blockedByDead' = TRUE
    /\ Set(r, "stopped")
    /\ UNCHANGED <<call, file, snap, lock, guard, armed, kills>>

\* Naive recovery: see a dead owner, then remove the lock directory.
SeeDead(r) ==
    /\ pc[r] = "acquire" /\ Recovery = "naive" /\ DeadOwner(lock)
    /\ Set(r, "break")
    /\ UNCHANGED <<call, file, snap, lock, guard, armed, kills, blockedByDead>>
Break(r) ==
    /\ pc[r] = "break"
    /\ lock' = Free              \* whoever's it is by now
    /\ Set(r, "acquire")
    /\ UNCHANGED <<call, file, snap, guard, armed, kills, blockedByDead>>

\* Guarded recovery: one remover at a time, which looks again before removing.
TakeGuard(r) ==
    /\ pc[r] = "acquire" /\ Recovery = "guarded"
    /\ DeadOwner(lock) /\ guard = Free
    /\ guard' = <<r, "live">>
    /\ Set(r, "recheck")
    /\ UNCHANGED <<call, file, snap, lock, armed, kills, blockedByDead>>
Recheck(r) ==
    /\ pc[r] = "recheck"
    /\ Set(r, IF DeadOwner(lock) THEN "remove" ELSE "dropguard")
    /\ UNCHANGED <<call, file, snap, lock, guard, armed, kills, blockedByDead>>
Remove(r) ==
    /\ pc[r] = "remove"
    /\ lock' = Free
    /\ Set(r, "dropguard")
    /\ UNCHANGED <<call, file, snap, guard, armed, kills, blockedByDead>>
DropGuard(r) ==
    /\ pc[r] = "dropguard"
    /\ guard' = Free
    /\ Set(r, "acquire")
    /\ UNCHANGED <<call, file, snap, lock, armed, kills, blockedByDead>>

Append(r) ==
    /\ pc[r] = "write"
    /\ IF tail /\ ~RepairTail
       THEN glued' = TRUE /\ UNCHANGED <<rows, recorded>>
       ELSE /\ rows' = rows \cup {Key(r)}
            /\ recorded' = recorded \cup {Key(r)}
            /\ glued' = glued
    /\ tail' = FALSE
    /\ Set(r, IF NoLock THEN "next" ELSE "unlock")
    /\ UNCHANGED <<call, oldFile, snap, lock, guard, armed, kills, blockedByDead>>

\* on.exit removes the directory, whoever's it is by now.
Unlock(r) ==
    /\ pc[r] = "unlock"
    /\ lock' = Free
    /\ Set(r, "next")
    /\ UNCHANGED <<call, file, snap, guard, armed, kills, blockedByDead>>

Worker(r) ==
    \/ Read(r) \/ Upgrade(r) \/ NextCall(r) \/ CallDone(r) \/ Acquire(r)
    \/ GiveUp(r) \/ SeeDead(r) \/ Break(r) \/ TakeGuard(r) \/ Recheck(r)
    \/ Remove(r) \/ DropGuard(r) \/ Append(r) \/ Unlock(r)

(***************************************************************************)
(* Kills, the watchdog and the user                                         *)
(***************************************************************************)
Orphan(l, r) == IF ~Holds(r, l) THEN l
                ELSE IF Recovery = "kernel" THEN Free ELSE <<r, "dead">>

\* SIGKILL leaves the locks behind and, inside the append, maybe half a row.
Kill(r, next) ==
    /\ Set(r, next)
    /\ lock' = Orphan(lock, r)
    /\ guard' = Orphan(guard, r)
    /\ tail' \in (IF pc[r] = "write" THEN {tail, TRUE} ELSE {tail})
    /\ UNCHANGED <<call, rows, glued, recorded, oldFile, snap, blockedByDead>>

\* With a marker the watchdog records a crash and relaunches; without one it
\* returns the worker's exit status and the run is over.
OutsideKill(r) ==
    /\ Alive(r) /\ outside < MaxOutsideKills
    /\ outside' = outside + 1
    /\ Kill(r, IF Marked(r) THEN "dead" ELSE "stopped")
    /\ armed' = [armed EXCEPT ![r] = FALSE]
    /\ UNCHANGED wkills

\* The watchdog reads a live marker for a call past its limit, or after a
\* suspend, and decides to kill.
Arm(r) ==
    /\ Marked(r) /\ ~armed[r] /\ wkills < MaxWatchdogKills
    /\ wkills' = wkills + 1
    /\ IF PromptWatchdog
       THEN Kill(r, "dead") /\ UNCHANGED armed
       ELSE /\ armed' = [armed EXCEPT ![r] = TRUE]
            /\ UNCHANGED <<pc, call, file, snap, lock, guard, blockedByDead>>
    /\ UNCHANGED outside

WatchdogKill(r) ==
    /\ armed[r]
    /\ armed' = [armed EXCEPT ![r] = FALSE]
    /\ IF Alive(r) THEN Kill(r, "dead")
       ELSE UNCHANGED <<pc, call, file, snap, lock, guard, blockedByDead>>
    /\ UNCHANGED kills

Relaunch(r) ==      \* by the watchdog, or by the user after a run ended early
    /\ pc[r] \in {"dead", "stopped"} /\ ~armed[r]
    /\ Set(r, "read")
    /\ UNCHANGED <<call, file, snap, lock, guard, armed, kills, blockedByDead>>

Next == \E r \in Runs : \/ Worker(r) \/ OutsideKill(r) \/ Arm(r)
                        \/ WatchdogKill(r) \/ Relaunch(r)

\* Strong fairness on Acquire: a waiter polling every 50 ms does get the lock.
Spec == Init /\ [][Next]_vars
        /\ \A r \in Runs : /\ WF_vars(Worker(r)) /\ SF_vars(Acquire(r))
                           /\ SF_vars(TakeGuard(r))
                           /\ WF_vars(WatchdogKill(r)) /\ WF_vars(Relaunch(r))

(***************************************************************************)
(* Properties                                                               *)
(***************************************************************************)
TypeOK ==
    /\ rows \subseteq Runs \X (1..Calls) /\ recorded \subseteq Runs \X (1..Calls)
    /\ lock = Free \/ lock[1] \in Runs
    /\ guard = Free \/ guard[1] \in Runs

\* One writer at a time.
MutualExclusion == Cardinality({r \in Runs : Writing(r)}) <= 1

\* A row once written stays.
NoLostRows == recorded \subseteq rows

\* No row is appended onto the partial line a killed writer left.
NoGluedRow == ~glued

\* No run ends because of a lock whose owner is dead.
NoStuckLock == ~blockedByDead

\* Every call ends with its row in the CSV, however runs were killed.
AllRecorded == <>[](rows = Runs \X (1..Calls))
============================================================================
