#!/bin/bash
# Own oracle captures, trailing blanks stripped as in the family gates.
set -o pipefail
H=${1:-./hbc}; D=tests/dc1; T=$(mktemp -d); fail=0
trap 'rm -rf "$T"' EXIT
for p in dc_grid dc_l dc_r dc_p dc_pf dc_arr dc_nil_r dc_str_r dc_log_r dc_nil_p dc_str_p dc_log_p; do
  rm -f "$T/c" "$T/c.out"
  if "$H" "$D/$p.prg" "$T/c" >"$T/build.log" 2>&1 && timeout 10 "$T/c" </dev/null >"$T/raw" 2>&1 && sed 's/[ \t]*$//' "$T/raw" >"$T/c.out" && cmp -s "$T/c.out" "$D/$p.oracle"; then
    echo "PASS $p == oracle capture"
  else echo "FAIL $p"; fail=1; fi
done
for p in dc_nil_l dc_str_l dc_log_l; do
  rm -f "$T/c"
  if ! "$H" "$D/$p.prg" "$T/c" >"$T/build.log" 2>&1; then echo "FAIL $p compile"; fail=1; continue; fi
  timeout 10 "$T/c" </dev/null >"$T/error.log" 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && grep -q "Type error" "$T/error.log"; then
    echo "PASS $p clean type error (Harbour: argument-error dialog)"
  else echo "FAIL $p rc=$rc"; fail=1; fi
done
for p in dc_fd2c dc_dynsrc; do
  rm -f "$T/c"
  "$H" "$D/$p.prg" "$T/c" >"$T/reject.log" 2>&1; rc=$?
  if [ "$p" = dc_fd2c ]; then needle='covered LIMIT (FD2c)'; else needle='Dyn string slice length must be a typed integer'; fi
  if [ "$rc" -ne 0 ] && [ ! -e "$T/c" ] && grep -Fq "$needle" "$T/reject.log"; then
    echo "PASS $p keeps the named rejection"
  else echo "FAIL $p rc=$rc"; fail=1; fi
done
[ "$fail" -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
