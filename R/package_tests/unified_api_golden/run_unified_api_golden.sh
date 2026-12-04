#!/usr/bin/env bash
# v1.1.0-TODO-299, Phase 0 of unified_procedure_api.md: driver for capture_unified_api_golden.R.
# Runs plan -> 2 shards (each one single-threaded R process, both pinned to cores 0,1) -> a
# fresh-process determinism rerun -> merge. Every R process is restarted after --budget-sec of
# work (resumable by case_id); a process stuck in one case past the outer `timeout` is killed and
# that case is recorded as "timeout_hard".
#
# Usage: bash run_unified_api_golden.sh [OUT_DIR] [RERUN_FRAC]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE}"
FRAC="${2:-0.1}"
S="$HERE/capture_unified_api_golden.R"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
R() { taskset -c 0,1 nice -n 10 Rscript "$@"; }

loop() {  # loop <label> <args...>: rerun until exit 0 (done), at most 60 restarts
	local label="$1"; shift
	local rc=124
	for i in $(seq 1 60); do
		GOLDEN_LAST_RC=$rc timeout 1500 taskset -c 0,1 nice -n 10 Rscript "$S" "$@" --out "$OUT" --budget-sec 900 >> "$OUT/work/${label}.log" 2>&1
		rc=$?
		echo "[$(date -u +%H:%M:%S)] $label pass $i exit $rc" >> "$OUT/work/driver.log"
		[ "$rc" -eq 0 ] && return 0
	done
	return 1
}

mkdir -p "$OUT/work"
t0=$(date +%s)
[ -f "$OUT/plan.rds" ] || R "$S" plan --out "$OUT" > "$OUT/work/plan.log" 2>&1
loop shard01 run --shard 1 --nshards 2 &
p1=$!
loop shard02 run --shard 2 --nshards 2 &
p2=$!
wait $p1 $p2
loop rerun rerun --frac "$FRAC"
R "$S" merge --out "$OUT" > "$OUT/work/merge.log" 2>&1
echo "total wall seconds: $(( $(date +%s) - t0 ))" >> "$OUT/work/driver.log"
