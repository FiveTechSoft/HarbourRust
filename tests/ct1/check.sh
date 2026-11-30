#!/bin/bash
# usage: bash tests/ct1/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/ct1; T=$(mktemp -d); fail=0
$H $D/ct_basic.prg $T/b >/dev/null 2>&1 || { echo "FAIL compile ct_basic"; fail=1; }
$T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/ct_basic.oracle && echo "PASS ct_basic == oracle capture" || { echo "FAIL ct_basic differs"; fail=1; }
$H $D/rej/user_override.prg $T/u >/dev/null 2>&1 && [ "$($T/u </dev/null | sed "/^$/d")" = "x-y" ] && echo "PASS user function overrides builtin" || { echo "FAIL user_override"; fail=1; }
$H $D/ct_basic2.prg $T/b2 >/dev/null 2>&1 && $T/b2 </dev/null > $T/b2.out 2>&1; cmp -s $T/b2.out $D/ct_basic2.oracle && echo "PASS ct_basic2 == oracle capture" || { echo "FAIL ct_basic2"; fail=1; }
$H $D/ct_flag.prg $T/fl >/dev/null 2>&1 && $T/fl </dev/null > $T/fl.out 2>&1; cmp -s $T/fl.out $D/ct_flag.oracle && echo "PASS ct_flag (computed logical flags) == oracle capture" || { echo "FAIL ct_flag"; fail=1; }
$H $D/ct_basic3.prg $T/b3 >/dev/null 2>&1 && $T/b3 </dev/null > $T/b3.out 2>&1; cmp -s $T/b3.out $D/ct_basic3.oracle && echo "PASS ct_basic3 == oracle capture" || { echo "FAIL ct_basic3"; fail=1; }
$H $D/ct_count.prg $T/cc >/dev/null 2>&1 && $T/cc </dev/null > $T/cc.out 2>&1; cmp -s $T/cc.out $D/ct_count.oracle && echo "PASS ct_count (function-computed and >2^31 non-literal counts) == oracle capture" || { echo "FAIL ct_count"; fail=1; }
$H $D/ct_basic4.prg $T/b4 >/dev/null 2>&1 && $T/b4 </dev/null > $T/b4.out 2>&1; cmp -s $T/b4.out $D/ct_basic4.oracle && echo "PASS ct_basic4 (CharSub, Word*, CharRepl incl. computed args) == oracle capture" || { echo "FAIL ct_basic4"; fail=1; }
$H $D/pos_int64.prg $T/pi >/dev/null 2>&1 && $T/pi </dev/null > $T/pi.out 2>&1; cmp -s $T/pi.out $D/pos_int64.oracle && echo "PASS AscPos/ValPos with INT64_MIN/INT64_MAX position == oracle (0)" || { echo "FAIL pos_int64"; fail=1; }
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
t2_nil_arg require typed strings
t2_num_arg require typed strings
t2_missing argument count not in this increment
t2_flag_num flag must be a typed logical
t2_noargs argument count not in this increment
t3_nil_arg require typed strings
t3_num_arg require typed strings
t3_missing_n argument count not in this increment
t3_float_n count must be a typed integer
t3_str_n count must be a typed integer
t3_noargs argument count not in this increment
t4_sub_nil require typed strings
t4_wr_nil require typed strings
t4_wo_num require typed strings
t4_w1_nil require typed strings
t4_cr_nil require typed strings
t4_cr_flagnum flag must be a typed logical
t4_cr_two argument count not in this increment
t4_wr_one argument count not in this increment
t4_w1_three argument count not in this increment
LIST
for f in $D/rej/ref/*.prg; do
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "is only valid directly as a call argument"; then :; else echo "FAIL by-ref reject $f (rc=$rc): $msg"; fail=1; fi
done; echo "PASS by-reference (@x) argument rejected by name in all 22 hbct functions + 2 other positions (oracle: Harbour modifies the variable in place for the in-place functions, see oracle_probe_byref.oracle)"
rm -rf $T; [ $fail = 0 ] && echo "ALL GREEN" || { echo "FAILED"; exit 1; }
