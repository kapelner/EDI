-------------------------- MODULE SimulationPool --------------------------
(***************************************************************************)
(* The mirai pool during one SimulationFramework$run(): reuse or grow the   *)
(* pool, push the cell states, run the work units in a rolling window, and  *)
(* put the pool back in the on.exit handlers. A sibling of                  *)
(* ../mirai_lifecycle, which covers Inference$par_lapply() on a pool of one *)
(* size. Models R/EDI/R/simulations_framework.R and the pool functions of   *)
(* R/EDI/R/globals.R. It checks this model, not the R code: change one and  *)
(* update the other. Assumptions are listed in README.md.                   *)
(***************************************************************************)
EXTENDS Naturals

CONSTANTS
    Prev,          \* set_num_cores() pool before the run; 0 for none
    Sim,           \* the simulation's num_cores
    Units,         \* (replication, cell) work units
    MaxDeaths, MaxWedges,
    MaxLate,       \* launched daemons that connect after the launcher returned
    MaxInterrupts, \* user interrupts (Ctrl-C) of run()
    StopOnError,   \* run()'s stop_on_error, TRUE by default
    AlwaysRebuild, \* TRUE: never keep a larger pool, as before
    StallTimeout,  \* FALSE drops poll_mirai_tasks' stall_secs limit
    LaunchMayFail  \* a launch may connect no daemon before its deadline

VARIABLES
    pc,
    conns,      \* connected daemons
    ready,      \* those that hold the pushed cell states
    late,       \* daemons still starting after the launcher returned
    target,     \* edi_env$mirai_pool_target; 0 for NULL
    reg,        \* edi_env$global_mirai_num_cores; 0 for NULL
    size, attempt, restoring,  \* the ensure_mirai_daemons() call in progress
    grew,       \* the handler that puts the pool back is registered
    pending, inflight, stuck, ok, failed,  \* units
    outcome,    \* "none", "ok" or "error": how run() ends
    stateless,  \* a unit ran on a daemon without the states (history)
    launches, restoreFailed,  \* history
    disturbed,  \* a daemon died or stalled, or the pool gave no answer (history)
    deaths, wedges, interrupts

vars == <<pc, conns, ready, late, target, reg, size, attempt, restoring, grew,
          pending, inflight, stuck, ok, failed, outcome, stateless, launches,
          disturbed, restoreFailed, deaths, wedges, interrupts>>
units == <<pending, inflight, stuck, ok, failed, stateless>>
env == <<deaths, wedges, interrupts, grew>>

Keep == ~AlwaysRebuild /\ Prev > 0 /\ Sim <= Prev
Window == IF Keep /\ Prev > Sim THEN Sim ELSE 2 * Sim
Min(a, b) == IF a < b THEN a ELSE b

Init ==
    /\ pc = "enter"
    /\ conns \in (IF Prev = 0 THEN {0} ELSE 1..Prev)
    /\ target = Prev /\ reg = Prev
    /\ ready = 0 /\ late = 0
    /\ size = 0 /\ attempt = 1 /\ restoring = FALSE
    /\ grew = FALSE
    /\ pending = Units /\ inflight = 0 /\ stuck = 0 /\ ok = 0 /\ failed = 0
    /\ outcome = "none" /\ stateless = FALSE
    /\ launches = 0 /\ disturbed = FALSE /\ restoreFailed = FALSE
    /\ deaths = 0 /\ wedges = 0 /\ interrupts = 0

(***************************************************************************)
(* run() up to the work units                                               *)
(***************************************************************************)
\* A run that will not keep the pool stops it first: set_num_cores(1L).
Enter ==
    /\ pc = "enter"
    /\ pc' = "register"
    /\ IF Keep THEN UNCHANGED <<conns, target, reg>>
       ELSE conns' = 0 /\ target' = 0 /\ reg' = 0
    /\ UNCHANGED <<ready, late, size, attempt, restoring, units, outcome,
                   launches, disturbed, restoreFailed, env>>

\* Only now is the handler that restores the core count registered.
Register ==
    /\ pc = "register"
    /\ pc' = "check"
    /\ size' = IF Keep THEN Prev ELSE Sim
    /\ attempt' = 1
    /\ UNCHANGED <<conns, ready, late, target, reg, restoring, units, outcome,
                   launches, disturbed, restoreFailed, env>>

(***************************************************************************)
(* ensure_mirai_daemons(size, always_configure = TRUE)                      *)
(***************************************************************************)
Reusable == conns = size \/ (conns >= 1 /\ conns < size /\ target = size)

Check ==
    /\ pc = "check"
    /\ IF Reusable THEN pc' = "setup" /\ UNCHANGED <<conns, ready, late>>
       ELSE pc' = "launch" /\ conns' = 0 /\ ready' = 0 /\ late' = 0
    /\ UNCHANGED <<target, reg, size, attempt, restoring, units, outcome,
                   launches, disturbed, restoreFailed, env>>

\* The launcher accepts a short pool at its deadline, and relaunches the
\* missing daemons at half-time, so some may still connect after it returned.
Connect(n, got) ==
    /\ conns' = got /\ ready' = 0
    /\ late' \in (IF got = 0 THEN {0} ELSE 0..MaxLate)
    /\ target' = IF got = 0 THEN 0 ELSE n
    /\ launches' = launches + 1

Got(n) == (IF LaunchMayFail THEN 0 ELSE 1)..n

EnsureFailed ==      \* the second failure is a stop()
    IF attempt = 1 THEN pc' = "check" /\ attempt' = 2
                        /\ UNCHANGED <<outcome, restoreFailed>>
    ELSE /\ attempt' = attempt
         /\ outcome' = "error"
         /\ IF restoring THEN pc' = "cleanup" /\ restoreFailed' = TRUE
            ELSE pc' = "exit_cores" /\ UNCHANGED restoreFailed

Launch ==
    /\ pc = "launch"
    /\ \E got \in Got(size) :
        /\ Connect(size, got)
        /\ IF got = 0 THEN EnsureFailed
           ELSE pc' = "setup" /\ UNCHANGED <<attempt, outcome, restoreFailed>>
    /\ UNCHANGED <<reg, size, restoring, units, disturbed, env>>

Setup ==
    /\ pc = "setup" /\ conns >= 1
    /\ pc' = IF restoring THEN "cleanup" ELSE "push"
    /\ grew' = (~Keep)
    /\ UNCHANGED <<conns, ready, late, target, reg, size, attempt, restoring,
                   units, outcome, launches, disturbed, restoreFailed,
                   deaths, wedges, interrupts>>

SetupFail ==         \* every daemon gone, or none answered within 60 s
    /\ pc = "setup" /\ (conns = 0 \/ LaunchMayFail)
    /\ conns' = 0 /\ ready' = 0 /\ late' = 0 /\ target' = 0
    /\ disturbed' = TRUE
    /\ EnsureFailed
    /\ UNCHANGED <<reg, size, restoring, units, launches, env>>

(***************************************************************************)
(* Work units: everywhere() push, then poll_mirai_tasks()                   *)
(***************************************************************************)
Raise == pc' = "exit_cores" /\ outcome' = "error"

Push ==              \* reaches the daemons connected now, not later ones
    /\ pc = "push"
    /\ IF conns = 0 THEN Raise /\ UNCHANGED ready
       ELSE pc' = "window" /\ ready' = conns /\ UNCHANGED outcome
    /\ UNCHANGED <<conns, late, target, reg, size, attempt, restoring, units,
                   launches, disturbed, restoreFailed, env>>

Submit ==
    /\ pc = "window" /\ pending > 0 /\ inflight + stuck < Window
    /\ pending' = pending - 1 /\ inflight' = inflight + 1
    /\ UNCHANGED <<pc, conns, ready, late, target, reg, size, attempt,
                   restoring, stuck, ok, failed, outcome, stateless, launches,
                   disturbed, restoreFailed, env>>

Complete ==
    /\ pc = "window" /\ inflight > 0 /\ ready >= 1
    /\ inflight' = inflight - 1 /\ ok' = ok + 1
    /\ UNCHANGED <<pc, conns, ready, late, target, reg, size, attempt,
                   restoring, pending, stuck, failed, outcome, stateless,
                   launches, disturbed, restoreFailed, env>>

\* on_unit_ready(): an error value is recorded, and aborts if stop_on_error.
Fail == /\ inflight' = inflight - 1 /\ failed' = failed + 1
        /\ IF StopOnError THEN Raise ELSE UNCHANGED <<pc, outcome>>

NoStates ==          \* the unit lands on a daemon that connected after Push
    /\ pc = "window" /\ inflight > 0 /\ conns > ready
    /\ Fail
    /\ stateless' = TRUE
    /\ UNCHANGED <<conns, ready, late, target, reg, size, attempt, restoring,
                   pending, stuck, ok, launches, disturbed, restoreFailed, env>>

AllDead ==           \* seen within liveness_every_secs = 5
    /\ pc = "window" /\ conns = 0 /\ inflight + stuck > 0
    /\ Raise
    /\ UNCHANGED <<conns, ready, late, target, reg, size, attempt, restoring,
                   units, launches, disturbed, restoreFailed, env>>

Stall ==             \* may also fire on a slow unit; see README.md
    /\ pc = "window" /\ StallTimeout /\ conns >= 1 /\ inflight + stuck > 0
    /\ Raise
    /\ conns' = 0 /\ ready' = 0 /\ late' = 0 /\ target' = 0
    /\ disturbed' = TRUE
    /\ UNCHANGED <<reg, size, attempt, restoring, units, launches,
                   restoreFailed, env>>

WindowDone ==
    /\ pc = "window" /\ pending = 0 /\ inflight = 0 /\ stuck = 0
    /\ pc' = "exit_cores" /\ outcome' = "ok"
    /\ UNCHANGED <<conns, ready, late, target, reg, size, attempt, restoring,
                   units, launches, disturbed, restoreFailed, env>>

(***************************************************************************)
(* The on.exit handlers, in the order they were registered. One that raises *)
(* does not stop the later ones.                                            *)
(***************************************************************************)
\* set_num_cores(prev) when the count changed; a single launch, no retry. The
\* launcher's daemons(url = ) first resets the pool the run grew.
ExitCores ==
    /\ pc = "exit_cores"
    /\ pc' = "exit_pool"
    /\ IF reg = Prev
       THEN UNCHANGED <<conns, ready, late, target, reg, launches,
                        restoreFailed>>
       ELSE \E got \in Got(Prev) :
            /\ Connect(Prev, got)
            /\ reg' = IF got = 0 THEN 0 ELSE Prev
            /\ restoreFailed' = (got = 0)
    /\ UNCHANGED <<size, attempt, restoring, units, outcome, disturbed, env>>

\* Registered only when the pool was not kept, and only once ensure succeeded.
ExitPool ==
    /\ pc = "exit_pool"
    /\ IF ~grew THEN pc' = "cleanup" /\ UNCHANGED <<conns, ready, late, size,
                                                   attempt, restoring>>
       ELSE IF Prev > 0
       THEN /\ pc' = "check" /\ size' = Prev /\ attempt' = 1
            /\ restoring' = TRUE /\ UNCHANGED <<conns, ready, late>>
       ELSE /\ pc' = "cleanup" /\ conns' = 0 /\ ready' = 0 /\ late' = 0
            /\ UNCHANGED <<size, attempt, restoring>>
    /\ UNCHANGED <<target, reg, units, outcome, launches, disturbed,
                   restoreFailed, env>>

Cleanup ==           \* drops the pushed states; waits at most 15 s
    /\ pc = "cleanup"
    /\ pc' = "finished"
    /\ ready' = 0
    /\ UNCHANGED <<conns, late, target, reg, size, attempt, restoring, units,
                   outcome, launches, disturbed, restoreFailed, env>>

Host == \/ Enter \/ Register \/ Check \/ Launch \/ Setup \/ SetupFail \/ Push
        \/ Submit \/ Complete \/ NoStates \/ AllDead \/ Stall \/ WindowDone
        \/ ExitCores \/ ExitPool \/ Cleanup

(***************************************************************************)
(* Environment: bounded, and may never happen                               *)
(***************************************************************************)
\* A daemon dies, idle or with a unit, whose task then resolves to an error.
\* With all of them gone the units left stay unresolved, for AllDead to find.
Die ==
    /\ conns > 0 /\ deaths < MaxDeaths /\ pc # "finished"
    /\ deaths' = deaths + 1 /\ disturbed' = TRUE
    /\ conns' = conns - 1 /\ ready' = Min(ready, conns - 1)
    /\ \/ UNCHANGED <<pc, inflight, failed, outcome>>
       \/ pc = "window" /\ inflight > 0 /\ Fail
    /\ UNCHANGED <<late, target, reg, size, attempt, restoring, pending, stuck,
                   ok, stateless, launches, restoreFailed, wedges, interrupts,
                   grew>>

Wedge ==
    /\ pc = "window" /\ inflight > 0 /\ wedges < MaxWedges
    /\ inflight' = inflight - 1 /\ stuck' = stuck + 1 /\ wedges' = wedges + 1
    /\ UNCHANGED <<pc, conns, ready, late, target, reg, size, attempt,
                   restoring, pending, ok, failed, outcome, stateless,
                   launches, disturbed, restoreFailed, deaths, interrupts,
                   grew>>

LateConnect ==
    /\ late > 0 /\ pc # "finished"
    /\ late' = late - 1 /\ conns' = conns + 1
    /\ UNCHANGED <<pc, ready, target, reg, size, attempt, restoring, units,
                   outcome, launches, disturbed, restoreFailed, env>>

Interrupt ==
    /\ interrupts < MaxInterrupts
    /\ pc \in {"register", "check", "launch", "setup", "push", "window"}
    /\ ~restoring
    /\ interrupts' = interrupts + 1
    /\ outcome' = "error"
    /\ pc' = IF pc = "register" THEN "finished" ELSE "exit_cores"
    /\ UNCHANGED <<conns, ready, late, target, reg, size, attempt, restoring,
                   units, launches, disturbed, restoreFailed, deaths, wedges,
                   grew>>

Next == Host \/ Die \/ Wedge \/ LateConnect \/ Interrupt

Spec == Init /\ [][Next]_vars /\ WF_vars(Host)

(***************************************************************************)
(* Properties                                                               *)
(***************************************************************************)
TypeOK ==
    /\ conns \in 0..(Prev + Sim + MaxLate) /\ ready \in 0..conns
    /\ reg \in {0, Prev} /\ target \in {0, Prev, Sim}
    /\ pending + inflight + stuck + ok + failed = Units

WindowRespected == inflight + stuck <= Window

\* A run that ends normally accounts for every unit, and with stop_on_error
\* every unit has a result.
NoSilentLoss == outcome = "ok" =>
    ok + failed = Units /\ (StopOnError => ok = Units)

\* A healthy pool at least as large as the run is neither rebuilt nor resized.
PoolReused == (Prev >= Sim /\ ~disturbed) => launches = 0

\* The user's pool size is back afterwards, unless restoring it failed.
SizeRestored == (pc = "finished" /\ ~restoreFailed) =>
    /\ reg = Prev
    /\ Prev = 0 => conns = 0

\* No daemons outlive the run without a registered pool to stop them by.
NoUnownedPool == (pc = "finished" /\ reg = 0) => conns = 0

\* No unit fails only because its daemon connected after the push.
UnitsFindStates == ~stateless

Termination == <>(pc = "finished")
============================================================================
