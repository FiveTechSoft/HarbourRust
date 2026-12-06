#!/bin/bash
# usage: ORACLE_SRC=<Harbour tree> bash tools/census.sh ./hbc LIST > out.txt
# Compile census: for each path in LIST (one .prg path per line) print "path | first error line or empty". Runs 8 in parallel, but the output is SORTED (LC_ALL=C), so two runs are comparable byte for byte. Summary: grep -vc error out.txt = units that compile.
[ -n "$ORACLE_SRC" ] || { echo "ORACLE_SRC not set" >&2; exit 2; }
H=$(realpath "$1"); L=$2; T=$(mktemp -d)
one() { f=$1; e=$(timeout 10 "$H" "$f" "$T/cw.$$" -I "$ORACLE_SRC/include" -I "$ORACLE_SRC/contrib/hbct" -I "$(dirname "$f")" 2>&1 | grep -m1 -i error | cut -c1-120); echo "$f | $e"; rm -f "$T/cw.$$"; }
export -f one; export H T ORACLE_SRC
xargs -P8 -I{} bash -c 'one {}' < "$L" | LC_ALL=C sort
rm -rf "$T"
