#!/usr/bin/env bash
# Checks every config gives its expected result; see README.md for the table.
# Usage: run_configs.sh /path/to/tla2tools.jar
set -u
jar=$(realpath "${1:?usage: run_configs.sh /path/to/tla2tools.jar}")
cd "$(dirname "$0")" || exit 2
source ../run_tlc_configs.sh
m=SimulationPool
run_tlc_configs "$jar" $m \
	"$m|$NO_ERROR" \
	"${m}_grow|$NO_ERROR" \
	"${m}_no_pool|$NO_ERROR" \
	"${m}_keep_going|$NO_ERROR" \
	"${m}_always_rebuild|Error: Invariant PoolReused is violated" \
	"${m}_no_stall_timeout|$LIVENESS" \
	"${m}_late_daemon|Error: Invariant UnitsFindStates is violated" \
	"${m}_interrupt|Error: Invariant SizeRestored is violated" \
	"${m}_restore_fails|Error: Invariant NoUnownedPool is violated"
