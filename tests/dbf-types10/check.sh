#!/bin/bash
# usage: bash tests/dbf-types10/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# TYPES-10 (native INDEX ON <field> TO <file> [DESCENDING]): hbc creates the .ntx from the open table.
# Positives run over FRESH generated files: hbc stdout plus exit code must equal expected/<case>.txt
# (captured from the oracle build of the same program over the same files) AND the produced .ntx must
# be byte-identical to the gen.py reference, itself byte-verified against the oracle product during
# development (probes /tmp/pri/t10: c1/c2/e1/k4, ts1/td1 of t8/t9; the offset table is pre-filled for
# every slot, max is the largest even n with (n+1)*(item+2)<=1022). INDEX ON silently truncates an
# existing file, closes any open order, becomes the active order and leaves the pointer at its top
# (oracle probes o1/o2/st1/st2). p9 pins softseek/last and the Date day-prefix seek over a timestamp
# index CREATED by INDEX ON. Negatives (named failures where the oracle shows a GUI box under -gtstd
# or an unmeasured layout): r1 numeric key (negative-key complement encoding measured, unimplemented),
# V0013: r1 and r3 are positive checks now; see the separate runtime byte-layout gate.
# r2 no open workarea (oracle DBCMD/2001 box), r3 more than one index page (the oracle's page split
# follows the physical record order, probe mp1: 40 records land 20/20; unmeasured). Declared gaps:
# computed key expressions are a COMPILE-time named rejection (oracle admits them); numeric keys;
# multi-page creation; the key expression is stored upper-cased (the oracle preserves the typed case,
# probe k5; the lexer already lost it). Date seeks on a DESCENDING timestamp index keep the TYPES-9
# named rejection. Windows: the source mirrors the Linux one so the next blob regeneration keeps
# compiling; the embedded Windows blob stays frozen (stale hash declared) and this path is unmeasured
# there (no wine here).
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types10); T=$(mktemp -d); fail=0
for v in p1 p2 p3 p4 p5 p6 p7 p8 p9; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types10 $v equals the oracle capture"; else echo "FAIL types10 $v stdout"; fail=1; fi
done
for pair in "p1 c1 ref_c1" "p2 c2 ref_c2" "p3 e1 ref_e1" "p4 k4 ref_k4" "p5 ts1 ref_ts" "p6 ts1d ref_tsd" "p7 o2 ref_c1" "p8 st1 ref_c1" "p9 ts9 ref_ts"; do
  set -- $pair
  if cmp -s $T/w_$1/$2.ntx $T/w_$1/$3.ntx; then echo "PASS types10 $1 produced $2.ntx byte-identical to the reference"; else echo "FAIL types10 $1 $2.ntx bytes"; fail=1; fi
done
for v in r1 r2 r3; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
done
grep -q "llega|" $T/w_r1/out.txt && grep -q "^rc 0" $T/w_r1/out.txt && test -s $T/w_r1/n1.ntx && echo "PASS types10 r1 numeric creation (V0013)" || { echo "FAIL types10 r1"; fail=1; }
grep -q "DBF no workarea is open" $T/w_r2/out.txt && ! grep -q "^rc 0" $T/w_r2/out.txt && echo "PASS types10 r2 no workarea rejected by name" || { echo "FAIL types10 r2"; fail=1; }
grep -q "llega|" $T/w_r3/out.txt && grep -q "^rc 0" $T/w_r3/out.txt && test -s $T/w_r3/mp1.ntx && echo "PASS types10 r3 multi-page creation (B08)" || { echo "FAIL types10 r3"; fail=1; }
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
