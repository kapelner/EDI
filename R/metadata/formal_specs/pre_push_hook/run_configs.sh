#!/usr/bin/env bash
# Checks every config gives its expected result; see README.md for the table.
# Usage: run_configs.sh /path/to/tla2tools.jar
set -u
jar=$(realpath "${1:?usage: run_configs.sh /path/to/tla2tools.jar}")
cd "$(dirname "$0")" || exit 2
source ../run_tlc_configs.sh
m=PrePushHook
run_tlc_configs "$jar" $m \
	"$m|Error: Invariant PassedMeansCommitted is violated" \
	"${m}_ctrl_c|$NO_ERROR" \
	"${m}_left_staged|Error: Invariant NothingLeftStaged is violated" \
	"${m}_term|Error: Invariant NoInstallCollision is violated" \
	"${m}_hangup|Error: Invariant NoHalfInstall is violated" \
	"${m}_hangup_ignored|$NO_ERROR" \
	"${m}_hook_killed|$LIVENESS" \
	"${m}_kill_install|Error: Invariant NoHalfInstall is violated" \
	"${m}_compare_with_head|$NO_ERROR" \
	"${m}_fixed|$NO_ERROR"
