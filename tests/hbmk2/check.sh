#!/bin/bash
# usage: bash tests/hbmk2/check.sh ./hbc   (from the repo root). Own fixtures only.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/hbmk2); T=$(mktemp -d); fail=0
cp $H $T/hbmk2; M=$T/hbmk2   # a COPY named hbmk2 (not a symlink) must work, and so must a hard link
mkdir -p $T/hlk; ln $T/hbmk2 $T/hlk/hbmk2 2>/dev/null || cp $T/hbmk2 $T/hlk/hbmk2
ok(){ echo "PASS $1"; }; ko(){ echo "FAIL $1"; fail=1; }
cd $T; cp $D/fix/*.prg $D/fix/*.ch . 2>/dev/null; mkdir -p sub/src inc; cp $D/fix/sub.prg sub/src/m.prg; cp $D/fix/inc.ch inc/
# 1 default output name is the source stem, plain build
$M -q0 -gtstd a.prg </dev/null >/dev/null 2>&1; [ -x ./a ] && [ "$(./a </dev/null | sed '/^$/d')" = "hello a" ] && ok "default output name = source stem, run output" || ko "default name"
# 2 -o<name>, -o into a missing directory (created, like hbmk2)
$M -q0 -gtstd -onodir/x a.prg >/dev/null 2>&1; [ -x nodir/x ] && ok "-o into a missing directory creates it" || ko "-o dir"
# 3 -D and -i/-I/-incpath
$M -q0 -gtstd -DFOO=7 -od1 d.prg >/dev/null 2>&1; $M -q0 -gtstd -od2 d.prg >/dev/null 2>&1
[ "$(./d1 </dev/null | tr -s ' ' | sed '/^$/d')" = "foo 7" ] && [ "$(./d2 </dev/null | sed '/^$/d')" = "nofoo" ] && ok "-D defines" || ko "-D"
for o in -iinc -Iinc -incpath=inc; do $M -q0 -gtstd $o -oic ic.prg >/dev/null 2>&1; [ "$(./ic </dev/null | sed '/^$/d')" = "inc-value" ] && ok "include path $o" || ko "include path $o"; rm -f ic; done
# 4 same-directory include from another cwd
mkdir -p w; (cd w && $M -q0 -gtstd -o../sd ../s.prg >/dev/null 2>&1); [ "$(./sd </dev/null | sed '/^$/d')" = "same-dir" ] && ok "include next to the source" || ko "same-dir include"
# 5 project files: sources and -o relative to the .hbp directory, comments, several tokens per line
printf '# comment\n-gtstd\n-obin/app\nsrc/m.prg\n' > sub/app.hbp; $M -q0 sub/app.hbp >/dev/null 2>&1; [ -x sub/bin/app ] && [ "$(sub/bin/app </dev/null | sed '/^$/d')" = "in sub" ] && ok ".hbp: -o and sources relative to the project dir" || ko ".hbp paths"
printf -- '-gtstd\n-w1\n' > o.hbm; $M -q0 o.hbm a.prg -ohm >/dev/null 2>&1; [ "$(./hm </dev/null | sed '/^$/d')" = "hello a" ] && ok ".hbm options file" || ko ".hbm"
printf -- '-gtstd\n-ofromhbp\na.prg\n' > s.hbp; $M -q0 -ofromcli s.hbp >/dev/null 2>&1; [ -x fromhbp ] && [ ! -e fromcli ] && ok "the later -o (project file) wins" || ko "-o order"
# 6 -run executes the program (exit status 0 from the build tool)
out=$($M -q0 -gtstd -run a.prg </dev/null 2>&1); rc=$?; [ $rc = 0 ] && echo "$out" | grep -q "hello a" && ok "-run runs the program, rc 0" || ko "-run"
# 7 failures are rc 6 and write no executable
$M -q0 -gtstd -obad bad.prg >/dev/null 2>&1; rc=$?; [ $rc = 6 ] && [ ! -e bad ] && ok "compile error: rc 6 (oracle rc 6), no output" || ko "compile error rc ($rc)"
$M -q0 -gtstd nofile.prg >/dev/null 2>&1; rc=$?; [ $rc = 6 ] && ok "missing source: rc 6 (oracle rc 6)" || ko "missing source ($rc)"
$M -q0 -gtstd -bogusopt a.prg >/dev/null 2>&1; rc=$?; [ $rc = 6 ] && ok "unknown option: rc 6 (oracle rc 6)" || ko "unknown option ($rc)"
# 7b copy and hard link named hbmk2 re-enter the compiler, not hbmk2 mode
$T/hlk/hbmk2 -q0 -gtstd -ohl a.prg >/dev/null 2>&1; [ "$(./hl </dev/null | sed '/^$/d')" = "hello a" ] && ok "hard link / copy named hbmk2 builds" || ko "hard link"
# 7c -o equal to the source is rejected and the source is untouched; a failed build keeps the previous executable
cp a.prg self.prg; $M -q0 -gtstd -oself.prg self.prg >/dev/null 2>&1; rc=$?; cmp -s a.prg self.prg && [ $rc = 6 ] && ok "-o equal to the source rejected (oracle overwrites the source), source intact" || ko "-o == source"
cp a prev; $M -q0 -gtstd -oprev bad.prg >/dev/null 2>&1; cmp -s a prev && ok "failed build keeps the previous executable (oracle: same)" || ko "prior exe"
# 7d output name containing # is a plain name (oracle: file ab#c); a real .hbp with # in the middle of a line is rejected (oracle: rc 6, the words after # become sources)
$M -q0 -gtstd -oab#c a.prg >/dev/null 2>&1; [ -x "ab#c" ] && ok "-oab#c makes file ab#c (oracle: same)" || ko "-oab#c"
printf -- '-gtstd # trailing comment\n-ohp9\na.prg\n' > mid.hbp; $M -q0 mid.hbp >/dev/null 2>&1; rc=$?; [ $rc = 6 ] && [ ! -e hp9 ] && ok ".hbp with # in mid-line: rc 6, no output (oracle: rc 6)" || ko ".hbp mid-line # ($rc)"
# 8 named rejections of what Harbour accepts (oracle captures in tests/hbmk2/oracle_capture.txt)
while read name args; do $M -q0 -gtstd $args >$T/rj.out 2>&1; rc=$?; if [ $rc = 6 ] && grep -q "not supported by hbc" $T/rj.out; then ok "rejected by name: $name"; else ko "reject $name ($rc)"; fi; done <<'LIST'
lib -lhbct a.prg
other-gt -gtwin a.prg
shared -shared a.prg
hblib -hblib a.prg
main -main=other a.prg
request -request=other a.prg
w3-es2 -w3 -es2 a.prg
non-prg-source a.c
instpath -instpath=inst a.prg
clear-incpath -i- a.prg
info -info a.prg
implib -implib a.prg
instfile -instfile=a:b a.prg
unknown-inc -incx a.prg
quoted-token -o"q a.prg
quoted-source "a.prg"
hash-midline #c a.prg
LIST
# 9 HBMK-1: options with no effect on the program (probed against the oracle), @list files, several .prg
for o in -mt -gtcgi -warn=yes -cflag=-O0 -prgflag=-w3 -ldflag=-s -icon=x.ico -plat=linux -comp=gcc -main=Main -cpp -gui -debug -ignore; do rm -f nop; $M -q0 -gtstd $o -onop a.prg >/dev/null 2>&1; [ "$(./nop </dev/null | sed '/^$/d')" = "hello a" ] && ok "no-op option $o" || ko "no-op option $o"; done
for ord in "mm.prg oo.prg" "oo.prg mm.prg"; do rm -f two; $M -q0 -gtstd -otwo $ord >/dev/null 2>&1; [ "$(./two </dev/null | sed '/^$/d')" = "from other" ] && ok "two sources ($ord): the module with Main is the entry" || ko "two sources $ord"; done
printf -- '-gtstd\n-ofromlist\nmm.prg oo.prg\n' > l.lst; rm -f fromlist; $M -q0 @l.lst >/dev/null 2>&1; [ "$(./fromlist </dev/null | sed '/^$/d')" = "from other" ] && ok "@list file" || ko "@list file"
$M -q0 -gtstd -oun mm.prg nofile.prg >/dev/null 2>&1; rc=$?; [ $rc = 6 ] && ok "missing second source: rc 6" || ko "missing second source ($rc)"
rm -rf $T; [ $fail = 0 ] && echo "ALL GREEN" || { echo FAILED; exit 1; }
