#!/bin/bash
# usage: bash tests/val1/check.sh ./hbc   (from the repo root)
# VAL1: Val(string) of INTEGER text (no '.') with a value above 2^53 and at most 19 digits: Harbour keeps an exact
# integer, hbc rounds through a double -> hbc stops loudly. ok/ equal to the oracle capture; trap/ loud stop (and the
# capture differs); gap/ are KNOWN declared differences, informational, NOT trapped (to avoid breaking captured
# programs str-decimals/strfmt and float-lit): integer text of more than 19 digits (double rounding of the last digits
# differs in wide displays), decimal text with an integer part above 2^53 (last digit), more than 10 leading zeros (Str width).
H=${1:-./hbc}; D=tests/val1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null > $T/b.out 2>&1 && cmp -s $T/b.out $D/ok/$n.oracle; then echo "PASS ok $n == oracle"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/trap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1; then timeout 5 $T/b </dev/null > $T/b.out 2>&1; rc=$?
    if [ $rc -ne 0 ] && grep -q '^Limit: Val()' $T/b.out && ! cmp -s $T/b.out $D/trap/$n.oracle; then echo "PASS trap $n (loud stop)"; else echo "FAIL trap $n rc=$rc"; fail=1; fi
  else echo "FAIL trap $n does not compile"; fail=1; fi
done
for f in $D/gap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null 2>&1 | cmp -s - $D/gap/$n.oracle; then echo "NOTE gap $n now equals the oracle: move it to ok/"; else echo "KNOWN-GAP $n differs from the oracle (declared)"; fi
done
# bothreject/: Harbour also rejects (E0008 redefinition of a predefined function, e.g. CLASS Val): hbc must reject by name too.
for f in $D/bothreject/*.prg; do n=$(basename $f .prg)
  if msg=$($H $f $T/b 2>&1 >/dev/null); then echo "FAIL bothreject $n compiles"; fail=1; elif echo "$msg" | grep -q '^error'; then echo "PASS bothreject $n: $(echo "$msg" | head -1 | cut -c1-60)"; else echo "FAIL bothreject $n no named error"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
