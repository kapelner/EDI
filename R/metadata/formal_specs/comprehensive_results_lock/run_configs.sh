#!/usr/bin/env bash
# Checks every config gives its expected result; see README.md for the table.
# Usage: run_configs.sh /path/to/tla2tools.jar
set -u
jar=$(realpath "${1:?usage: run_configs.sh /path/to/tla2tools.jar}")
cd "$(dirname "$0")" || exit 2
source ../run_tlc_configs.sh
m=ComprehensiveResultsLock
run_tlc_configs "$jar" $m \
	"$m|$NO_ERROR" \
	"${m}_outside_kill|Error: Invariant NoStuckLock is violated" \
	"${m}_slow_watchdog|Error: Invariant NoStuckLock is violated" \
	"${m}_schema_upgrade|Error: Invariant NoLostRows is violated" \
	"${m}_no_lock|Error: Invariant MutualExclusion is violated" \
	"${m}_naive_recovery|Error: Invariant MutualExclusion is violated" \
	"${m}_guarded_recovery|$NO_ERROR" \
	"${m}_guard_orphaned|$LIVENESS" \
	"${m}_kernel_lock|$NO_ERROR" \
	"${m}_kernel_lock_no_repair|Error: Invariant NoGluedRow is violated"
