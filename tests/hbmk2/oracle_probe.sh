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
