#!/usr/bin/env bash
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): run a list of testthat files, one R process per file,
# two at a time (one per core, cores 0 and 1), each under a time limit, and collect the per-test results.
#
# Usage (any directory):
#   run_test_shards.sh <file list (paths relative to the repo's R/ dir, one per line)> <out dir> [timeout s]
#
# Writes <out dir>/<file basename>.csv per file (and .log with stderr); a file that timed out gets a
# one-row CSV with test "<timeout>". Combine with summarise_test_shards.R.
set -u
list="$1"; outdir="$2"; tmo="${3:-900}"
here="$(cd "$(dirname "$0")" && pwd)"
rdir="$(cd "$here/../.." && pwd)"
mkdir -p "$outdir"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NOT_CRAN=true EDI_SKIP_POST_PULL_INSTALL=1

run_one() {
	f="$1"; core="$2"
	b="$(basename "$f")"
	[ -s "$outdir/$b.csv" ] && return 0
	cd "$rdir" || return 1
	timeout -k 30 "$tmo" nice -n 10 taskset -c "$core" Rscript "$here/run_one_test_file.R" "$f" "$outdir/$b.csv" \
		> "$outdir/$b.log" 2>&1
	st=$?
	if [ ! -s "$outdir/$b.csv" ]; then
		printf '"file","test","nb","failed","skipped","error","warning","passed","message","elapsed_file"\n"%s","<%s>",0,0,FALSE,TRUE,0,0,"exit status %s",%s\n' \
			"$b" "$([ $st -eq 124 ] && echo timeout || echo crash)" "$st" "$tmo" > "$outdir/$b.csv"
	fi
}
export -f run_one
export outdir tmo here rdir

# Two workers, worker i pinned to core i; files dealt round robin.
mapfile -t files < <(grep -v '^[[:space:]]*$' "$list")
worker() {
	core="$1"; shift
	for f in "$@"; do run_one "$f" "$core"; done
}
w0=(); w1=()
for i in "${!files[@]}"; do
	if (( i % 2 == 0 )); then w0+=("${files[$i]}"); else w1+=("${files[$i]}"); fi
done
worker 0 "${w0[@]}" &
p0=$!
worker 1 "${w1[@]}" &
p1=$!
wait $p0 $p1
echo "done: $(ls "$outdir"/*.csv 2>/dev/null | wc -l) result files in $outdir"
