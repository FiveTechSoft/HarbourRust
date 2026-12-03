#!/bin/bash
# usage: bash tests/hkeys2/check.sh ./hbc   (from the repo root)
# HKEYS2: hb_HKeys with literal integer keys, stored in a bare LOCAL (Dyn-cell array slot).
# ok/    compile and equal the oracle capture (trailing whitespace stripped per line).
# mem/   instrumented build; output must equal the oracle capture of its ok/ twin plus the final hb_memcheck 0.
# named/ the oracle accepts these; this compiler rejects them with the pinned message tag.
# gap/   declared limit: compiles, stops loud at run time, oracle differs.
H=${1:-./hbc}; D=tests/hkeys2; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 10 $T/b </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/mem/*.prg; do n=$(basename $f .prg); twin=${n%_m}
  if $H $f $T/m --instrument >/dev/null 2>&1 && timeout 20 $T/m </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - <({ cat $D/ok/$twin.oracle; printf '\n         0'; }); then echo "PASS mem $n == oracle + hb_memcheck 0"; else echo "FAIL mem $n"; fail=1; fi
done
for f in $D/named/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -qF "$(cat $D/named/$n.tag)"; then echo "PASS named $n ($(cat $D/named/$n.tag))"
  else echo "FAIL named $n (rc=$rc): $msg"; fail=1; fi
done
for f in $D/gap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/g >/dev/null 2>&1; then
    go=$(timeout 10 $T/g </dev/null 2>&1); grc=$?
    if printf '%s\n' "$go" | sed 's/[ \t]*$//' | cmp -s - $D/gap/$n.oracle; then echo "NOTE gap $n now equals the oracle: move it to ok/"; fail=1
    elif [ $grc -ne 0 ] && printf '%s' "$go" | grep -q '^Limit:'; then echo "KNOWN-GAP-LOUD $n compiles, stops loud at run time (rc=$grc), oracle differs (declared)"
    else echo "FAIL gap $n changed state (rc=$grc)"; fail=1; fi
  else echo "FAIL gap $n is now rejected: move it to named/"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
