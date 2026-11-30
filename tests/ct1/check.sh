#!/bin/bash
# usage: bash tests/ct1/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/ct1; T=$(mktemp -d); fail=0
$H $D/ct_basic.prg $T/b >/dev/null 2>&1 || { echo "FAIL compile ct_basic"; fail=1; }
$T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/ct_basic.oracle && echo "PASS ct_basic == oracle capture" || { echo "FAIL ct_basic differs"; fail=1; }
$H $D/rej/user_override.prg $T/u >/dev/null 2>&1 && [ "$($T/u </dev/null | sed "/^$/d")" = "x-y" ] && echo "PASS user function overrides builtin" || { echo "FAIL user_override"; fail=1; }
$H $D/require_any.prg $T/q >/dev/null 2>&1 && [ "$($T/q </dev/null | sed "/^$/d")" = "ok" ] && echo "PASS #require of an unknown package is an inert directive (oracle: accepted, rc 0)" || { echo "FAIL require_any"; fail=1; }
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
nil_arg require typed strings
one_arg require exactly two typed string
num_arg require typed strings
asc_str_pos position must be a typed integer
asc_float_pos position must be a typed integer
asc_nil require a typed string first
ctinit_value only as a statement
LIST
rm -rf $T; [ $fail = 0 ] && echo "ALL GREEN" || { echo "FAILED"; exit 1; }
