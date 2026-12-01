#!/bin/bash
# usage: bash tests/atsay2b/check.sh ./hbc   (from the repo root)
# ATSAY2b: long `?`/`??` text wraps at column 80 like the oracle (continues on the next row, scrolling at row 23).
# Comparison ignores trailing newlines (captures are stored with exactly one).
# known/: declared mismatch asserted byte-exact: a row that ends exactly at column 80 as the program's last output
#   gets one extra trailing newline here (runtime QOut wrap); the oracle capture is kept.
# neg/: literal rows above 23 and negative literal rows/columns are compile-time rejections (messages pinned in .msg).
# run/: forms the emulation refuses at run time with a stderr message and a quit (no oracle expectation): control
#   characters in @ SAY / ? / ?? text, rows outside 0..23, negative columns. The message is pinned.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay2b; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in known/*.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null > $T/x.out 2>&1
  if cmp -s $T/x.out $n.declared && ! cmp -s $T/x.out $n.oracle; then echo "PASS $n differs from the oracle exactly as declared"; else echo "FAIL $n (declared mismatch changed)"; fail=1; fi
  rm -f $T/x $T/x.out
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with the pinned message" || { echo "FAIL $f message"; fail=1; }; }
done
for f in run/*.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null >/dev/null 2>$T/err
  case $n in run/ctl_*) want='a control character in @ SAY / ? / ?? text is not modelled';; *) want='row outside 0..23 or negative column is not modelled';; esac
  grep -qF "hbc @ SAY emulation: $want" $T/err && echo "PASS $n refused at run time with the pinned message" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/err
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
