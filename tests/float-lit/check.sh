#!/bin/bash
# Float literal / Val parse vs Harbour capture.
# Usage: tests/float-lit/check.sh /path/to/hbc
set -u
HBC=$(readlink -f "${1:?usage: check.sh /path/to/hbc}")
cd "$(dirname "$0")"
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
"$HBC" float_lit.prg "$W/x" --target=linux > "$W/build.log" 2>&1 || { echo "FAIL compile"; head -3 "$W/build.log"; exit 1; }
"$W/x" > "$W/out" 2>&1 < /dev/null
if cmp -s float_lit.oracle.out "$W/out"; then echo "PASS float-lit ($(wc -l < "$W/out") lines)"; else echo "FAIL float-lit"; diff float_lit.oracle.out "$W/out" | head; exit 1; fi
