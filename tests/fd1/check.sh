#!/bin/bash
# usage: bash tests/fd1/check.sh ./hbc   (from the repo root)
# FD1: a DATA member read in + - * with an integer, outside a Dyn-aware consumer, dies at run time when the
# member holds a float. ok/ programs must equal the oracle capture. rej/ programs are pinned named rejections:
# if one of them starts compiling the check FAILS on purpose (lifting the rule needs the real implementation,
# FD2a/FD2b, and a conscious move of the program to ok/).
H=${1:-./hbc}; D=tests/fd1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null > $T/b.out 2>&1 && cmp -s $T/b.out $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/rej/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -qF "($(cat $D/rej/$n.tag))"; then echo "PASS reject $n ($(cat $D/rej/$n.tag))"
  elif [ $rc -eq 0 ]; then
    if timeout 5 $T/r </dev/null 2>&1 | cmp -s - $D/rej/$n.oracle; then echo "FAIL $n compiles now and equals the oracle: FD1 rule lifted; move it to ok/ consciously"; else echo "FAIL $n compiles but does NOT equal the oracle (silent failure)"; fi; fail=1
  else echo "FAIL reject $n (rc=$rc): $msg"; fail=1; fi
done
# named/: Harbour accepts these; this compiler rejects them by another named limit (never compiles silently).
for f in $D/named/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/n 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q "^error"; then echo "PASS named $n rejected: $(echo "$msg" | head -1 | cut -c1-60)"; else echo "FAIL named $n (rc=$rc) compiles or has no named error"; fail=1; fi
done
# gap/: KNOWN open hole (declared, informational): compiles but differs from the oracle. Fails only if it becomes a different state unnoticed.
for f in $D/gap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/g >/dev/null 2>&1; then
    go=$(timeout 5 $T/g </dev/null 2>&1); grc=$?
    if printf '%s\n' "$go" | cmp -s - $D/gap/$n.oracle; then echo "NOTE gap $n now equals the oracle: move it to ok/"
    elif [ $grc -ne 0 ] && printf '%s' "$go" | grep -qiE 'error|trap|unrecoverable|^Limit:'; then echo "KNOWN-GAP-LOUD $n compiles, stops loud at run time (rc=$grc), oracle differs (declared, see LEEME)"
    else echo "KNOWN-GAP-SILENT $n compiles and prints DIFFERENT output (declared, see LEEME)"; fi
  else echo "NOTE gap $n is now rejected: move it to rej/"; fi
done
# measure/: oracle captures only (not pass/fail): records whether this compiler matches the oracle on them.
for f in $D/measure/*.prg; do n=$(basename $f .prg)
  if $H $f $T/m >/dev/null 2>&1; then
    if timeout 5 $T/m </dev/null 2>&1 | cmp -s - $D/measure/$n.oracle; then echo "MEASURE $n equals the oracle"; else echo "MEASURE $n compiles and DIFFERS from the oracle (declared, see LEEME)"; fi
  else echo "MEASURE $n rejected by name"; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
