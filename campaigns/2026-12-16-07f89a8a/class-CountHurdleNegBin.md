[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountHurdleNegBin

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **fail** (11 flagged test(s): 9 failing, 0 pending, 2 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountHurdleNegBin-dark.png"><img alt="CountHurdleNegBin convergence of the error with n" src="figures/class-CountHurdleNegBin.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | slower |
| gradient | coverage | slower |
| lik_ratio | coverage | slower |
| score | coverage | slower |
| wald | coverage | slower |
| estimator | mse | slower |
| gradient | se_ratio | slower |
| lik_ratio | se_ratio | slower |
| score | se_ratio | slower |
| wald | se_ratio | slower |
| gradient | size | slower |
| lik_ratio | size | slower |
| rand | size | not applicable |
| score | size | slower |
| wald | size | slower |

Null effect: 978 cells (9 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.128 | 0.954 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.0851 | 0.963 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.0756 | 0.954 | -0.067 | 0.05 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.032 | 0.964 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.0297 | 0.967 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.0388 | 0.959 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.0439 |  | 0.084 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.0394 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.0351 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0493 | 0.97 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.0445 | 0.965 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.044 | 0.959 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.0387 | 0.961 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.0371 | 0.963 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.0402 | 0.96 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.0518 | 0.949 | 0.045 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.063 | 0.937 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.058 | 0.942 | -0.0083 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.0538 | 0.946 | 0.045 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.06 | 0.94 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | -0.0083 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.0496 |  | 0.045 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.06 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.06 |  | -0.0083 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.0396 | 0.96 | 0.045 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.058 | 0.942 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.057 | 0.943 | -0.0083 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.0568 | 0.943 | 0.045 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.059 | 0.941 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.056 | 0.944 | -0.0083 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.107 | 0.958 | 0.000048 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.0798 | 0.959 | -0.066 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.0771 | 0.955 | 0.00062 | 0.05 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0243 | 0.966 | 0.000048 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0439 | 0.954 | -0.066 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.0432 | 0.954 | 0.00062 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.0632 |  | 0.000048 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.0563 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.0536 |  | 0.00062 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0282 | 0.972 | 0.000048 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.0447 | 0.962 | -0.066 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.0455 | 0.956 | 0.00062 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.048 | 0.952 | 0.000048 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.0473 | 0.953 | -0.066 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0409 | 0.959 | 0.00062 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0488 | 0.951 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.063 | 0.937 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0732 | 0.961 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.0374 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.057 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.0326 | 0.966 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.047 | 0.953 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.048 | 0.952 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0822 | 0.918 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.06 | 0.94 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.119 | 0.955 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.104 | 0.958 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.0729 | 0.967 | 0.11 | 0.05 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0312 | 0.962 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.0347 | 0.958 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.0336 | 0.965 | 0.11 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.0491 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.0319 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.0351 |  | 0.11 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0545 | 0.964 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.0534 | 0.956 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.041 | 0.96 | 0.11 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0341 | 0.966 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.0363 | 0.964 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.0371 | 0.963 | 0.11 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.0173 | 0.984 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.014 | 0.986 | -0.052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.008 | 0.992 | 0.036 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.0153 | 0.985 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.014 | 0.986 | -0.052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.007 | 0.993 | 0.036 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.0455 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.048 |  | -0.052 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.039 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.0133 | 0.988 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.013 | 0.987 | -0.052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.007 | 0.993 | 0.036 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.0417 | 0.958 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.049 | 0.951 | -0.052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.037 | 0.963 | 0.036 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.133 | 0.952 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.115 | 0.953 | -0.016 | 0.0625 | 0.938 | **FAIL** |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.0756 | 0.965 | 0.024 | 0.05 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.0328 | 0.959 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.0344 | 0.958 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.0349 | 0.964 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.0491 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.0582 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.0425 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0554 | 0.963 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.0506 | 0.958 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.0422 | 0.964 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.0449 | 0.955 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.0436 | 0.956 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.0346 | 0.965 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.0497 | 0.95 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.056 | 0.944 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.032 | 0.968 | -0.0062 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.0436 | 0.956 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.049 | 0.951 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.03 | 0.97 | -0.0062 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.0425 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.051 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.029 |  | -0.0062 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.0365 | 0.962 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.048 | 0.952 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.03 | 0.97 | -0.0062 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.0486 | 0.951 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.052 | 0.948 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.03 | 0.97 | -0.0062 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.137 | 0.952 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.116 | 0.941 | -0.059 | 0.0625 | 0.938 | **FAIL** |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.0605 | 0.965 | -0.061 | 0.05 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.0513 | 0.964 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.0393 | 0.944 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.0312 | 0.966 | -0.061 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.0386 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.0544 |  | -0.059 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.0425 |  | -0.061 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.0626 | 0.96 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.0648 | 0.942 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.0325 | 0.966 | -0.061 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0627 | 0.937 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.0743 | 0.926 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.0388 | 0.961 | -0.061 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.0377 | 0.962 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | -0.074 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.0622 | 0.951 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.057 | 0.943 | -0.074 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.044 | 0.956 | -0.055 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.0364 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.054 |  | -0.074 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.046 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.0347 | 0.961 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.056 | 0.944 | -0.074 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.044 | 0.956 | -0.055 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.0652 | 0.935 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | -0.074 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.122 | 0.954 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.0974 | 0.952 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.0785 | 0.951 | -0.033 | 0.05 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0386 | 0.959 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.0426 | 0.953 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.046 | 0.955 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.0526 |  | 0.00049 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.0582 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.0518 |  | -0.033 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0652 | 0.961 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.0508 | 0.953 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.048 | 0.955 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0417 | 0.958 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.0522 | 0.948 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.0493 | 0.951 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.0244 | 0.976 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.019 | 0.981 | -0.076 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.018 | 0.982 | -0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.0224 | 0.978 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.017 | 0.983 | -0.076 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.017 | 0.983 | -0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.0526 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.052 |  | -0.076 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.044 |  | -0.008 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.0173 | 0.983 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.016 | 0.984 | -0.076 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.016 | 0.984 | -0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.0264 | 0.974 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.017 | 0.983 | -0.076 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.017 | 0.983 | -0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.119 | 0.967 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.0794 | 0.964 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.089 | 0.938 | 0.008 | 0.05 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0303 | 0.974 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.0265 | 0.964 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.0568 | 0.934 | 0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.0246 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.0507 |  | -0.07 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.0536 |  | 0.008 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0345 | 0.972 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.0377 | 0.974 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.0675 | 0.938 | 0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.0503 | 0.95 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.0301 | 0.97 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.062 | 0.938 | 0.008 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.0183 | 0.982 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.016 | 0.984 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.022 | 0.978 | 0.07 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.0437 | 0.975 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.019 | 0.981 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | 0.07 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.0374 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.045 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.07 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.0223 | 0.982 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.016 | 0.984 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.024 | 0.976 | 0.07 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.0396 | 0.96 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.016 | 0.984 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.022 | 0.978 | 0.07 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.122 | 0.954 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.0972 | 0.952 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.0885 | 0.948 | -0.023 | 0.05 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0386 | 0.959 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.0425 | 0.955 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.0433 | 0.95 | -0.023 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.0526 |  | 0.00049 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.0563 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.0518 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0652 | 0.961 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.0507 | 0.951 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.0517 | 0.95 | -0.023 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0417 | 0.958 | 0.00049 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.0521 | 0.948 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.0487 | 0.951 | -0.023 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.0244 | 0.976 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.019 | 0.981 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.015 | 0.985 | -0.0056 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.0224 | 0.978 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.017 | 0.983 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.013 | 0.987 | -0.0056 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.0526 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.052 |  | -0.075 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.047 |  | -0.0056 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.0173 | 0.983 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.016 | 0.984 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.013 | 0.987 | -0.0056 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.0264 | 0.974 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.017 | 0.983 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.016 | 0.984 | -0.0056 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.119 | 0.967 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.0794 | 0.964 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.0959 | 0.936 | 0.014 | 0.05 | 0.948 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0303 | 0.974 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.0265 | 0.964 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.0564 | 0.939 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.0246 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.0507 |  | -0.07 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.0647 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0345 | 0.976 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.0377 | 0.974 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.0636 | 0.939 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0503 | 0.95 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.0301 | 0.97 | -0.07 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.0599 | 0.94 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.0183 | 0.982 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.016 | 0.984 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.023 | 0.977 | 0.076 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.0437 | 0.975 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.019 | 0.981 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.018 | 0.982 | 0.076 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.0374 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.044 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.051 |  | 0.076 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.0223 | 0.982 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.016 | 0.984 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.02 | 0.98 | 0.076 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.0396 | 0.96 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.016 | 0.984 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.076 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.105 | 0.959 | -0.000039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.0848 | 0.956 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.0667 | 0.955 | 0.016 | 0.05 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0324 | 0.97 | -0.000039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.0328 | 0.964 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.0381 | 0.954 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.0544 |  | -0.000039 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.045 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.0462 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0608 | 0.962 | -0.000039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.0505 | 0.966 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.0476 | 0.954 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.0522 | 0.948 | -0.000039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.0343 | 0.966 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.0455 | 0.955 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.0478 | 0.952 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.051 | 0.949 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.063 | 0.937 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.0478 | 0.952 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.044 | 0.956 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.0425 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.039 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.054 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.0387 | 0.961 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.039 | 0.961 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.055 | 0.945 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.0549 | 0.945 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.045 | 0.955 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.055 | 0.945 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.118 | 0.959 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.0731 | 0.968 | -0.078 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.0768 | 0.946 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0243 | 0.971 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0308 | 0.966 | -0.078 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.0412 | 0.95 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.0474 |  | -0.11 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.0413 |  | -0.078 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.0555 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.0302 | 0.979 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.0326 | 0.972 | -0.078 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.0493 | 0.948 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.0424 | 0.958 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.0342 | 0.966 | -0.078 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.0502 | 0.95 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.0562 | 0.944 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.046 | 0.954 | -0.038 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.063 | 0.937 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0705 | 0.947 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.056 | 0.944 | -0.038 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.0476 |  | -0.16 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.038 |  | -0.038 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.056 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.046 | 0.954 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.054 | 0.946 | -0.038 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.0735 | 0.927 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.058 | 0.942 | -0.038 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.057 | 0.943 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.132 | 0.962 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.0998 | 0.951 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.093 | 0.936 | 0.034 | 0.05 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.035 | 0.963 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.0419 | 0.952 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.0626 | 0.936 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.0582 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.0525 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.0591 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0609 | 0.959 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.0536 | 0.952 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.0731 | 0.936 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.0534 | 0.947 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.041 | 0.959 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.064 | 0.936 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.0152 | 0.985 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.01 | 0.99 | -0.0075 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.0152 | 0.985 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.01 | 0.99 | -0.0075 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.0446 |  | 0.001 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.053 |  | -0.0075 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.05 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.0132 | 0.987 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.01 | 0.99 | -0.0075 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.0142 | 0.986 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.011 | 0.989 | -0.0075 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.118 | 0.96 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.0998 | 0.964 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.0507 | 0.971 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0321 | 0.957 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.0384 | 0.964 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.0292 | 0.971 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.055 | 0.962 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.0543 | 0.956 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.0301 | 0.971 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.0437 | 0.956 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.0397 | 0.96 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.029 | 0.971 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.0203 | 0.98 | 0.0087 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.025 | 0.975 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.016 | 0.984 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.0183 | 0.982 | 0.0087 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.022 | 0.978 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.012 | 0.988 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.0142 | 0.986 | 0.0087 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.022 | 0.978 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.012 | 0.988 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.0223 | 0.978 | 0.0087 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.025 | 0.975 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.014 | 0.986 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.11 | 0.955 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.0848 | 0.956 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.0698 | 0.956 | 0.074 | 0.05 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.0322 | 0.96 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.0364 | 0.954 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.0426 | 0.956 | 0.074 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.0425 | 0.972 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.0543 | 0.96 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.0464 | 0.956 | 0.074 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.0689 | 0.931 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.0557 | 0.944 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.0424 | 0.958 | 0.074 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.0183 | 0.981 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.02 | 0.98 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.015 | 0.985 | -0.0046 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.0386 | 0.975 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.011 | 0.989 | -0.0046 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.0183 | 0.979 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.022 | 0.978 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.011 | 0.989 | -0.0046 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.0305 | 0.97 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.029 | 0.971 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.012 | 0.988 | -0.0046 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.133 | 0.969 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.115 | 0.963 | -0.037 | 0.0625 | 0.938 | **FAIL** |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.0835 | 0.95 | 0.018 | 0.05 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.0329 | 0.967 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.0296 | 0.969 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.0466 | 0.949 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.0474 |  | -0.0095 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.0469 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.0628 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.0533 | 0.969 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.0587 | 0.969 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.0505 | 0.951 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0434 | 0.957 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.0373 | 0.963 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.0484 | 0.952 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.0387 | 0.962 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.03 | 0.97 | -0.064 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.026 | 0.974 | 0.059 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.0417 | 0.958 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.025 | 0.975 | -0.064 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.025 | 0.975 | 0.059 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.0455 |  | -0.0083 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.046 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.053 |  | 0.059 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.0295 | 0.971 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.023 | 0.977 | -0.064 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.025 | 0.975 | 0.059 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.0437 | 0.956 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.025 | 0.975 | -0.064 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.025 | 0.975 | 0.059 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.127 | 0.964 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.099 | 0.961 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.0754 | 0.944 | 0.019 | 0.05 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0253 | 0.964 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.0311 | 0.963 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.0464 | 0.949 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.0421 |  | -0.074 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.0319 |  | -0.08 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.0462 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0493 | 0.964 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.0356 | 0.971 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.0485 | 0.949 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.048 | 0.952 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.0347 | 0.965 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.0537 | 0.946 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.0327 | 0.968 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.036 | 0.964 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.028 | 0.972 | 0.0046 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.0408 | 0.967 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.044 | 0.956 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | 0.0046 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.0334 |  | -0.089 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.051 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.0046 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.0204 | 0.973 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.04 | 0.96 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.022 | 0.978 | 0.0046 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0417 | 0.958 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.039 | 0.961 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.0046 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.145 | 0.941 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.1 | 0.951 | 0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.0752 | 0.95 | -0.009 | 0.05 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.044 | 0.956 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.0359 | 0.95 | 0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.0489 | 0.952 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.0614 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.06 |  | 0.00092 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.061 |  | -0.009 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0751 | 0.965 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.0423 | 0.954 | 0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.0581 | 0.952 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.0426 | 0.957 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.0487 | 0.951 | 0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.0504 | 0.95 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.0316 | 0.968 | 0.049 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.036 | 0.964 | 0.0006 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.025 | 0.975 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.0276 | 0.972 | 0.049 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.034 | 0.966 | 0.0006 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.0425 |  | 0.049 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.054 |  | 0.0006 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.044 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.0224 | 0.978 | 0.049 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.033 | 0.967 | 0.0006 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.021 | 0.979 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.0347 | 0.965 | 0.049 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.034 | 0.966 | 0.0006 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.02 | 0.98 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.113 | 0.961 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.0835 | 0.967 | 0.0036 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.0824 | 0.968 | -0.015 | 0.05 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0317 | 0.964 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.0311 | 0.965 | 0.0036 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.0318 | 0.968 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.0456 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.0394 |  | 0.0036 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.0333 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0362 | 0.97 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.0366 | 0.963 | 0.0036 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.0417 | 0.968 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.0445 | 0.956 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.0443 | 0.956 | 0.0036 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.0334 | 0.967 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.0286 | 0.971 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.028 | 0.972 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.0358 | 0.968 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.029 | 0.971 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.0455 |  | -0.089 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.047 |  | -0.041 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.043 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.0204 | 0.977 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.022 | 0.978 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.023 | 0.977 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.0418 | 0.958 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.028 | 0.972 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.027 | 0.973 | -0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.126 | 0.949 | 0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.0861 | 0.965 | 0.00081 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.066 | 0.952 | 0.064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0437 | 0.956 | 0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.0254 | 0.968 | 0.00081 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.0466 | 0.952 | 0.064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.0509 |  | 0.078 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.045 |  | 0.00081 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.0462 |  | 0.064 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.0629 | 0.964 | 0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.0333 | 0.968 | 0.00081 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.052 | 0.952 | 0.064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.0478 | 0.952 | 0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.0311 | 0.969 | 0.00081 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.0483 | 0.952 | 0.064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.0272 | 0.974 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.026 | 0.974 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.019 | 0.981 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.0262 | 0.974 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.024 | 0.976 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.017 | 0.983 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.0516 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.048 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.049 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.0162 | 0.984 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.023 | 0.977 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.017 | 0.983 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.0343 | 0.966 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.026 | 0.974 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.016 | 0.984 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.128 | 0.954 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.0937 | 0.95 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.0889 | 0.95 | -0.062 | 0.05 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0321 | 0.954 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.0407 | 0.955 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.0407 | 0.95 | -0.062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.0526 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.0488 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.0407 |  | -0.062 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.0577 | 0.958 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.0534 | 0.955 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.0523 | 0.95 | -0.062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.052 | 0.948 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.044 | 0.956 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.0497 | 0.95 | -0.062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.0489 | 0.951 | 0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.05 | 0.95 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.068 | 0.932 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.0479 | 0.952 | 0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.066 | 0.934 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.0425 |  | 0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.041 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.059 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.0428 | 0.956 | 0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.046 | 0.954 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.063 | 0.937 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.0509 | 0.949 | 0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.046 | 0.954 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.066 | 0.934 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.111 | 0.955 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.0833 | 0.961 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.0879 | 0.95 | -0.067 | 0.05 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0274 | 0.969 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0456 | 0.953 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.0527 | 0.944 | -0.067 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.0421 |  | -0.065 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.0469 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.0573 |  | -0.067 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.0414 | 0.967 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.055 | 0.955 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.0536 | 0.946 | -0.067 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0631 | 0.937 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.0505 | 0.95 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0522 | 0.948 | -0.067 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.049 | 0.951 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.059 | 0.941 | -0.097 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.062 | 0.938 | -0.051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0715 | 0.947 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.069 | 0.932 | -0.097 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | -0.051 | 0.05 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.0496 |  | -0.093 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.053 |  | -0.097 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.058 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.0358 | 0.959 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.059 | 0.941 | -0.097 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.06 | 0.94 | -0.051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0806 | 0.919 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.063 | 0.937 | -0.097 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.063 | 0.937 | -0.051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.114 | 0.963 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.102 | 0.961 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.0868 | 0.938 | -0.048 | 0.05 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0225 | 0.962 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.0374 | 0.963 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.0566 | 0.936 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.0561 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.0432 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.061 |  | -0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0528 | 0.962 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.0457 | 0.968 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.0711 | 0.936 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0385 | 0.962 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.0388 | 0.961 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.06 | 0.94 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.0509 | 0.948 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.051 | 0.949 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.056 | 0.944 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.0519 | 0.947 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.0415 |  | -0.0086 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.047 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.049 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.0377 | 0.961 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.045 | 0.955 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.049 | 0.951 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.058 | 0.942 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.046 | 0.954 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.05 | 0.95 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.147 | 0.954 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.114 | 0.937 | -0.047 | 0.0625 | 0.938 | **FAIL** |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.0663 | 0.953 | 0.079 | 0.05 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.0337 | 0.962 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.0467 | 0.943 | -0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.0442 | 0.958 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.0439 |  | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.0469 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.0555 |  | 0.079 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.063 | 0.968 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.066 | 0.943 | -0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.0503 | 0.958 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.0348 | 0.965 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.057 | 0.943 | -0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.0455 | 0.955 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.0538 | 0.947 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.073 | 0.927 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.059 | 0.941 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.0599 | 0.942 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.065 | 0.935 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.0435 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.059 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.052 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.0457 | 0.956 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.062 | 0.938 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.054 | 0.946 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.0589 | 0.941 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.068 | 0.932 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.055 | 0.945 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.0993 | 0.955 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.096 | 0.954 | -0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.072 | 0.95 | -0.031 | 0.05 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0294 | 0.969 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0403 | 0.953 | -0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.0545 | 0.946 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.0351 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.045 |  | -0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.0536 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.0357 | 0.971 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.0508 | 0.951 | -0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.0624 | 0.944 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0489 | 0.951 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.0439 | 0.956 | -0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.0523 | 0.948 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.0389 | 0.961 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.07 | 0.93 | -0.083 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.069 | 0.931 | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0726 | 0.959 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.068 | 0.932 | -0.083 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.068 | 0.932 | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.0445 |  | -0.096 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.063 |  | -0.083 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.066 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.0378 | 0.965 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.064 | 0.936 | -0.083 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.068 | 0.932 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.0683 | 0.932 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.068 | 0.932 | -0.083 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.068 | 0.932 | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.127 | 0.962 | 0.0072 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.11 | 0.962 | -0.0032 | 0.0625 | 0.938 | **FAIL** |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.0875 | 0.944 | -0.011 | 0.05 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0314 | 0.962 | 0.0072 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.025 | 0.966 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.0484 | 0.949 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.0491 |  | 0.0072 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.0638 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.0573 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0533 | 0.96 | 0.0072 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.037 | 0.964 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.0504 | 0.95 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.0289 | 0.971 | 0.0072 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.0361 | 0.964 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.0537 | 0.946 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.0264 | 0.974 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.021 | 0.979 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.019 | 0.981 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.0295 | 0.97 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.02 | 0.98 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.0395 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.05 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.051 |  | -0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.0214 | 0.978 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.019 | 0.981 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.016 | 0.984 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.0467 | 0.953 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.051 | 0.949 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.056 | 0.944 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.129 | 0.965 | -0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.125 | 0.939 | 0.086 | 0.0625 | 0.938 | **FAIL** |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.0878 | 0.949 | -0.071 | 0.05 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0206 | 0.972 | -0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.0517 | 0.939 | 0.086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.0439 | 0.952 | -0.071 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.0456 |  | -0.0048 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.0657 |  | 0.086 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.0573 |  | -0.071 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0493 | 0.974 | -0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.0668 | 0.941 | 0.086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.0554 | 0.952 | -0.071 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.0313 | 0.969 | -0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.053 | 0.947 | 0.086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.0511 | 0.949 | -0.071 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.0264 | 0.974 | 0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.021 | 0.979 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.016 | 0.984 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.0234 | 0.977 | 0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.02 | 0.98 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.015 | 0.985 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.0435 |  | 0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.049 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.054 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.0152 | 0.985 | 0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.019 | 0.981 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.015 | 0.985 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.0477 | 0.952 | 0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.048 | 0.952 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.104 | 0.963 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.112 | 0.949 | 0.022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.0513 | 0.97 | 0.049 | 0.05 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0189 | 0.972 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.0414 | 0.959 | 0.022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.0266 | 0.971 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.0298 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.0507 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.0388 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0391 | 0.972 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.057 | 0.961 | 0.022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.03 | 0.971 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.024 | 0.976 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.0409 | 0.959 | 0.022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.0303 | 0.97 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.0265 | 0.975 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.022 | 0.978 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.015 | 0.985 | -0.0055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.0265 | 0.974 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.022 | 0.978 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.014 | 0.986 | -0.0055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.0445 |  | 0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.052 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.043 |  | -0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.0163 | 0.983 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.017 | 0.983 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.013 | 0.987 | -0.0055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.0428 | 0.957 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.053 | 0.947 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.044 | 0.956 | -0.0055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.138 | 0.954 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.107 | 0.942 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.0455 | 0.971 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.039 | 0.955 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.0517 | 0.939 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.0257 | 0.972 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.0386 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.0769 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.0388 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.0661 | 0.951 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.0753 | 0.937 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.0289 | 0.972 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.0492 | 0.951 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.06 | 0.94 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.0314 | 0.969 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.0468 | 0.954 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.051 | 0.949 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.0397 | 0.96 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.046 | 0.954 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.0405 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.048 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.057 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.0285 | 0.972 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.042 | 0.958 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.05 | 0.95 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.0447 | 0.955 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.047 | 0.953 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.052 | 0.948 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.135 | 0.961 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.0798 | 0.963 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.0805 | 0.948 | -0.029 | 0.05 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0227 | 0.972 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.0299 | 0.969 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.0449 | 0.95 | -0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.0368 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.0507 |  | -0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.0444 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.0603 | 0.972 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.0419 | 0.973 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.0491 | 0.948 | -0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.0307 | 0.969 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.0315 | 0.969 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.0519 | 0.948 | -0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.0499 | 0.949 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.052 | 0.948 | 0.00066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.045 | 0.955 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.0459 | 0.953 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.047 | 0.953 | 0.00066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.0486 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.053 |  | 0.00066 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.04 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.0337 | 0.965 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.043 | 0.957 | 0.00066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.039 | 0.961 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.0611 | 0.939 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.053 | 0.947 | 0.00066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.041 | 0.959 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.109 | 0.958 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.117 | 0.949 | -0.061 | 0.0625 | 0.938 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.076 | 0.956 | -0.096 | 0.05 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.0286 | 0.966 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.0382 | 0.961 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.0468 | 0.95 | -0.096 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.0456 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.0563 |  | -0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.0536 |  | -0.096 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.0364 | 0.966 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.0418 | 0.966 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.0569 | 0.946 | -0.096 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.0546 | 0.945 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.0453 | 0.955 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.0464 | 0.954 | -0.096 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.0527 | 0.948 | -0.17 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.057 | 0.943 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.04 | 0.96 | -0.063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.072 | 0.949 | -0.17 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.055 | 0.945 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.0516 |  | -0.17 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.056 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.0457 | 0.953 | -0.17 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.037 | 0.963 | -0.063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.0822 | 0.918 | -0.17 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.061 | 0.939 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.037 | 0.963 | -0.063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.139 | 0.947 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.115 | 0.948 | 0.04 | 0.0625 | 0.938 | **FAIL** |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.0857 | 0.948 | -0.036 | 0.05 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.0315 | 0.959 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.0404 | 0.952 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.0466 | 0.949 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.0579 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.0732 |  | 0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.0425 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.0523 | 0.969 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.0652 | 0.952 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.0584 | 0.947 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.0492 | 0.951 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.0516 | 0.948 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.0534 | 0.947 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.0628 | 0.939 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.054 | 0.946 | 0.0013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.042 | 0.958 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.0598 | 0.941 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.053 | 0.947 | 0.0013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.04 | 0.96 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.0617 |  | -0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.051 |  | 0.0013 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.042 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.0507 | 0.95 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.051 | 0.949 | 0.0013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.04 | 0.96 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.0638 | 0.936 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.053 | 0.947 | 0.0013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.041 | 0.959 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.136 | 0.952 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.104 | 0.946 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.08 | 0.945 | -0.057 | 0.05 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.0341 | 0.96 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.0471 | 0.943 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.0552 | 0.94 | -0.057 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.0456 |  | -0.1 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.0525 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.0591 |  | -0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0538 | 0.96 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.0527 | 0.951 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.0533 | 0.944 | -0.057 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0626 | 0.937 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.0544 | 0.946 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | -0.057 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.0386 | 0.961 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.061 | 0.96 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.064 | 0.936 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.0395 |  | -0.13 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.052 |  | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.0366 | 0.963 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.05 | 0.95 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.063 | 0.937 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.0711 | 0.929 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.055 | 0.945 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.138 | 0.955 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.0978 | 0.95 | -0.073 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.0813 | 0.946 | -0.016 | 0.05 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.0153 | 0.978 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.0431 | 0.947 | -0.073 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.0473 | 0.944 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.0526 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.0525 |  | -0.073 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.0499 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0359 | 0.982 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.0568 | 0.951 | -0.073 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.0533 | 0.942 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.0318 | 0.968 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.0484 | 0.952 | -0.073 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.0563 | 0.944 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.0467 | 0.952 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.056 | 0.944 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.066 | 0.934 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.0488 | 0.951 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.06 | 0.94 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.0405 |  | -0.0073 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.052 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.057 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.0376 | 0.961 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.051 | 0.949 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.059 | 0.941 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.0518 | 0.948 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.055 | 0.945 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.06 | 0.94 | 0.015 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.18 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.156 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.34 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.391 | 0.977 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.69 | 0.975 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.768 | 0.989 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.125 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.145 | 0.963 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.253 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.367 | 0.975 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.613 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.737 | 0.988 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.151 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.422 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.446 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.719 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.779 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.148 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.169 | 0.967 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.289 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.402 | 0.975 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.652 | 0.977 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.798 | 0.984 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.157 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.152 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.352 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.412 | 0.977 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.691 | 0.975 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.797 | 0.985 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.127 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.102 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.221 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.21 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.385 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.4 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.115 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.227 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.192 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.375 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.398 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.197 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.374 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.0926 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.088 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.199 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.186 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.327 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.384 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.125 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.096 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.232 | 0.941 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.206 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.383 | 0.941 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.404 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.0958 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.14 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.27 | 0.953 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.242 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.47 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.502 | 0.957 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0383 | 0.967 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0736 | 0.955 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.131 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.167 | 0.959 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.273 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.4 | 0.951 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.141 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.123 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.309 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.519 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.601 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0661 | 0.971 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.0894 | 0.943 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.17 | 0.987 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.226 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.327 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.452 | 0.955 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.134 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.934 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.315 | 0.961 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.286 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.557 | 0.959 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.598 | 0.949 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.0909 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.068 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.166 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.154 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.275 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.302 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0465 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.048 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0343 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.07 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0951 | 0.939 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.158 | 0.926 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.0847 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.076 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.146 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.273 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.0364 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.06 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.0486 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.088 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.117 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.19 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.125 | 0.931 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.214 | 0.927 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.158 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.323 | 0.913 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.29 | 0.932 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.142 | 0.972 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.168 | 0.981 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.362 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.416 | 0.977 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.716 | 0.957 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.694 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.0931 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.133 | 0.98 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.331 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.401 | 0.975 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.709 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.655 | 0.979 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.151 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.434 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.438 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.741 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.754 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.113 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.143 | 0.976 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.369 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.439 | 0.975 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.714 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.702 | 0.975 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.0949 | 0.98 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.13 | 0.985 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.323 | 0.989 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.406 | 0.977 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.655 | 0.975 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.702 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.0425 | 0.99 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.038 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.159 | 0.992 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.142 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.366 | 0.99 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.34 | 0.986 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.0364 | 0.99 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.034 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.165 | 0.99 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.132 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.372 | 0.992 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.336 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.0684 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.261 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.5 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.55 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.0283 | 0.99 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.032 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.131 | 0.994 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.124 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.316 | 0.996 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.322 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.085 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.114 | 0.96 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.271 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.292 | 0.976 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.52 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.576 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.16 | 0.963 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.131 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.393 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.383 | 0.978 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.676 | 0.965 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.715 | 0.988 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.114 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.116 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.313 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.383 | 0.981 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.597 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.665 | 0.987 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.165 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.155 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.389 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.452 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.729 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.777 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.129 | 0.969 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.133 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.341 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.409 | 0.973 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.618 | 0.973 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.716 | 0.983 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.125 | 0.971 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.141 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.377 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.415 | 0.978 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.702 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.737 | 0.984 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.105 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.084 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.203 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.21 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.423 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.39 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.109 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.203 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.206 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.425 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.39 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.199 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.4 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.0867 | 0.974 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.07 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.171 | 0.974 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.198 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.369 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.374 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.107 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.076 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.206 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.204 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.422 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.384 | 0.97 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.113 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.0798 | 0.967 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.258 | 0.961 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.254 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.483 | 0.975 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.533 | 0.973 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0428 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0546 | 0.965 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.1 | 0.981 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.18 | 0.963 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.28 | 0.969 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.417 | 0.972 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.0881 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.319 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.327 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.573 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.64 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.0708 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.0742 | 0.974 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.16 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.226 | 0.967 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.32 | 0.981 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.472 | 0.984 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.133 | 0.935 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.102 | 0.971 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.32 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.27 | 0.965 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.537 | 0.961 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.575 | 0.969 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.0786 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.06 | 0.966 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.158 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.134 | 0.956 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.276 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.236 | 0.956 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0262 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.036 | 0.958 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0264 | 0.947 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.062 | 0.944 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0706 | 0.933 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.144 | 0.958 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.0744 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.163 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.295 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.248 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.0202 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.04 | 0.966 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.0365 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.076 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.0968 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.168 | 0.962 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.0968 | 0.933 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.188 | 0.949 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.134 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.326 | 0.941 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.248 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.169 | 0.957 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.162 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.351 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.397 | 0.98 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.701 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.715 | 0.974 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.142 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.135 | 0.948 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.31 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.381 | 0.983 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.655 | 0.983 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.696 | 0.972 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.163 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.419 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.439 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.791 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.76 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.148 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.16 | 0.944 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.333 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.411 | 0.983 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.672 | 0.975 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.746 | 0.969 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.149 | 0.957 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.138 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.329 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.427 | 0.98 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.73 | 0.973 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.775 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.0503 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.05 | 0.986 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.141 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.144 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.375 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.362 | 0.986 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.0483 | 0.98 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.127 | 0.986 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.138 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.369 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.342 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.0944 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.231 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.529 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.52 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.0322 | 0.986 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.044 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.104 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.134 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.325 | 0.994 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.338 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.0523 | 0.978 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.054 | 0.986 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.139 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.136 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.377 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.346 | 0.988 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.0839 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.111 | 0.962 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.276 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.261 | 0.973 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.528 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.48 | 0.98 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0365 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0573 | 0.975 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.126 | 0.975 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.195 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.317 | 0.973 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.387 | 0.971 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.117 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.275 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.632 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.59 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.0656 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.088 | 0.979 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.179 | 0.971 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.22 | 0.976 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.356 | 0.973 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.432 | 0.979 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.104 | 0.961 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.106 | 0.973 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.331 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.323 | 0.981 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.597 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.548 | 0.976 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.0365 | 0.99 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.038 | 0.99 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.0909 | 0.986 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.114 | 0.988 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.246 | 0.986 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.238 | 0.992 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.00811 | 0.961 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.008 | 0.982 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0101 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.034 | 0.986 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0363 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.096 | 0.982 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.0644 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.165 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.427 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.378 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.0101 | 0.98 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.01 | 0.984 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.0242 | 0.988 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.052 | 0.988 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.0665 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.128 | 0.984 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.0426 | 0.955 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.982 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.107 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.11 | 0.99 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.267 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.232 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.169 | 0.957 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.164 | 0.953 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.351 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.393 | 0.98 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.701 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.715 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.142 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.947 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.31 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.377 | 0.983 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.655 | 0.979 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.696 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.163 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.419 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.791 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.76 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.148 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.162 | 0.943 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.333 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.407 | 0.979 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.672 | 0.975 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.746 | 0.969 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.149 | 0.957 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.14 | 0.953 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.329 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.427 | 0.98 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.73 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.775 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.0503 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.05 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.141 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.142 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.375 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.362 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.0483 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.127 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.136 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.369 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.342 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.0944 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.231 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.246 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.529 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.516 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.0322 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.044 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.104 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.132 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.325 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.338 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.0523 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.054 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.139 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.134 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.377 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.346 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.0839 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.111 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.276 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.256 | 0.973 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.528 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.48 | 0.98 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0365 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0573 | 0.975 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.126 | 0.971 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.191 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.317 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.387 | 0.971 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.117 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.139 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.275 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.632 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.59 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.0656 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.088 | 0.979 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.179 | 0.967 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.216 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.356 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.432 | 0.979 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.104 | 0.961 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.106 | 0.973 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.331 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.318 | 0.981 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.597 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.548 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.0365 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.038 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.0909 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.114 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.246 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.238 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.00811 | 0.961 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.008 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0101 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.034 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0363 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.096 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.0644 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.165 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.427 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.378 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.0101 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.01 | 0.984 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.0242 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.052 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.0665 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.128 | 0.984 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.0426 | 0.955 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.107 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.11 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.267 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.232 | 0.986 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.128 | 0.975 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.179 | 0.955 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.346 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.331 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.634 | 0.978 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.665 | 0.973 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.0803 | 0.98 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.285 | 0.988 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.31 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.551 | 0.977 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.633 | 0.971 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.403 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.409 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.667 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.742 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.103 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.167 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.298 | 0.992 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.34 | 0.963 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.579 | 0.98 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.681 | 0.967 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.101 | 0.971 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.162 | 0.955 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.336 | 0.977 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.343 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.592 | 0.981 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.725 | 0.969 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.1 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.11 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.222 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.196 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.379 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.392 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.108 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.212 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.2 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.387 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.384 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.0902 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.0944 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.102 | 0.96 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.186 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.196 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.335 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.372 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.101 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.104 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.217 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.202 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.371 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.388 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.115 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.135 | 0.945 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.232 | 0.97 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.247 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.419 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.447 | 0.967 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0308 | 0.98 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0794 | 0.955 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.108 | 0.971 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.154 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.307 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.366 | 0.965 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.0964 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.123 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.277 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.299 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.502 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.539 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.0531 | 0.98 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.103 | 0.955 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.158 | 0.975 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.189 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.352 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.433 | 0.965 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.109 | 0.97 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.941 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.284 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.279 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.502 | 0.941 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.559 | 0.963 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.0892 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.082 | 0.942 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.155 | 0.972 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.17 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.229 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.27 | 0.954 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0385 | 0.925 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.06 | 0.936 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0444 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.074 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0704 | 0.919 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.148 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.0783 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.229 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.0304 | 0.951 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.074 | 0.936 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.0544 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.1 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.0907 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.178 | 0.956 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.113 | 0.919 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.928 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.165 | 0.935 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.162 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.27 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.266 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.149 | 0.967 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.137 | 0.965 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.436 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.401 | 0.97 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.745 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.69 | 0.975 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.985 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.102 | 0.967 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.376 | 0.955 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.382 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.715 | 0.969 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.669 | 0.973 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.431 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.766 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.765 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.141 | 0.973 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.14 | 0.971 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.406 | 0.947 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.422 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.739 | 0.965 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.716 | 0.969 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.138 | 0.967 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.14 | 0.969 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.424 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.447 | 0.974 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.746 | 0.971 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.733 | 0.963 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.0463 | 0.988 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.03 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.141 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.122 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.362 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.332 | 0.994 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.0483 | 0.988 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.028 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.145 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.106 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.376 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.322 | 0.994 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.111 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.271 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.284 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.558 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.578 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.0423 | 0.99 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.028 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.112 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.1 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.31 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.314 | 0.994 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.0584 | 0.99 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.03 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.145 | 0.992 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.106 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.375 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.318 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.145 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.114 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.388 | 0.959 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.354 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.673 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.756 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.113 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.0813 | 0.975 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.327 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.351 | 0.981 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.633 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.737 | 0.977 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.14 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.112 | 0.975 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.346 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.381 | 0.981 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.679 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.773 | 0.977 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.131 | 0.975 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.126 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.38 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.413 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.72 | 0.975 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.79 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.0402 | 0.986 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.058 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.129 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.168 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.359 | 0.986 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.406 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.0362 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.123 | 0.986 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.164 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.357 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.402 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.0322 | 0.994 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.05 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.107 | 0.994 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.152 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.299 | 0.994 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.384 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.0464 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.056 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.138 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.156 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.374 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.402 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.12 | 0.957 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.104 | 0.97 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.243 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.272 | 0.981 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.492 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.508 | 0.976 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0377 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0541 | 0.967 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.108 | 0.974 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.214 | 0.972 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.259 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.405 | 0.967 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.0846 | 0.971 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.0738 | 0.959 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.154 | 0.974 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.263 | 0.98 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.315 | 0.988 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.468 | 0.975 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.133 | 0.947 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.125 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.276 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.323 | 0.973 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.566 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.562 | 0.968 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.0385 | 0.986 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.036 | 0.984 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.0848 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.118 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.215 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.192 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0183 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.014 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0101 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.032 | 0.986 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0221 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.066 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.0142 | 0.988 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.014 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.0162 | 0.99 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.048 | 0.986 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.0463 | 0.988 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.094 | 0.986 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.0425 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.042 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.113 | 0.98 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.1 | 0.984 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.256 | 0.986 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.194 | 0.986 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.144 | 0.965 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.131 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.351 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.371 | 0.975 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.71 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.728 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.0791 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.12 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.28 | 0.973 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.349 | 0.977 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.649 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.691 | 0.987 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.147 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.394 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.436 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.736 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.745 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.107 | 0.977 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.135 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.305 | 0.981 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.398 | 0.973 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.628 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.731 | 0.991 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.127 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.162 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.335 | 0.979 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.399 | 0.975 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.699 | 0.985 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.748 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.0704 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.162 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.194 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.382 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.386 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.0684 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.17 | 0.957 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.176 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.392 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.374 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.0845 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.431 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.0563 | 0.974 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.136 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.174 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.331 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.366 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.0825 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.054 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.17 | 0.947 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.184 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.384 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.378 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.12 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.138 | 0.963 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.266 | 0.981 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.293 | 0.953 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.475 | 0.985 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.488 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0321 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0855 | 0.955 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.12 | 0.979 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.191 | 0.951 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.242 | 0.988 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.425 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.147 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.37 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.592 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.615 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.0511 | 0.975 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.0992 | 0.955 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.156 | 0.983 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.24 | 0.963 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.3 | 0.984 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.471 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.142 | 0.961 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.147 | 0.945 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.318 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.335 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.546 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.563 | 0.951 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.0505 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.07 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.123 | 0.984 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.15 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.258 | 0.992 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.272 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0162 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.028 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0141 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.074 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0523 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.104 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.0646 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.171 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.206 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.333 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.35 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.0202 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.042 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.0263 | 0.986 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.088 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.0825 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.138 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.0707 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.062 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.171 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.14 | 0.942 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.306 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.264 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.148 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.154 | 0.943 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.356 | 0.989 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.383 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.712 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.679 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.109 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.138 | 0.947 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.296 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.973 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.667 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.631 | 0.967 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.159 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.155 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.429 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.751 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.781 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.141 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.171 | 0.947 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.329 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.384 | 0.969 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.71 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.702 | 0.971 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.124 | 0.961 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.163 | 0.943 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.366 | 0.985 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.404 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.721 | 0.985 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.729 | 0.973 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.0423 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.064 | 0.958 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.151 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.176 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.344 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.356 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.0403 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.161 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.17 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.37 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.356 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.0827 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.21 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.465 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.474 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.0363 | 0.992 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.052 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.129 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.166 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.316 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.344 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.0485 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.062 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.156 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.174 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.379 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.354 | 0.982 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.128 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.104 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.226 | 0.955 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.208 | 0.958 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.468 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.468 | 0.965 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0415 | 0.957 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0478 | 0.971 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.0958 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.147 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.241 | 0.977 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.393 | 0.971 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.131 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.143 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.297 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.581 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.556 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.0746 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.0711 | 0.975 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.143 | 0.963 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.175 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.302 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.469 | 0.967 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.122 | 0.949 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.115 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.288 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.249 | 0.936 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.561 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.547 | 0.953 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.0446 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.06 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.0968 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.12 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.224 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.254 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0203 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.022 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0202 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.042 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0404 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.122 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.0765 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.315 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.0142 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.03 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.0364 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.054 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.0586 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.156 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.0668 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.058 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.139 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.118 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.242 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.254 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.137 | 0.965 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.132 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.378 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.378 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.697 | 0.982 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.684 | 0.988 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.105 | 0.963 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.108 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.324 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.37 | 0.975 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.653 | 0.977 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.66 | 0.988 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.149 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.431 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.44 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.757 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.797 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.136 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.131 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.349 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.369 | 0.975 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.674 | 0.973 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.713 | 0.992 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.129 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.123 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.388 | 0.981 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.378 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.706 | 0.982 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.745 | 0.992 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.0645 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.074 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.179 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.17 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.351 | 0.982 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.364 | 0.994 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.0706 | 0.98 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.982 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.171 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.162 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.363 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.346 | 0.996 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.115 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.251 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.497 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.0544 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.07 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.145 | 0.99 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.16 | 0.988 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.315 | 0.99 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.33 | 0.998 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.0825 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.074 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.188 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.162 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.368 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.346 | 0.994 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.113 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.163 | 0.957 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.336 | 0.974 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.339 | 0.977 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.657 | 0.986 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.646 | 0.975 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.0729 | 0.969 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.147 | 0.959 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.317 | 0.973 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.315 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.592 | 0.989 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.616 | 0.974 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.375 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.732 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.0802 | 0.974 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.166 | 0.963 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.3 | 0.969 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.34 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.596 | 0.985 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.674 | 0.97 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.0913 | 0.972 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.154 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.332 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.341 | 0.977 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.661 | 0.979 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.667 | 0.971 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.0964 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.07 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.18 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.194 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.359 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.394 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.0884 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.188 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.371 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.392 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.0803 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.155 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.0805 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.068 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.156 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.17 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.313 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.386 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.0944 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.074 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.176 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.184 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.359 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.394 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.131 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.092 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.221 | 0.965 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.282 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.489 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.479 | 0.97 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.041 | 0.972 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.052 | 0.967 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.0893 | 0.963 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.203 | 0.953 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.28 | 0.988 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.388 | 0.969 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.123 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.307 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.339 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.597 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.551 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0565 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.0684 | 0.967 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.124 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.242 | 0.945 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.351 | 0.992 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.451 | 0.965 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.12 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.107 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.275 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.316 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.609 | 0.974 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.556 | 0.959 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.0769 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.088 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.142 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.172 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.273 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.292 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0324 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.06 | 0.928 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0486 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.076 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0743 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.156 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.0827 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.145 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.281 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.0284 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.062 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.0526 | 0.957 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.102 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.102 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.194 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.107 | 0.919 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.192 | 0.935 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.162 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.324 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.298 | 0.936 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.131 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.129 | 0.972 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.369 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.405 | 0.978 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.691 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.621 | 0.988 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.972 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.108 | 0.971 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.277 | 0.961 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.375 | 0.981 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.589 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.609 | 0.987 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.133 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.181 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.759 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.136 | 0.98 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.117 | 0.971 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.305 | 0.961 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.416 | 0.981 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.593 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.65 | 0.987 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.117 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.13 | 0.968 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.364 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.445 | 0.982 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.675 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.71 | 0.988 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.0806 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.094 | 0.976 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.219 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.216 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.406 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.386 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.0847 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.088 | 0.974 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.227 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.214 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.404 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.376 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.0763 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.371 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.342 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.0685 | 0.97 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.076 | 0.976 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.203 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.208 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.359 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.368 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.0867 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.09 | 0.974 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.236 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.216 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.414 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.378 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.148 | 0.961 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.15 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.376 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.391 | 0.972 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.67 | 0.978 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.669 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.971 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.111 | 0.951 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.314 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.367 | 0.978 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.61 | 0.98 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.665 | 0.975 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.165 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.145 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.417 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.441 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.725 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.731 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.163 | 0.963 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.132 | 0.951 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.346 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.372 | 0.978 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.611 | 0.976 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.702 | 0.975 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.128 | 0.953 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.131 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.379 | 0.957 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.416 | 0.972 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.675 | 0.974 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.72 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.0729 | 0.953 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.098 | 0.93 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.191 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.212 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.397 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.336 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.0628 | 0.951 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.201 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.202 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.409 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.334 | 0.96 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.0584 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.179 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.0526 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.086 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.169 | 0.974 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.196 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.367 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.33 | 0.96 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.0709 | 0.955 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.088 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.201 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.208 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.403 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.328 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.101 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.112 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.209 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.252 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.531 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.45 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0361 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0736 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.083 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.204 | 0.967 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.281 | 0.976 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.345 | 0.969 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.0805 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.292 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.322 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.634 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.592 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.0541 | 0.973 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.0935 | 0.963 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.119 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.229 | 0.971 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.347 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.399 | 0.969 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.125 | 0.961 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.112 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.252 | 0.957 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.292 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.604 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.522 | 0.978 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.0869 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.08 | 0.932 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.123 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.158 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.278 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.276 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0323 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.926 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0364 | 0.941 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.068 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0806 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.138 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.0785 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.127 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.283 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.272 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.0343 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.056 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.0466 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.09 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.105 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.178 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.117 | 0.937 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.93 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.162 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.16 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.333 | 0.941 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.276 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.132 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.128 | 0.967 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.344 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.377 | 0.951 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.662 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.611 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.106 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.0988 | 0.969 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.299 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.335 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.586 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.113 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.394 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.665 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.742 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.131 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.119 | 0.973 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.324 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.383 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.596 | 0.971 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.641 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.0886 | 0.982 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.111 | 0.971 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.277 | 0.973 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.392 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.545 | 0.977 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.68 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.0624 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.056 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.173 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.174 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.362 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.334 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.0584 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.054 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.181 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.166 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.384 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.332 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.0907 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.191 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.0463 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.052 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.137 | 0.99 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.162 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.332 | 0.988 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.318 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.103 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.098 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.228 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.266 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.423 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.464 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.167 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.16 | 0.977 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.341 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.348 | 0.975 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.627 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.631 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.115 | 0.963 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.306 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.319 | 0.973 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.57 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.612 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.135 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.181 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.419 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.352 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.714 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.727 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.133 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.149 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.307 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.358 | 0.973 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.597 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.664 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.107 | 0.971 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.132 | 0.985 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.274 | 0.959 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.36 | 0.975 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.596 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.674 | 0.971 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.0828 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.052 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.185 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.136 | 0.982 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.373 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.352 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.0828 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.191 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.128 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.396 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.334 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.109 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.231 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.431 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.48 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.0707 | 0.986 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.048 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.147 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.122 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.339 | 0.982 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.332 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.111 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.106 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.256 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.248 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.442 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.498 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.117 | 0.975 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.127 | 0.963 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.323 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.382 | 0.969 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.656 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.648 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.103 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.111 | 0.969 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.264 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.378 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.595 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.648 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.403 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.433 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.717 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.726 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.127 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.114 | 0.965 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.305 | 0.979 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.403 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.602 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.699 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0932 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.134 | 0.967 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.273 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.367 | 0.969 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.606 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.7 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.0802 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.056 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.18 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.16 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.371 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.338 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.0862 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.186 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.15 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.38 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.324 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.419 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.458 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.0681 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.04 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.156 | 0.982 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.146 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.323 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.31 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.121 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.124 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.256 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.262 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.452 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.47 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.166 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.137 | 0.947 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.391 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.352 | 0.963 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.614 | 0.963 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.695 | 0.976 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.0954 | 0.963 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.112 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.332 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.341 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.562 | 0.971 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.671 | 0.984 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.145 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.425 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.713 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.787 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.158 | 0.963 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.143 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.348 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.384 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.586 | 0.971 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.733 | 0.98 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.132 | 0.972 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.146 | 0.947 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.369 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.4 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.631 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.762 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.097 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.096 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.216 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.196 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.36 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.374 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.0909 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.228 | 0.972 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.192 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.368 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.366 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.0926 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.347 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.0788 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.092 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.188 | 0.974 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.186 | 0.974 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.32 | 0.974 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.356 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.0972 | 0.953 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.096 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.23 | 0.961 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.192 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.369 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.362 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.141 | 0.957 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.141 | 0.953 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.387 | 0.961 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.427 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.681 | 0.982 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.68 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.108 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.121 | 0.951 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.336 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.399 | 0.961 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.607 | 0.981 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.658 | 0.969 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.737 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.764 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.136 | 0.957 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.154 | 0.951 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.35 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.421 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.624 | 0.985 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.705 | 0.969 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.13 | 0.961 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.155 | 0.961 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.401 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.43 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.679 | 0.986 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.724 | 0.959 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.099 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.098 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.204 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.202 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.381 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.432 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.101 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.204 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.184 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.373 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.432 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.0988 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.203 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.416 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.0848 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.09 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.174 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.182 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.347 | 0.978 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.428 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.103 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.096 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.206 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.184 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.386 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.43 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.112 | 0.953 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.161 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.273 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.257 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.456 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.498 | 0.972 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0297 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0784 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.124 | 0.988 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.166 | 0.969 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.239 | 0.981 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.418 | 0.967 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.125 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.167 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.282 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.292 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.562 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.615 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.0533 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.11 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.161 | 0.992 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.237 | 0.965 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.31 | 0.984 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.464 | 0.975 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.135 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.149 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.303 | 0.957 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.287 | 0.959 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.505 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.564 | 0.98 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.085 | 0.957 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.102 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.141 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.164 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.28 | 0.951 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.288 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0324 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0444 | 0.919 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.086 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0872 | 0.937 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.152 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.0768 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.145 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.304 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.0283 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.056 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.0444 | 0.945 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.104 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.114 | 0.955 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.188 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.111 | 0.925 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.1 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.16 | 0.921 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.168 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.289 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.3 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.134 | 0.955 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.127 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.344 | 0.969 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.365 | 0.971 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.696 | 0.957 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.678 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.117 | 0.965 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.108 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.288 | 0.973 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.361 | 0.977 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.63 | 0.967 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.669 | 0.969 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.131 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.421 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.734 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.792 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.143 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.113 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.326 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.388 | 0.977 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.653 | 0.963 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.695 | 0.969 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.133 | 0.961 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.121 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.378 | 0.976 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.396 | 0.974 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.686 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.71 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.0909 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.08 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.174 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.202 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.382 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.378 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.0909 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.185 | 0.957 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.198 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.396 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.368 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.0843 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.204 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.373 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.364 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.0707 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.064 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.154 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.192 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.348 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.362 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.0907 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.076 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.185 | 0.947 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.2 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.384 | 0.937 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.366 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.145 | 0.949 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.0906 | 0.974 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.225 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.271 | 0.953 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.494 | 0.971 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.479 | 0.979 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0372 | 0.977 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0528 | 0.988 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.0974 | 0.976 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.183 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.284 | 0.977 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.396 | 0.991 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.107 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.305 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.333 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.581 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.59 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.0625 | 0.973 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.0645 | 0.988 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.126 | 0.976 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.206 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.337 | 0.981 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.469 | 0.987 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.145 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.0855 | 0.985 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.269 | 0.959 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.327 | 0.961 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.541 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.576 | 0.992 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.0711 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.09 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.139 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.15 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.253 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.246 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0264 | 0.943 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.048 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0504 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.08 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0683 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.112 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.0891 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.141 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.261 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.0285 | 0.951 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.052 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.0585 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.102 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.0865 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.146 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.108 | 0.939 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.155 | 0.923 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.152 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.304 | 0.913 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.246 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.14 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.168 | 0.939 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.37 | 0.978 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.354 | 0.947 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.7 | 0.965 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.663 | 0.961 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.0985 | 0.961 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.117 | 0.947 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.322 | 0.98 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.335 | 0.951 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.63 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.631 | 0.968 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.389 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.725 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.736 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.122 | 0.961 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.133 | 0.947 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.343 | 0.984 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.367 | 0.951 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.639 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.661 | 0.968 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.104 | 0.955 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.133 | 0.942 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.385 | 0.971 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.365 | 0.954 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.691 | 0.965 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.7 | 0.973 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.0808 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.116 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.179 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.236 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.388 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.38 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.0828 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.112 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.171 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.234 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.394 | 0.968 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.37 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.0667 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.157 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.214 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.357 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.0646 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.106 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.145 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.218 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.337 | 0.978 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.354 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.0869 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.114 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.181 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.234 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.391 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.362 | 0.942 | 0.938 | ok |

Fit warnings: 1200 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (118/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | boundary (87/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | boundary (109/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | boundary (126/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (118/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (87/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (109/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (126/500) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (118/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | boundary (87/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | boundary (109/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | boundary (126/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (118/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | boundary (87/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | boundary (109/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | boundary (126/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (118/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | boundary (87/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | boundary (109/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | boundary (126/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | boundary (35/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | boundary (61/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | boundary (110/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (35/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (61/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (110/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | boundary (35/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | boundary (61/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | boundary (110/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | boundary (35/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | boundary (61/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | boundary (110/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | boundary (35/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | boundary (61/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | boundary (110/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (181/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (132/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (163/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (181/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (132/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (163/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (181/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (132/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (163/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (181/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (132/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (163/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (181/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (132/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (163/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (226/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (183/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (231/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (226/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (183/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (231/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (226/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (183/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (231/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (226/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (183/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (231/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (226/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (183/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (231/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (258/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (118/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | boundary (110/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | boundary (135/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (118/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | boundary (110/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | boundary (135/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (118/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | boundary (110/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | boundary (135/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (118/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | boundary (110/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | boundary (135/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (118/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | boundary (110/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | boundary (135/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | boundary (101/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | boundary (101/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | boundary (101/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | boundary (101/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | boundary (101/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (112/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | boundary (73/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | boundary (115/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | boundary (122/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (112/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | boundary (73/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | boundary (115/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | boundary (122/500) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (112/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | boundary (73/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | boundary (115/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | boundary (122/500) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (112/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | boundary (73/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | boundary (115/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | boundary (122/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (112/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | boundary (73/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | boundary (115/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | boundary (122/500) |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | boundary (64/500) |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | boundary (91/500) |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | boundary (64/500) |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | boundary (91/500) |
| Fixed:Blocking | 50 | power20 | `~1` | rand | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | rand | boundary (64/500) |
| Fixed:Blocking | 50 | power80 | `~1` | rand | boundary (91/500) |
| Fixed:Blocking | 50 | power20 | `~1` | score | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | score | boundary (64/500) |
| Fixed:Blocking | 50 | power80 | `~1` | score | boundary (91/500) |
| Fixed:Blocking | 50 | power20 | `~1` | wald | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | wald | boundary (64/500) |
| Fixed:Blocking | 50 | power80 | `~1` | wald | boundary (91/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (208/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | boundary (128/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | boundary (143/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (208/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (128/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (143/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (208/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | boundary (128/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | boundary (143/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (208/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | boundary (128/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | boundary (143/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (208/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | boundary (128/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | boundary (143/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | gradient | boundary (209/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | boundary (162/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | boundary (203/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | boundary (248/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | lik_ratio | boundary (209/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (162/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (203/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (248/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | rand | boundary (209/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | boundary (162/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | boundary (203/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | boundary (248/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | score | boundary (209/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | boundary (162/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | boundary (203/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | boundary (248/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | wald | boundary (209/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | boundary (162/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | boundary (203/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | boundary (248/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | boundary (94/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | boundary (100/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | boundary (118/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | boundary (94/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | boundary (100/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | boundary (118/500) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | rand | boundary (94/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | boundary (100/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | boundary (118/500) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | boundary (94/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | boundary (100/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | boundary (118/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | boundary (94/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | boundary (100/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | boundary (118/500) |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | boundary (103/500) |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| Fixed:Greedy | 50 | power20 | `~1` | rand | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | rand | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | rand | boundary (103/500) |
| Fixed:Greedy | 50 | power20 | `~1` | score | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | score | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | score | boundary (103/500) |
| Fixed:Greedy | 50 | power20 | `~1` | wald | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | wald | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | wald | boundary (103/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (207/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | boundary (116/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | boundary (134/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | boundary (167/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (207/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (116/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (134/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (167/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (207/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | boundary (116/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | boundary (134/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | boundary (167/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (207/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | boundary (116/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | boundary (134/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | boundary (167/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (207/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | boundary (116/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | boundary (134/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | boundary (167/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | gradient | boundary (210/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | boundary (155/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | boundary (192/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | boundary (235/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | lik_ratio | boundary (210/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (155/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (192/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (235/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | rand | boundary (210/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | boundary (155/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | boundary (192/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | boundary (235/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | score | boundary (210/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | boundary (155/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | boundary (192/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | boundary (235/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | wald | boundary (210/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | boundary (155/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | boundary (192/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | boundary (94/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | boundary (100/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | boundary (118/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | boundary (94/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | boundary (100/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | boundary (118/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (114/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | boundary (94/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | boundary (100/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | boundary (118/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (114/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | boundary (94/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | boundary (100/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | boundary (118/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (114/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | boundary (94/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | boundary (100/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | boundary (118/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | boundary (103/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | boundary (103/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | boundary (103/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | boundary (103/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (207/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | boundary (116/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | boundary (134/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | boundary (167/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (207/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (116/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (134/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (167/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (207/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | boundary (116/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | boundary (134/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | boundary (167/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (207/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | boundary (116/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | boundary (134/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | boundary (167/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (207/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | boundary (116/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | boundary (134/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | boundary (167/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | gradient | boundary (210/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | boundary (155/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | boundary (192/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | boundary (235/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (210/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (155/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (192/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (235/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | rand | boundary (210/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | boundary (155/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | boundary (192/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | boundary (235/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | score | boundary (210/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | boundary (155/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | boundary (192/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | boundary (235/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | wald | boundary (210/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | boundary (155/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | boundary (192/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | boundary (235/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (122/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | boundary (99/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | boundary (107/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | boundary (133/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (122/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (99/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (107/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (133/500) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (122/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | boundary (99/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | boundary (107/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | boundary (133/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (122/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | boundary (99/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | boundary (107/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | boundary (133/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (122/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | boundary (99/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | boundary (107/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | boundary (133/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | boundary (45/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | boundary (59/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | boundary (100/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (45/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (59/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (100/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | boundary (45/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | boundary (59/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | boundary (100/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | score | boundary (45/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | score | boundary (59/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | score | boundary (100/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | boundary (45/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | boundary (59/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | boundary (100/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (177/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (113/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (138/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (175/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (177/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (113/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (138/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (175/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (177/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (113/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (138/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (175/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (177/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (113/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (138/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (175/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (177/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (113/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (138/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (175/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (202/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (192/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (256/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (202/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (192/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (256/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (202/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (192/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (256/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | score | boundary (202/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (192/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (256/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (202/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (192/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (256/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (102/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (93/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | boundary (102/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | boundary (140/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (102/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (93/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | boundary (102/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | boundary (140/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (102/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | boundary (93/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | boundary (102/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | boundary (140/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (102/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (93/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | boundary (102/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | boundary (140/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (102/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (93/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | boundary (102/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | boundary (140/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | boundary (50/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | boundary (96/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | boundary (50/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | boundary (96/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | boundary (50/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | boundary (96/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | boundary (50/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | boundary (96/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | boundary (50/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | boundary (96/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (123/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | boundary (85/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | boundary (97/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | boundary (124/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (123/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | boundary (85/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | boundary (97/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | boundary (124/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (123/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | boundary (85/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | boundary (97/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | boundary (124/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (123/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | boundary (85/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | boundary (97/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | boundary (124/500) |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | boundary (37/500) |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | boundary (50/500) |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | boundary (86/500) |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | boundary (37/500) |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | boundary (50/500) |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | boundary (86/500) |
| Fixed:Optimal | 50 | power20 | `~1` | score | boundary (37/500) |
| Fixed:Optimal | 50 | power50 | `~1` | score | boundary (50/500) |
| Fixed:Optimal | 50 | power80 | `~1` | score | boundary (86/500) |
| Fixed:Optimal | 50 | power20 | `~1` | wald | boundary (37/500) |
| Fixed:Optimal | 50 | power50 | `~1` | wald | boundary (50/500) |
| Fixed:Optimal | 50 | power80 | `~1` | wald | boundary (86/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (182/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | boundary (126/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | boundary (163/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | boundary (167/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (182/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (126/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (163/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (167/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (182/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | boundary (126/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | boundary (163/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | boundary (167/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (182/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | boundary (126/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | boundary (163/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | boundary (167/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | gradient | boundary (188/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | boundary (151/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | boundary (203/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | boundary (243/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (188/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (151/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (203/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (243/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | score | boundary (188/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | boundary (151/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | boundary (203/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | boundary (243/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | wald | boundary (188/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | boundary (151/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | boundary (203/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | boundary (243/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (126/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | boundary (97/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | boundary (115/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | boundary (128/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (126/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | boundary (97/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | boundary (115/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | boundary (128/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (126/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | boundary (97/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | boundary (115/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | boundary (128/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (126/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | boundary (97/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | boundary (115/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | boundary (128/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (126/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | boundary (97/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | boundary (115/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | boundary (128/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | boundary (88/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | boundary (88/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | boundary (88/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | boundary (88/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | boundary (88/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (176/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | boundary (115/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | boundary (135/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | boundary (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (176/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (115/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (135/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (176/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | boundary (115/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | boundary (135/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | boundary (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (176/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | boundary (115/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | boundary (135/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | boundary (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (176/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | boundary (115/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | boundary (135/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | boundary (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | gradient | boundary (187/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | boundary (153/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | boundary (218/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | boundary (258/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | lik_ratio | boundary (187/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (153/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (218/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (258/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | rand | boundary (187/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | boundary (153/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | boundary (218/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | boundary (258/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | score | boundary (187/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | boundary (153/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | boundary (218/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | boundary (258/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | wald | boundary (187/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | boundary (153/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | boundary (218/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | boundary (258/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | boundary (79/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | boundary (95/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | boundary (123/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | boundary (79/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | boundary (95/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | boundary (123/500) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (117/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | boundary (79/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | boundary (95/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | boundary (123/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (117/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | boundary (79/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | boundary (95/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | boundary (123/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | boundary (79/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | boundary (95/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | boundary (123/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | boundary (41/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | boundary (51/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | boundary (104/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | boundary (41/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | boundary (51/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | boundary (104/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | boundary (41/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | boundary (51/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | boundary (104/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | boundary (41/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | boundary (51/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | boundary (104/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | boundary (41/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | boundary (51/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | boundary (104/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (173/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | boundary (126/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | boundary (132/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | boundary (168/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (173/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (126/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (132/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (168/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (173/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | boundary (126/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | boundary (132/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | boundary (168/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (173/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | boundary (126/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | boundary (132/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | boundary (168/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (173/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | boundary (126/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | boundary (132/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | boundary (168/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | gradient | boundary (201/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | boundary (152/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | boundary (211/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | boundary (242/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | lik_ratio | boundary (201/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (152/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (211/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (242/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | rand | boundary (201/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | boundary (152/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | boundary (211/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | boundary (242/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | score | boundary (201/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | boundary (152/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | boundary (211/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | boundary (242/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | wald | boundary (201/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | boundary (152/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | boundary (211/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | boundary (242/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (129/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | boundary (103/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | boundary (116/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | boundary (121/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (129/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | boundary (103/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | boundary (116/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | boundary (121/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (129/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | boundary (103/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | boundary (116/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | boundary (121/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (129/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | boundary (103/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | boundary (116/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | boundary (121/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (129/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | boundary (103/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | boundary (116/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | boundary (121/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | boundary (94/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | boundary (94/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | boundary (94/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | boundary (94/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | boundary (94/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (124/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (81/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | boundary (114/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | boundary (123/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (124/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (81/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (114/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (123/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (124/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | boundary (81/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | boundary (114/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | boundary (123/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (124/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (81/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | boundary (114/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | boundary (123/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (124/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (81/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | boundary (114/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | boundary (123/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | gradient | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | boundary (116/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | lik_ratio | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (116/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | rand | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | boundary (116/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | score | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | boundary (116/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | wald | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | boundary (116/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (188/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (125/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (158/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (163/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (188/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (125/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (158/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (163/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (188/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (125/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (158/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (163/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (188/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (125/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (158/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (163/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (188/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (125/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (158/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (163/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (222/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (161/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (215/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (258/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (222/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (161/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (215/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (258/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (222/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (161/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (215/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (258/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (222/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (161/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (215/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (258/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (222/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (161/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (215/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (258/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (124/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | boundary (83/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | boundary (110/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | boundary (131/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (124/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | boundary (83/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | boundary (110/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | boundary (131/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (124/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | boundary (83/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | boundary (110/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | boundary (131/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (124/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | boundary (83/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | boundary (110/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | boundary (131/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (124/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | boundary (83/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | boundary (110/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | boundary (131/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | boundary (32/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | boundary (61/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | boundary (98/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | boundary (32/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | boundary (61/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | boundary (98/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | boundary (32/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | boundary (61/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | boundary (98/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | boundary (32/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | boundary (61/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | boundary (98/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | boundary (32/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | boundary (61/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (96/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | boundary (79/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | boundary (129/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (96/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (79/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (129/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (96/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | boundary (79/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | boundary (129/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (96/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | boundary (79/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | boundary (129/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (96/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | boundary (79/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | boundary (98/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | boundary (129/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | boundary (108/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (202/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (142/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (157/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (202/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (142/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (157/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (202/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (142/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (157/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (202/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (142/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (157/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (202/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (142/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (157/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (144/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (195/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (242/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (144/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (195/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (242/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (144/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (195/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (242/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | score | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (144/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (195/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (242/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (144/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (195/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (242/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (124/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | boundary (106/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | boundary (117/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (124/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | boundary (106/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | boundary (117/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (124/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | boundary (106/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | boundary (117/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (124/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | boundary (106/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | boundary (117/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (124/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | boundary (106/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | boundary (117/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | boundary (92/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | boundary (92/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | boundary (92/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | boundary (92/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | boundary (92/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (115/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | boundary (87/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | boundary (91/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | boundary (106/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (115/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | boundary (87/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | boundary (91/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | boundary (106/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (115/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | boundary (87/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | boundary (91/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | boundary (106/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (115/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | boundary (87/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | boundary (91/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | boundary (106/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (115/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | boundary (87/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | boundary (91/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | boundary (106/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | boundary (42/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | boundary (100/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | boundary (42/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | boundary (100/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | boundary (42/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | boundary (100/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | boundary (42/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | boundary (100/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | boundary (42/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | boundary (100/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (128/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | boundary (97/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | boundary (113/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (128/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | boundary (97/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | boundary (113/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (128/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | boundary (97/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | boundary (113/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (128/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | boundary (97/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | boundary (113/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (128/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | boundary (97/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | boundary (113/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | boundary (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | boundary (56/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | boundary (103/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | boundary (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | boundary (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | boundary (56/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | boundary (103/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | boundary (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | boundary (56/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | boundary (103/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | boundary (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | boundary (56/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | boundary (103/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (124/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | boundary (90/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | boundary (108/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | boundary (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (124/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | boundary (90/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | boundary (108/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | boundary (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (124/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | boundary (90/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | boundary (108/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | boundary (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (124/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | boundary (90/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | boundary (108/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | boundary (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (124/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | boundary (90/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | boundary (108/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | boundary (134/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | boundary (41/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | boundary (61/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | boundary (103/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | boundary (41/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | boundary (61/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | boundary (41/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | boundary (61/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | boundary (103/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | boundary (41/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | boundary (61/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | boundary (103/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | boundary (41/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | boundary (61/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | boundary (103/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (128/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | boundary (94/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | boundary (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (128/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | boundary (94/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | boundary (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (128/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | boundary (94/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | boundary (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (128/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | boundary (94/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | boundary (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (128/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | boundary (94/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | boundary (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | boundary (52/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | boundary (116/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | boundary (52/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | boundary (116/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | boundary (52/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | boundary (116/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | boundary (52/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | boundary (116/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | boundary (52/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | boundary (116/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (178/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | boundary (119/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | boundary (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | boundary (175/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (178/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (119/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (175/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (178/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | boundary (119/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | boundary (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | boundary (175/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (178/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | boundary (119/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | boundary (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | boundary (175/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (178/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | boundary (119/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | boundary (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | boundary (175/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | gradient | boundary (191/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | boundary (158/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | boundary (216/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | boundary (263/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | lik_ratio | boundary (191/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (158/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (216/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (263/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | rand | boundary (191/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | boundary (158/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | boundary (216/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | boundary (263/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | score | boundary (191/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | boundary (158/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | boundary (216/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | boundary (263/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | wald | boundary (191/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | boundary (158/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | boundary (216/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | boundary (263/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (113/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | boundary (105/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | boundary (133/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (113/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | boundary (105/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | boundary (133/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (113/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | boundary (105/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | boundary (133/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (113/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | boundary (105/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | boundary (133/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (113/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | boundary (105/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | boundary (133/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | boundary (116/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | boundary (116/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | boundary (116/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | boundary (116/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | boundary (116/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (180/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | boundary (128/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | boundary (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | boundary (190/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (180/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (128/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (190/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (180/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | boundary (128/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | boundary (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | boundary (190/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (180/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | boundary (128/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | boundary (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | boundary (190/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (180/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | boundary (128/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | boundary (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | boundary (190/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | gradient | boundary (216/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | boundary (166/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | boundary (217/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | boundary (268/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | lik_ratio | boundary (216/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (166/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (217/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (268/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | rand | boundary (216/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | boundary (166/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | boundary (217/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | boundary (268/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | score | boundary (216/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | boundary (166/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | boundary (217/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | boundary (268/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | wald | boundary (216/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | boundary (166/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | boundary (217/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | boundary (268/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (106/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | boundary (79/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | boundary (101/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | boundary (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (106/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | boundary (79/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | boundary (101/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | boundary (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (106/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | boundary (79/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | boundary (101/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | boundary (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (106/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | boundary (79/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | boundary (101/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | boundary (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (106/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | boundary (79/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | boundary (101/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | boundary (135/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | boundary (102/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | boundary (102/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | boundary (102/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | boundary (102/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | boundary (102/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
