#!/bin/sh
# usage: check.sh HBC
# b*.prg  : must compile and print exactly the captured oracle output (res/NAME.txt)
# n*.prg  : must still be REJECTED (use of a moved value), as before BORROW-1
# mem1.prg: hbc-only memory balance, N = 1, 500, 1000: "pending 0"
HBC=${1:?hbc path}; here=$(cd "$(dirname "$0")" && pwd); fail=0; n=0; tmp=$(mktemp -d)
for f in "$here"/b*.prg; do b=$(basename "$f" .prg); n=$((n+1))
  "$HBC" "$f" "$tmp/$b.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL $b"; fail=1; continue; }
  "$tmp/$b.bin" </dev/null >"$tmp/$b.out" 2>/dev/null
  if cmp -s "$tmp/$b.out" "$here/res/$b.txt"; then echo "EQUAL $b"; else echo "DIFF $b"; fail=1; fi
done
for f in "$here"/n*.prg; do b=$(basename "$f" .prg); n=$((n+1))
  if "$HBC" "$f" "$tmp/$b.bin" >"$tmp/$b.log" 2>&1; then echo "ADMITTED $b"; fail=1
  elif grep -q 'moved' "$tmp/$b.log"; then echo "REJECTED $b"; else echo "OTHERERROR $b"; fail=1; fi
done
for k in 1 500 1000; do n=$((n+1)); sed "s/@N@/$k/g" "$here/mem1.prg" >"$tmp/mem$k.prg"
  "$HBC" "$tmp/mem$k.prg" "$tmp/mem$k.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL mem$k"; fail=1; continue; }
  if "$tmp/mem$k.bin" </dev/null 2>/dev/null | tr -s ' ' | grep -q '^pending 0$'; then echo "BALANCED mem$k"; else echo "UNBALANCED mem$k"; fail=1; fi
done
rm -rf "$tmp"; echo "fixtures=$n fail=$fail"; exit $fail
