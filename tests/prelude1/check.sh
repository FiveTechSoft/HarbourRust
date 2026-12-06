#!/bin/sh
# usage: check.sh HBC  (compiles each fixture with HBC and compares with the captured oracle output)
HBC=${1:?hbc path}; here=$(cd "$(dirname "$0")" && pwd); fail=0; n=0; tmp=$(mktemp -d)
for f in "$here"/*.prg; do b=$(basename "$f" .prg); n=$((n+1))
  "$HBC" "$f" "$tmp/$b.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL $b"; fail=1; continue; }
  "$tmp/$b.bin" </dev/null >"$tmp/$b.out" 2>/dev/null
  if cmp -s "$tmp/$b.out" "$here/res/$b.txt"; then echo "EQUAL $b"; else echo "DIFF $b"; fail=1; fi
done
rm -rf "$tmp"; echo "fixtures=$n fail=$fail"; exit $fail
