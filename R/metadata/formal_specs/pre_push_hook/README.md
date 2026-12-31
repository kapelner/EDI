# Pre-push hook spec

`PrePushHook.tla` models the parallel mode of `scripts/pre-push`: the EDI install
beside the other prechecks and the python block, then the test blocks, one of
which commits regenerated CSVs. Any of them may fail, one signal may arrive, and
a failed push may be tried again.

Like `../mirai_lifecycle`, it is optional, and TLC checks this model, not the
shell script: if you change how the hook starts, stops or waits for its blocks,
update the spec by hand.

## Running it

```sh
bash run_configs.sh /path/to/tla2tools.jar     # v1.7.4, see ../mirai_lifecycle
```

Up to three pushes and one signal. The names below follow `PrePushHook`.

| Config | What changes | Expected result |
|---|---|---|
| `.cfg` | the current code, two pushes, no signal | `PassedMeansCommitted` violated: a real problem |
| `_ctrl_c.cfg` | Ctrl-C at any moment | no broken install, no stale git lock, nothing waits forever |
| `_left_staged.cfg` | Ctrl-C at any moment | `NothingLeftStaged` violated: how the first problem starts |
| `_term.cfg` | SIGTERM to the hook alone, then another push | `NoInstallCollision` violated: a real problem |
| `_hangup.cfg` | the terminal closes | `NoHalfInstall` violated: a real problem |
| `_hangup_ignored.cfg` | the same, with the install ignoring SIGHUP | the checked properties hold |
| `_hook_killed.cfg` | SIGKILL to the hook alone | `AllQuiet` violated: possible, but rare |
| `_kill_install.cfg` | a failed precheck kills the install, the bug fixed on 2026-11-29 | `NoHalfInstall` violated |
| `_compare_with_head.cfg` | fix: compare the CSVs with `HEAD` | the checked properties hold |
| `_fixed.cfg` | all the fixes below, except for SIGHUP | all properties hold |

## What it found

1. **A push can pass with its regenerated CSVs uncommitted.** The
   comprehensive block runs `git add`, then `git commit`. If it is stopped between
   the two, because another block failed or on Ctrl-C, or if the commit fails, the
   CSVs stay staged. The next push compares the working tree with the index, sees
   no drift and passes. Comparing with `HEAD` fixes it, and committing without the
   separate `git add` leaves nothing staged.
2. **SIGTERM leaves the install running.** The trap stops the blocks but not the
   prechecks, so the install outlives the hook. The next push's install then
   fails, and R suggests deleting the lock directory that the first install is
   still using. The fixed trap waits for the install.
3. **Closing the terminal breaks the installed EDI.** SIGHUP kills R during the
   install, which leaves `00LOCK-EDI` and no usable EDI.
4. **Killing the hook can leave the python block waiting.** It waits for
   `install.done`, which a failed install never writes. Nothing is left to stop
   the block. The fixed wait also ends when the hook is gone.

## What it assumes

- Ctrl-C reaches the install's R process, which undoes the install. SIGTERM and
  SIGHUP kill R at once. Checked with a toy package.
- A `git commit` that gets SIGTERM removes its lock files. Checked with git
  2.56.1. Only a SIGKILL of git itself leaves `.git/index.lock`, and the hook
  never sends one.
- The generators always give the same CSVs, and nobody edits the sources
  meanwhile. That case is what the hook's five attempts are for.

## Not modeled

- `EDI_PREPUSH_SERIAL=1`, the checks before the parallel part, and their time
  limits.
- The moment between starting a block and recording its process id, when a signal
  would miss that block.
- An interrupted `pip install` in the python block's own environment.
- After SIGHUP with the fix, the install keeps running, so a push made at once
  can still meet it.
