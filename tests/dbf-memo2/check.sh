#!/bin/bash
# usage: bash tests/dbf-memo2/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# MEMO-2 (memo writes): each positive runs over a FRESH generated table (the probes write), and hbc output
# plus exit code must equal expected/<case>.txt, captured from the oracle build of the same program over
# the same generated files. Negative: REPLACE on a readonly=.T. open is rejected by name with a non-zero
# exit (the oracle shows an error box and waits for a key; hbc names it, declared gap).
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-memo2); T=$(mktemp -d); fail=0
for v in short long bounds append empty reopen third chr26; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS memo2 $v equals the oracle capture"; else echo "FAIL memo2 $v"; fail=1; fi
done
mkdir $T/w_ro; python3 $D/gen.py $T/w_ro >/dev/null; cp $D/ro.prg $T/w_ro/
( cd $T/w_ro; $H --hbmk2 -q0 -gtstd -on ro.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "requires a readonly=.F. open" $T/w_ro/out.txt && ! grep -q "^rc 0" $T/w_ro/out.txt; then echo "PASS memo2 ro rejected by name"; else echo "FAIL memo2 ro"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
