#!/usr/bin/env bash
# Lists the Lean modules that still need checking: prints "<module> <digest>" for every module
# whose digest is not in the passed-digests file given as $1 (one digest per line).
#
# A module's digest covers everything that can change whether it compiles: lean-toolchain,
# lakefile.toml, lake-manifest.json (if committed), the module's path and source, and the
# digests of the EdiProofs modules it imports (recursively). A module is rechecked when any of
# those change, and skipped otherwise. Used by .github/workflows/formal-proofs-lean.yml.
#
# Bash, not Python: build-wheels.yml triggers on any **/*.py in the repo.
set -euo pipefail
cd "$(dirname "$0")"
passed_file="$1"
touch "$passed_file"

base=$(for f in lean-toolchain lakefile.toml lake-manifest.json; do
	if [[ -f "$f" ]]; then echo "== $f"; cat "$f"; fi
done | sha256sum | cut -d' ' -f1)

digest() {
	local mod="$1" file dep deps=""
	file="${mod//.//}.lean"
	for dep in $(sed -nE 's/^import[[:space:]]+(EdiProofs(\.[A-Za-z0-9_]+)*)[[:space:]]*$/\1/p' "$file" | sort -u); do
		deps+="$dep=$(digest "$dep");"
	done
	{ echo "$base"; echo "$mod"; echo "$deps"; cat "$file"; } | sha256sum | cut -d' ' -f1
}

# Leaf modules first, the root EdiProofs.lean (imports everything) last.
for f in $(find EdiProofs -name '*.lean' | sort) EdiProofs.lean; do
	mod="${f%.lean}"
	mod="${mod//\//.}"
	h=$(digest "$mod")
	grep -qxF "$h" "$passed_file" || echo "$mod $h"
done
