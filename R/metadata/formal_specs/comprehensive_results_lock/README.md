# Comprehensive-test results lock spec

`ComprehensiveResultsLock.tla` models runs of
`R/dev_tests/comprehensive_tests.R` appending rows to one results CSV under its
`<file>.lock` directory. Each run has its own watchdog
(`comprehensive_tests_watchdog.R`), and any of them may be killed. A run that
ends early is started again and resumes from the CSV.

Like `../mirai_lifecycle`, it is optional, and TLC checks this model, not the R
code: if you change the lock, the watchdog or resuming, update the spec by hand.

## Running it

```sh
bash run_configs.sh /path/to/tla2tools.jar     # v1.7.4, see ../mirai_lifecycle
```

Two runs with one or two calls each and at most two kills. The names below
follow `ComprehensiveResultsLock`.

| Config | What changes | Expected result |
|---|---|---|
| `.cfg` | the current code; only a prompt watchdog kills | all properties hold |
| `_outside_kill.cfg` | a SIGKILL from outside | `NoStuckLock` violated: a real problem |
| `_slow_watchdog.cfg` | the watchdog is delayed between reading the marker and killing | `NoStuckLock` violated: possible, but rare |
| `_schema_upgrade.cfg` | two runs start on a CSV that lacks a column | `NoLostRows` violated: a real problem |
| `_no_lock.cfg` | appends without the lock, the bug fixed on 2026-09-11 | `MutualExclusion` violated |
| `_naive_recovery.cfg` | recovery: "owner dead, so remove the lock" | `MutualExclusion` violated |
| `_guarded_recovery.cfg` | recovery under a second lock, checking again | the safety properties hold |
| `_guard_orphaned.cfg` | the same, and the recovering run is killed too | `AllRecorded` violated |
| `_kernel_lock.cfg` | a lock the kernel frees when its owner dies | all properties hold |
| `_kernel_lock_no_repair.cfg` | the same, without removing a partial last line | `NoGluedRow` violated |

## What it found

1. **A killed writer leaves the lock for good.** Later runs wait 30 s and stop,
   until someone deletes the directory.
2. **The watchdog can do this too, but only if it is delayed.** It kills only
   while the call's marker exists, and the worker removes the marker before it
   takes the lock. So the watchdog has to be held up between reading the marker
   and killing, for long enough that the worker finishes the call and starts to
   write. The worker's `Sys.sleep(2)` does not rule this out. It runs only for
   calls past the time limit, so not after a short suspend.
3. **The schema upgrade takes no lock.** At startup a run reads the CSV and, if a
   column is missing, rewrites the whole file from what it read. Rows another run
   appended in between are lost.
4. **Removing a stale lock is easy to get wrong.** Two runs can both see the dead
   owner. The first removes the lock and takes it; the second then removes the
   first one's lock.
5. **Recovery needs a repair step.** A writer killed partway can leave a partial
   last line, and the next append continues that line. Today the stuck lock hides
   this until it is deleted.

## What it assumes

- A live lock holder finishes within the 30 s that others wait.
- In the recovery configs the lock appears together with its owner's identity.
  In R that means creating a directory with an owner file in it and renaming it
  to the lock's name, which fails if the lock exists. `dir.create()` followed by
  writing an owner file would leave a moment with no owner.
- A process can be recognised as dead. A process id alone can be reused, so an
  owner file also needs the start time.
- Runs do not share calls. Two runs given the same calls would both write them.

## Not modeled

- `merge_comprehensive_slice_results.R`. It takes the same lock without waiting,
  replaces the file by renaming, and releases the lock on errors, but a SIGKILL
  leaves the lock behind in the same way.
- Whether a row records a result, a timeout or a crash, and the restart limit.
- `fork=TRUE` mode's 50-row batches, whose unwritten rows are rerun on resume.
