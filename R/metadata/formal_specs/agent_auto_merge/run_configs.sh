#!/usr/bin/env bash
# Checks every config gives its expected result; see README.md for the table.
# Usage: run_configs.sh /path/to/tla2tools.jar
set -u
jar=$(realpath "${1:?usage: run_configs.sh /path/to/tla2tools.jar}")
cd "$(dirname "$0")" || exit 2
source ../run_tlc_configs.sh
run_tlc_configs "$jar" AgentAutoMerge \
	"AgentAutoMerge|Error: Invariant BaseCurrent is violated" \
	"AgentAutoMerge_branch_behind|Error: Invariant MergedTreeTested is violated" \
	"AgentAutoMerge_refetch|$NO_ERROR" \
	"AgentAutoMerge_refetch_owner_push|Error: Invariant BaseCurrent is violated" \
	"AgentAutoMerge_strict|$NO_ERROR" \
	"AgentAutoMerge_no_pin|Error: Invariant HeadGated is violated"
