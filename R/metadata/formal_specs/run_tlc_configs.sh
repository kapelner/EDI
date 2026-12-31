#!/usr/bin/env bash
# Shared by the run_configs.sh of the specs beside it. Runs TLC on every config
# and checks each gives its expected result. Many configs must fail, so TLC's exit
# code alone cannot judge them: each needs the specific violation in its log, not
# just any error such as a parse failure.
#
# Usage, from a run_configs.sh:
#   source run_tlc_configs.sh; run_tlc_configs JAR MODULE "config|expected text"...
# TLC_WORKERS (default auto) and TLC_HEAP (default 2g) limit what TLC uses.
# TLC_KEEP_LOGS=DIR keeps the logs, counterexamples included.

NO_ERROR="Model checking completed. No error has been found."
LIVENESS="Error: Temporal properties were violated."

run_tlc_configs() {
	local jar=$1 module=$2 entry config expected log work failures=0 start
	shift 2
	jar=$(realpath "$jar") || return 2
	work=$(mktemp -d)
	for entry in "$@"; do
		config=${entry%%|*}
		expected=${entry#*|}
		log="$work/$config.log"
		start=$SECONDS
		java -XX:+UseParallelGC -Xmx"${TLC_HEAP:-2g}" -cp "$jar" tlc2.TLC \
			-workers "${TLC_WORKERS:-auto}" -metadir "$work/$config" \
			-config "$config.cfg" "$module.tla" > "$log" 2>&1
		if grep -qF "$expected" "$log"; then
			echo "ok    $config: $expected ($(grep -oE '[0-9]+ distinct states' "$log" | tail -n 1), $((SECONDS - start))s)"
		else
			echo "FAIL  $config: expected \"$expected\" in the TLC output"
			tail -n 40 "$log"
			failures=$((failures + 1))
		fi
		if [ -n "${TLC_KEEP_LOGS:-}" ]; then mkdir -p "$TLC_KEEP_LOGS" && cp "$log" "$TLC_KEEP_LOGS/"; fi
	done
	rm -rf "$work"
	if [ "$failures" -gt 0 ]; then
		echo "$failures config(s) did not give the expected result"
		return 1
	fi
}
