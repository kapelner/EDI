# Agent auto-merge spec

`AgentAutoMerge.tla` models `.github/scripts/agent_auto_merge.py` merging
agents' PRs on the exact-match route, while the gate
(`.github/workflows/agent-pr-gate.yml`) runs, agents push to their branches and
the owner pushes to `main`. A tree is modelled as the set of package changes in
it. Auto-merge is switched off, so nothing here has happened yet.

Like `../mirai_lifecycle`, it is optional, and TLC checks this model, not the
Python: if you change the auto-merge job or the gate, update the spec by hand.

## Running it

```sh
bash run_configs.sh /path/to/tla2tools.jar     # v1.7.4, see ../mirai_lifecycle
```

Two PRs. Each push to a branch reruns its gate.

| Config | Rules | Expected result |
|---|---|---|
| `AgentAutoMerge.cfg` | the current code | `BaseCurrent` violated: a real problem |
| `AgentAutoMerge_branch_behind.cfg` | also fetches `main` before each PR | `MergedTreeTested` violated: a real problem |
| `AgentAutoMerge_refetch.cfg` | fetches before each PR and requires the branch to contain `main` | all properties hold if nobody pushes to `main` |
| `AgentAutoMerge_refetch_owner_push.cfg` | the same, with one direct push to `main` | `BaseCurrent` violated |
| `AgentAutoMerge_strict.cfg` | the current code plus branch protection's "require branches to be up to date" | all properties hold, direct pushes included |
| `AgentAutoMerge_no_pin.cfg` | the same without `--match-head-commit` | `HeadGated` violated |

## What it found

1. **One fetch for the whole loop.** `main()` fetches `origin/main` once, before
   the loop over PRs. After it merges PR 1, PR 2 is still compared with the
   `main` from before that merge, so PR 2 merges on a verdict about an older
   `main`.
2. **The gate does not test the tree that is merged.** It compares the base
   commit with the PR's head commit, not with the two merged. If PR 2 branched
   before PR 1 was merged and was pushed after it, the gate's base contains PR 1
   but PR 2's head does not. Both can give the old outputs, yet nothing has run
   the two changes together. Fetching more often does not help, because the
   gate's base is up to date.

The up-to-date setting closes both, and also the gap between the last check and
the merge, because GitHub applies it at the merge itself. A check in the script
cannot close that gap.

## What it assumes about GitHub

- A PR's `base.sha` is `main`'s tip when its head was last pushed, and does not
  change until the next push. The script reads it from the gate run's
  `pull_requests` field, which describes the PR as it is now rather than as it
  was when the gate ran. If GitHub ever moved `base.sha` without a push, the
  script would compare `main` with itself and see no change.
- With the up-to-date setting on, the merge and its check are one step, and the
  merging identity cannot bypass it.
- The worst case for the gate: every head passes. A gate that fails merges
  nothing.
- Somebody updates a branch that has fallen behind. The script waits for that
  but does not do it.

## Not modeled

- The `no-ci` and `help-pages` routes. A `no-ci` PR changes no package file, so
  it cannot make another PR's verdict stale.
- `.github/CODEOWNERS` changing on `main` between the fetch and the merge.
- Approvals, required checks other than up-to-date, and failed API calls.
