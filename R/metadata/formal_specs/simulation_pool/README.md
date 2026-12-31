# SimulationFramework pool spec

`SimulationPool.tla` models the mirai pool during one
`SimulationFramework$run()`: keep or grow the pool, push the cell states, run
the work units in a rolling window, and put the pool back in the `on.exit`
handlers. It is a sibling of `../mirai_lifecycle`, which covers
`Inference$par_lapply()`.

Like that spec, it is optional, and TLC checks this model, not the R code: if you
change the pool handling in `R/EDI/R/simulations_framework.R` or
`R/EDI/R/globals.R`, update the spec by hand.

## Running it

```sh
bash run_configs.sh /path/to/tla2tools.jar     # v1.7.4, see ../mirai_lifecycle
```

Five work units, at most two daemon deaths and one wedged daemon. The names
below follow `SimulationPool`.

| Config | Pool before, `num_cores` | What changes | Expected result |
|---|---|---|---|
| `.cfg` | 3, 2 | the current code keeps the larger pool | all properties hold |
| `_grow.cfg` | 2, 3 | grows, then restores | all properties hold |
| `_no_pool.cfg` | none, 2 | starts a pool, then stops it | all properties hold |
| `_keep_going.cfg` | 2, 2 | `stop_on_error = FALSE` | all properties hold |
| `_always_rebuild.cfg` | 3, 2 | the old behaviour, never keeping a pool | `PoolReused` violated |
| `_no_stall_timeout.cfg` | 3, 2 | a wedged daemon, no `stall_secs` limit | `Termination` violated |
| `_late_daemon.cfg` | 2, 3 | a daemon connects after the launcher returned | `UnitsFindStates` violated: a real problem |
| `_interrupt.cfg` | 2, 3 | one Ctrl-C | `SizeRestored` violated: possible, but rare |
| `_restore_fails.cfg` | 2, 3 | no daemon connects when the pool is restored | `NoUnownedPool` violated: possible, but rare |

## What it found

1. **A late daemon has no cell states.** The launcher accepts a short pool at its
   deadline, and relaunches the missing daemons at half-time, so a daemon can
   still connect after it returns. `everywhere()` reaches only the daemons
   connected at that moment. A unit that lands on a later one fails because it
   cannot find the states, and by default that stops the simulation.
2. **Ctrl-C at the very start of `run()`.** A run that needs a larger pool stops
   the user's pool a few lines before it registers the handler that restores it.
   An interrupt in between loses the pool.
3. **A failed restore.** If no daemon connects when the core count is restored,
   that handler raises an error, but the next one can still start a pool. EDI then
   has no record of that pool, so `unset_num_cores()` does not stop it.

## What it assumes

- All of `../mirai_lifecycle`'s assumptions about mirai.
- `everywhere()` without a dispatcher does not reach a daemon that connects
  later. Checked with mirai 2.7.2: half the tasks then ran on the new daemon
  without the state.
- An error in one `on.exit` handler does not stop the later ones. Checked in R.
- A pool that does not answer its settings within 60 s is not healthy, so
  rebuilding it does not count against `PoolReused`.
- The stall timer may fire on a unit that is merely slow, which ends in an error.

## Not modeled

- The design cache jobs before the replications. They use the same polling loop,
  and carry their own data instead of the pushed states.
- The fork cluster that Unix uses unless mirai was used earlier in the session.
- `num_cores_override` and thread counts, results files and resuming.
- Interrupts during the `on.exit` handlers.
