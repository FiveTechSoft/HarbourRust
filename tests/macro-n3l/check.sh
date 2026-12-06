#!/bin/bash
# usage: tests/macro-n3l/check.sh HBC  (compile each ok/*.prg, run with stdin closed, compare stdout+stderr and exit code 0 with ok/*.out)
H=$(realpath "$1"); cd "$(dirname "$0")/ok" || exit 2
T=$(mktemp -d); fail=0; n=0
for p in *.prg; do b=${p%.prg}; n=$((n+1))
  if ! timeout 30 "$H" "$p" "$T/$b.bin" >"$T/$b.log" 2>&1; then echo "FAIL compile $b"; fail=$((fail+1)); continue; fi
  timeout 10 "$T/$b.bin" </dev/null >"$T/$b.act" 2>&1; rc=$?
  if [ $rc -ne 0 ] || ! cmp -s "$T/$b.act" "$b.out"; then echo "FAIL equal $b rc=$rc"; fail=$((fail+1)); else echo "PASS $b"; fi
done
rm -rf "$T"; echo "$((n-fail)) / $n passed"; [ $fail -eq 0 ]
