#!/usr/bin/env bash
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): per test file, (1) run it as it is ("before", skipped when
# <out>/before/<file>.csv exists), (2) rewrite it to the verbs in place (rewrite_tests_to_verbs.R --apply),
# (3) run it again ("after"). Two workers, one per core (0 and 1), one R process per file, time limit per run.
# Compare with summarise_test_shards.R.
#
# Usage (any directory):
#   migrate_and_compare.sh <file list (paths relative to the repo's R/ dir)> <out dir> [timeout s]
# Never builds anything (pkgload::load_all(compile = FALSE) inside run_one_test_file.R).
set -u
list="$1"; outdir="$2"; tmo="${3:-900}"
here="$(cd "$(dirname "$0")" && pwd)"
rdir="$(cd "$here/../.." && pwd)"
mkdir -p "$outdir/before" "$outdir/after" "$outdir/rewrite"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NOT_CRAN=true EDI_SKIP_POST_PULL_INSTALL=1

run_test() {  # file core outcsv
	f="$1"; core="$2"; out="$3"
	timeout -k 30 "$tmo" nice -n 10 taskset -c "$core" Rscript "$here/run_one_test_file.R" "$f" "$out" > "${out%.csv}.log" 2>&1
	st=$?
	if [ ! -s "$out" ]; then
		printf '"file","test","nb","failed","skipped","error","warning","passed","message","elapsed_file"\n"%s","<%s>",0,0,FALSE,TRUE,0,0,"exit status %s",%s\n' \
			"$(basename "$f")" "$([ $st -eq 124 ] && echo timeout || echo crash)" "$st" "$tmo" > "$out"
	fi
}

one() {  # file core
	f="$1"; core="$2"; b="$(basename "$f")"
	cd "$rdir" || return 1
	[ -s "$outdir/after/$b.csv" ] && return 0
	[ -s "$outdir/before/$b.csv" ] || run_test "$f" "$core" "$outdir/before/$b.csv"
	nice -n 10 taskset -c "$core" Rscript "$here/rewrite_tests_to_verbs.R" --apply --report="$outdir/rewrite/$b.csv" "$f" \
		> "$outdir/rewrite/$b.log" 2>&1
	if grep -q ' 1 rewritten' "$outdir/rewrite/$b.log"; then
		run_test "$f" "$core" "$outdir/after/$b.csv"
	else
		cp "$outdir/before/$b.csv" "$outdir/after/$b.csv"
	fi
}

mapfile -t files < <(grep -v '^[[:space:]]*$' "$list")
worker() { core="$1"; shift; for f in "$@"; do one "$f" "$core"; done; }
w0=(); w1=()
for i in "${!files[@]}"; do
	if (( i % 2 == 0 )); then w0+=("${files[$i]}"); else w1+=("${files[$i]}"); fi
done
worker 0 "${w0[@]}" &
p0=$!
worker 1 "${w1[@]}" &
p1=$!
wait $p0 $p1
echo "done: $(ls "$outdir"/after/*.csv 2>/dev/null | wc -l) after results in $outdir"
