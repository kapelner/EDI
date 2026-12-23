#!/usr/bin/env bash
# v1.1.0-TODO-299 (unified_procedure_api.md §14, R7): driver for capture_unified_api_golden.R, the
# verb-keyed golden snapshot. Runs plan (translate the 1.0.x corpus into verb calls) -> 2 shards
# (each one single-threaded R process, both pinned to cores 0,1) -> a fresh-process determinism
# rerun -> merge -> compare with the 1.0.x snapshot (D2). Every R process is restarted after
# --budget-sec of work (resumable by case_id); a process stuck in one case past the outer `timeout`
# is killed and that case is recorded as "timeout_hard". The 1.0.x capture (Phase 0, old methods)
# was driven by the 2026-12-04 version of this script (git history); it cannot run after Phase 4.
#
# Usage: bash run_unified_api_golden.sh [OUT_DIR] [RERUN_FRAC]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE}"
FRAC="${2:-0.05}"
S="$HERE/capture_unified_api_golden.R"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
R() { taskset -c 0,1 nice -n 10 Rscript "$@"; }

loop() {  # loop <label> <args...>: rerun until exit 0 (done), at most 60 restarts
	local label="$1"; shift
	local rc=124
	for i in $(seq 1 60); do
		GOLDEN_LAST_RC=$rc timeout 1500 taskset -c 0,1 nice -n 10 Rscript "$S" "$@" --out "$OUT" --budget-sec 900 >> "$OUT/work_verbs/${label}.log" 2>&1
		rc=$?
		echo "[$(date -u +%H:%M:%S)] $label pass $i exit $rc" >> "$OUT/work_verbs/driver.log"
		[ "$rc" -eq 0 ] && return 0
		[ "$rc" -ne 3 ] && sleep 60   # a load failure (e.g. a file mid-edit in a shared checkout): wait, then retry
	done
	return 1
}

mkdir -p "$OUT/work_verbs"
t0=$(date +%s)
[ -f "$OUT/plan_verbs.rds" ] || R "$S" plan --out "$OUT" > "$OUT/work_verbs/plan.log" 2>&1
loop shard01 run --shard 1 --nshards 2 &
p1=$!
loop shard02 run --shard 2 --nshards 2 &
p2=$!
wait $p1 $p2
loop rerun rerun --frac "$FRAC"
R "$S" merge --out "$OUT" > "$OUT/work_verbs/merge.log" 2>&1
R "$S" compare --out "$OUT" > "$OUT/work_verbs/compare.log" 2>&1
echo "total wall seconds: $(( $(date +%s) - t0 ))" >> "$OUT/work_verbs/driver.log"
