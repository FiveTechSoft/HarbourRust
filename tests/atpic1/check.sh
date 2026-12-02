#!/bin/bash
# usage: bash tests/atpic1/check.sh ./hbc   (from the repo root)
# ATPIC1: `@ r,c SAY expr [PICTURE p] [COLOR "literal"]` (clauses in either order) on the gtstd console, stacked on CURSOR1b.
# COLOR with a string literal is ignored (the oracle prints the same bytes with and without it). PICTURE is lowered to Transform(expr, p) behind a typed guard.
# Positives (*.prg) equal a FRESH oracle capture after sed 's/[ \t]*$//'. Grid: numeric and string values x ~15 templates (@!, @E, @Z, @B, @C, @R, @X, @(, plain masks).
# rt/: DECLARED LIMITS, loud runtime refusal (message pinned per .msg, run rc pinned per .rc): a logical value with PICTURE, and a character value with @E or @Z (the published Transform builtin and the oracle differ there: oracle prints e.g. "ab/" for "abc" @E, an empty string for @Z; captured as .oracle, not modelled).
# ATPIC1b: the guard now reads the whole flag block after the @ (up to the first space). Character values: only the flags ! R B C X ( L are admitted (E Z S A N D and digits refuse: combos like @!E @BZ @CE @RE @!Z @ZE @S2 were probed, the published Transform diverges from the oracle for them). Numeric values: S in the flag block refuses (@S2E diverged). Probed combos: 4 values x 19 flag combos (numeric), 2 strings x 13 (!RBCXL combos) and 2 x 18 (E/Z combos); date values with PICTURE equal the oracle (x1, x5); NIL value, non-string PICTURE and NIL PICTURE stay loud compile rejections (neg/atpic1b_x2..x4; the oracle prints an empty line for NIL with PICTURE, an Argument error dialog for a numeric PICTURE (observation) and the plain number for a NIL PICTURE); a plain date SAY without PICTURE stays a named rejection (x6, oracle accepts).
# neg/: named compile rejections (rc and message pinned): COLOR with a non-literal, the PICT abbreviation, a dynamic-typed value (n*2) behind Transform, a repeated clause, VALID. The oracle ACCEPTS c4, c5, c10 (declared limits) and REJECTS c9, c14 itself (parity).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atpic1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1; crc=$?
  [ "$crc" = "$(cat ${f%.prg}.rc)" ] && [ $crc -ne 0 ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with compile rc=$crc (pinned) and the pinned message" || { echo "FAIL $f (rc=$crc)"; fail=1; }
done
for f in rt/*.prg; do
  rc=255; : > $T/x.out; rm -f $T/x
  $H $f $T/x >/dev/null 2>&1 && { timeout 20 $T/x </dev/null > $T/x.out 2>&1; rc=$?; }
  [ "$rc" = "$(cat ${f%.prg}.rc)" ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/x.out && echo "PASS $f declared limit, loud refusal with the pinned message, run rc=$rc (pinned)" || { echo "FAIL $f (rc=$rc)"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
