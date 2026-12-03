#!/bin/bash
# usage: bash tests/hcase1/check.sh ./hbc   (from the repo root)
# HCASE1: the logical CaseMatch contract is the default (hb_HCaseMatch(h) is a logical,
# a logical flag in hb_HSetCaseMatch / hb_HCaseMatch(h, flag) acts, integer / string / NIL flags in
# hb_HSetCaseMatch are accepted and ignored, hb_HClear keeps the flag).
# ok/    compile and equal the oracle capture (trailing whitespace stripped per line).
# mem/   instrumented builds. t564_m must equal the oracle capture of the root t564 program plus the
#        final hb_memcheck 0; memory.prg is an own ownership loop pinned in memory.expect (not an oracle capture).
# named/ declared limits: rejected with the pinned message prefix (the oracle accepts or returns the hash there).
# targets/ the getter program compiles for every target (cross emission only, no wine).
H=${1:-./hbc}; D=tests/hcase1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 10 $T/b </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
if $H $D/mem/t564_m.prg $T/m --instrument >/dev/null 2>&1 && timeout 20 $T/m </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - <({ cat tests/expectations/qout/t564_casematch_owned.linux.out; printf '\n         0'; }); then echo "PASS mem t564_m == oracle capture of t564 + hb_memcheck 0"; else echo "FAIL mem t564_m"; fail=1; fi
if $H $D/mem/memory.prg $T/m2 --instrument >/dev/null 2>&1 && timeout 60 $T/m2 </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - $D/mem/memory.expect; then echo "PASS mem memory.prg == pinned own output"; else echo "FAIL mem memory.prg"; fail=1; fi
for f in $D/named/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -qF "$(cat $D/named/$n.tag)"; then echo "PASS named $n ($(cat $D/named/$n.tag))"
  else echo "FAIL named $n (rc=$rc): $msg"; fail=1; fi
done
for tg in linux windows macho macho-arm64; do
  if $H $D/ok/h1_getter.prg $T/t.$tg --target=$tg >/dev/null 2>&1; then echo "PASS target $tg emits the getter program"; else echo "FAIL target $tg"; fail=1; fi
done
[ -f $T/x ] || true
if $H $D/ok/h1_getter.prg $T/o1 --hash-logical-case 2>$T/w.txt >/dev/null && grep -q 'obsolete' $T/w.txt; then echo "PASS obsolete flag accepted with a warning"; else echo "FAIL obsolete flag"; fail=1; fi
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
