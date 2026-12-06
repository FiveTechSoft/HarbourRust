#!/bin/sh
# usage: check.sh HBC  (positives equal the captured oracle output; negatives are rejected with the pinned message)
# Each fixture is a directory: main.prg is the primary input, every other *.prg joins the build via --with (sorted).
HBC=${1:?hbc path}; here=$(cd "$(dirname "$0")" && pwd); fail=0; n=0; tmp=$(mktemp -d)
for d in "$here"/f*; do [ -d "$d" ] || continue; b=$(basename "$d"); n=$((n+1))
  set --; for u in "$d"/*.prg; do case "$(basename "$u")" in main.prg) ;; *) set -- "$@" --with="$u";; esac; done
  "$HBC" "$d/main.prg" "$@" "$tmp/$b.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL $b"; fail=1; continue; }
  "$tmp/$b.bin" </dev/null >"$tmp/$b.out" 2>/dev/null
  if cmp -s "$tmp/$b.out" "$here/res/$b.txt"; then echo "EQUAL $b"; else echo "DIFF $b"; fail=1; fi
done
for d in "$here"/neg/*; do [ -d "$d" ] || continue; b=$(basename "$d"); n=$((n+1))
  set --; for u in "$d"/*.prg; do case "$(basename "$u")" in main.prg) ;; *) set -- "$@" --with="$u";; esac; done
  if "$HBC" "$d/main.prg" "$@" "$tmp/n$b.bin" >"$tmp/n$b.msg" 2>&1; then echo "NOT-REJECTED $b"; fail=1
  elif grep -q "defined in more than one input unit" "$tmp/n$b.msg"; then echo "REJECTED $b"; else echo "WRONG-MESSAGE $b"; fail=1; fi
done
rm -rf "$tmp"; echo "fixtures=$n fail=$fail"; exit $fail
