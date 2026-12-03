#!/bin/bash
# usage: bash tests/ppf2/check.sh ./hbc   (from the repo root)
# PP-F2: the preprocessor predefines the standard-header symbols measured on the pinned Harbour: the Set() index
# constants (_SET_EXACT .. _SET_COUNT, object-like with numeric bodies) and the switches HB_COMPAT_C53,
# HB_LEGACY_LEVEL4, HB_LEGACY_LEVEL5, HB_CLP_UNDOC (defined, empty body) and HB_VER_REVID (numeric body).
# ok/ compile and equal the oracle capture (.oracle stripped per line, .raw as captured). p_notdef pins symbols
#     the oracle does NOT define; p_override pins that a program #undef / #define still wins.
H=${1:-./hbc}; D=tests/ppf2; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 10 $T/b </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
