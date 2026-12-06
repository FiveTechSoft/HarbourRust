#!/bin/sh
# usage: check.sh HBC  (positives equal the captured oracle output; negatives are rejected with the pinned message)
HBC=${1:?hbc path}; here=$(cd "$(dirname "$0")" && pwd); fail=0; n=0; tmp=$(mktemp -d)
for f in "$here"/*.prg; do b=$(basename "$f" .prg); n=$((n+1))
  "$HBC" "$f" "$tmp/$b.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL $b"; fail=1; continue; }
  "$tmp/$b.bin" </dev/null >"$tmp/$b.out" 2>/dev/null
  if cmp -s "$tmp/$b.out" "$here/res/$b.txt"; then echo "EQUAL $b"; else echo "DIFF $b"; fail=1; fi
done
for f in "$here"/neg/*.prg; do [ -e "$f" ] || continue; b=$(basename "$f" .prg); n=$((n+1))
  if "$HBC" "$f" "$tmp/$b.bin" >"$tmp/$b.msg" 2>&1; then echo "NOT-REJECTED $b"; fail=1
  elif grep -q -e "type mismatch in assignment" -e "a call site omits it" -e "is not measured in this PoC" "$tmp/$b.msg"; then echo "REJECTED $b"; else echo "WRONG-MESSAGE $b"; fail=1; fi
done
rm -rf "$tmp"; echo "fixtures=$n fail=$fail"; exit $fail
