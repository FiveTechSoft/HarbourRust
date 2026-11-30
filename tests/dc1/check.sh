#!/bin/bash
# Own oracle captures, trailing blanks stripped as in the family gates.
set -o pipefail
H=${1:-./hbc}; D=tests/dc1; T=$(mktemp -d); fail=0
trap 'rm -rf "$T"' EXIT
for p in dc_grid dc_l dc_r dc_p dc_pf dc_arr dc_tarr_rp dc_nil_r dc_str_r dc_log_r dc_nil_p dc_str_p dc_log_p; do
  rm -f "$T/c" "$T/c.out"
  if "$H" "$D/$p.prg" "$T/c" >"$T/build.log" 2>&1 && timeout 10 "$T/c" </dev/null >"$T/raw" 2>&1 && sed 's/[ \t]*$//' "$T/raw" >"$T/c.out" && cmp -s "$T/c.out" "$D/$p.oracle"; then
    echo "PASS $p == oracle capture"
  else echo "FAIL $p"; fail=1; fi
done
for p in dc_nil_l dc_str_l dc_log_l dc_tarr_l; do
  rm -f "$T/c"
  if ! "$H" "$D/$p.prg" "$T/c" >"$T/build.log" 2>&1; then echo "FAIL $p compile"; fail=1; continue; fi
  timeout 10 "$T/c" </dev/null >"$T/error.log" 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && grep -q "Type error" "$T/error.log"; then
    echo "PASS $p clean type error (Harbour: argument-error dialog)"
  else echo "FAIL $p rc=$rc"; fail=1; fi
done
for spec in   "dc_fd2c|covered LIMIT (FD2c)"   "dc_dynsrc|Dyn string slice length must be a typed integer"   "dc_flt1|covered LIMIT (FD2c)"   "dc_flt2|covered LIMIT (FD2c)"   "dc_fval|covered LIMIT (FD2c)"   "dc_fpow|covered LIMIT (FD2c)"   "dc_fhuge|covered LIMIT (FD2c)"   "dc_tdate_l|length is an integer"   "dc_thash_l|type mismatch in assignment"   "dc_tblk_l|type mismatch in assignment"   "dc_tobj_hbc|requires two numeric literals" \
  "dc_g_ret|covered LIMIT (FD2c)" \
  "dc_g_par|length is an integer" \
  "dc_g_div|covered LIMIT (FD2c)"; do
  p=${spec%%|*}; needle=${spec#*|}
  rm -f "$T/c"
  "$H" "$D/$p.prg" "$T/c" >"$T/reject.log" 2>&1; rc=$?
  if [ "$rc" -ne 0 ] && [ ! -e "$T/c" ] && grep -Fq "$needle" "$T/reject.log"; then
    echo "PASS $p keeps the named rejection"
  else echo "FAIL $p rc=$rc"; fail=1; fi
done
rm -f "$T/c"
if "$H" "$D/dc_panicrc.prg" "$T/c" >"$T/build.log" 2>&1; then
  timeout 10 "$T/c" </dev/null >"$T/limit.log" 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && grep -q "Limit:" "$T/limit.log"; then
    echo "PASS dc_panicrc limit route exits rc=1 with a Limit message"
  else echo "FAIL dc_panicrc rc=$rc"; fail=1; fi
else echo "FAIL dc_panicrc compile"; fail=1; fi
rm -f "$T/g.s"
if "$H" "$D/dc_grid.prg" "$T/g.s" >"$T/build.log" 2>&1   && [ "$(grep -c 'cmp \$2, %rcx' "$T/g.s")" -ge 3 ]   && [ "$(grep -c 'jmp hbc_panic_exit' "$T/g.s")" -ge 3 ]; then
  echo "PASS dc_grid asm carries the float guard at the Dyn-count sites"
else echo "FAIL dc_grid asm guard"; fail=1; fi
[ "$fail" -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
