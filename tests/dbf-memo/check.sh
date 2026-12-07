#!/bin/bash
# usage: bash tests/dbf-memo/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# Positives: hbc output and exit code equal expected/<variant>.txt, captured from the oracle build of rd.prg
# over the same generated files. Negatives: the oracle stops with a run-time error box on these files;
# hbc rejects the open with a named message and a non-zero exit code.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-memo); T=$(mktemp -d); fail=0
python3 $D/gen.py $T/fx
for v in ok past_end zeros block0 padded dbt_cut dbt_header_only; do
  mkdir $T/w_$v; cp $T/fx/$v/* $T/w_$v/; cp $D/rd.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on rd.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS memo $v equals the oracle capture"; else echo "FAIL memo $v"; fail=1; fi
done
for v in bad_ref_letters bad_ref_left no_dbt; do
  mkdir $T/w_$v; cp $T/fx/$v/* $T/w_$v/; cp $D/rd.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on rd.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if grep -q "DBF open rejected" $T/w_$v/out.txt && ! grep -q "^rc 0" $T/w_$v/out.txt; then echo "PASS memo $v rejected by name"; else echo "FAIL memo $v"; fail=1; fi
done
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
