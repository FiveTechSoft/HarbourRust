#!/bin/bash
# usage: bash tests/hb1/check.sh ./hbc   (from the repo root)
# hb_FNameSplit / hb_NumToHex oracle-capture grids. Each *.oracle is a fresh
# oracle capture of the same program (trailing blanks stripped like in every
# other gate).
# p1: split rules on ordinary paths - last-slash dir, last-dot ext with the
#   dot-at-remainder-start exception, bare "." ext, empty name, 1-4 by-ref
#   outputs, pre-set slot overwrite, NIL return.
# p2: backslash is not a separator, drive always "", ValType of the result,
#   1-arg form.
# p3: the 263-byte input cap truncates BEFORE splitting (300-char paths),
#   repeated dots, dots in the dir part.
# p4: an embedded NUL byte stops the scan (path via Chr(0)).
# nth/nth2/nth3: hb_NumToHex natural minimal-nibble form, negatives as 16
#   two's-complement digits, width w = max(digits,1), w <= 16 masks to w*4
#   bits, w > 16 zero-pads left; nthw pins the oracle width cap of 32
#   (widths 100 and 100000 both produce a 32-byte string).
H=${1:-./hbc}; D=tests/hb1; T=$(mktemp -d); fail=0
for p in p1 p2 p3 p4 nth nth2 nth3 nthw; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
