#!/bin/bash
# usage: bash tests/dynrecv/check.sh ./hbc   (from the repo root)
# Front (b): a local assigned fresh objects of unrelated classes keeps a tagged (Dyn) slot and dispatches by runtime class.
# Positives equal the oracle capture, EXCEPT dynrecv_2scope and dynrecv_mixed: the oracle rejects block-LOCAL shapes
# (E0004 "LOCAL declaration follows executable statement"), so 2scope's expectation is a capture of the PUBLISHED
# compiler (block-scoped static dispatch is existing behaviour this front must not regress, C2 item 1) and mixed's is
# constructed from that capture plus the oracle-captured dy_local semantics (widened scope dispatches dynamically,
# sibling scope of the same name stays static and keeps member reads). Kept limits are named compile rejections, each
# with an oracle capture of the oracle's own (accepting) behaviour. rej/nest, nest2, byref, byref2 are block-LOCAL shapes the
# oracle itself rejects (E0004), so they carry .published captures (the published compiler's message) instead; the
# scope tests prove widening never leaks into a sibling or enclosing binding and never miscompiles. dynrecv_loop also measures peak RSS (C2 item 3).
H=${1:-./hbc}; D=tests/dynrecv; T=$(mktemp -d); fail=0
for f in $D/dynrecv_*.prg; do p=$(basename $f .prg)
  $H $f $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out; cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == expected capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
scalar reassigning it to a non-object value is not in this increment
chain on a Dyn value
member on a Dyn value
args B1 dynamic message arguments require
retv B1 Dyn arithmetic/comparison is outside scope
virt B1 Dyn arithmetic/comparison is outside scope
foreach B1 mixed-method programs do not yet combine with
switch B1 mixed-method programs do not yet combine with
nest duplicate local
nest2 duplicate local
byref B1 mixed-method programs do not yet combine with
byref2 B1 mixed-method programs do not yet combine with
LIST
# retain/free of the Dyn slot under reassignment: 300000 fresh objects must not grow peak RSS (C2 item 3)
$H $D/dynrecv_loop.prg $T/l >/dev/null 2>&1
rss=$(python3 -I -S -c '
import os,sys
pid=os.fork()
if pid==0:
 os.dup2(os.open("/dev/null",os.O_RDONLY),0); os.dup2(os.open(sys.argv[2],os.O_WRONLY|os.O_CREAT|os.O_TRUNC),1); os.execv(sys.argv[1],[sys.argv[1]])
_,st,ru=os.wait4(pid,0)
print(ru.ru_maxrss)
' $T/l $T/l.out)
if [ "${rss:-999999}" -lt 8000 ]; then echo "PASS dynrecv_loop peak RSS ${rss} KB < 8000"; else echo "FAIL dynrecv_loop peak RSS ${rss} KB"; fail=1; fi
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
