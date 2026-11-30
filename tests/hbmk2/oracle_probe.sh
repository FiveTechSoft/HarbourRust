#!/bin/bash
# usage: bash tests/hbmk2/oracle_probe.sh /path/to/hbmk2 > oracle_capture.txt  (run from tests/hbmk2)
O=$1; T=$(mktemp -d); cp fix/*.prg fix/*.ch $T/; cd $T; mkdir -p sub/src inc; cp fix/sub.prg sub/src/m.prg 2>/dev/null; cp inc.ch inc/
cp /dev/null b2.prg; printf 'function main()\n   ? helper()\n   return nil\n' > m2.prg
run(){ name=$1; shift; rm -f a x; timeout 60 $O -q0 -gtstd "$@" -ox </dev/null >$T/log 2>&1; rc=$?; ex=no; [ -x x ] && ex=yes; echo "$name: rc=$rc executable=$ex"; }
run default-name a.prg
rm -f a; timeout 60 $O -q0 -gtstd a.prg </dev/null >/dev/null 2>&1; echo "default-name-file: rc=$? executable=$([ -x a ] && echo yes || echo no)"
run two-sources m2.prg b.prg
run lib -lnosuchlib a.prg
run other-gt -gtcgi a.prg
run mt -mt a.prg
run shared -shared a.prg
run hblib -hblib a.prg
run main -main=helper b.prg a.prg
run request -request=helper a.prg
run w3-no-es2 -w3 a.prg
run w3-es2-clean -w3 -es2 a.prg
run unused-local-w3-es2 -w3 -es2 w.prg
run non-prg-source a.c
run unknown-option -bogusopt a.prg
run missing-source nofile.prg
run compile-error bad.prg
# H2b additions
mkdir -p inst; run instpath -instpath=inst a.prg; echo "instpath copies: $(ls inst | tr '\n' ' ')"
run icon -icon=x.ico a.prg
run implib -implib a.prg
run instfile -instfile=a:foo a.prg
cp a.prg self.prg; timeout 60 $O -q0 -gtstd -oself.prg self.prg </dev/null >/dev/null 2>&1; echo "o-equals-source: rc=$? source-is-now-ELF=$([ "$(head -c4 self.prg | tail -c3)" = ELF ] && echo yes || echo no)"
timeout 60 $O -q0 -gtstd -oprev a.prg </dev/null >/dev/null 2>&1; cp prev prev0; timeout 60 $O -q0 -gtstd -oprev bad.prg </dev/null >/dev/null 2>&1; echo "failed-build-keeps-previous-exe: rc=$? $(cmp -s prev prev0 && echo unchanged || echo changed)"
timeout 60 $O -q0 -ogt1 a.prg </dev/null >/dev/null 2>&1; echo "stdout without -gtstd (hex): $(./gt1 </dev/null | head -c 40 | od -An -tx1 | tr -d ' \n')..."
timeout 60 $O -q0 -gtstd -ogt2 a.prg </dev/null >/dev/null 2>&1; echo "stdout with -gtstd (hex): $(./gt2 </dev/null | od -An -tx1 | tr -d ' \n')"
printf -- '-gtstd # c\n-oh3\na.prg\n' > h3.hbp; timeout 60 $O -q0 h3.hbp </dev/null >/dev/null 2>&1; echo "hbp mid-line #: rc=$? (the # c words are taken as sources)"
printf -- '-gtstd\n"a.prg"\n-oh2\n' > h2.hbp; timeout 60 $O -q0 h2.hbp </dev/null >/dev/null 2>&1; echo "hbp quoted source: rc=$? executable=$([ -x h2 ] && echo yes || echo no)"
run w3-es2-clean-program -w3 -es2 a.prg
run clear-incpath -i- a.prg
run info -info a.prg
run unknown-include-path -ixx a.prg
run out-name-hash -oab#c a.prg
