#!/bin/bash
# usage: bash tests/ctstr6/check.sh ./hbc   (from the repo root)
# StrDiff oracle-capture grid (own synthetic program; c6.oracle is a fresh
# capture from the oracle binary, hbct linked as a library only; trailing
# blanks stripped like in every other gate).
# Pinned: StrDiff(t1, t2 [, replace [, delete [, insert]]]) is the weighted
# edit distance turning t1 into t2 (case-sensitive bytes); NIL or absent
# weights are replace 3, delete 6, insert 1. A 1500-case random sweep of
# weights 0..7 over strings of up to 4 bytes matched a standard
# dynamic-programming model with 0 mismatches before the fixture was fixed.
# Safe range (declared, enforced): texts of 1..4096 bytes, weights 0..65535.
# The reference keeps a full matrix and wraps in 32-bit arithmetic, so larger
# inputs are not comparable (it returns -1, wraps, or is killed by memory use);
# its empty-text case is a segmentation fault. Inside the range every cost is
# below 2^29. Out of range: a literal weight is a named compile error, an empty
# text literal is a named compile error, and a run-time empty text, text over
# 4096 bytes or weight outside 0..65535 stops the program with a message on
# stderr and exit code 1 (checked below; not an oracle-equal result).
# limits.prg pins the range edges against the oracle (4096-byte texts, weight
# 65535). Other targets (windows, macho, macho-arm64) and the LLVM path reject
# StrDiff by name (checked below).
# Named rejections (tests/tct6_neg_*): non-string texts, non-integer weights,
# arity outside 2-5.
H=${1:-./hbc}; D=tests/ctstr6; T=$(mktemp -d); fail=0
for p in c6 limits; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
for p in stop neg_weight big_weight long_text long_text2; do
  $H $D/$p.prg $T/s >/dev/null 2>&1 && { $T/s </dev/null >$T/s.out 2>$T/s.err; rc=$?; }
  if [ "$rc" = 1 ] && grep -q '^before$' $T/s.out && ! grep -q after $T/s.out && grep -q 'StrDiff: empty text, text over 4096 bytes or weight outside 0..65535' $T/s.err; then echo "PASS $p runtime stop"; else echo "FAIL $p runtime stop"; fail=1; fi
done
for t in windows macho macho-arm64; do
  if $H $D/c6.prg $T/x_$t --target=$t 2>&1 | grep -q 'StrDiff requires ordinary Linux'; then echo "PASS target $t rejected"; else echo "FAIL target $t"; fail=1; fi
done
if $H $D/c6.prg $T/x_llvm --experimental-llvm 2>&1 | grep -q 'StrDiff requires ordinary Linux'; then echo "PASS llvm rejected"; else echo "FAIL llvm"; fail=1; fi
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
