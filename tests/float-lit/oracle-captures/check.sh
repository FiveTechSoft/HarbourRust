#!/bin/bash
# Each program is compiled by hbc and compared with the raw Harbour oracle capture stored next to it.
# Usage: tests/float-lit/oracle-captures/check.sh /path/to/hbc
set -u
HBC=$(readlink -f "${1:?usage: check.sh /path/to/hbc}")
cd "$(dirname "$0")"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; fail=0
for p in t*.prg; do
  n=${p%.prg}
  "$HBC" "$p" "$W/x" --target=linux > "$W/b.log" 2>&1 || { echo "FAIL $n (compile)"; fail=1; continue; }
  "$W/x" > "$W/o" 2>&1 < /dev/null
  if cmp -s "$n.oracle.out" "$W/o"; then echo "PASS $n"; else echo "FAIL $n"; fail=1; fi
done
exit $fail
